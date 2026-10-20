%% ========================================================================
%  SHRINKAGE SWEEP  (2026-10-18)
%  ========================================================================
%  Motivation (persistence baseline, 2026-10-18): on D the frozen UNIFORM matrix beat the
%  learned one by +5.6 pp [3.6, 7.6]; on C learning beat uniform by +3.3 pp [0.9, 5.6]; and the
%  TRUE matrix reached 59% (C) / 74% (D) vs ~18% for round-robin. The learner is the bottleneck
%  and, on D, is worse than not learning. Hypothesis: a row with 1-3 noisy events (flat prior
%  mass only 16*0.25 = 4) is over-trusted, and the same-channel gate means self-transitions are
%  never counted. Test: shrink learning toward a prior.
%  Arms (predictive scheduler; row mass = pseudo-observations per row):
%    roundrobin
%    uniform-frozen       : reference to beat (no learning)
%    learned rm=4         : CURRENT behaviour (transPseudo 0.25)
%    learned rm=16, 64    : stronger flat (uniform) prior
%    persist-prior rm=4,16,64 : learning on, starting from a persistence prior (self 0.5)
%  Paired CIs vs round-robin and vs uniform-frozen. Scenarios C and D (25 trials each).
% ========================================================================
nTrials = 25;
scenarioNames = {'C_Markov','D_Persistent'};
armNames = {'roundrobin','uniform-frozen','learned rm=4','learned rm=16','learned rm=64', ...
            'persist-prior rm=4','persist-prior rm=16','persist-prior rm=64'};
nArms = numel(armNames);
cont = nan(numel(scenarioNames), nArms, nTrials);
fprintf('=== Shrinkage sweep: %d trials x %d scenarios x %d arms ===\n\n', nTrials, numel(scenarioNames), nArms);
pri = (1-0.5)/(nCh6-1)*ones(nCh6); pri(1:nCh6+1:end) = 0.5;
for trial = 1:nTrials
    rng(9000 + trial);
    pSelf6 = 0.50;
    markovMat6_trial = build_structured_transition_matrix_v2(nCh6);
    burstyMat6_trial = (1-pSelf6)*markovMat6_trial;
    burstyMat6_trial(1:nCh6+1:end) = burstyMat6_trial(1:nCh6+1:end) + pSelf6;
    seqs = {simulate_markov_chain_v2(markovMat6_trial, nHopsSim6, 1), ...
            simulate_markov_chain_v2(burstyMat6_trial, nHopsSim6, 1)};
    for si = 1:numel(scenarioNames)
        hopSeq = seqs{si};
        detSeed = 30000 + 1000*trial + 10*si;       % identical across arms -> paired
        for ai = 1:nArms
            detStream = RandStream('mt19937ar','Seed',detSeed);
            opts = struct('dwellPrior',0.75e-3,'adaptDwell',false);
            kind = 'predictive';
            switch armNames{ai}
                case 'roundrobin',          kind = 'roundrobin';
                case 'uniform-frozen',      opts.learnTransitions = false; opts.oracleTransition = ones(nCh6);
                case 'learned rm=4',        opts.transPseudo = 4/nCh6;
                case 'learned rm=16',       opts.transPseudo = 16/nCh6;
                case 'learned rm=64',       opts.transPseudo = 64/nCh6;
                case 'persist-prior rm=4',  opts.priorMatrix = pri; opts.priorStrength = 4;
                case 'persist-prior rm=16', opts.priorMatrix = pri; opts.priorStrength = 16;
                case 'persist-prior rm=64', opts.priorMatrix = pri; opts.priorStrength = 64;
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
    fprintf('=== %s: continuity %% (mean of %d trials) ===\n', strrep(scenarioNames{si},'_',' '), nTrials);
    fprintf('%-20s %8s | %-28s | %-28s\n','Arm','Mean%','minus round-robin [95% CI]','minus uniform-frozen [95% CI]');
    rr = squeeze(cont(si,1,:))'; un = squeeze(cont(si,2,:))';
    for ai = 1:nArms
        x = squeeze(cont(si,ai,:))';
        [m1,l1,h1] = ci_(x-rr); [m2,l2,h2] = ci_(x-un);
        if ai==1, s1='-'; else, s1=sprintf('%+6.2f [%+6.2f,%+6.2f]%s',m1,l1,h1,sig_(l1,h1)); end
        if ai<=2, s2='-'; else, s2=sprintf('%+6.2f [%+6.2f,%+6.2f]%s',m2,l2,h2,sig_(l2,h2)); end
        fprintf('%-20s %8.2f | %-28s | %-28s\n', armNames{ai}, mean(x), s1, s2);
    end
    fprintf('\n');
end
fprintf(['Reading guide: an arm marked *+ in the last column beats the no-learning\n' ...
    'uniform baseline, i.e. learning is finally earning its keep. If no arm does on D,\n' ...
    'the learner as designed cannot beat "hold the last detection" and the claim should say so.\n' ...
    'Gap to truematrix (59%% C / 74%% D, previous experiment) shows how much is still unlearned.\n']);

%% ---- local functions ----
function [mu,lo,hi] = ci_(d)
    d = d(isfinite(d)); n = numel(d); mu = mean(d);
    if n < 2 || std(d)==0, lo = mu; hi = mu; return; end
    hw = tinv(0.975,n-1)*std(d)/sqrt(n); lo = mu-hw; hi = mu+hw;
end
function s = sig_(lo,hi)
    if lo > 0, s = ' *+'; elseif hi < 0, s = ' *-'; else, s = ''; end
end
