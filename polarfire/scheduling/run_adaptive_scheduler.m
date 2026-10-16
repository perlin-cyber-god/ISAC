%% Phase 6 emitter scenarios, schedulers, metrics and plots
% Refactored from the corresponding block of the original 1496-line script.
%% ========================================================================
%  PHASE 6 -- TIME-AWARE ADAPTIVE SENSING / RESOURCE ALLOCATION
%  ========================================================================
%  This phase models a realistic narrowband receiver that can observe only
%  ONE channel at a time. Every sensing action costs retuning + dwell time.
%
%  Four hidden emitter behaviors are compared:
%    A  deterministic cyclic hopping
%    B  independent uniformly-random hopping
%    C  structured Markov hopping
%    D  persistent / bursty Markov hopping
%
%  Four receiver policies are compared under the SAME sensing budget:
%    1. round-robin
%    2. random
%    3. reactive adaptive
%    4. time-aware predictive adaptive
%
%  SESSION AUDIT FIXES APPLIED IN THIS VERSION (see chat for full report):
%   FIX#1  Transition-matrix learning no longer fires on every pair of
%          consecutive detections -- only when exactly one hop is
%          estimated to have occurred between them (q==1), preventing
%          missed-hop pairs from contaminating the learned Markov model.
%   FIX#2  Cooldown state is now set uniformly for every scheduler kind
%          (previously only 'reactive' ever wrote it, leaving the
%          predictive branch's cooldown check permanently dead).
%   FIX#3/4 Belief is now a continuously-maintained Bayes filter
%          (predict every action via the transition model, update every
%          action -- hit or miss -- via an explicit Pd/Pfa likelihood),
%          replacing the old "freeze belief on miss, hard-collapse to
%          one-hot on hit" logic.
%   FIX#6  predictionAccuracy (channel-selection correctness) is now
%          reported separately from predictionToDetectionRate (did that
%          correct selection also yield an actual detection).
%   FIX#7  Added falseAlarmRatePerAction, retuningOverhead,
%          usefulSensingFraction, maxRevisitInterval (previously
%          missing against the project's own metric spec).
%
%  STILL UNCHANGED / STILL OPEN (not attempted this pass):
%   - Experiment 2 exploration mechanisms (revisit urgency / uncertainty
%     / coverage constraint) -- current exploration is still just the
%     flat 0.08 uniform-blend weight.
%   - dwell-estimation rounding (round(dt/dwellEstimate)) is structurally
%     lower-risk now (predict runs every ~0.33ms action instead of only
%     between detections), but not yet stress-tested -- that is
%     Experiment 6.
%   - Experiments 1, 4-8 (baseline validation, Pd/Pfa sweeps, 4-scenario
%     statistical runs with confidence intervals, ablation study) are
%     not run. NO MATLAB/OCTAVE WAS AVAILABLE TO EXECUTE THIS CODE --
%     every number this script prints is unverified by me. Run it and
%     check against the two hand-worked belief-update cases in chat
%     before trusting anything downstream of scheduler_update_v2.
%
%  The receiver only uses its own observations:
%       sensed channel, sensing time, detection/no-detection.
%  It never receives the true channel sequence or true transition matrix.
% ========================================================================

%% ---- PART M: hidden emitter environments ----
nCh6 = 16;
freqs6 = linspace(-450e3,450e3,nCh6);
hopDwell6 = 1.0e-3;
nHopsSim6 = 800;

rng(6);
markovMat6 = build_structured_transition_matrix_v2(nCh6);
pSelf6 = 0.50;
burstyMat6 = (1-pSelf6)*markovMat6;
burstyMat6(1:nCh6+1:end) = burstyMat6(1:nCh6+1:end) + pSelf6;

scenarioSeqs6 = struct();
scenarioSeqs6.A_Deterministic = mod((0:nHopsSim6-1).',nCh6)+1;
scenarioSeqs6.B_Random = randi(nCh6,nHopsSim6,1);
scenarioSeqs6.C_Markov = simulate_markov_chain_v2(markovMat6,nHopsSim6,1);
scenarioSeqs6.D_Persistent = simulate_markov_chain_v2(burstyMat6,nHopsSim6,1);
scenarioNames6 = fieldnames(scenarioSeqs6);

fprintf('\n=== Part M: four emitter behaviors built (%d channels, %.2f ms hop dwell, %d hops each) ===\n', ...
    nCh6,hopDwell6*1e3,nHopsSim6);
fprintf('A_Deterministic: fixed cyclic order\n');
fprintf('B_Random       : independent uniform hopping\n');
fprintf('C_Markov       : structured 60/30/10 transition model\n');
fprintf('D_Persistent   : same structure + 50%% self-transition\n\n');

figure('Name','Part M1: hidden emitter transition matrices');
subplot(1,2,1); imagesc(markovMat6); axis square; colorbar;
xlabel('Next channel'); ylabel('Current channel');
title('Scenario C: structured Markov');
subplot(1,2,2); imagesc(burstyMat6); axis square; colorbar;
xlabel('Next channel'); ylabel('Current channel');
title('Scenario D: persistent');
sgtitle('TRUE transition structure -- hidden from every scheduler');

figure('Name','Part M2: emitter hop sequences');
for si=1:numel(scenarioNames6)
    subplot(4,1,si);
    seq = scenarioSeqs6.(scenarioNames6{si});
    stairs((0:numel(seq)-1)*hopDwell6*1e3,seq,'LineWidth',1);
    ylim([0 nCh6+1]); ylabel('Channel');
    title(strrep(scenarioNames6{si},'_',' '),'FontSize',9);
    if si==4, xlabel('Time (ms)'); end
end
sgtitle('Hidden emitter behavior used as ground truth');

%% ---- PART N: receiver timing ----
retuneTime6 = 0.08e-3;
rxDwell6 = 0.25e-3;
actionTime6 = retuneTime6 + rxDwell6;
pDetectGivenTuned6 = 0.95;
falseAlarmProb6 = 0.01;

fprintf('=== Part N: receiver timing ===\n');
fprintf('Retune = %.2f ms | sensing dwell = %.2f ms | action = %.2f ms\n', ...
    retuneTime6*1e3,rxDwell6*1e3,actionTime6*1e3);
fprintf('Emitter dwell = %.2f ms\n',hopDwell6*1e3);
fprintf('The receiver gets no direct knowledge of the true emitter dwell.\n\n');

%% ---- PART O: run all schedulers under the same sensing budget ----
schedulers6 = {'roundrobin','random','reactive','predictive'};
results6 = struct();
logs6 = struct();

fprintf('=== Part O: running %d schedulers x %d scenarios ===\n', ...
    numel(schedulers6),numel(scenarioNames6));

for si=1:numel(scenarioNames6)
    hopSeq = scenarioSeqs6.(scenarioNames6{si});
    for ki=1:numel(schedulers6)
        rng(1000 + 100*si + ki);
        log6 = simulate_scheduler_v2(hopSeq,hopDwell6,schedulers6{ki}, ...
            retuneTime6,rxDwell6,pDetectGivenTuned6,falseAlarmProb6,nCh6);
        logs6.(scenarioNames6{si}).(schedulers6{ki}) = log6;
        results6.(scenarioNames6{si}).(schedulers6{ki}) = ...
            compute_metrics_v2(log6,hopSeq,hopDwell6,nCh6,retuneTime6,rxDwell6);
    end
end
fprintf('Done.\n\n');

%% ---- PART P: comparison plots ----
metricNames6 = {'continuity','sensingEfficiency','avgReacqTime', ...
                'channelCoverage','revisitInterval'};
metricLabels6 = {'Continuity (%)','Sensing efficiency (%)', ...
                 'Reacquisition time (ms)','Channel coverage (%)', ...
                 'Mean revisit interval (ms)'};

figure('Name','Part P1: scheduler comparison');
for mi=1:numel(metricNames6)
    subplot(2,3,mi);
    M=zeros(numel(scenarioNames6),numel(schedulers6));
    for si=1:numel(scenarioNames6)
        for ki=1:numel(schedulers6)
            v=results6.(scenarioNames6{si}).(schedulers6{ki}).(metricNames6{mi});
            if strcmp(metricNames6{mi},'avgReacqTime') || strcmp(metricNames6{mi},'revisitInterval')
                M(si,ki)=v*1e3;
            else
                M(si,ki)=v*100;
            end
        end
    end
    bar(M);
    set(gca,'XTickLabel',strrep(scenarioNames6,'_',' '));
    legend(schedulers6,'Location','best','FontSize',7);
    ylabel(metricLabels6{mi});
    title(metricLabels6{mi},'FontSize',9);
    grid on;
end
sgtitle('Four sensing policies under an identical receiver timing budget');

%% ---- P2: prediction quality (now shows the split metrics from FIX#6) ----
predAcc = zeros(numel(scenarioNames6),1);
predFrac = zeros(numel(scenarioNames6),1);
predToDet = zeros(numel(scenarioNames6),1);
for si=1:numel(scenarioNames6)
    m=results6.(scenarioNames6{si}).predictive;
    predAcc(si)=m.predictionAccuracy;
    predFrac(si)=m.predictionFraction;
    predToDet(si)=m.predictionToDetectionRate;
end

figure('Name','Part P2: predictive scheduler diagnostics');
subplot(1,3,1);
bar(categorical(strrep(scenarioNames6,'_',' ')),predAcc*100);
ylabel('Channel-selection accuracy (%)'); ylim([0 100]); grid on;
title('Did the scheduler pick the right channel?');
subplot(1,3,2);
bar(categorical(strrep(scenarioNames6,'_',' ')),predToDet*100);
ylabel('Prediction\rightarrowdetection rate (%)'); ylim([0 100]); grid on;
title('Given correct pick, did sensing actually succeed? (depends on Pd)');
subplot(1,3,3);
bar(categorical(strrep(scenarioNames6,'_',' ')),predFrac*100);
ylabel('Decisions using prediction (%)'); ylim([0 100]); grid on;
title('Fraction of decisions using predictive mode');
sgtitle('FIX#6: selection correctness and detection success are no longer conflated into one number');

%% ---- P3: learned transition matrices ----
figure('Name','Part P3: learned transition models');
for si=1:numel(scenarioNames6)
    logP = logs6.(scenarioNames6{si}).predictive;
    imagesc(logP(1).finalTransition);
    axis square; colorbar;
    xlabel('Predicted next channel'); ylabel('Observed channel');
    title(strrep(scenarioNames6{si},'_',' '));
    if si < numel(scenarioNames6)
        figure('Name',sprintf('Part P3 learned model %d',si));
    end
end

%% ---- P4: Markov timeline, same sequence and same sensing budget ----
hopSeqC = scenarioSeqs6.C_Markov;
logRR = logs6.C_Markov.roundrobin;
logPred = logs6.C_Markov.predictive;

figure('Name','Part P4: round-robin vs time-aware predictive');
subplot(2,1,1);
stairs((0:numel(hopSeqC)-1)*hopDwell6*1e3,hopSeqC,'k-','LineWidth',1.1); hold on;
hitRR = [logRR.detected] & ~[logRR.isFalseAlarm] & ([logRR.ch]==[logRR.trueCh]);
tRR=[logRR.t]*1e3; cRR=[logRR.ch];
scatter(tRR(hitRR),cRR(hitRR),18,'g','filled');
xlim([0 100]); ylim([0 nCh6+1]);
ylabel('Channel'); title(sprintf('Round-robin: %.1f%% continuity',results6.C_Markov.roundrobin.continuity*100));
grid on;
subplot(2,1,2);
stairs((0:numel(hopSeqC)-1)*hopDwell6*1e3,hopSeqC,'k-','LineWidth',1.1); hold on;
hitP = [logPred.detected] & ~[logPred.isFalseAlarm] & ([logPred.ch]==[logPred.trueCh]);
tP=[logPred.t]*1e3; cP=[logPred.ch];
scatter(tP(hitP),cP(hitP),18,'b','filled');
xlim([0 100]); ylim([0 nCh6+1]);
xlabel('Time (ms)'); ylabel('Channel');
title(sprintf('Time-aware predictive: %.1f%% continuity',results6.C_Markov.predictive.continuity*100));
grid on;
sgtitle('Same hidden Markov emitter, same sensing budget');

%% ---- PART Q: complete metrics table ----
fprintf('=== Part Q: full metrics table ===\n');
fprintf('%-16s %-12s %8s %8s %8s %9s %9s %8s %8s %9s %9s %9s %9s\n', ...
    'Scenario','Scheduler','Cont.%','MissHop','FalseDet','SensEff%','ReacqMs', ...
    'ChCov%','Actions','Retunes','RevisitMs','MaxRvstMs','FARate');

for si=1:numel(scenarioNames6)
    for ki=1:numel(schedulers6)
        m=results6.(scenarioNames6{si}).(schedulers6{ki});
        fprintf('%-16s %-12s %8.1f %8d %8d %9.1f %9.3f %8.1f %8d %9d %9.3f %9.3f %9.4f\n', ...
            strrep(scenarioNames6{si},'_',' '),schedulers6{ki}, ...
            m.continuity*100,m.missedHops,m.falseDetections, ...
            m.sensingEfficiency*100,m.avgReacqTime*1e3, ...
            m.channelCoverage*100,m.nActions,m.nRetunes,m.revisitInterval*1e3, ...
            m.maxRevisitInterval*1e3,m.falseAlarmRatePerAction);
    end
end

fprintf('\n=== Part Q: predictive diagnostics ===\n');
for si=1:numel(scenarioNames6)
    m=results6.(scenarioNames6{si}).predictive;
    fprintf('%-16s selectAcc=%6.2f%% | pred->det=%6.2f%% | predDecisions=%6.2f%% | dwell est=%.3fms | retuneOH=%5.1f%% | usefulFrac=%5.1f%%\n', ...
        strrep(scenarioNames6{si},'_',' '),m.predictionAccuracy*100, ...
        m.predictionToDetectionRate*100,m.predictionFraction*100,m.finalDwellEstimate*1e3, ...
        m.retuningOverhead*100,m.usefulSensingFraction*100);
end

fprintf('\n=== Part Q: scientific interpretation ===\n');
fprintf('Deterministic: round-robin is expected to be very competitive because its scan order matches the emitter.\n');
fprintf('Random: no history-based scheduler has a fundamental predictive advantage because the next state is independent.\n');
fprintf('Markov: the predictive scheduler has a genuine opportunity because temporal structure exists.\n');
fprintf('Persistent: recent state information becomes especially useful because self-transition probability is high.\n');
fprintf('The goal is NOT to prove that adaptive sensing always wins. The goal is to show that the best policy depends on emitter behavior.\n');

fprintf('\n=== Part Q: model assumptions ===\n');
fprintf('- Fixed emitter dwell is used for the hidden simulation only; the predictive receiver estimates dwell from observations.\n');
fprintf('- The receiver never accesses hopSeq, the hidden transition matrix, or true hop timing.\n');
fprintf('- Detection is represented by Pd/Pfa probabilities rather than rerunning the full CFAR chain inside this resource-allocation experiment.\n');
fprintf('- Predictive learning is observation-driven; missed intermediate hops can make learning difficult -- as of this version, pairs spanning more than one estimated hop are excluded from transition learning rather than silently contaminating it (FIX#1).\n');
fprintf('- Belief is now a continuous Bayes filter: predicted via the transition model and updated via an explicit Pd/Pfa likelihood on every action, not only at detections (FIX#3/4).\n');
fprintf('- Every sensing action pays the full retuneTime unconditionally, even when the policy repeats its previous channel -- applied identically across all four schedulers, so it does not bias the comparison, but there is currently no cost advantage modeled for staying tuned.\n');
fprintf('- Round-robin/random are O(1) per decision; reactive scores O(nCh) channels; predictive scores O(nCh) channels plus an O(nCh^2) transition-matrix-vector product per action.\n');

