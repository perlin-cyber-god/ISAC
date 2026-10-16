%% Single/dual receiver continuity and illustrative TDOA analysis
% Refactored from the corresponding block of the original 1496-line script.
%% ========================================================================
%  PART J: MULTI-RECEIVER CONTINUITY -- why a single re-tuning receiver
%  loses the hopper, and what staggering a second receiver buys back
%  ========================================================================
%  Motive: everything above (Parts B-I) assumed a receiver that captures
%  the WHOLE band continuously -- fine for working out detection/feature/
%  classification algorithms, but unrealistic for a real wideband sensor,
%  which usually cannot watch every channel at once. This part asks a
%  different question: if a receiver can only watch ONE channel at a
%  time and must physically RETUNE (with real dead time) to watch
%  another, how much of THIS SAME hopper's transmissions does it
%  actually capture -- and does a second, staggered receiver help?
%  We reuse this scene's own hop parameters so the two parts connect
%  directly: the hopper you already detected in Parts B-I is the exact
%  emitter being scanned here, just from a scanning-receiver's point of
%  view instead of a wideband-capture point of view.

fprintf('=== Part J: single vs staggered dual-receiver continuity ===\n');

% Treat this scene's own hop frequencies as the hopper's channel set.
hopChannelFreqs = hopFreqs;             % reuse Part B's true hop frequencies (Hz)
nChannelsJ = numel(hopChannelFreqs);
hopDwellJ = hopDur;                      % reuse this scene's hop dwell time
hopSeqJ = (1:nChannelsJ).';              % this scene hops through them in order once
hopTimesJ = arrayfun(@(k) trueScene(k).t0, 1:nChannelsJ).';  % true start time of each hop, from Part B

rxDwellJ = 0.5e-3;        % a scanning receiver's own dwell time per channel
retuneDeadTimeJ = 0.08e-3; % PLL/filter settling dead time per retune
cycleTimeJ = nChannelsJ*(rxDwellJ+retuneDeadTimeJ);


% --- single receiver ---
single_det = false(nChannelsJ,1);
for hJ = 1:nChannelsJ
    [ch,dead] = rx_schedule_roundrobin(hopTimesJ(hJ)+hopDwellJ/2, rxDwellJ, retuneDeadTimeJ, nChannelsJ, 0);
    single_det(hJ) = (~dead) && (ch==hopSeqJ(hJ));
end
singleContinuityJ = mean(single_det);

% --- two staggered receivers (detection-level fusion only) ---
phaseOffsetJ = cycleTimeJ/2;
rx1_det = false(nChannelsJ,1); rx2_det = false(nChannelsJ,1);
for hJ = 1:nChannelsJ
    [ch1,dead1] = rx_schedule_roundrobin(hopTimesJ(hJ)+hopDwellJ/2, rxDwellJ, retuneDeadTimeJ, nChannelsJ, 0);
    [ch2,dead2] = rx_schedule_roundrobin(hopTimesJ(hJ)+hopDwellJ/2, rxDwellJ, retuneDeadTimeJ, nChannelsJ, phaseOffsetJ);
    rx1_det(hJ) = (~dead1) && (ch1==hopSeqJ(hJ));
    rx2_det(hJ) = (~dead2) && (ch2==hopSeqJ(hJ));
end
dual_det = rx1_det | rx2_det;
both_det = rx1_det & rx2_det;
dualContinuityJ = mean(dual_det);

fprintf('Receiver dwell=%.2f ms/channel, retune dead time=%.2f ms, scan cycle=%.2f ms\n', ...
    rxDwellJ*1e3, retuneDeadTimeJ*1e3, cycleTimeJ*1e3);
fprintf('Single receiver : %d/%d hops observed (%.1f%% continuity)\n', sum(single_det), nChannelsJ, singleContinuityJ*100);
fprintf('Dual, fused (>=1 receiver): %d/%d hops observed (%.1f%% continuity)\n', sum(dual_det), nChannelsJ, dualContinuityJ*100);
fprintf('Hops caught by BOTH simultaneously (usable for TDOA, Part K): %d/%d\n\n', sum(both_det), nChannelsJ);

