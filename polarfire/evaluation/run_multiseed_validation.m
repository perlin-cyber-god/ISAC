%% ========================================================================
%  MULTI-SEED VALIDATION HARNESS
%  ========================================================================
%  Wraps the existing Part O (simulate_scheduler_v2 x compute_metrics_v2)
%  in an outer loop over nTrials independent seeds, for each of the 4
%  emitter scenarios x 4 schedulers, and reports mean +/- std +/- 95% CI
%  for continuity (all schedulers) and prediction accuracy (predictive only).
%
%  WHY THIS EXISTS: a single seed's result (what Part Q prints) cannot
%  distinguish a real effect from seed noise. With only ~47 single-hop
%  transition-learning events per scenario per run (measured from your
%  own DWELL TRACE output), a single run's selectAcc or continuity could
%  plausibly swing by several points from seed to seed. This harness
%  answers: is the predictive scheduler's advantage in C_Markov/
%  D_Persistent repeatable, or was it one lucky run?
%
%  Requires: nHopsSim6, hopDwell6, retuneTime6, rxDwell6,
%  pDetectGivenTuned6, falseAlarmProb6, nCh6 all already in the workspace
%  (i.e. run this AFTER Parts A-N). It does NOT reuse the scenarioSeqs6
%  built once in Part M -- see "FIX (round 2)" below for why.
%
%  FIX (round 2), applied after review caught two real flaws in the first
%  version of this harness:
%
%   1. Each scheduler receives a dedicated detection RandStream reset to
%      the same seed for a given trial/scenario. The stream is separate
%      from global RNG used by scheduler policy randomness. The scheduler
%      draws two detection uniforms unconditionally per action, keeping
%      detection-noise draws aligned by action index across schedulers.
%
%   2. THE HIDDEN EMITTER SEQUENCE IS NOW REGENERATED PER TRIAL, not
%      reused from one fixed scenarioSeqs6 built once in Part M. The
%      first version held hopSeq fixed across all 25 trials and only
%      varied detection-noise draws -- so the reported CIs described
%      variability in sensor noise for ONE specific emitter realization,
%      not variability across independently-drawn emitter behavior. This
%      version rebuilds the structured transition matrix (for C/D) and
%      redraws the random sequence (for B) fresh inside the trial loop,
%      seeded deterministically per trial so the whole thing stays
%      reproducible. The Markov-chain helper's third argument is startCh,
%      not a seed; the trial RNG is set before generating the sequences.
% ========================================================================

nTrials = 25;   % 20-30 is the range discussed; 25 is a reasonable default

scenarioNames6 = {'A_Deterministic','B_Random','C_Markov','D_Persistent'};
schedulers6 = {'roundrobin','random','reactive','predictive'};

% Storage: continuity(scenario, scheduler, trial)
contAll = nan(numel(scenarioNames6), numel(schedulers6), nTrials);
% Selection accuracy is meaningful for predictive actions only.
selectAccAll = nan(numel(scenarioNames6), nTrials);
faRateAll = nan(numel(scenarioNames6), numel(schedulers6), nTrials);
sensingEffAll = nan(numel(scenarioNames6), numel(schedulers6), nTrials);

predIdx = find(strcmp(schedulers6,'predictive'));

fprintf('=== Multi-seed validation: %d trials x %d scenarios x %d schedulers ===\n', ...
    nTrials, numel(scenarioNames6), numel(schedulers6));
fprintf('(this will take a while -- %d total simulate_scheduler_v2 calls)\n\n', ...
    nTrials*numel(scenarioNames6)*numel(schedulers6));

