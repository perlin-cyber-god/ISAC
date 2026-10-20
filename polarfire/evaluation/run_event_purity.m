%% ========================================================================
%  EVENT-PURITY DIAGNOSTIC: what is the transition learner actually fed?
%  ========================================================================
%  The learning diagnostic REFUTED simple data starvation: 4x more hops and a
%  weaker prior left the learned matrix as far from the truth as uniform
%  (TV ~0.74 vs 0.775) and in D made things worse. So the admitted "single-hop
%  transition" events must be contaminated or badly distributed. This script
%  opens them up, using ground truth for DIAGNOSIS ONLY (never given to the
%  scheduler):
%    purity    : of admitted events, % that are true 1-hop samples of T
%                (cat 1), multi-hop pairs (cat 2), false-alarm-involved (cat 3)
%    coverage  : # of the 16 matrix rows with >=3 admitted events
%    TVoff     : off-diagonal TV distance to the TRUE matrix for
%                  - the scheduler's own learned matrix
%                  - admitted-event counts + 0.25 prior (offline replica)
%                  - PURE-only counts + 0.25 prior  (ceiling for the live gate)
%                  - hop-count-aware EM on all detections (offline)
%                  - uniform (reference)
%  Detection streams analysed: (a) the learned-mode predictive run (what the
%  learner really sees), (b) the oracle-mode run (the dense, on-target stream
%  a well-informed scheduler would collect -- the best case for any estimator).
%  Dwell is the TRUE 1.0ms throughout so dwell error is excluded.
%  Sanity check: 'events (replica)' for the learned stream must match the
%  scheduler's own admitted-event count (printed alongside; earlier diagnostic
%  means: C 48.1/185.6, D 42.4/114.3 for 800/3200 hops).
%  Decision rule: EM TV << admitted TV on the learned stream => the stream has
%  the information, the live GATE throws it away => replace the learner.
%  EM TV also high on the oracle stream => information is not there either.
% ========================================================================

nTrials   = 25;
dwell     = 1.0e-3;
hopCounts = [800 3200];
scNames   = {'C_Markov','D_Persistent'};
scIdx     = [3 4];
srcNames  = {'learned-stream','oracle-stream'};
nS = numel(scNames); nH = numel(hopCounts); nSrc = numel(srcNames);

nDet   = nan(nS,nH,nSrc,nTrials);
nEv    = nan(nS,nH,nSrc,nTrials);
evSch  = nan(nS,nH,nTrials);                 % scheduler's own count (learned run)
fracC  = nan(3,nS,nH,nSrc,nTrials);          % purity categories
rowsOK = nan(nS,nH,nSrc,nTrials);
tvM    = nan(5,nS,nH,nSrc,nTrials);          % sched, admitted, pure, EM, uniform
tvLabels = {'sched-own','admitted','pure-only','EM','uniform'};

outFile = 'event_purity_output.txt';
if exist(outFile,'file'), delete(outFile); end
diary(outFile);
fprintf('=== Event purity diagnostic: %d trials, true dwell %.2fms ===\n', nTrials, dwell*1e3);