%% ---- J1: single receiver vs this scene's own hopper, as a timeline ----
figure('Name','Part J1: single scanning receiver vs this scene''s hopper');
stairs(hopTimesJ*1e3, hopChannelFreqs/1e3, 'k-','LineWidth',1.5); hold on;
scatter(hopTimesJ(single_det)*1e3, hopChannelFreqs(single_det)/1e3, 60,'g','filled');
scatter(hopTimesJ(~single_det)*1e3, hopChannelFreqs(~single_det)/1e3, 40,'r','x','LineWidth',1.5);
xlabel('Time (ms)'); ylabel('Hop frequency (kHz)');
legend('True hop sequence (same hops as Parts B-I)','Caught by the scanning receiver','Missed (receiver elsewhere / dead time)','Location','best');
title(sprintf('A realistic single scanning receiver would only catch %.0f%% of these hops', singleContinuityJ*100));
subtitle('Contrast this with Parts B-I, which assumed full-band continuous capture -- this is the more realistic constraint');
grid on;

%% ---- J2: staggered dual-receiver timeline on the SAME hops ----
figure('Name','Part J2: staggered dual-receiver vs this scene''s hopper');
stairs(hopTimesJ*1e3, hopChannelFreqs/1e3, 'k-','LineWidth',1.5); hold on;
scatter(hopTimesJ(dual_det)*1e3, hopChannelFreqs(dual_det)/1e3, 60,'g','filled');
scatter(hopTimesJ(~dual_det)*1e3, hopChannelFreqs(~dual_det)/1e3, 40,'r','x','LineWidth',1.5);
scatter(hopTimesJ(both_det)*1e3, hopChannelFreqs(both_det)/1e3, 110,'b','o','LineWidth',1.5);
xlabel('Time (ms)'); ylabel('Hop frequency (kHz)');
legend('True hop sequence','Caught by \geq1 receiver','Missed by both','Caught by BOTH (TDOA-usable)','Location','best');
title(sprintf('Staggered dual receivers: %.0f%% continuity (vs %.0f%% single)', dualContinuityJ*100, singleContinuityJ*100));
grid on;

%% ---- J3: continuity comparison bar chart ----
figure('Name','Part J3: continuity comparison');
bar(categorical({'Single receiver','Rx1 of pair','Rx2 of pair','Dual, fused (\geq1)'}), ...
    [singleContinuityJ, mean(rx1_det), mean(rx2_det), dualContinuityJ]*100);
ylabel('Hops observed (%)'); ylim([0 100]);
title('Detection continuity on THIS scene''s hopper: single vs staggered dual-receiver fusion');
subtitle('Fusion here is detection-level only (hop/no-hop decisions) -- no raw IQ exchanged between receivers');
grid on;

%% ---- J4: WHY staggering works -- both schedules plotted together ----
tFineJ = linspace(0, 2*cycleTimeJ, 3000);
ch1F = zeros(size(tFineJ)); dead1F=false(size(tFineJ));
ch2F = zeros(size(tFineJ)); dead2F=false(size(tFineJ));
for iJ=1:numel(tFineJ)
    [ch1F(iJ),dead1F(iJ)] = rx_schedule_roundrobin(tFineJ(iJ), rxDwellJ, retuneDeadTimeJ, nChannelsJ, 0);
    [ch2F(iJ),dead2F(iJ)] = rx_schedule_roundrobin(tFineJ(iJ), rxDwellJ, retuneDeadTimeJ, nChannelsJ, phaseOffsetJ);
end
figure('Name','Part J4: why staggering works -- blind-spot overlap');
subplot(2,1,1);
stairs(tFineJ*1e3, ch1F, 'b'); hold on; stairs(tFineJ(dead1F)*1e3, ch1F(dead1F), 'r.');
xlabel('Time (ms)'); ylabel('Rx1 tuned channel #'); title('Receiver 1 schedule (red = dead time, not capturing)');
subplot(2,1,2);
stairs(tFineJ*1e3, ch2F, 'g'); hold on; stairs(tFineJ(dead2F)*1e3, ch2F(dead2F), 'r.');
xlabel('Time (ms)'); ylabel('Rx2 tuned channel #'); title('Receiver 2 schedule, phase-offset by half a scan cycle');
sgtitle('At any instant Rx1 and Rx2 are usually on DIFFERENT channels -- their dead times/blind spots rarely coincide');

