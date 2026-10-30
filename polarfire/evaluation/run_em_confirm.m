%% ========================================================================
%  STREAM-EM LEARNER CONFIRMATION ON HELD-OUT SEEDS  (2026-10-22)
%  ========================================================================
%  Fresh seeds, never used in development or in the shrinkage confirmation:
%    scenario seeds  90000 + trial     (shrinkage confirm used 70000+, dev 9000+)
%    detection seeds 80000 + 1000*trial + 10*scenario  (identical across arms -> paired)
%
%  PRIMARY (declared before running):
%     "EM rm=64" minus "gate rm=64" continuity, on C and D.
%     Replicates if BOTH 95% CIs exclude 0 on the positive side.
%  Everything else is exploratory (5 arms x 4 scenarios, CIs not multiplicity-adjusted):
%     - EM rm=64 minus frozen uniform (does learning beat no learning?)
%     - A and B: does the EM learner still lose to round-robin with no structure?
%     - EM rm=16: is the prior strength still important with EM?
%     - TV table: off-diagonal distance of the final learned matrix to the true one
%       (C and D only). Lower = better learned structure.
%
%  Arms: roundrobin | uniform-frozen | gate rm=64 (current default) | EM rm=16 | EM rm=64
%  rm = prior row mass in pseudo-observations (transPseudo = rm/nCh).
%
%  Needs the workspace variables set by main.m / run_adaptive_scheduler.m:
%    nCh6, nHopsSim6, hopDwell6, retuneTime6, rxDwell6, pDetectGivenTuned6, falseAlarmProb6
%  Optional: emConfirmTrials (default 30). Use 3 for a smoke test.
%  Runtime: roughly 0.5 minute per trial.
% ========================================================================
if ~exist('emConfirmTrials', 'var'), emConfirmTrials = 30; end
nTrials = emConfirmTrials;
scenarioNames = {'A_Deterministic','B_Random','C_Markov','D_Persistent'};
armNames = {'roundrobin','uniform-frozen','gate rm=64','EM rm=16','EM rm=64'};
nArms = numel(armNames);
cont = nan(numel(scenarioNames), nArms, nTrials);
tvOff = nan(numel(scenarioNames), nArms, nTrials);   % only C (3) and D (4) filled
tStart = tic;
fprintf('=== EM confirmation (held-out seeds): %d trials x %d scenarios x %d arms ===\n\n', nTrials, numel(scenarioNames), nArms);
for trial = 1:nTrials
    rng(90000 + trial);
    pSelf6 = 0.50;
    markovMat6_trial = build_structured_transition_matrix_v2(nCh6);
    burstyMat6_trial = (1-pSelf6)*markovMat6_trial;
    burstyMat6_trial(1:nCh6+1:end) = burstyMat6_trial(1:nCh6+1:end) + pSelf6;
    seqs = {mod((0:nHopsSim6-1).',nCh6)+1, randi(nCh6,nHopsSim6,1), ...
            simulate_markov_chain_v2(markovMat6_trial, nHopsSim6, 1), ...
            simulate_markov_chain_v2(burstyMat6_trial, nHopsSim6, 1)};
    trueMats = {[], [], markovMat6_trial, burstyMat6_trial};
    for si = 1:numel(scenarioNames)
        hopSeq = seqs{si};
        detSeed = 80000 + 1000*trial + 10*si;
        for ai = 1:nArms
            detStream = RandStream('mt19937ar','Seed',detSeed);
            opts = struct('dwellPrior',0.75e-3,'adaptDwell',false);
            kind = 'predictive';
            switch armNames{ai}
                case 'roundrobin',     kind = 'roundrobin';
                case 'uniform-frozen', opts.learnTransitions = false; opts.oracleTransition = ones(nCh6);
                case 'gate rm=64',     opts.transPseudo = 64/nCh6;
                case 'EM rm=16',       opts.transPseudo = 16/nCh6; opts.learnMode = 'em';
                case 'EM rm=64',       opts.transPseudo = 64/nCh6; opts.learnMode = 'em';
            end
            log6 = simulate_scheduler_v2(hopSeq, hopDwell6, kind, retuneTime6, rxDwell6, ...
                pDetectGivenTuned6, falseAlarmProb6, nCh6, detStream, false, opts);
            m = compute_metrics_v2(log6, hopSeq, hopDwell6, nCh6, retuneTime6, rxDwell6);
            cont(si,ai,trial) = m.continuity*100;
            if ~isempty(trueMats{si}) && strcmp(kind,'predictive') && ~strcmp(armNames{ai},'uniform-frozen')
                tvOff(si,ai,trial) = tv_offdiag_v2(log6(end).finalTransition, trueMats{si});
            end
        end
    end
    if mod(trial,5)==0 || trial==nTrials
        fprintf('  completed trial %d/%d  (%.1f min elapsed)\n', trial, nTrials, toc(tStart)/60);
    end
end
fprintf('\nDone.\n\n');

gi = find(strcmp(armNames,'gate rm=64'));
ui = find(strcmp(armNames,'uniform-frozen'));
for si = 1:numel(scenarioNames)
    fprintf('=== %s: continuity %% (mean of %d trials) ===\n', strrep(scenarioNames{si},'_',' '), nTrials);
    fprintf('%-16s %8s | %-28s | %-28s | %-28s\n','Arm','Mean%','minus round-robin [95% CI]','minus uniform-frozen [95% CI]','minus gate rm=64 [95% CI]');
    rr = squeeze(cont(si,1,:))'; un = squeeze(cont(si,ui,:))'; ga = squeeze(cont(si,gi,:))';
    for ai = 1:nArms
        x = squeeze(cont(si,ai,:))';
        [m1,l1,h1] = ci_(x-rr); [m2,l2,h2] = ci_(x-un); [m3,l3,h3] = ci_(x-ga);
        if ai==1, s1='-'; else, s1=sprintf('%+6.2f [%+6.2f,%+6.2f]%s',m1,l1,h1,sig_(l1,h1)); end
        if ai<=2, s2='-'; else, s2=sprintf('%+6.2f [%+6.2f,%+6.2f]%s',m2,l2,h2,sig_(l2,h2)); end
        if ai<=gi, s3='-'; else, s3=sprintf('%+6.2f [%+6.2f,%+6.2f]%s',m3,l3,h3,sig_(l3,h3)); end
        fprintf('%-16s %8.2f | %-28s | %-28s | %-28s\n', armNames{ai}, mean(x), s1, s2, s3);
    end
    fprintf('\n');
end
fprintf('=== Off-diagonal TV distance of final learned matrix to the true matrix (lower = better) ===\n');
for si = 3:4
    fprintf('%s: ', strrep(scenarioNames{si},'_',' '));
    for ai = gi:nArms
        fprintf('%s %.3f | ', armNames{ai}, mean(squeeze(tvOff(si,ai,:)),'omitnan'));
    end
    fprintf('(uniform = 0.767)\n');
end
fprintf(['\nPRIMARY test: "EM rm=64" minus "gate rm=64" on C and D (last column above).\n' ...
    'Replicates if both CIs exclude 0 on the positive side.\n' ...
    'The Python replica (not MATLAB) predicted roughly +9 pp on both; treat that as a hypothesis, not a result.\n']);
if exist('projectRoot','var')
    save(fullfile(projectRoot,'evaluation','em_confirm_results.mat'),'cont','tvOff','armNames','scenarioNames');
end

%% ---- local functions ----
function [mu,lo,hi] = ci_(d)
    d = d(isfinite(d)); n = numel(d); mu = mean(d);
    if n < 2 || std(d)==0, lo = mu; hi = mu; return; end
    hw = tinv(0.975,n-1)*std(d)/sqrt(n); lo = mu-hw; hi = mu+hw;
end
function s = sig_(lo,hi)
    if lo > 0, s = ' *+'; elseif hi < 0, s = ' *-'; else, s = ''; end
end
