%% ========================================================================
%  LEARNING DIAGNOSTIC: why does the learned transition model fall so far
%  short of the oracle?
%  ========================================================================
%  Ablation result: with the TRUE transition matrix the predictive scheduler
%  gains +47..+56pp over round-robin in C/D; with the matrix it actually
%  learns it gains +3..+19pp, and in D at the default dwell it is WORSE than
%  never learning at all. Leading hypothesis = DATA STARVATION: the learner
%  collects only ~3 single-hop observations per matrix row per run, while the
%  default pseudocount (0.25 x 16 columns = 4 per row) swamps them.
%  Two cheap, direct tests, at the TRUE dwell (1.0ms) only:
%    (1) pseudocount sweep: 0.25 (default) / 0.05 / 0.01
%    (2) run length: 800 hops (default) vs 3200 hops
%  and two direct diagnostics of the learner itself:
%    - events: number of transition observations actually admitted
%    - TV:     mean total-variation distance between learned and TRUE rows
%              (0 = perfect; a uniform matrix scores ~0.775 here)
%  Predictions if the hypothesis is right: TV falls and the gain rises as the
%  pseudocount shrinks and as hops grow; gains approach the oracle at 3200 hops.
%  If NOTHING moves, the learner's gating (q==1, dwellConsistent) is the
%  problem rather than data volume, and the next step targets that instead.
%  Regression check: at 800 hops, pseudocount 0.25, the learned row must equal
%  the ablation's 1.00ms row (C +3.00, D +14.19), uniform (C -1.72, D +13.28),
%  oracle (C +47.52, D +56.52).
%  Runtime ~1.4x the ablation (3200-hop runs are 4x longer).
% ========================================================================

nTrials   = 25;
dwell     = 1.0e-3;
pseudos   = [0.25 0.05 0.01];
hopCounts = [800 3200];
scNames   = {'C_Markov','D_Persistent'};
scIdx     = [3 4];
nS = numel(scNames); nH = numel(hopCounts); nP = numel(pseudos);
nV = 2 + nP;                                  % uniform, oracle, learned x pseudos
vNames = [{'uniform','oracle'}, arrayfun(@(p) sprintf('learned p=%.2f',p), pseudos, 'UniformOutput', false)];

contRR = nan(nS,nH,nTrials);
cont   = nan(nS,nH,nV,nTrials);
tvDist = nan(nS,nH,nV,nTrials);
events = nan(nS,nH,nV,nTrials);

outFile = 'learning_diagnostic_output.txt';
if exist(outFile,'file'), delete(outFile); end
diary(outFile);
fprintf('=== Learning diagnostic: %d trials, dwell %.2fms, hops %s, pseudocounts %s ===\n', ...
    nTrials, dwell*1e3, mat2str(hopCounts), mat2str(pseudos));