%% ========================================================================
%  PART K: MINIMAL TDOA CONCEPT -- crude localization from hops BOTH
%  receivers happen to catch together (Part J's "both_det" hops)
%  ========================================================================
%  Motive: whenever both receivers independently catch the SAME hop, the
%  tiny difference in arrival time between them (because the two
%  receivers sit at different distances from the emitter) is a usable
%  measurement: TDOA (time-difference-of-arrival). One TDOA measurement
%  constrains the emitter to a HYPERBOLA, not a point -- this is the
%  minimal building block real multilateration systems use (a 3rd
%  receiver's independent TDOA would give a second hyperbola, and their
%  intersection pins down a 2D position; that step is explicitly out of
%  scope here).

c_light = 3e8;
emitterPosJ = [1200, 800];   % meters -- unknown to the receivers in reality, known here for ground truth
rx1PosJ = [0, 0];
rx2PosJ = [2000, 300];
trueRange1J = norm(emitterPosJ-rx1PosJ);
trueRange2J = norm(emitterPosJ-rx2PosJ);
trueTDOA_J = (trueRange2J-trueRange1J)/c_light;

timingJitterStd = 50e-9;  % 50 ns, realistic cheap-hardware timestamp jitter
nMeasureJ = 2000;
measuredTDOA_J = trueTDOA_J + timingJitterStd*randn(nMeasureJ,1);

fprintf('=== Part K: TDOA on the %d hops both receivers caught together ===\n', sum(both_det));
fprintf('True range: Rx1=%.1f m, Rx2=%.1f m | True TDOA = %.3f us\n', trueRange1J, trueRange2J, trueTDOA_J*1e6);
fprintf('Simulated measurement noise: %.0f ns timing jitter per hop\n\n', timingJitterStd*1e9);

figure('Name','Part K1: TDOA measurement distribution');
histogram(measuredTDOA_J*1e6, 60, 'Normalization','pdf'); hold on;
xline(trueTDOA_J*1e6, 'r-', 'true TDOA', 'LineWidth',1.5);
xlabel('Measured TDOA (\mus)'); ylabel('pdf');
title(sprintf('Simulated TDOA measurements (\\sigma=%.0f ns jitter) scattered around the true value', timingJitterStd*1e9));
subtitle(sprintf('Only the %d hops caught by BOTH receivers (Part J, blue circles) can ever produce a TDOA measurement', sum(both_det)));

oneMeasTDOA_J = measuredTDOA_J(1);
rangeDiffMeasJ = oneMeasTDOA_J*c_light;
[gxJ,gyJ] = meshgrid(linspace(-500,2500,400), linspace(-800,1800,400));
rangeDiffGridJ = sqrt((gxJ-rx2PosJ(1)).^2+(gyJ-rx2PosJ(2)).^2) - sqrt((gxJ-rx1PosJ(1)).^2+(gyJ-rx1PosJ(2)).^2);

figure('Name','Part K2: TDOA hyperbola -- where the emitter could be');
contour(gxJ,gyJ,rangeDiffGridJ, [rangeDiffMeasJ rangeDiffMeasJ], 'b-','LineWidth',2); hold on;
plot(rx1PosJ(1),rx1PosJ(2),'k^','MarkerFaceColor','k','MarkerSize',10);
plot(rx2PosJ(1),rx2PosJ(2),'k^','MarkerFaceColor','k','MarkerSize',10);
plot(emitterPosJ(1),emitterPosJ(2),'rp','MarkerFaceColor','r','MarkerSize',14);
text(rx1PosJ(1),rx1PosJ(2)-80,'Rx1'); text(rx2PosJ(1),rx2PosJ(2)-80,'Rx2');
text(emitterPosJ(1),emitterPosJ(2)+80,'true emitter position');
xlabel('x (m)'); ylabel('y (m)'); axis equal; grid on;
title('One TDOA measurement constrains the emitter to a hyperbola (NOT a single point)');
subtitle('A 3rd receiver (2nd independent TDOA -> 2nd hyperbola -> intersection) would be needed for an actual position fix -- out of scope here');

fprintf('Note: with 2 receivers, TDOA narrows the emitter to a LINE of possible positions,\n');
fprintf('not a fixed point. A real position fix needs >=3 receivers. This module only\n');
fprintf('establishes the concept and shows it is only usable on hops BOTH receivers\n');
fprintf('independently catch -- directly tying back to Part J''s continuity numbers.\n\n');

%% ====================================================================
%  PART L: PHASE 5 SUMMARY
%  ====================================================================
fprintf('=== Part L: Phase 5 summary ===\n');
fprintf('Single receiver continuity on this scene''s hopper   : %.1f%%\n', singleContinuityJ*100);
fprintf('Staggered dual-receiver continuity                  : %.1f%% (gain: +%.1f pts)\n', ...
    dualContinuityJ*100, (dualContinuityJ-singleContinuityJ)*100);
fprintf('Hops usable for TDOA (caught by both simultaneously): %d/%d\n', sum(both_det), nChannelsJ);
fprintf('All fusion above is DETECTION-LEVEL ONLY (hop/no-hop decisions per receiver) --\n');
fprintf('cheap to implement, realistic for loosely-synchronized independent sensors, and\n');
fprintf('directly explains why a hopping emitter defeats a single re-tuning receiver.\n');