for trial = 1:nTrials
    rng(9000 + trial);
    pSelf6 = 0.50;
    markovMat6_trial = build_structured_transition_matrix_v2(nCh6);
    burstyMat6_trial = (1-pSelf6)*markovMat6_trial;
    burstyMat6_trial(1:nCh6+1:end) = burstyMat6_trial(1:nCh6+1:end) + pSelf6;
    dummyB = randi(nCh6,nHopsSim6,1); %#ok<NASGU>
    mats = {markovMat6_trial, burstyMat6_trial};
    seqs = cell(nS,nH);
    for hi = 1:nH      % 800-hop sequences first, as in the earlier diagnostics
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
        Ttrue = mats{s};
        for hi = 1:nH
            hopSeq = seqs{s,hi};
            for src = 1:nSrc
                opts = struct('dwellPrior',dwell,'adaptDwell',false, ...
                    'learnTransitions',true,'oracleTransition',[],'transPseudo',0.25);
                if src == 2
                    opts.learnTransitions = false; opts.oracleTransition = Ttrue;
                end
                rng(baseSeed,'twister');
                detStream = RandStream('mt19937ar','Seed',baseSeed);
                log6 = simulate_scheduler_v2(hopSeq,hopDwell6,'predictive',retuneTime6,rxDwell6, ...
                    pDetectGivenTuned6,falseAlarmProb6,nCh6,detStream,false,opts);

                [ev, det] = extract_transition_events_v2(log6, hopSeq, hopDwell6, dwell);
                nDet(s,hi,src,trial) = numel(det.t);
                nEv(s,hi,src,trial)  = numel(ev.c1);
                if src == 1
                    evSch(s,hi,trial) = sum(log6(end).finalTransitionCounts(:)) - nCh6^2*0.25;
                end
                for c = 1:3
                    fracC(c,s,hi,src,trial) = sum(ev.cat==c) / max(1,numel(ev.cat));
                end
                cnt = zeros(nCh6);
                for e = 1:numel(ev.c1), cnt(ev.c1(e),ev.c2(e)) = cnt(ev.c1(e),ev.c2(e)) + 1; end
                rowsOK(s,hi,src,trial) = sum(sum(cnt,2) >= 3);
                cntP = zeros(nCh6);
                for e = find(ev.cat==1)
                    cntP(ev.c1(e),ev.c2(e)) = cntP(ev.c1(e),ev.c2(e)) + 1;
                end
                Padm  = (cnt  + 0.25); Padm  = Padm  ./ sum(Padm,2);
                Ppure = (cntP + 0.25); Ppure = Ppure ./ sum(Ppure,2);
                Pem   = em_transition_estimate_v2(det.t, det.ch, nCh6, dwell, 0.1, 30, 4*dwell);
                tvM(1,s,hi,src,trial) = tv_offdiag_v2(log6(end).finalTransition, Ttrue);
                tvM(2,s,hi,src,trial) = tv_offdiag_v2(Padm,  Ttrue);
                tvM(3,s,hi,src,trial) = tv_offdiag_v2(Ppure, Ttrue);
                tvM(4,s,hi,src,trial) = tv_offdiag_v2(Pem,   Ttrue);
                tvM(5,s,hi,src,trial) = tv_offdiag_v2(ones(nCh6)/nCh6, Ttrue);
            end
        end
    end
    if mod(trial,5)==0, fprintf('  completed trial %d/%d\n',trial,nTrials); end
end
fprintf('\nDone.\n\n');

for s = 1:nS
    for hi = 1:nH
        fprintf('=== %s | %d hops ===\n', strrep(scNames{s},'_',' '), hopCounts(hi));
        fprintf('%-15s %7s %7s | %6s %6s %6s | %7s | %s\n','stream','detect','events', ...
            '%pure','%multi','%FA','rows>=3','TVoff: sched / admitted / pure-only / EM / uniform');
        for src = 1:nSrc
            fprintf('%-15s %7.0f %7.1f | %5.0f%% %5.0f%% %5.0f%% | %7.1f | ', srcNames{src}, ...
                mean(squeeze(nDet(s,hi,src,:))), mean(squeeze(nEv(s,hi,src,:))), ...
                100*mean(squeeze(fracC(1,s,hi,src,:)),'omitnan'), ...
                100*mean(squeeze(fracC(2,s,hi,src,:)),'omitnan'), ...
                100*mean(squeeze(fracC(3,s,hi,src,:)),'omitnan'), ...
                mean(squeeze(rowsOK(s,hi,src,:))));
            for k = 1:5
                fprintf('%6.3f ', mean(squeeze(tvM(k,s,hi,src,:))));
            end
            fprintf('\n');
        end
        fprintf('   sanity: scheduler own admitted events (learned run) = %.1f vs replica = %.1f\n\n', ...
            mean(squeeze(evSch(s,hi,:))), mean(squeeze(nEv(s,hi,1,:))));
    end
end
fprintf('Reading guide: (1) replica events must match scheduler events. (2) If %%multi+%%FA is\n');
fprintf('large the gate is feeding the learner contaminated samples. (3) rows>=3 far below 16 =>\n');
fprintf('most of the matrix is never observed (scheduler only looks where it already sees\n');
fprintf('the emitter). (4) EM << admitted on the learned stream => replace the live gate.\n');
diary off;
save('event_purity_results.mat','nDet','nEv','evSch','fracC','rowsOK','tvM','tvLabels','srcNames','scNames','hopCounts');
fprintf('\nSaved event_purity_output.txt and event_purity_results.mat\n');
