%% ========================================================================
%  DWELL-SENSITIVITY STUDY  (replaces the invalid validate_dwell_estimator.m)
%  ========================================================================
%  QUESTION: the predictive scheduler assumes a hop dwell (frozen, since the
%  online estimator was shown not to learn). True dwell is hopDwell6 = 1.0ms.
%  How much does the D_Persistent advantage over round-robin depend on that
%  assumed value? If it barely moves, dwell estimation is not worth more
%  effort. If it moves a lot, dwell knowledge matters and we revisit.
%
%  DESIGN: identical world/seed construction to run_multiseed_validation.m
%  (same rng(9000+trial) emitter draws, same baseSeed, same detStream
%  pairing), so the row for dwellPrior = 0.75ms MUST reproduce the headline
%  numbers of the main harness (D: about +8.34pp). Treat any mismatch there
%  as a regression and stop.
%  Round-robin does not use dwell, so it is simulated once per trial/scenario
%  and every prior is compared against that same paired baseline.
%  The last row ("adaptive from 0.75") turns online dwell learning ON, to
%  show directly whether it helps or hurts versus frozen.
%
%  Requires (run after Parts A-N, same as the main harness): nHopsSim6,
%  hopDwell6, retuneTime6, rxDwell6, pDetectGivenTuned6, falseAlarmProb6, nCh6.
%  Runtime: roughly (1+7)/4 = 2x the main harness.
% ========================================================================

nTrials = 25;
dwellPriors = [0.4 0.5 0.75 1.0 1.5 2.0] * 1e-3;     % seconds, frozen
nVar = numel(dwellPriors) + 1;                        % +1 = adaptive variant
varLabels = [arrayfun(@(d) sprintf('frozen %.2fms', d*1e3), dwellPriors, ...
                      'UniformOutput', false), {'adaptive from 0.75ms'}];

scenarioNames6 = {'A_Deterministic','B_Random','C_Markov','D_Persistent'};
nSc = numel(scenarioNames6);

contRR   = nan(nSc, nTrials);
contPred = nan(nSc, nVar, nTrials);
selPred  = nan(nSc, nVar, nTrials);

outFile = 'dwell_sensitivity_output.txt';
if exist(outFile,'file'), delete(outFile); end
diary(outFile);

fprintf('=== Dwell sensitivity: %d trials x %d scenarios x (1 RR + %d predictive variants) ===\n', ...
    nTrials, nSc, nVar);
fprintf('True dwell = %.2f ms\n\n', hopDwell6*1e3);