for trial = 1:nTrials
    % --- regenerate the hidden emitter sequence for THIS trial, fresh,
    %     seeded deterministically from the trial index only (not from
    %     scenario or scheduler) so all 4 scenarios in a trial come from
    %     one consistent "world" draw, and the draw differs trial to
    %     trial as intended. ---
    rng(9000 + trial);
    pSelf6 = 0.50;
    markovMat6_trial = build_structured_transition_matrix_v2(nCh6);
    burstyMat6_trial = (1-pSelf6)*markovMat6_trial;
    burstyMat6_trial(1:nCh6+1:end) = burstyMat6_trial(1:nCh6+1:end) + pSelf6;

    trialSeqs = struct();
    trialSeqs.A_Deterministic = mod((0:nHopsSim6-1).',nCh6)+1;   % no randomness by design
    trialSeqs.B_Random        = randi(nCh6,nHopsSim6,1);
    trialSeqs.C_Markov        = simulate_markov_chain_v2(markovMat6_trial,nHopsSim6,1);
    trialSeqs.D_Persistent    = simulate_markov_chain_v2(burstyMat6_trial,nHopsSim6,1);

    for si = 1:numel(scenarioNames6)
        hopSeq = trialSeqs.(scenarioNames6{si});

        % Base seed for this (trial, scenario) pair -- now IDENTICAL
        % across all 4 schedulers (true pairing, see FIX #1 above).
        baseSeed = 20000 + 1000*trial + 10*si;

        for ki = 1:numel(schedulers6)
            % Keep policy randomness and detection randomness separate.
            % Reset both streams for each scheduler so the comparison is
            % reproducible; only detStream drives Pd/Pfa draws.
            rng(baseSeed, 'twister');
            detStream = RandStream('mt19937ar', 'Seed', baseSeed);
            log6 = simulate_scheduler_v2(hopSeq, hopDwell6, schedulers6{ki}, ...
                retuneTime6, rxDwell6, pDetectGivenTuned6, falseAlarmProb6, ...
                nCh6, detStream, false, struct('learnMode','gate','transPseudo',4/nCh6));
            m = compute_metrics_v2(log6, hopSeq, hopDwell6, nCh6, retuneTime6, rxDwell6);

            contAll(si, ki, trial) = m.continuity;
            sensingEffAll(si, ki, trial) = m.sensingEfficiency;
            faRateAll(si, ki, trial) = m.falseAlarmRatePerAction;
            if ki == predIdx
                selectAccAll(si, trial) = m.predictionAccuracy;
            end
        end
    end
    if mod(trial,5)==0
        fprintf('  completed trial %d/%d\n', trial, nTrials);
    end
end
fprintf('\nDone.\n\n');

%% ---- Summary: continuity mean/std/95%% CI per scenario x scheduler ----
fprintf('=== Continuity: mean %% +/- std [95%% CI], n=%d trials ===\n', nTrials);
fprintf('%-16s %-12s %8s %8s %18s\n','Scenario','Scheduler','Mean%','Std%','95%% CI (%%)');
for si = 1:numel(scenarioNames6)
    for ki = 1:numel(schedulers6)
        vals = squeeze(contAll(si,ki,:)) * 100;
        validVals = vals(isfinite(vals));
        mu = mean(validVals);
        sd = std(validVals);
        nValid = numel(validVals);
        if nValid >= 2
            ci = tinv(0.975, nValid-1) * sd / sqrt(nValid);
        else
            ci = NaN;
        end
        fprintf('%-16s %-12s %8.2f %8.2f %9.2f to %-6.2f\n', ...
            strrep(scenarioNames6{si},'_',' '), schedulers6{ki}, mu, sd, mu-ci, mu+ci);
    end
    fprintf('\n');
end

%% ---- Summary: predictive selectAcc mean/std/95%% CI per scenario ----
fprintf('=== Predictive selectAcc: mean %% +/- std [95%% CI], n=%d trials ===\n', nTrials);
fprintf('%-16s %8s %8s %18s\n','Scenario','Mean%','Std%','95%% CI (%%)');
for si = 1:numel(scenarioNames6)
    vals = squeeze(selectAccAll(si,:)) * 100;
    validVals = vals(isfinite(vals));
    nValid = numel(validVals);
    mu = mean(validVals);
    sd = std(validVals);
    if nValid >= 2
        ci = tinv(0.975, nValid-1) * sd / sqrt(nValid);
    else
        ci = NaN;
    end
    fprintf('%-16s %8.2f %8.2f %9.2f to %-6.2f\n', ...
        strrep(scenarioNames6{si},'_',' '), mu, sd, mu-ci, mu+ci);
end
fprintf('\n');

%% ---- Paired comparison: predictive vs roundrobin, per scenario ----
%  This is the test that actually answers "is the predictive advantage
%  real?" -- for each trial, compute (predictive continuity - roundrobin
%  continuity) using that trial's PAIRED draws, then look at the mean and
%  CI of that DIFFERENCE. If the CI excludes zero, the advantage (or
%  disadvantage) is unlikely to be pure seed noise.
%% ---- Paired comparison: predictive vs roundrobin ----
rrIdx = find(strcmp(schedulers6, 'roundrobin'));

fprintf(['=== Paired difference (predictive - roundrobin) ', ...
    'continuity, n=%d trials ===\n'], nTrials);

fprintf('%-20s %10s %10s %22s\n', ...
    'Scenario', 'MeanDiff%', 'StdDiff%', '95% CI of diff (%)');

for si = 1:numel(scenarioNames6)
    diffs = squeeze(contAll(si,predIdx,:) - ...
                    contAll(si,rrIdx,:)) * 100;

    diffs = diffs(isfinite(diffs));
    n = numel(diffs);
    if n < 2
        fprintf('%-20s insufficient valid trials (n=%d)\n', ...
            strrep(scenarioNames6{si}, '_', ' '), n);
        continue;
    end

    mu = mean(diffs);
    sd = std(diffs);

    % Two-sided 95% Student t confidence interval
    tcrit = tinv(0.975, n-1);
    halfWidth = tcrit * sd / sqrt(n);

    ciLow = mu - halfWidth;
    ciHigh = mu + halfWidth;

    if ciLow > 0
        verdict = 'Predictive higher';
    elseif ciHigh < 0
        verdict = 'Predictive lower';
    else
        verdict = 'Inconclusive';
    end

    fprintf('%-20s %10.2f %10.2f %9.2f to %-8.2f %s\n', ...
        strrep(scenarioNames6{si}, '_', ' '), ...
        mu, sd, ciLow, ciHigh, verdict);
end

%% ---- Additional diagnostics: sensing efficiency and false alarms ----
fprintf('=== Sensing efficiency: mean %% across trials ===\n');
fprintf('%-20s %-12s %10s\n', 'Scenario', 'Scheduler', 'Mean%');
for si = 1:numel(scenarioNames6)
    for ki = 1:numel(schedulers6)
        vals = squeeze(sensingEffAll(si,ki,:)) * 100;
        fprintf('%-20s %-12s %10.2f\n', ...
            strrep(scenarioNames6{si}, '_', ' '), schedulers6{ki}, mean(vals,'omitnan'));
    end
end
fprintf('\n=== False alarm rate: mean false alarms per action (%%) ===\n');
fprintf('%-20s %-12s %10s\n', 'Scenario', 'Scheduler', 'Mean%');
for si = 1:numel(scenarioNames6)
    for ki = 1:numel(schedulers6)
        vals = squeeze(faRateAll(si,ki,:)) * 100;
        fprintf('%-20s %-12s %10.3f\n', ...
            strrep(scenarioNames6{si}, '_', ' '), schedulers6{ki}, mean(vals,'omitnan'));
    end
end
fprintf('\nValidation complete.\n');