for trial = 1:nTrials
    rng(9000 + trial);                         % same world construction as ablation
    pSelf6 = 0.50;
    markovMat6_trial = build_structured_transition_matrix_v2(nCh6);
    burstyMat6_trial = (1-pSelf6)*markovMat6_trial;
    burstyMat6_trial(1:nCh6+1:end) = burstyMat6_trial(1:nCh6+1:end) + pSelf6;
    dummyB = randi(nCh6,nHopsSim6,1); %#ok<NASGU>   % keep RNG stream aligned
    mats = {markovMat6_trial, burstyMat6_trial};

    % 800-hop sequences FIRST (identical to the ablation), then the longer ones.
    seqs = cell(nS,nH);
    for hi = 1:nH
        if hopCounts(hi) == nHopsSim6
            seqs{1,hi} = simulate_markov_chain_v2(markovMat6_trial,hopCounts(hi),1);
            seqs{2,hi} = simulate_markov_chain_v2(burstyMat6_trial,hopCounts(hi),1);
        end
    end
    for hi = 1:nH
        if hopCounts(hi) ~= nHopsSim6
            seqs{1,hi} = simulate_markov_chain_v2(markovMat6_trial,hopCounts(hi),1);
            seqs{2,hi} = simulate_markov_chain_v2(burstyMat6_trial,hopCounts(hi),1);
        end
    end

    for s = 1:nS
        baseSeed = 20000 + 1000*trial + 10*scIdx(s);
        for hi = 1:nH
            hopSeq = seqs{s,hi};

            rng(baseSeed,'twister');
            detStream = RandStream('mt19937ar','Seed',baseSeed);
            log6 = simulate_scheduler_v2(hopSeq,hopDwell6,'roundrobin',retuneTime6,rxDwell6, ...
                pDetectGivenTuned6,falseAlarmProb6,nCh6,detStream,false);
            m = compute_metrics_v2(log6,hopSeq,hopDwell6,nCh6,retuneTime6,rxDwell6);
            contRR(s,hi,trial) = m.continuity;

            for vi = 1:nV
                opts = struct('dwellPrior',dwell,'adaptDwell',false, ...
                              'learnTransitions',true,'oracleTransition',[],'transPseudo',0.25);
                pseudoUsed = 0.25;
                if vi == 1                      % uniform: never learn
                    opts.learnTransitions = false;
                elseif vi == 2                  % oracle: true matrix, never learn
                    opts.learnTransitions = false; opts.oracleTransition = mats{s};
                else                            % learned with chosen pseudocount
                    pseudoUsed = pseudos(vi-2); opts.transPseudo = pseudoUsed;
                end
                rng(baseSeed,'twister');
                detStream = RandStream('mt19937ar','Seed',baseSeed);
                log6 = simulate_scheduler_v2(hopSeq,hopDwell6,'predictive',retuneTime6,rxDwell6, ...
                    pDetectGivenTuned6,falseAlarmProb6,nCh6,detStream,false,opts);
                m = compute_metrics_v2(log6,hopSeq,hopDwell6,nCh6,retuneTime6,rxDwell6);
                cont(s,hi,vi,trial) = m.continuity;
                P = log6(end).finalTransition;
                tvDist(s,hi,vi,trial) = 0.5*mean(sum(abs(P - mats{s}),2));
                if vi >= 3
                    events(s,hi,vi,trial) = sum(log6(end).finalTransitionCounts(:)) - nCh6^2*pseudoUsed;
                else
                    events(s,hi,vi,trial) = 0;
                end
            end
        end
    end
    if mod(trial,5)==0, fprintf('  completed trial %d/%d\n',trial,nTrials); end
end
fprintf('\nDone.\n\n');

ci = @(d) deal(mean(d), tinv(0.975,numel(d)-1)*std(d)/sqrt(numel(d)));

for s = 1:nS
    for hi = 1:nH
        fprintf('=== %s | %d hops | dwell %.2fms | predictive - roundrobin (pp) ===\n', ...
            strrep(scNames{s},'_',' '), hopCounts(hi), dwell*1e3);
        fprintf('%-18s %-26s %9s %9s %s\n','Variant','Gain [95% CI]','TVdist','Events','learned - uniform [95% CI]');
        U = squeeze(cont(s,hi,1,:));
        for vi = 1:nV
            c = squeeze(cont(s,hi,vi,:));
            d = (c - squeeze(contRR(s,hi,:))) * 100;
            [mu,hw] = ci(d);
            tvm = mean(squeeze(tvDist(s,hi,vi,:)));
            evm = mean(squeeze(events(s,hi,vi,:)));
            if vi >= 3
                [mu2,hw2] = ci((c-U)*100);
                extra = sprintf('%+6.2f [%+6.2f,%+6.2f]', mu2, mu2-hw2, mu2+hw2);
            else
                extra = '';
            end
            fprintf('%-18s %+7.2f [%+6.2f,%+6.2f]   %9.3f %9.1f %s\n', ...
                vNames{vi}, mu, mu-hw, mu+hw, tvm, evm, extra);
        end
        fprintf('\n');
    end
end

fprintf('=== Does more data / smaller prior close the gap to the oracle? (oracle - learned, pp) ===\n');
for s = 1:nS
    for hi = 1:nH
        fprintf('%-13s %4d hops:', strrep(scNames{s},'_',' '), hopCounts(hi));
        for vi = 3:nV
            [mu,hw] = ci((squeeze(cont(s,hi,2,:)) - squeeze(cont(s,hi,vi,:)))*100);
            fprintf('  %s %+6.2f [%+5.2f,%+5.2f]', vNames{vi}(9:end), mu, mu-hw, mu+hw);
        end
        fprintf('\n');
    end
end
diary off;
save('learning_diagnostic_results.mat','pseudos','hopCounts','scNames','vNames','contRR','cont','tvDist','events');
fprintf('\nSaved learning_diagnostic_output.txt and learning_diagnostic_results.mat\n');
