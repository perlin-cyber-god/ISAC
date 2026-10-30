function log=simulate_scheduler_v2(hopSeq,hopDwell,schedKind,retuneTime,rxDwell,pDet,pFA,nCh,detStream,verboseTrace,schedOpts)
    % ------------------------------------------------------------------
    % FIX (pairing): hit/fa used to be computed as
    %   hit = (ch==trueCh) && (rand<pDet);
    %   fa  = (~hit) && (rand<pFA);
    % MATLAB's && short-circuits, so rand() was only CALLED when the
    % left side was true. That means the number of random draws consumed
    % per action depended on which channel the scheduler picked -- so
    % two schedulers given the "same seed" would silently diverge onto
    % different points in the random stream within a handful of actions,
    % because they don't hit/miss at the same rate. Seeding rng()
    % identically before each scheduler call (as the multi-seed harness
    % does) therefore did NOT guarantee paired detection outcomes.
    %
    % Fix: draw r1, r2 UNCONDITIONALLY every action, before either is
    % used, and draw them from a dedicated RandStream (detStream) that
    % is entirely separate from the scheduler's own policy randomness
    % (e.g. 'random' kind's channel pick, 'reactive' kind's explore
    % flag -- both of those still use the ordinary global rand/randi,
    % since they're part of the POLICY being evaluated and should be
    % free to differ between schedulers). Every scheduler now consumes
    % exactly 2 draws from detStream per action, always, regardless of
    % its own channel choice -- so resetting detStream to the same seed
    % before each scheduler call gives TRUE lockstep pairing: identical
    % "did this sensing action succeed" outcomes action-by-action across
    % all 4 schedulers, for a given trial+scenario.
    %
    % detStream is optional for backward compatibility: if omitted, this
    % falls back to the global rand() exactly as before (unconditional
    % draws, so still an improvement, just not independently seedable
    % from the scheduler's own policy randomness).
    % ------------------------------------------------------------------
    if nargin < 9 || isempty(detStream)
        detStream = [];   % fall back to global stream below
    end
    if nargin < 10 || isempty(verboseTrace)
        verboseTrace = false;   % TRACE prints off by default -- turn on
                                 % only for single-run debugging, not
                                 % multi-seed harness runs (where it
                                 % would print thousands of lines).
    end

    % schedOpts (optional struct): fields dwellPrior (s), adaptDwell (logical).
    dwellPrior = []; adaptDwell = []; learnTransitions = []; oracleTransition = []; transPseudo = [];
    % explorationMode/explorationWeight (2026-10-18 exploration patch):
    %   explorationMode   - 'fixed' (default, reproduces all earlier runs)
    %                       or 'uncertainty' (row-coverage-aware explore).
    %   explorationWeight - blend weight, default 0.08 either way.
    explorationMode = []; explorationWeight = [];
    % priorMatrix/priorStrength (2026-10-18, shrinkage sweep): learning starts from
    % counts = priorStrength*rownormalise(priorMatrix) (row mass = priorStrength pseudo-obs)
    % instead of flat transPseudo counts. Defaults ([]) reproduce all earlier runs exactly.
    priorMatrix = []; priorStrength = [];
    % learnMode/emEvery/emIters: 'em' (default) or explicit legacy 'gate'.
    learnMode = []; emEvery = []; emIters = [];
    if nargin >= 11 && isstruct(schedOpts)
        if isfield(schedOpts,'dwellPrior'), dwellPrior = schedOpts.dwellPrior; end
        if isfield(schedOpts,'adaptDwell'), adaptDwell = schedOpts.adaptDwell; end
        if isfield(schedOpts,'learnTransitions'), learnTransitions = schedOpts.learnTransitions; end
        if isfield(schedOpts,'oracleTransition'), oracleTransition = schedOpts.oracleTransition; end
        if isfield(schedOpts,'transPseudo'), transPseudo = schedOpts.transPseudo; end
        if isfield(schedOpts,'explorationMode'), explorationMode = schedOpts.explorationMode; end
        if isfield(schedOpts,'explorationWeight'), explorationWeight = schedOpts.explorationWeight; end
        if isfield(schedOpts,'priorMatrix'), priorMatrix = schedOpts.priorMatrix; end
        if isfield(schedOpts,'priorStrength'), priorStrength = schedOpts.priorStrength; end
        if isfield(schedOpts,'learnMode'), learnMode = schedOpts.learnMode; end
        if isfield(schedOpts,'emEvery'), emEvery = schedOpts.emEvery; end
        if isfield(schedOpts,'emIters'), emIters = schedOpts.emIters; end
    end

    Ttotal=numel(hopSeq)*hopDwell;
    st=scheduler_init_v2(schedKind,nCh,pDet,pFA,dwellPrior,adaptDwell,learnTransitions,oracleTransition,transPseudo,explorationMode,explorationWeight);
    if ~isempty(priorMatrix) && ~isempty(priorStrength) && priorStrength > 0
        st.transitionCounts = priorStrength*normalize_rows_v2(priorMatrix);
        st.transitionProb = normalize_rows_v2(st.transitionCounts);
    end
    % The EM learner's prior is whatever the counts are after any prior override.
    st.priorCounts = st.transitionCounts;
    if ~isempty(learnMode), st.learnMode = learnMode; end
    if ~isempty(emEvery),   st.emEvery   = emEvery;   end
    if ~isempty(emIters),   st.emIters   = emIters;   end
    cursor=0;
    k=0;

    log=struct('t',{},'ch',{},'detected',{},'isFalseAlarm',{}, ...
        'trueCh',{},'isPred',{},'predictedCh',{},'dwellEstimate',{}, ...
        'belief',{});

    while cursor<Ttotal
        [ch,isPred,st]=scheduler_choose_v2(st,cursor,retuneTime,rxDwell);
        tSense=cursor+retuneTime+rxDwell/2;
        trueCh=true_channel_at_v2(tSense,hopSeq,hopDwell);

        % Unconditional draws -- see FIX note above. r1 is always spent
        % on the Pd test, r2 is always spent on the Pfa test, regardless
        % of whether hit turns out true or false.
        if isempty(detStream)
            r1 = rand; r2 = rand;
        else
            r1 = rand(detStream); r2 = rand(detStream);
        end
        hit = (ch==trueCh) && (r1<pDet);
        fa  = (~hit) && (r2<pFA);
        detected=hit || fa;

        k=k+1;
        log(k).t=tSense;
        log(k).ch=ch;
        log(k).detected=detected;
        log(k).isFalseAlarm=fa;
        log(k).trueCh=trueCh;
        log(k).isPred=isPred;
        log(k).predictedCh=ch;
        log(k).dwellEstimate=st.dwellEstimate;
        log(k).belief=st.belief;

        if verboseTrace && strcmp(schedKind, 'predictive') && k <= 15
            [peakBelief, beliefCh] = max(st.belief);
            fprintf(['TRACE k=%02d | t=%.3f ms | chosen=%2d | true=%2d | ' ...
                     'detected=%d | beliefPeakCh=%2d | peak=%.3f | ' ...
                     'beliefAtChosen=%.3f\n'], ...
                k, 1e3*tSense, ch, trueCh, detected, ...
                beliefCh, peakBelief, st.belief(ch));
        end

        % The scheduler receives only its actual observation. trueCh is
        % retained in the simulation log strictly for offline evaluation.
        st = scheduler_update_v2(st, ch, tSense, detected);

        cursor=cursor+retuneTime+rxDwell;
    end

    for ii=1:numel(log)
        log(ii).finalTransition=st.transitionProb;
        log(ii).finalTransitionCounts=st.transitionCounts;
        log(ii).finalDwellEstimate=st.dwellEstimate;
    end
end