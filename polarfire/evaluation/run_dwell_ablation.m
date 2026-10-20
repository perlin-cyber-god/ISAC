%% ========================================================================
%  DWELL-EFFECT DECOMPOSITION: learned vs uniform vs oracle transitions
%  ========================================================================
%  WHY: the dwell sweep showed (a) dwell knowledge matters, (b) over-estimating
%  dwell beats the truth in D_Persistent, (c) an unexplained dip at 0.5ms.
%  Hypothesis: much of the D gain is "stay on the last detected channel"
%  (sticky belief exploiting the 50% self-transition), not learned Markov
%  structure. This script separates the two by running the predictive
%  scheduler in three transition-knowledge modes at each frozen dwell:
%     uniform : transition matrix never learned, stays uniform (pure stickiness)
%     learned : normal behaviour (current default)
%     oracle  : TRUE transition matrix supplied, no learning (upper bound)
%  Scenarios C_Markov and D_Persistent only (A/B have nothing to learn).
%  Same seeds / world construction / pairing as run_dwell_sensitivity.m, so
%  the 'learned' column must reproduce those frozen rows exactly
%  (D: 0.75ms +7.95, 1.00ms +14.19, 1.50ms +18.95, 2.00ms +18.75;
%   C: 0.75ms +1.19, 1.00ms +3.00, 1.50ms +3.90, 2.00ms +0.32).
%  Requires the same workspace variables as the other harnesses.
% ========================================================================

nTrials = 25;
dwellPriors = [0.4 0.5 0.75 1.0 1.5 2.0 3.0] * 1e-3;
modes = {'uniform','learned','oracle'};
scNames = {'C_Markov','D_Persistent'};
scIdx   = [3 4];                         % indices used for baseSeed (10*si)
nD = numel(dwellPriors); nM = numel(modes); nS = numel(scNames);

contRR   = nan(nS, nTrials);
contPred = nan(nS, nD, nM, nTrials);

outFile = 'dwell_ablation_output.txt';
if exist(outFile,'file'), delete(outFile); end
diary(outFile);
fprintf('=== Dwell ablation: %d trials x %d scenarios x (1 RR + %d dwell x %d modes) ===\n', ...
    nTrials, nS, nD, nM);

for trial = 1:nTrials
    rng(9000 + trial);                   % identical world construction
    pSelf6 = 0.50;
    markovMat6_trial = build_structured_transition_matrix_v2(nCh6);
    burstyMat6_trial = (1-pSelf6)*markovMat6_trial;
    burstyMat6_trial(1:nCh6+1:end) = burstyMat6_trial(1:nCh6+1:end) + pSelf6;
    % NOTE: B_Random's randi draw happens in the main harness between the
    % matrix build and the Markov chains; it is repeated here only to keep the
    % RNG stream (and therefore the Markov sequences) identical.
    dummyB = randi(nCh6,nHopsSim6,1); %#ok<NASGU>
    seqs = {simulate_markov_chain_v2(markovMat6_trial,nHopsSim6,1), ...
            simulate_markov_chain_v2(burstyMat6_trial,nHopsSim6,1)};
    mats = {markovMat6_trial, burstyMat6_trial};

    for s = 1:nS
        hopSeq = seqs{s};
        baseSeed = 20000 + 1000*trial + 10*scIdx(s);

        rng(baseSeed,'twister');
        detStream = RandStream('mt19937ar','Seed',baseSeed);
        log6 = simulate_scheduler_v2(hopSeq,hopDwell6,'roundrobin',retuneTime6,rxDwell6, ...
            pDetectGivenTuned6,falseAlarmProb6,nCh6,detStream,false);
        m = compute_metrics_v2(log6,hopSeq,hopDwell6,nCh6,retuneTime6,rxDwell6);
        contRR(s,trial) = m.continuity;

        for di = 1:nD
            for mi = 1:nM
                opts = struct('dwellPrior',dwellPriors(di),'adaptDwell',false, ...
                              'learnTransitions',true,'oracleTransition',[]);
                switch modes{mi}
                    case 'uniform', opts.learnTransitions = false;
                    case 'oracle',  opts.learnTransitions = false; opts.oracleTransition = mats{s};
                end
                rng(baseSeed,'twister');
                detStream = RandStream('mt19937ar','Seed',baseSeed);
                log6 = simulate_scheduler_v2(hopSeq,hopDwell6,'predictive',retuneTime6,rxDwell6, ...
                    pDetectGivenTuned6,falseAlarmProb6,nCh6,detStream,false,opts);
                m = compute_metrics_v2(log6,hopSeq,hopDwell6,nCh6,retuneTime6,rxDwell6);
                contPred(s,di,mi,trial) = m.continuity;
            end
        end
    end
    if mod(trial,5)==0, fprintf('  completed trial %d/%d\n',trial,nTrials); end
end
fprintf('\nDone.\n\n');

ci = @(d) deal(mean(d), tinv(0.975,numel(d)-1)*std(d)/sqrt(numel(d)));

%% ---- Table 1: predictive - roundrobin (pp), by dwell and mode ----
for s = 1:nS
    fprintf('=== %s: predictive - roundrobin continuity (pp) [95%% CI], n=%d ===\n', ...
        strrep(scNames{s},'_',' '), nTrials);
    fprintf('%-8s', 'dwell');
    for mi = 1:nM, fprintf(' | %-26s', modes{mi}); end
    fprintf('\n');
    for di = 1:nD
        fprintf('%5.2fms ', dwellPriors(di)*1e3);
        for mi = 1:nM
            d = (squeeze(contPred(s,di,mi,:)) - contRR(s,:).') * 100;
            [mu,hw] = ci(d);
            fprintf(' | %+6.2f [%+6.2f,%+6.2f]  ', mu, mu-hw, mu+hw);
        end
        fprintf('\n');
    end
    fprintf('\n');
end

%% ---- Table 2: the decomposition (paired differences, pp) ----
fprintf('=== Decomposition (paired, pp): how much does KNOWING the transitions add? ===\n');
fprintf('learned-uniform = benefit of what the scheduler actually learns beyond stickiness\n');
fprintf('oracle-learned  = headroom left on the table by imperfect learning\n');
fprintf('oracle-uniform  = total value of true Markov structure at that dwell\n\n');
for s = 1:nS
    fprintf('--- %s ---\n', strrep(scNames{s},'_',' '));
    fprintf('%-8s | %-24s | %-24s | %-24s\n','dwell','learned - uniform','oracle - learned','oracle - uniform');
    for di = 1:nD
        U = squeeze(contPred(s,di,1,:)); L = squeeze(contPred(s,di,2,:)); O = squeeze(contPred(s,di,3,:));
        fprintf('%5.2fms ', dwellPriors(di)*1e3);
        for dd = {L-U, O-L, O-U}
            [mu,hw] = ci(dd{1}*100);
            fprintf(' | %+6.2f [%+6.2f,%+6.2f] ', mu, mu-hw, mu+hw);
        end
        fprintf('\n');
    end
    fprintf('\n');
end
fprintf('Reading guide: if uniform ~= learned ~= oracle in D, the D advantage is\n');
fprintf('persistence exploitation, not Markov learning. If oracle >> uniform, true\n');
fprintf('structure is valuable and the learner is the bottleneck (learned-vs-oracle gap).\n');
diary off;
save('dwell_ablation_results.mat','dwellPriors','modes','scNames','contRR','contPred');
fprintf('\nSaved dwell_ablation_output.txt and dwell_ablation_results.mat\n');
