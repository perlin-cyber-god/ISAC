%% ========================================================================
%  SHRINKAGE CONFIRMATION ON HELD-OUT SEEDS  (2026-10-18)
%  ========================================================================
%  The shrinkage sweep was run on seeds 9000+trial, the same seeds used all
%  through development, and picked rm=64 after seeing results. This script
%  re-tests on FRESH seeds (70000+trial, detection seeds 50000+...) and on all
%  four scenarios (A and B were not in the sweep).
%  PRIMARY (declared before running): learned rm=64 minus frozen-uniform, on C and D.
%  Everything else is exploratory (6 arms x 4 scenarios; CIs are NOT multiplicity-adjusted).
%  Arms: roundrobin | uniform-frozen | learned rm=4 (old default) | rm=64 | rm=128 | rm=256
%  rm = prior row mass in pseudo-observations (transPseudo = rm/nCh).
%  Needs the same workspace variables as run_shrinkage_sweep.m.
% ========================================================================
nTrials = 40;
scenarioNames = {'A_Deterministic','B_Random','C_Markov','D_Persistent'};
armNames = {'roundrobin','uniform-frozen','learned rm=4','learned rm=64','learned rm=128','learned rm=256'};
nArms = numel(armNames);
cont = nan(numel(scenarioNames), nArms, nTrials);
fprintf('=== Shrinkage confirmation (held-out seeds): %d trials x %d scenarios x %d arms ===\n\n', nTrials, numel(scenarioNames), nArms);
for trial = 1:nTrials
    rng(70000 + trial);
    pSelf6 = 0.50;
    markovMat6_trial = build_structured_transition_matrix_v2(nCh6);
    burstyMat6_trial = (1-pSelf6)*markovMat6_trial;
    burstyMat6_trial(1:nCh6+1:end) = burstyMat6_trial(1:nCh6+1:end) + pSelf6;
    seqs = {mod((0:nHopsSim6-1).',nCh6)+1, randi(nCh6,nHopsSim6,1), ...
            simulate_markov_chain_v2(markovMat6_trial, nHopsSim6, 1), ...
            simulate_markov_chain_v2(burstyMat6_trial, nHopsSim6, 1)};
    for si = 1:numel(scenarioNames)
        hopSeq = seqs{si};
        detSeed = 50000 + 1000*trial + 10*si;       % identical across arms -> paired
        for ai = 1:nArms
            detStream = RandStream('mt19937ar','Seed',detSeed);
            opts = struct('dwellPrior',0.75e-3,'adaptDwell',false);
            kind = 'predictive';
            switch armNames{ai}
                case 'roundrobin',      kind = 'roundrobin';
                case 'uniform-frozen',  opts.learnTransitions = false; opts.oracleTransition = ones(nCh6);
                case 'learned rm=4',    opts.transPseudo = 4/nCh6;
                case 'learned rm=64',   opts.transPseudo = 64/nCh6;
                case 'learned rm=128',  opts.transPseudo = 128/nCh6;
                case 'learned rm=256',  opts.transPseudo = 256/nCh6;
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
    fprintf('%-18s %8s | %-28s | %-28s\n','Arm','Mean%','minus round-robin [95% CI]','minus uniform-frozen [95% CI]');
    rr = squeeze(cont(si,1,:))'; un = squeeze(cont(si,2,:))';
    for ai = 1:nArms
        x = squeeze(cont(si,ai,:))';
        [m1,l1,h1] = ci_(x-rr); [m2,l2,h2] = ci_(x-un);
        if ai==1, s1='-'; else, s1=sprintf('%+6.2f [%+6.2f,%+6.2f]%s',m1,l1,h1,sig_(l1,h1)); end
        if ai<=2, s2='-'; else, s2=sprintf('%+6.2f [%+6.2f,%+6.2f]%s',m2,l2,h2,sig_(l2,h2)); end
        fprintf('%-18s %8.2f | %-28s | %-28s\n', armNames{ai}, mean(x), s1, s2);
    end
    fprintf('\n');
end
fprintf(['PRIMARY test: "learned rm=64" minus uniform-frozen on C and D (rows above).\n' ...
    'Replicates if both CIs exclude 0 on the positive side. A and B show whether the shrunk\n' ...
    'learner still loses to round-robin where there is no exploitable structure.\n']);

%% ---- local functions ----
function [mu,lo,hi] = ci_(d)
    d = d(isfinite(d)); n = numel(d); mu = mean(d);
    if n < 2 || std(d)==0, lo = mu; hi = mu; return; end
    hw = tinv(0.975,n-1)*std(d)/sqrt(n); lo = mu-hw; hi = mu+hw;
end
function s = sig_(lo,hi)
    if lo > 0, s = ' *+'; elseif hi < 0, s = ' *-'; else, s = ''; end
end
