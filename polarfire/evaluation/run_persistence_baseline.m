%% ========================================================================
%  PERSISTENCE-ONLY BASELINE  (2026-10-18)
%  ========================================================================
%  Question: how much of the predictive scheduler's gain comes from the LEARNED
%  transition matrix, versus a transition model that only says "the emitter tends
%  to stay where it is" (no learning at all)?
%  Arms (predictive scheduler, same belief filter, same RNG pairing):
%    learned      : default online learning (the current headline configuration)
%    uniform      : transition matrix frozen at uniform (no structure, no persistence)
%    persist0.50  : frozen, self-prob 0.50, rest uniform (matches D's true pSelf)
%    persist0.25  : frozen, self-prob 0.25 (mis-specified -> robustness check)
%    truematrix   : frozen at the TRUE matrix (upper bound on what learning could give)
%  plus round-robin as the reference. Scenarios: C_Markov (true self-prob = 0, so
%  persistence prior is deliberately WRONG there: a control) and D_Persistent.
%  Reports paired CIs: each arm minus round-robin, and each arm minus learned.
%  Needs nHopsSim6, hopDwell6, retuneTime6, rxDwell6, pDetectGivenTuned6,
%  falseAlarmProb6, nCh6 in the workspace (same as run_exploration_ablation.m).
% ========================================================================
nTrials = 25;
scenarioNames = {'C_Markov','D_Persistent'};
armNames = {'roundrobin','learned','uniform','persist0.50','persist0.25','truematrix'};
nArms = numel(armNames);
cont = nan(numel(scenarioNames), nArms, nTrials);
fprintf('=== Persistence-only baseline: %d trials x %d scenarios x %d arms ===\n\n', nTrials, numel(scenarioNames), nArms);

for trial = 1:nTrials
    rng(9000 + trial);
    pSelf6 = 0.50;
    markovMat6_trial = build_structured_transition_matrix_v2(nCh6);
    burstyMat6_trial = (1-pSelf6)*markovMat6_trial;
    burstyMat6_trial(1:nCh6+1:end) = burstyMat6_trial(1:nCh6+1:end) + pSelf6;
    trueMats = {markovMat6_trial, burstyMat6_trial};
    seqs = {simulate_markov_chain_v2(markovMat6_trial, nHopsSim6, 1), ...
            simulate_markov_chain_v2(burstyMat6_trial, nHopsSim6, 1)};
    for si = 1:numel(scenarioNames)
        hopSeq = seqs{si};
        detSeed = 30000 + 1000*trial + 10*si;       % identical for every arm -> paired
        for ai = 1:nArms
            detStream = RandStream('mt19937ar','Seed',detSeed);
            opts = struct('dwellPrior',0.75e-3,'adaptDwell',false);
            kind = 'predictive';
            switch armNames{ai}
                case 'roundrobin', kind = 'roundrobin';
                case 'learned'     % defaults
                case 'uniform',     opts.learnTransitions = false; opts.oracleTransition = ones(nCh6);
                case 'persist0.50', opts.learnTransitions = false; opts.oracleTransition = persistMat(nCh6,0.50);
                case 'persist0.25', opts.learnTransitions = false; opts.oracleTransition = persistMat(nCh6,0.25);
                case 'truematrix',  opts.learnTransitions = false; opts.oracleTransition = trueMats{si};
            end
            log6 = simulate_scheduler_v2(hopSeq, hopDwell6, kind, retuneTime6, rxDwell6, ...
                pDetectGivenTuned6, falseAlarmProb6, nCh6, detStream, false, opts);
            m = compute_metrics_v2(log6, hopSeq, hopDwell6, nCh6, retuneTime6, rxDwell6);
            cont(si,ai,trial) = m.continuity*100;
        end
    end
    if mod(trial,5)==0, fprintf('  completed trial %d/%d\n', trial, nTrials); end
end
fprintf('\nDone.\n\n');

for si = 1:numel(scenarioNames)
    fprintf('=== %s: continuity %% (mean over %d trials) and paired differences ===\n', strrep(scenarioNames{si},'_',' '), nTrials);
    fprintf('%-13s %8s | %-30s | %-30s\n','Arm','Mean%','minus round-robin [95% CI]','minus learned [95% CI]');
    for ai = 1:nArms
        x = squeeze(cont(si,ai,:))'; rr = squeeze(cont(si,1,:))'; ln = squeeze(cont(si,2,:))';
        [m1,l1,h1] = ci_(x-rr); [m2,l2,h2] = ci_(x-ln);
        if ai==1, s1 = '-'; else, s1 = sprintf('%+6.2f [%+6.2f, %+6.2f]%s',m1,l1,h1,sig_(l1,h1)); end
        if ai<=2, s2 = '-'; else, s2 = sprintf('%+6.2f [%+6.2f, %+6.2f]%s',m2,l2,h2,sig_(l2,h2)); end
        fprintf('%-13s %8.2f | %-30s | %-30s\n', armNames{ai}, mean(x), s1, s2);
    end
    fprintf('\n');
end
fprintf(['Reading guide: if persist0.50 ~ learned on D (diff vs learned CI contains 0) the\n' ...
    'learned matrix adds nothing over a persistence prior -> the claim should be\n' ...
    '"persistence-aware scheduling", which needs no learning and is far cheaper on FPGA.\n' ...
    'If truematrix >> learned, structure is valuable but unlearnable at this sensing budget.\n' ...
    'If uniform ~ persist0.50, the gain is the Bayes belief filter itself, not persistence.\n']);

%% ---- local functions (must stay at the end of a script file) ----
function P = persistMat(n,p)
    P = (1-p)/(n-1)*ones(n); P(1:n+1:end) = p;
end
function [mu,lo,hi] = ci_(d)
    d = d(isfinite(d)); n = numel(d); mu = mean(d);
    if n < 2 || std(d)==0, lo = mu; hi = mu; return; end
    hw = tinv(0.975,n-1)*std(d)/sqrt(n); lo = mu-hw; hi = mu+hw;
end
function s = sig_(lo,hi)
    if lo > 0, s = ' *+'; elseif hi < 0, s = ' *-'; else, s = ''; end
end
