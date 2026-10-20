%% ========================================================================
%  EXPLORATION-MECHANISM ABLATION  (2026-10-18)
%  ========================================================================
%  Direct follow-up to the event-purity diagnostic: EM-vs-admitted-count
%  estimator choice barely matters on EITHER the learned or the oracle
%  stream, but row-coverage (rows>=3 observations per FROM-channel) was
%  only 2.6-4.0 of 16 -- i.e. the scheduler almost never collects enough
%  transitions FROM most channels to learn anything about them. This
%  script compares the predictive scheduler's 'fixed' (flat 8% uniform
%  exploration -- the only mode that existed before today) against the
%  new 'uncertainty' mode (same 8% budget, but spent preferentially on
%  under-sampled FROM-channels) to see whether this closes the gap.
%
%  Reports, per scenario (C_Markov, D_Persistent -- the two where
%  transition structure actually exists to learn):
%    1. Paired CI: predictive(uncertainty) - predictive(fixed), continuity
%    2. Mean achieved row coverage (rows>=3 of 16) at end of run, both modes
%    3. TV distance of final learned transitionProb to ground truth, both modes
%
%  Requires: nHopsSim6, hopDwell6, retuneTime6, rxDwell6,
%  pDetectGivenTuned6, falseAlarmProb6, nCh6 already in the workspace
%  (same globals run_multiseed_validation_v3.m uses).
% ========================================================================

nTrials = 25;
scenarioNames = {'C_Markov','D_Persistent'};

covFixed  = nan(numel(scenarioNames), nTrials);
covUncert = nan(numel(scenarioNames), nTrials);
tvFixed   = nan(numel(scenarioNames), nTrials);
tvUncert  = nan(numel(scenarioNames), nTrials);
contFixed  = nan(numel(scenarioNames), nTrials);
contUncert = nan(numel(scenarioNames), nTrials);

fprintf('=== Exploration-mechanism ablation: fixed-uniform vs row-coverage-aware ===\n');
fprintf('(%d trials x %d scenarios, predictive scheduler only, true dwell frozen at 0.75ms)\n\n', ...
    nTrials, numel(scenarioNames));

for trial = 1:nTrials
    rng(9000 + trial);
    pSelf6 = 0.50;
    markovMat6_trial = build_structured_transition_matrix_v2(nCh6);
    burstyMat6_trial = (1-pSelf6)*markovMat6_trial;
    burstyMat6_trial(1:nCh6+1:end) = burstyMat6_trial(1:nCh6+1:end) + pSelf6;

    trueMats = struct('C_Markov', markovMat6_trial, 'D_Persistent', burstyMat6_trial);
    trialSeqs = struct();
    trialSeqs.C_Markov     = simulate_markov_chain_v2(markovMat6_trial, nHopsSim6, 1);
    trialSeqs.D_Persistent = simulate_markov_chain_v2(burstyMat6_trial, nHopsSim6, 1);

    for si = 1:numel(scenarioNames)
        scen = scenarioNames{si};
        hopSeq = trialSeqs.(scen);
        detSeed = 30000 + 1000*trial + 10*si;   % identical across both modes -> paired

        for mode = {'fixed','uncertainty'}
            modeStr = mode{1};
            detStream = RandStream('mt19937ar','Seed', detSeed);

            opts = struct('dwellPrior',0.75e-3,'adaptDwell',false, ...
                'explorationMode',modeStr,'explorationWeight',0.08);

            log6 = simulate_scheduler_v2(hopSeq, hopDwell6, 'predictive', ...
                retuneTime6, rxDwell6, pDetectGivenTuned6, falseAlarmProb6, nCh6, ...
                detStream, false, opts);
            m = compute_metrics_v2(log6, hopSeq, hopDwell6, nCh6, retuneTime6, rxDwell6);

            finalCounts = log6(end).finalTransitionCounts;
            rowReal = max(0, sum(finalCounts,2) - 0.25*nCh6);   % transPseudo default 0.25
            coverage = sum(rowReal >= 3);
            tv = tv_offdiag_v2(log6(end).finalTransition, trueMats.(scen));

            if strcmp(modeStr,'fixed')
                contFixed(si,trial) = m.continuity;
                covFixed(si,trial)  = coverage;
                tvFixed(si,trial)   = tv;
            else
                contUncert(si,trial) = m.continuity;
                covUncert(si,trial)  = coverage;
                tvUncert(si,trial)   = tv;
            end
        end
    end
    if mod(trial,5)==0, fprintf('  completed trial %d/%d\n', trial, nTrials); end
end
fprintf('\nDone.\n\n');

fprintf('=== Row coverage (mean channels with rows>=3 of %d), n=%d trials ===\n', nCh6, nTrials);
fprintf('%-15s %12s %12s\n', 'Scenario','fixed','uncertainty');
for si = 1:numel(scenarioNames)
    fprintf('%-15s %12.2f %12.2f\n', strrep(scenarioNames{si},'_',' '), ...
        mean(covFixed(si,:)), mean(covUncert(si,:)));
end

fprintf('\n=== TV distance to true transition matrix (lower=better), n=%d trials ===\n', nTrials);
fprintf('%-15s %12s %12s\n', 'Scenario','fixed','uncertainty');
for si = 1:numel(scenarioNames)
    fprintf('%-15s %12.3f %12.3f\n', strrep(scenarioNames{si},'_',' '), ...
        mean(tvFixed(si,:)), mean(tvUncert(si,:)));
end

fprintf('\n=== Paired difference (uncertainty - fixed) continuity, n=%d trials ===\n', nTrials);
fprintf('%-15s %10s %10s %22s   %s\n', 'Scenario','MeanDiff%','StdDiff%','95%% CI of diff (%%)','Verdict');
for si = 1:numel(scenarioNames)
    diffs = (contUncert(si,:) - contFixed(si,:)) * 100;
    [mu, ciLow, ciHigh, verdict] = pairedCI(diffs);
    fprintf('%-15s %10.2f %10.2f %9.2f to %-8.2f   %s\n', ...
        strrep(scenarioNames{si}, '_', ' '), mu, std(diffs(isfinite(diffs))), ciLow, ciHigh, verdict);
end

fprintf(['\nReading guide: if coverage goes up a lot and TV distance goes down\n' ...
    'but continuity barely moves, that CONFIRMS coverage was the estimator-\n' ...
    'quality bottleneck but shows the scheduler still is not converting a\n' ...
    'better-learned matrix into better scheduling (a different, downstream\n' ...
    'problem -- e.g. explorationWeight=0.08 may now be too small/large once\n' ...
    'coverage is fixed, or the belief-propagation horizon needs revisiting).\n' ...
    'If continuity also improves with a CI excluding zero, that is a genuine,\n' ...
    'ready-to-report improvement to the headline result.\n']);

%% ---- local functions (MUST stay at the end of the file in a MATLAB script) ----
function [mu, ciLow, ciHigh, verdict] = pairedCI(diffs)
    diffs = diffs(isfinite(diffs));
    n = numel(diffs);
    mu = mean(diffs);
    sd = std(diffs);
    tcrit = tinv(0.975, n-1);
    halfWidth = tcrit * sd / sqrt(n);
    ciLow = mu - halfWidth;
    ciHigh = mu + halfWidth;
    if ciLow > 0
        verdict = 'Uncertainty higher';
    elseif ciHigh < 0
        verdict = 'Uncertainty lower';
    else
        verdict = 'Inconclusive';
    end
end
