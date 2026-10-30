function st=scheduler_init_v2(kind,nCh,pDet,pFA,dwellPrior,adaptDwell,learnTransitions,oracleTransition,transPseudo,explorationMode,explorationWeight)
    % Optional args (added 2026-10-18 for the dwell-sensitivity study):
    %   dwellPrior  - dwell value (seconds) the scheduler assumes. Default 0.75e-3.
    %   adaptDwell  - true = learn dwell online (the estimator was shown NOT to
    %                 converge, see PROGRESS_LOG); default false = dwell frozen
    %                 at dwellPrior. Old 4-argument calls keep the frozen default.
    if nargin < 5 || isempty(dwellPrior), dwellPrior = 0.75e-3; end
    if nargin < 6 || isempty(adaptDwell), adaptDwell = false; end
    % Ablation options (added for the dwell-effect decomposition study):
    %   learnTransitions - false = never update the transition matrix.
    %   oracleTransition - [nCh x nCh] matrix to start from (e.g. the TRUE matrix).
    % Defaults (true, []) reproduce all earlier behaviour exactly.
    if nargin < 7 || isempty(learnTransitions), learnTransitions = true; end
    if nargin < 8, oracleTransition = []; end
    % transPseudo - Dirichlet pseudocount added to EVERY transition-count cell.
    % Default 64/nCh (row mass 64). Historically 0.25 gave 4 pseudo-observations
    % per row, which can swamp the ~3 real observations per row a run collects.
    if nargin < 9 || isempty(transPseudo), transPseudo = 64/nCh; end
    % explorationMode/explorationWeight (added 2026-10-18 for the
    % row-coverage-aware exploration patch -- direct response to the
    % event-purity diagnostic showing only ~2.6-4.0 of 16 channel rows
    % ever accumulate rows>=3 real transition observations).
    %   'fixed'       - old behaviour: blend predBelief with a FLAT
    %                   uniform distribution at weight explorationWeight
    %                   (default 0.08). Reproduces all earlier results
    %                   exactly -- this stays the default.
    %   'uncertainty' - blend predBelief with a distribution that is
    %                   concentrated on UNDER-SAMPLED "from" channels
    %                   (low real transitionCounts row-mass), so the
    %                   scheduler deliberately spends sensing actions
    %                   closing specifically the coverage gap the
    %                   diagnostic found, instead of exploring uniformly
    %                   at random.
    if nargin < 10 || isempty(explorationMode), explorationMode = 'fixed'; end
    if nargin < 11 || isempty(explorationWeight), explorationWeight = 0.08; end
    st.kind=kind;
    st.nCh=nCh;
    st.rrIndex=0;

    % Observation history only.
    st.lastSensedTime=-inf(1,nCh);
    st.lastDetectedTime=-inf(1,nCh);

    % FIX#2: cooldown is now tracked uniformly for every scheduler kind.
    % Previously only 'reactive' ever wrote cooldownCh/cooldownUntil
    % (inside the old scheduler_update_v2), which left the predictive
    % branch's own cooldown check in scheduler_choose_v2 permanently
    % unreachable -- it looked like a working anti-repeat mechanism but
    % never actually fired. Harmless for roundrobin/random (they never
    % read it), but now consistent and actually functional everywhere
    % that checks it.
    st.cooldownCh=0;
    st.cooldownUntil=-inf;
    st.cooldownDuration=0;

    % Predictive state.
    st.transitionCounts=transPseudo*ones(nCh,nCh);
    st.transitionProb=normalize_rows_v2(st.transitionCounts);
    st.learnTransitions=learnTransitions;
    st.transPseudo=transPseudo;   % stored so scheduler_choose_v2 can back
                                   % out REAL (non-pseudocount) row mass.
    if ~isempty(oracleTransition)
        st.transitionProb=normalize_rows_v2(oracleTransition);
    end

    st.explorationMode=explorationMode;
    st.explorationWeight=explorationWeight;

    % FIX#3/4: belief is now a continuously-maintained Bayes filter
    % (predict every action via scheduler_choose_v2, update every action
    % -- hit or miss -- via scheduler_update_v2), anchored by beliefTime,
    % not just a value that only changes at detection events.
    st.belief=ones(1,nCh)/nCh;
    st.beliefTime=0;

    st.lastDetCh=NaN;
    st.lastDetTime=-inf;

    % Sensor model parameters the belief filter needs. Passed in
    % explicitly (rather than hardcoded) so a future experiment can give
    % the scheduler a MISMATCHED Pd/Pfa vs the simulation's true values,
    % to study robustness to sensor-model error -- out of scope for this
    % pass, but the plumbing is now in place for it.
    st.pDet=pDet;
    st.pFA=pFA;

    % The receiver does NOT know the true 1 ms dwell.
    % Start with a deliberately imperfect generic prior and learn from data.
    st.dwellEstimate=dwellPrior;
    st.adaptDwell=adaptDwell;
    st.traceDwell=false;   % set true only for single-run debugging
    st.dwellMin=0.40e-3;
    st.dwellMax=2.00e-3;
    st.dwellEvidence=[];
    st.sameChannelIntervals=[];

    % ---- stream-EM learner options (added 2026-10-22) ----
    % Default is 'em' with row mass 64 at 16 channels. The historical
    % 'gate' learner is still selectable using schedOpts.learnMode='gate'.
    st.learnMode='em';
    st.emEvery=100;                 % refit every emEvery actions
    st.emIters=2;                   % EM iterations per refit (warm start)
    st.priorCounts=st.transitionCounts;   % overwritten in simulate_scheduler_v2 after any prior override
    st.histN=0;
    st.histCh=zeros(1,4096);
    st.histDet=false(1,4096);
    st.histT=zeros(1,4096);

    st.predictionCount=0;
    st.predictionCorrect=0;
    st.lastPrediction=NaN;
    st.lastPredictionTime=-inf;
end