for trial = 1:nTrials
    % --- identical emitter-world construction to run_multiseed_validation.m ---
    rng(9000 + trial);
    pSelf6 = 0.50;
    markovMat6_trial = build_structured_transition_matrix_v2(nCh6);
    burstyMat6_trial = (1-pSelf6)*markovMat6_trial;
    burstyMat6_trial(1:nCh6+1:end) = burstyMat6_trial(1:nCh6+1:end) + pSelf6;

    trialSeqs = struct();
    trialSeqs.A_Deterministic = mod((0:nHopsSim6-1).',nCh6)+1;
    trialSeqs.B_Random        = randi(nCh6,nHopsSim6,1);
    trialSeqs.C_Markov        = simulate_markov_chain_v2(markovMat6_trial,nHopsSim6,1);
    trialSeqs.D_Persistent    = simulate_markov_chain_v2(burstyMat6_trial,nHopsSim6,1);

    for si = 1:nSc
        hopSeq = trialSeqs.(scenarioNames6{si});
        baseSeed = 20000 + 1000*trial + 10*si;   % same as main harness

        % ---- round-robin baseline (dwell-independent) ----
        rng(baseSeed, 'twister');
        detStream = RandStream('mt19937ar', 'Seed', baseSeed);
        log6 = simulate_scheduler_v2(hopSeq, hopDwell6, 'roundrobin', ...
            retuneTime6, rxDwell6, pDetectGivenTuned6, falseAlarmProb6, ...
            nCh6, detStream, false);
        m = compute_metrics_v2(log6, hopSeq, hopDwell6, nCh6, retuneTime6, rxDwell6);
        contRR(si, trial) = m.continuity;

        % ---- predictive, each dwell variant ----
        for vi = 1:nVar
            if vi <= numel(dwellPriors)
                opts = struct('dwellPrior', dwellPriors(vi), 'adaptDwell', false);
            else
                opts = struct('dwellPrior', 0.75e-3, 'adaptDwell', true);
            end
            rng(baseSeed, 'twister');
            detStream = RandStream('mt19937ar', 'Seed', baseSeed);
            log6 = simulate_scheduler_v2(hopSeq, hopDwell6, 'predictive', ...
                retuneTime6, rxDwell6, pDetectGivenTuned6, falseAlarmProb6, ...
                nCh6, detStream, false, opts);
            m = compute_metrics_v2(log6, hopSeq, hopDwell6, nCh6, retuneTime6, rxDwell6);
            contPred(si, vi, trial) = m.continuity;
            selPred(si, vi, trial)  = m.predictionAccuracy;
        end
    end
    if mod(trial,5)==0, fprintf('  completed trial %d/%d\n', trial, nTrials); end
end
fprintf('\nDone.\n\n');

%% ---- Paired difference (predictive variant - round-robin), per scenario ----
for si = 1:nSc
    fprintf('=== %s: predictive - roundrobin continuity (pp), n=%d, paired ===\n', ...
        strrep(scenarioNames6{si},'_',' '), nTrials);
    fprintf('%-22s %9s %9s %20s %10s  %s\n', 'Variant', 'MeanDiff', 'StdDiff', ...
        '95% CI', 'selectAcc%', 'Verdict');
    for vi = 1:nVar
        d = (squeeze(contPred(si,vi,:)) - contRR(si,:).') * 100;
        d = d(isfinite(d)); n = numel(d);
        mu = mean(d); sd = std(d);
        hw = tinv(0.975, n-1) * sd / sqrt(n);
        if mu-hw > 0,     verdict = 'Predictive higher';
        elseif mu+hw < 0, verdict = 'Predictive lower';
        else,             verdict = 'Inconclusive'; end
        sa = mean(squeeze(selPred(si,vi,:)), 'omitnan') * 100;
        fprintf('%-22s %+9.2f %9.2f %+8.2f to %+-8.2f %10.1f  %s\n', ...
            varLabels{vi}, mu, sd, mu-hw, mu+hw, sa, verdict);
    end
    fprintf('\n');
end

%% ---- Direct test: is dwell knowledge worth anything in D_Persistent? ----
% Paired difference between the best-matched frozen value (1.0ms = truth)
% and the current default (0.75ms), and between adaptive and frozen 0.75.
di = find(strcmp(scenarioNames6,'D_Persistent'));
i075 = find(abs(dwellPriors-0.75e-3)<1e-9);
i100 = find(abs(dwellPriors-1.00e-3)<1e-9);
pairs = {i100, i075, 'frozen 1.00ms (truth) - frozen 0.75ms'; ...
         nVar, i075, 'adaptive - frozen 0.75ms'};
fprintf('=== D_Persistent: does dwell knowledge matter? (paired, pp) ===\n');
for pi_ = 1:size(pairs,1)
    d = squeeze(contPred(di,pairs{pi_,1},:) - contPred(di,pairs{pi_,2},:)) * 100;
    d = d(isfinite(d)); n = numel(d);
    mu = mean(d); hw = tinv(0.975, n-1) * std(d) / sqrt(n);
    fprintf('%-40s %+6.2f  [%+.2f, %+.2f]\n', pairs{pi_,3}, mu, mu-hw, mu+hw);
end
fprintf('\nInterpretation guide: if the D_Persistent MeanDiff stays inside roughly\n');
fprintf('+/-1-2pp across 0.5-1.5ms and the two paired CIs above include 0, dwell\n');
fprintf('estimation is NOT worth more effort. A clear peak near 1.0ms or a strong\n');
fprintf('collapse at the extremes means dwell matters. Also confirm the frozen\n');
fprintf('0.75ms D row reproduces the main harness (+8.34pp, [5.75, 10.92]).\n');
diary off;
save('dwell_sensitivity_results.mat','dwellPriors','contRR','contPred','selPred','varLabels','scenarioNames6');
fprintf('\nSaved dwell_sensitivity_output.txt and dwell_sensitivity_results.mat\n');
