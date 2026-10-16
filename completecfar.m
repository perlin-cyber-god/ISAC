%% ========================================================================
%  FULL END-TO-END PIPELINE
%  raw IQ --STFT--> time-freq PSD --CA-CFAR--> detections --grouping-->
%  bursts --feature extraction--> {centerF,BW,dur,instBW,cyclic} -->
%  SHALLOW CLASSIFIER (trained separately on labeled synthetic data) -->
%  predicted signal TYPE for every burst actually found in the scene.
%
%  This is Phases 1-4 wired together into one signal chain, run on ONE
%  realistic scene. Run cell-by-cell (Ctrl+Enter); Part C (classifier
%  training data generation) is the slowest cell.
% =========================================================================

clear; clc; close all;
rng(4);

Fs = 1e6;
k_boltz=1.380649e-23; T0=290; NF_dB=6; F=10^(NF_dB/10);
sigma2 = k_boltz*T0*Fs*F*5e12;   % same physically-derived, rescaled noise level as earlier scripts

%% ====================================================================
%  PART A: SIGNAL GENERATORS (shared building blocks for both the TEST
%  SCENE and the CLASSIFIER TRAINING DATA -- same functions, so the
%  classifier is trained on the same kind of signals it will later see)
%  ====================================================================

function iq = make_wifi_like(Fs, dur, bw, snr_dB, sigma2)
    N = round(dur*Fs); nCarriers = 32;
    carrierFreqs = linspace(-bw/2, bw/2, nCarriers);
    t = (0:N-1).'/Fs; sigPow = sigma2*10^(snr_dB/10); ampPer = sqrt(sigPow/nCarriers);
    iq = zeros(N,1);
    for c = 1:nCarriers
        iq = iq + ampPer*exp(1j*(2*pi*carrierFreqs(c)*t + 2*pi*rand));
    end
end

function iq = make_hopping_tone(Fs, dur, hopFreq, snr_dB, sigma2)
    N = round(dur*Fs); t=(0:N-1).'/Fs; amp = sqrt(sigma2*10^(snr_dB/10));
    iq = amp*exp(1j*2*pi*hopFreq*t);
end

function iq = make_drone_ctrl_like(Fs, dur, carrierFreq, beaconRate, snr_dB, sigma2)
    N = round(dur*Fs); t=(0:N-1).'/Fs; amp = sqrt(sigma2*10^(snr_dB/10));
    keyPeriod = 1/beaconRate; dutyOn = 0.4;
    keying = mod(t, keyPeriod) < (dutyOn*keyPeriod);
    iq = amp*keying.*exp(1j*2*pi*carrierFreq*t);
end

function iq = make_chirp(Fs, dur, f_start, f_end, snr_dB, sigma2)
    N = round(dur*Fs); t=(0:N-1).'/Fs; amp = sqrt(sigma2*10^(snr_dB/10));
    kchirp = (f_end-f_start)/dur;
    iq = amp*exp(1j*2*pi*(f_start*t + 0.5*kchirp*t.^2));
end

%% ====================================================================
%  PART B: BUILD THE TEST SCENE -- what the pipeline will actually see
%  ====================================================================
%  Deliberately includes: 3 hops (class = Hopping-tone), 1 WiFi-like
%  burst (class = WiFi-like), 1 drone-ctrl-like burst (class =
%  Drone-ctrl-like), AND 1 CHIRP -- which the classifier was NEVER
%  trained on. The chirp is included on purpose: it's your out-of-
%  distribution sanity check, showing what a shallow classifier does
%  when it meets something genuinely unfamiliar (it will NOT say "I
%  don't know" -- it will confidently pick its nearest trained class,
%  which is exactly the honest limitation worth seeing directly).

Ttotal = 20e-3; N = round(Fs*Ttotal); t=(0:N-1).'/Fs;
iq = sqrt(sigma2/2)*(randn(N,1)+1j*randn(N,1));

trueScene = struct('name',{},'t0',{},'t1',{},'trueClass',{});

hopFreqs = [80e3, -150e3, 30e3]; hopDur=1e-3; hopGap=0.6e-3; tCursor=2e-3;
for h=1:numel(hopFreqs)
    i0=round(tCursor*Fs)+1; i1=i0+round(hopDur*Fs)-1;
    iq(i0:i1) = iq(i0:i1) + make_hopping_tone(Fs,hopDur,hopFreqs(h),11,sigma2);
    trueScene(end+1) = struct('name',sprintf('Hop%d(%.0fkHz)',h,hopFreqs(h)/1e3),'t0',t(i0),'t1',t(i1),'trueClass','Hopping-tone'); %#ok<SAGROW>
    tCursor = tCursor + hopDur + hopGap;
end

wifiStart=6.5e-3; wifiDur=0.8e-3; wifiBW=350e3;
i0w=round(wifiStart*Fs)+1; i1w=i0w+round(wifiDur*Fs)-1;
iq(i0w:i1w) = iq(i0w:i1w) + make_wifi_like(Fs,wifiDur,wifiBW,13,sigma2);
trueScene(end+1) = struct('name','WiFi-like burst','t0',t(i0w),'t1',t(i1w),'trueClass','WiFi-like');

chirpStart=9e-3; chirpDur=3e-3; f_start=-100e3; f_end=250e3;
i0c=round(chirpStart*Fs)+1; i1c=i0c+round(chirpDur*Fs)-1;
iq(i0c:i1c) = iq(i0c:i1c) + make_chirp(Fs,chirpDur,f_start,f_end,12,sigma2);
trueScene(end+1) = struct('name','CHIRP (unseen by classifier!)','t0',t(i0c),'t1',t(i1c),'trueClass','(none - OOD)');

droneStart=14e-3; droneDur=4e-3; droneCF=-50e3; droneBR=6e3;
i0d=round(droneStart*Fs)+1; i1d=i0d+round(droneDur*Fs)-1;
iq(i0d:i1d) = iq(i0d:i1d) + make_drone_ctrl_like(Fs,droneDur,droneCF,droneBR,13,sigma2);
trueScene(end+1) = struct('name','Drone-ctrl-like burst','t0',t(i0d),'t1',t(i1d),'trueClass','Drone-ctrl-like');

fprintf('=== Part B: scene built ===\n');
for s=1:numel(trueScene)
    fprintf('%-24s : %.2f - %.2f ms | true class: %s\n', trueScene(s).name, trueScene(s).t0*1e3, trueScene(s).t1*1e3, trueScene(s).trueClass);
end
fprintf('\n');

%% ---- B1: raw time-domain IQ, with every ground-truth span marked ----
%  Motive: this is what the receiver actually sees before ANY processing
%  -- pure time-domain amplitude. At this level none of the five signals
%  are visually distinguishable from noise or from each other. This plot
%  exists purely to make that fact visible, motivating everything that
%  follows (STFT, CFAR, features, classifier).
figure('Name','Part B1: raw time-domain IQ with ground truth spans marked');
subplot(2,1,1);
plot(t*1e3, real(iq), 'Color',[0.3 0.3 0.8]); hold on;
cols = lines(numel(trueScene));
for s=1:numel(trueScene)
    xline(trueScene(s).t0*1e3, '--', 'Color', cols(s,:));
    xline(trueScene(s).t1*1e3, '--', 'Color', cols(s,:));
end
xlabel('Time (ms)'); ylabel('I (real part)');
title('Real (I) component of the full 20 ms recording');
subtitle('Dashed colored lines = true start/end of each injected signal (see legend-by-color in Part B2)');
subplot(2,1,2);
plot(t*1e3, abs(iq), 'Color',[0.15 0.15 0.15]); hold on;
for s=1:numel(trueScene)
    xline(trueScene(s).t0*1e3, '--', 'Color', cols(s,:));
    xline(trueScene(s).t1*1e3, '--', 'Color', cols(s,:));
end
xlabel('Time (ms)'); ylabel('|IQ| envelope');
title('Envelope -- notice how little of this is visually obvious even knowing exactly where to look');

%% ---- B2: one clean example of each SIGNAL TYPE, isolated, no noise mixing ----
%  Motive: before hunting for these signals inside the noisy 20 ms scene,
%  see each one in isolation -- clean time domain AND frequency domain --
%  so you know exactly what shape you're later trying to detect/classify.
demo_wifi  = make_wifi_like(Fs, 1e-3, 350e3, 15, sigma2);
demo_hop   = make_hopping_tone(Fs, 1e-3, 80e3, 15, sigma2);
demo_drone = make_drone_ctrl_like(Fs, 3e-3, -50e3, 6e3, 15, sigma2);
demo_chirp = make_chirp(Fs, 2e-3, -100e3, 200e3, 15, sigma2);
demoSigs = {demo_wifi, demo_hop, demo_drone, demo_chirp};
demoNames = {'WiFi-like (multi-carrier, wideband)','Hopping-tone (single narrowband tone)', ...
             'Drone-ctrl-like (ON-OFF keyed carrier)','Chirp (linear frequency sweep -- classifier will NEVER see this class)'};
figure('Name','Part B2: one clean isolated example of every signal type used anywhere in this script');
for k=1:4
    subplot(4,2,2*k-1);
    plot((0:numel(demoSigs{k})-1)/Fs*1e6, real(demoSigs{k}));
    xlabel('Time (\mus)'); ylabel('I'); title([demoNames{k} ' -- time domain'],'FontSize',8);
    subplot(4,2,2*k);
    Xk = fftshift(fft(demoSigs{k}.*hann(numel(demoSigs{k}))));
    fax = (-numel(demoSigs{k})/2:numel(demoSigs{k})/2-1).'*(Fs/numel(demoSigs{k}));
    plot(fax/1e3, 10*log10(abs(Xk).^2+eps));
    xlabel('Frequency (kHz)'); ylabel('Power (dB)'); title([demoNames{k} ' -- spectrum'],'FontSize',8);
end
sgtitle('Reference gallery: what each signal TYPE looks like in isolation, clean SNR, before anything gets mixed into noise');

%% ====================================================================
%  PART C: STFT (time-frequency map) -- same as the earlier Phase-1/3 script
%  ====================================================================
segLen = 512; hop = segLen/4; win = hann(segLen); U = sum(win.^2);
nCols = floor((N-segLen)/hop)+1;
freqAxis = (-segLen/2:segLen/2-1).'*(Fs/segLen);
timeAxis = ((0:nCols-1)*hop + segLen/2)/Fs;
STFT_PSD = zeros(segLen, nCols);
for c = 1:nCols
    idx = (c-1)*hop + (1:segLen);
    STFT_PSD(:,c) = abs(fftshift(fft(iq(idx).*win))).^2 / (Fs*U);
end

figure('Name','Part C: STFT spectrogram with ground truth');
imagesc(timeAxis*1e3, freqAxis/1e3, 10*log10(STFT_PSD)); axis xy; hold on;
cb=colorbar; cb.Label.String='PSD (dB/Hz)';
cols = lines(numel(trueScene));
for s = 1:numel(trueScene)
    xline(trueScene(s).t0*1e3,'--','Color',cols(s,:)); xline(trueScene(s).t1*1e3,'--','Color',cols(s,:));
    text(trueScene(s).t0*1e3, 470-25*mod(s,4), trueScene(s).name, 'Color',cols(s,:), 'FontSize',7,'FontWeight','bold');
end
xlabel('Time (ms)'); ylabel('Frequency (kHz)');
title('Full scene spectrogram -- colored dashed lines + labels mark every true signal''s time span');
subtitle('Compare this labelled ground truth against the CFAR mask (next figure) and the final classifier output (Part I)');
clim([10*log10(sigma2/Fs)-5, 10*log10(sigma2/Fs)+35]); hold off;

%% ====================================================================
%  PART D: CA-CFAR DETECTION (Nguard widened to fix the earlier
%  false-alarm bug -- see the detailed explanation in the previous script)
%  ====================================================================
Nguard = 10; Nref = 12; Pfa_design = 1e-4;
alpha_cfar = Nref*(Pfa_design^(-1/(2*Nref))-1);

function [det,thr] = ca_cfar_1d(power, Nguard, Nref, alpha)
    Ncells = numel(power); det=false(Ncells,1); thr=nan(Ncells,1);
    win_ = Nguard+Nref;
    for i=1:Ncells
        loLead=max(i-win_,1); hiLead=i-Nguard-1;
        loLag=i+Nguard+1; hiLag=min(i+win_,Ncells);
        leadIdx=[]; lagIdx=[];
        if hiLead>=loLead, leadIdx=loLead:hiLead; end
        if hiLag>=loLag, lagIdx=loLag:hiLag; end
        if numel(leadIdx)<Nref || numel(lagIdx)<Nref, continue; end
        noiseEst = mean([power(leadIdx); power(lagIdx)]);
        thr(i)=alpha*noiseEst; det(i)=power(i)>thr(i);
    end
end

detMask = false(segLen, nCols);
for c = 1:nCols
    [d,~] = ca_cfar_1d(STFT_PSD(:,c), Nguard, Nref, alpha_cfar);
    detMask(:,c) = d;
end

noiseOnlyRows = freqAxis < -350e3;
noiseOnlyCols = timeAxis*1e3 > 0.3 & timeAxis*1e3 < 1.8;
empiricalPfa = mean(reshape(detMask(noiseOnlyRows,noiseOnlyCols),[],1));
fprintf('=== Part D: CFAR validation ===\n');
fprintf('Nguard=%d, Nref=%d, design Pfa=%.1e | empirical Pfa on known-noise patch = %.2e\n\n', ...
    Nguard, Nref, Pfa_design, empiricalPfa);

figure('Name','Part D: CA-CFAR detection mask');
imagesc(timeAxis*1e3, freqAxis/1e3, detMask); axis xy;
colormap(gca,[0 0 0;1 1 1]); xlabel('Time (ms)'); ylabel('Frequency (kHz)');
title(sprintf('CA-CFAR detections (white) -- empirical Pfa=%.2e vs design %.1e', empiricalPfa, Pfa_design));
subtitle('Compare white blobs here against the labelled ground truth in Part C -- every true signal should produce a blob, and empty space should stay black');

%% ---- D1: zoom on the validated pure-noise patch (proof, not assertion) ----
figure('Name','Part D1: CFAR false-alarm validation patch');
imagesc(timeAxis(noiseOnlyCols)*1e3, freqAxis(noiseOnlyRows)/1e3, detMask(noiseOnlyRows,noiseOnlyCols)); axis xy;
colormap(gca,[0 0 0;1 1 1]); xlabel('Time (ms)'); ylabel('Frequency (kHz)');
title(sprintf('Zoom on a KNOWN pure-noise region: empirical Pfa=%.2e (design target %.1e)', empiricalPfa, Pfa_design));
subtitle('No signal was ever injected here -- every white cell in this specific figure is a genuine false alarm, not a real detection');

%% ---- D2: CA-CFAR mechanics, drawn directly on one real detected slice ----
%  Motive: show HOW the threshold at one specific cell was actually
%  built -- which cells were averaged (reference), which were excluded
%  (guard), and the resulting threshold vs the tested cell's own power --
%  using REAL data from this exact scene, not an abstract example.
function plot_cfar_mechanics(power, freqAxis_Hz, cutIdx, Nguard, Nref, alpha, titleStr)
    Ncells = numel(power); win_ = Nguard+Nref;
    loLead=max(cutIdx-win_,1); hiLead=cutIdx-Nguard-1;
    loLag=cutIdx+Nguard+1; hiLag=min(cutIdx+win_,Ncells);
    leadIdx = max(loLead,1):min(hiLead,Ncells);
    lagIdx  = max(loLag,1):min(hiLag,Ncells);
    guardIdx = (cutIdx-Nguard):(cutIdx+Nguard);
    noiseEst = mean([power(leadIdx); power(lagIdx)]);
    thr = alpha*noiseEst;
    fkHz = freqAxis_Hz/1e3;
    plot(fkHz, 10*log10(power), 'Color',[0.6 0.6 0.6],'LineWidth',1); hold on;
    plot(fkHz(leadIdx), 10*log10(power(leadIdx)), 'b.', 'MarkerSize',10);
    plot(fkHz(lagIdx),  10*log10(power(lagIdx)),  'b.', 'MarkerSize',10);
    plot(fkHz(guardIdx),10*log10(power(guardIdx)),'y.', 'MarkerSize',10);
    plot(fkHz(cutIdx),  10*log10(power(cutIdx)),  'ko','MarkerFaceColor','k','MarkerSize',7);
    yline(10*log10(noiseEst), 'b--','local noise estimate');
    yline(10*log10(thr), 'r-', sprintf('threshold (%.1fx est.)',alpha),'LineWidth',1.5);
    verdict = 'not detected'; vColor=[0.3 0.3 0.3];
    if power(cutIdx) > thr, verdict='DETECTED'; vColor='g'; end
    text(fkHz(cutIdx), 10*log10(power(cutIdx))+4, verdict, 'Color',vColor,'FontWeight','bold','HorizontalAlignment','center');
    xlabel('Frequency (kHz)'); ylabel('Power (dB)'); title(titleStr,'FontSize',9);
    legend({'full spectrum this column','reference cells (\rightarrow noise est.)','','guard cells (excluded)','cell under test'}, ...
        'Location','northoutside','FontSize',7,'NumColumns',2); grid on; hold off;
end
[~,hopColEx] = min(abs(timeAxis - (trueScene(1).t0+trueScene(1).t1)/2));
[~,hopCUT]   = min(abs(freqAxis - hopFreqs(1)));
[~,wifiColEx] = min(abs(timeAxis - (wifiStart+wifiDur/2)));
[~,wifiCUT]   = min(abs(freqAxis - 0));
[~,noiseColEx] = min(abs(timeAxis - 1.0e-3));
[~,noiseCUT]   = min(abs(freqAxis - (-400e3)));
figure('Name','Part D2: CA-CFAR mechanics on real scene data');
subplot(3,1,1);
plot_cfar_mechanics(STFT_PSD(:,hopColEx), freqAxis, hopCUT, Nguard, Nref, alpha_cfar, ...
    sprintf('CUT on Hop 1 (true freq %.0f kHz) -- expect DETECTED', hopFreqs(1)/1e3));
subplot(3,1,2);
plot_cfar_mechanics(STFT_PSD(:,wifiColEx), freqAxis, wifiCUT, Nguard, Nref, alpha_cfar, ...
    'CUT on WiFi-like burst, center subcarrier -- expect DETECTED');
subplot(3,1,3);
plot_cfar_mechanics(STFT_PSD(:,noiseColEx), freqAxis, noiseCUT, Nguard, Nref, alpha_cfar, ...
    'CUT in pure noise, far from any signal -- expect NOT detected');
sgtitle('CA-CFAR''s local averaging mechanism, shown on three real cells from this exact scene');

%% ====================================================================
%  PART E: CONNECTED-REGION GROUPING -- detections into discrete bursts
%  ====================================================================
[nRows,nColsMask] = size(detMask);
labels = zeros(nRows,nColsMask); curLabel=0;
for r0=1:nRows
    for c0=1:nColsMask
        if detMask(r0,c0) && labels(r0,c0)==0
            curLabel=curLabel+1; stack=[r0 c0]; labels(r0,c0)=curLabel;
            while ~isempty(stack)
                rc=stack(end,:); stack(end,:)=[];
                neigh=[rc(1)-1 rc(2); rc(1)+1 rc(2); rc(1) rc(2)-1; rc(1) rc(2)+1];
                for nn=1:4
                    rr=neigh(nn,1); cc=neigh(nn,2);
                    if rr>=1&&rr<=nRows&&cc>=1&&cc<=nColsMask&&detMask(rr,cc)&&labels(rr,cc)==0
                        labels(rr,cc)=curLabel; stack=[stack;rr cc]; %#ok<AGROW>
                    end
                end
            end
        end
    end
end
minBurstCells = 6;
burstIDs = unique(labels(labels>0));
validBursts = burstIDs(histc(labels(labels>0), burstIDs) >= minBurstCells); %#ok<HISTC>
fprintf('=== Part E ===\nRaw regions: %d | kept as real bursts: %d\n\n', numel(burstIDs), numel(validBursts));

%% ---- E1: which connected regions survived the size filter ----
%  Motive: shows exactly what got kept as a "real burst" (green) vs
%  thrown out as an isolated false-alarm speck (red) -- the direct
%  visual outcome of the CFAR+grouping steps combined.
keptMask = ismember(labels, validBursts) & labels>0;
discardedMask = labels>0 & ~keptMask;
figure('Name','Part E1: kept bursts (green) vs discarded specks (red)');
overlay = zeros(nRows,nColsMask,3);
overlay(:,:,1) = discardedMask; overlay(:,:,2) = keptMask;
image(timeAxis*1e3, freqAxis/1e3, overlay); axis xy;
xlabel('Time (ms)'); ylabel('Frequency (kHz)');
title('Green = kept as a real burst | Red = discarded (< min cell count, isolated false alarm)');
subtitle(sprintf('Size filter: keep connected regions with >= %d cells', minBurstCells));

%% ====================================================================
%  PART F: PER-BURST FEATURE EXTRACTION (Phase 3, run on each detected burst)
%  ====================================================================
%  Motive: for each detected burst, go back to the RAW IQ samples under
%  that burst's time span and compute the same 5-number feature vector
%  {centerFreq_kHz, BW_kHz, duration_ms, instBW_kHz, cyclicStrength} the
%  classifier will have been trained on. Using raw IQ (not just the
%  already-thresholded STFT cells) gives a cleaner cyclic-autocorrelation
%  estimate, since that computation wants the full waveform, not just
%  the cells that happened to cross the CFAR threshold.

segLenF = 256; winF = hann(segLenF); UF = sum(winF.^2);

function feat = extract_features_from_burst(iqSeg, Fs, segLen, win, U)
    Nb = numel(iqSeg);
    if Nb < segLen, iqSeg = [iqSeg; zeros(segLen-Nb,1)]; Nb = segLen; end
    hopF = max(round(segLen/4),1);
    nColsF = max(floor((Nb-segLen)/hopF)+1, 1);
    freqAxisF = (-segLen/2:segLen/2-1).'*(Fs/segLen);
    ridge = nan(nColsF,1);
    for c = 1:nColsF
        idx = (c-1)*hopF + (1:segLen);
        if idx(end) > Nb, idx = Nb-segLen+1:Nb; end
        X = fftshift(fft(iqSeg(idx).*win));
        [~,pkIdx] = max(abs(X).^2);
        ridge(c) = freqAxisF(pkIdx);
    end
    centerFreq = mean(ridge);
    BW = (max(ridge)-min(ridge)) + Fs/segLen;
    duration = numel(iqSeg)/Fs;
    instBW = std(ridge)*2;
    alphaCandidates = linspace(1e3, 20e3, 60);
    pow_n = abs(iqSeg).^2; nvec=(0:numel(iqSeg)-1).';
    Rmag = zeros(size(alphaCandidates));
    for ai=1:numel(alphaCandidates)
        Rmag(ai) = abs(sum(pow_n.*exp(-1j*2*pi*alphaCandidates(ai)*nvec/Fs)))/numel(iqSeg);
    end
    cyclicStrength = max(Rmag)/mean(pow_n);
    feat = [centerFreq/1e3, BW/1e3, duration*1e3, instBW/1e3, cyclicStrength];
end

detectedBursts = struct('feat',{}, 'timeSpan_ms',{}, 'trueClass',{}, 'ridge_kHz',{}, 'ridgeTime_ms',{});
onTimeMask = false(1,nColsMask);
for bi = 1:numel(validBursts)
    mask_b = labels==validBursts(bi);
    [rIdxB,cIdx] = find(mask_b);
    onTimeMask(unique(cIdx)) = true;
    tSpan = [min(timeAxis(cIdx)) max(timeAxis(cIdx))] + [-segLen/2 segLen/2]/Fs;
    i0b = max(1,round(tSpan(1)*Fs)); i1b = min(N,round(tSpan(2)*Fs));
    iqSeg = iq(i0b:i1b);
    f = extract_features_from_burst(iqSeg, Fs, segLenF, winF, UF);

    % ridge for THIS burst directly from its own STFT detected cells (for plotting)
    colsInBurst = unique(cIdx);
    ridge_kHz = nan(numel(colsInBurst),1);
    for ci=1:numel(colsInBurst)
        rowsHere = rIdxB(cIdx==colsInBurst(ci));
        [~,pk] = max(STFT_PSD(rowsHere, colsInBurst(ci)));
        ridge_kHz(ci) = freqAxis(rowsHere(pk))/1e3;
    end

    matchedClass = '(no ground-truth overlap)';
    for s = 1:numel(trueScene)
        if tSpan(1) < trueScene(s).t1 && tSpan(2) > trueScene(s).t0
            matchedClass = trueScene(s).trueClass; break;
        end
    end
    detectedBursts(end+1) = struct('feat',f,'timeSpan_ms',tSpan*1e3,'trueClass',matchedClass, ...
        'ridge_kHz',ridge_kHz,'ridgeTime_ms',timeAxis(colsInBurst)*1e3); %#ok<SAGROW>
end
fprintf('=== Part F: extracted features for %d detected bursts ===\n', numel(detectedBursts));
for bi=1:numel(detectedBursts)
    f = detectedBursts(bi).feat;
    fprintf('Burst %2d [%.2f-%.2f ms] true=%-20s | centerF=%7.1fkHz BW=%6.1fkHz dur=%5.2fms instBW=%5.1fkHz cyc=%.3f\n', ...
        bi, detectedBursts(bi).timeSpan_ms(1), detectedBursts(bi).timeSpan_ms(2), detectedBursts(bi).trueClass, f(1),f(2),f(3),f(4),f(5));
end
fprintf('\n');

%% ---- F1: per-burst instantaneous-frequency ridge, one subplot each ----
%  Motive: see each detected burst's own frequency-vs-time trace --
%  flat = tone/hop, sloped = chirp, choppy/broken = keyed carrier,
%  wide/scattered = wideband multi-carrier burst.
nB = numel(detectedBursts); nRC = ceil(sqrt(max(nB,1)));
figure('Name','Part F1: per-burst instantaneous-frequency ridges');
for bi = 1:nB
    subplot(nRC,nRC,bi);
    plot(detectedBursts(bi).ridgeTime_ms, detectedBursts(bi).ridge_kHz, 'o-','MarkerSize',3,'LineWidth',1);
    xlabel('Time (ms)'); ylabel('Freq (kHz)');
    title(sprintf('Burst %d (true: %s)', bi, detectedBursts(bi).trueClass), 'FontSize',7,'Interpreter','none');
    grid on;
end
sgtitle('Instantaneous-frequency ridge per detected burst -- flat=tone, sloped=chirp, broken=keyed carrier');

%% ---- F2: duty cycle / channel-occupancy timeline ----
dutyCycle = mean(onTimeMask);
figure('Name','Part F2: channel occupancy (duty cycle) timeline');
area(timeAxis*1e3, double(onTimeMask), 'FaceColor',[0.2 0.6 0.9],'EdgeColor','none');
ylim([0 1.2]); xlabel('Time (ms)'); ylabel('Burst active (1) / inactive (0)');
title(sprintf('Channel occupancy over the recording -- overall duty cycle = %.1f%%', dutyCycle*100));
subtitle('Each blue block = at least one detected burst present in that STFT time column');
grid on;
fprintf('Overall channel duty cycle: %.1f%% of the %.0f ms recording\n\n', dutyCycle*100, Ttotal*1e3);

%% ====================================================================
%  PART G: TRAIN THE CLASSIFIER SEPARATELY on labeled synthetic data
%  ====================================================================
%  Motive: exactly Phase 4's training step -- a classifier must be
%  trained on DIFFERENT instances than it is evaluated on. So we
%  generate a fresh, randomized, labeled dataset here (never touching
%  the scene above) and train on that alone.

nPerClass = 100;
classNames = {'WiFi-like','Hopping-tone','Drone-ctrl-like'};
Xtr = zeros(nPerClass*3,5); Ytr = cell(nPerClass*3,1); r=1;
fprintf('=== Part G: generating training data (%d/class) ===\n', nPerClass);
for k=1:3
    for n=1:nPerClass
        snr = 6+10*rand;
        switch k
            case 1, s = make_wifi_like(Fs,(0.5+rand)*1e-3,(200+300*rand)*1e3,snr,sigma2);
            case 2, s = make_hopping_tone(Fs,(0.5+rand)*1e-3,(rand-0.5)*400e3,snr,sigma2);
            case 3, s = make_drone_ctrl_like(Fs,(2+2*rand)*1e-3,(rand-0.5)*300e3,(3+4*rand)*1e3,snr,sigma2);
        end
        Xtr(r,:) = extract_features_from_burst(s, Fs, segLenF, winF, UF);
        Ytr{r} = classNames{k}; r=r+1;
    end
end
Ytr = categorical(Ytr);

cv = cvpartition(Ytr,'HoldOut',0.3);
treeModel = fitctree(Xtr(training(cv),:), Ytr(training(cv)), 'PredictorNames', ...
    {'centerFreq_kHz','BW_kHz','duration_ms','instBW_kHz','cyclicStrength'});
YpredHoldout = predict(treeModel, Xtr(test(cv),:));
accHoldout = mean(YpredHoldout==Ytr(test(cv)));
fprintf('Classifier trained. Held-out validation accuracy on FRESH synthetic data: %.1f%%\n\n', accHoldout*100);

figure('Name','Part G: classifier validation (on synthetic held-out data, NOT the scene)');
confusionchart(Ytr(test(cv)), YpredHoldout);
title(sprintf('Training-side validation accuracy: %.1f%% (this is NOT tested on the real scene yet)', accHoldout*100));

%% ---- G1: feature space -- training data (colored) vs real detected bursts (black) ----
%  Motive: THE most useful diagnostic for a feature-driven classifier --
%  see where the training clusters sit, and where each real detected
%  burst from the actual scene lands relative to them. A burst landing
%  cleanly inside a cluster = confident, sensible classification. A
%  burst landing in the gaps between clusters (like the chirp should)
%  = a genuine "this doesn't clearly belong anywhere" case.
figure('Name','Part G1: feature space -- training clusters vs real detected bursts');
colorsC = lines(3);
subplot(1,2,1); hold on;
for k=1:3
    idxK = Ytr==classNames{k};
    scatter(Xtr(idxK,2), Xtr(idxK,4), 18, colorsC(k,:), 'filled', 'MarkerFaceAlpha',0.4);
end
for bi=1:numel(detectedBursts)
    f = detectedBursts(bi).feat;
    scatter(f(2), f(4), 70, 'k', 'p','filled');
    text(f(2), f(4), sprintf('  B%d',bi), 'FontSize',8);
end
xlabel('Bandwidth (kHz)'); ylabel('Instantaneous BW (kHz)');
legend([classNames, {'real detected bursts'}], 'Location','best');
title('BW vs instBW: training clusters (colored) + real bursts (black stars)'); grid on;
subplot(1,2,2); hold on;
for k=1:3
    idxK = Ytr==classNames{k};
    scatter(Xtr(idxK,3), Xtr(idxK,5), 18, colorsC(k,:), 'filled', 'MarkerFaceAlpha',0.4);
end
for bi=1:numel(detectedBursts)
    f = detectedBursts(bi).feat;
    scatter(f(3), f(5), 70, 'k', 'p','filled');
    text(f(3), f(5), sprintf('  B%d',bi), 'FontSize',8);
end
xlabel('Duration (ms)'); ylabel('Cyclic strength (a.u.)');
legend([classNames, {'real detected bursts'}], 'Location','best');
title('Duration vs cyclic strength: training clusters (colored) + real bursts (black stars)'); grid on;
sgtitle('Where each REAL detected burst lands relative to the trained class clusters -- check if the chirp (an unseen class) sits OUTSIDE every cluster');

%% ---- G2: the tree itself + which features it actually relies on ----
figure('Name','Part G2: the trained decision tree');
view(treeModel, 'Mode','graph');
imp = predictorImportance(treeModel);
figure('Name','Part G3: feature importance');
bar(categorical({'centerFreq','BW','duration','instBW','cyclicStrength'}), imp);
ylabel('Importance (estimate)'); title('Which features actually drive the classifier''s decisions'); grid on;
fprintf('=== Part G: feature importance ===\n');
featNamesImp = {'centerFreq_kHz','BW_kHz','duration_ms','instBW_kHz','cyclicStrength'};
for i=1:5, fprintf('%-16s : %.4f\n', featNamesImp{i}, imp(i)); end
fprintf('\n');

%% ====================================================================
%  PART H: APPLY THE TRAINED CLASSIFIER TO THE REAL DETECTED BURSTS
%  ====================================================================
%  Motive: the actual point of the whole pipeline -- take the features
%  extracted in Part F from REAL CFAR-detected bursts in the scene
%  (never used for training) and classify each one.

fprintf('=== Part H: FINAL PIPELINE OUTPUT ===\n');
fprintf('%-6s %-22s %-18s %-18s %-10s\n','Burst','Time span (ms)','True class','PREDICTED class','Match?');
predClasses = strings(numel(detectedBursts),1);
for bi = 1:numel(detectedBursts)
    pred = predict(treeModel, detectedBursts(bi).feat);
    predClasses(bi) = string(pred);
    isMatch = strcmp(string(detectedBursts(bi).trueClass), string(pred));
    matchStr = '--';
    if ~strcmp(detectedBursts(bi).trueClass, '(no ground-truth overlap)')
        if strcmp(detectedBursts(bi).trueClass, '(none - OOD)')
            matchStr = 'N/A (unseen class)';
        elseif isMatch
            matchStr = 'correct';
        else
            matchStr = 'WRONG';
        end
    end
    fprintf('%-6d %-22s %-18s %-18s %-10s\n', bi, sprintf('%.2f-%.2f',detectedBursts(bi).timeSpan_ms(1),detectedBursts(bi).timeSpan_ms(2)), ...
        detectedBursts(bi).trueClass, char(pred), matchStr);
end

fprintf('\nNote the CHIRP burst: it has NO true class in the classifier''s vocabulary\n');
fprintf('(it was never a training class), yet the tree WILL output one of the three\n');
fprintf('trained labels anyway -- a decision tree (like most classifiers) always picks\n');
fprintf('its closest trained class, it does not know how to say "unfamiliar signal".\n');
fprintf('This is a genuine, honest limitation worth stating explicitly in any writeup:\n');
fprintf('a production system would need a separate novelty/outlier detector layered on\n');
fprintf('top (e.g. flag predictions where the burst sits far from every training\n');
fprintf('cluster in feature space) if truly unknown waveforms are expected in the field.\n\n');

%% ====================================================================
%  PART I: FINAL ANNOTATED SPECTROGRAM -- the complete pipeline result
%  ====================================================================
figure('Name','Part I: FINAL PIPELINE RESULT -- detected & classified bursts');
imagesc(timeAxis*1e3, freqAxis/1e3, 10*log10(STFT_PSD)); axis xy; hold on;
cb=colorbar; cb.Label.String='PSD (dB/Hz)';
cmap = containers.Map({'WiFi-like','Hopping-tone','Drone-ctrl-like'}, {[1 1 1],[0 1 0],[1 0.6 0]});
for bi = 1:numel(detectedBursts)
    ts = detectedBursts(bi).timeSpan_ms;
    predC = char(predClasses(bi));
    col = [1 0 1]; if isKey(cmap,predC), col = cmap(predC); end
    xline(ts(1),'--','Color',col); xline(ts(2),'--','Color',col);
    text(mean(ts), 480, sprintf('B%d:%s',bi,predC), 'Color',col,'FontSize',8,'Rotation',90,'VerticalAlignment','top');
end
xlabel('Time (ms)'); ylabel('Frequency (kHz)');
title('Full pipeline result: every CFAR-detected burst, labeled with its PREDICTED class');
subtitle('Color = predicted class (white=WiFi-like, green=Hopping-tone, orange=Drone-ctrl-like) -- check against Part H table for correctness, esp. the chirp');
clim([10*log10(sigma2/Fs)-5, 10*log10(sigma2/Fs)+35]); hold off;

%% ---- I1: one final summary chart, all detected bursts' features side by side ----
figure('Name','Part I1: summary of every detected burst''s features');
labelsX = categorical(arrayfun(@(b) sprintf('B%d',b), 1:numel(detectedBursts), 'UniformOutput',false));
subplot(2,2,1); bar(labelsX, arrayfun(@(b) b.feat(2), detectedBursts)); ylabel('Bandwidth (kHz)'); title('Bandwidth per burst'); grid on;
subplot(2,2,2); bar(labelsX, arrayfun(@(b) b.feat(4), detectedBursts)); ylabel('Inst. BW (kHz)'); title('Instantaneous bandwidth per burst'); grid on;
subplot(2,2,3); bar(labelsX, arrayfun(@(b) b.feat(3), detectedBursts)); ylabel('Duration (ms)'); title('Duration per burst'); grid on;
subplot(2,2,4); bar(labelsX, arrayfun(@(b) b.feat(5), detectedBursts)); ylabel('Cyclic strength (a.u.)'); title('Cyclic strength per burst'); grid on;
sgtitle(sprintf('All %d detected bursts, every feature at a glance | overall duty cycle = %.1f%%', numel(detectedBursts), dutyCycle*100));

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

function [tunedCh, isDead] = rx_schedule_roundrobin(tQuery, rxDwell, retuneDead, nCh, phaseOffset)
    slotTime = rxDwell+retuneDead;
    tLocal = mod(tQuery - phaseOffset, slotTime*nCh);
    slotIdx = floor(tLocal/slotTime);
    withinSlot = mod(tLocal, slotTime);
    tunedCh = mod(slotIdx, nCh)+1;
    isDead = withinSlot > rxDwell;
end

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

%% ========================================================================
%  LOCAL FUNCTIONS FOR PHASE 6
%  ========================================================================

function Tmat = build_structured_transition_matrix_v2(nCh)
    Tmat=zeros(nCh,nCh);
    for i=1:nCh
        others=setdiff(1:nCh,i);
        p=others(randperm(numel(others),2));
        primary=p(1); secondary=p(2);
        rest=setdiff(others,p);
        Tmat(i,primary)=0.60;
        Tmat(i,secondary)=0.30;
        Tmat(i,rest)=0.10/numel(rest);
    end
end

function seq=simulate_markov_chain_v2(Tmat,nHops,startCh)
    nCh=size(Tmat,1);
    seq=zeros(nHops,1);
    seq(1)=startCh;
    for k=2:nHops
        seq(k)=sample_discrete_v2(1:nCh,Tmat(seq(k-1),:));
    end
end

function v=sample_discrete_v2(vals,p)
    p=max(p,0); p=p/sum(p);
    c=cumsum(p);
    r=rand;
    idx=find(r<=c,1,'first');
    if isempty(idx), idx=numel(vals); end
    v=vals(idx);
end

function ch=true_channel_at_v2(t,hopSeq,hopDwell)
    idx=floor(t/hopDwell)+1;
    idx=min(max(idx,1),numel(hopSeq));
    ch=hopSeq(idx);
end

function st=scheduler_init_v2(kind,nCh,pDet,pFA)
    st.kind=kind;
    st.nCh=nCh;
    st.rrIndex=0;

    % Observation history only.
    st.lastSensedTime=-inf(1,nCh);
    st.lastDetectedTime=-inf(1,nCh);

    % FIX#2: cooldown is now tracked uniformly for every scheduler kind.
    % Previously only 'reactive' ever wrote cooldownCh/cooldownUntil
    % (inside the old scheduler_update_v2), which left the predictive
    % branch's own cooldown check in scheduler_choose_v2 permanently
    % unreachable -- it looked like a working anti-repeat mechanism but
    % never actually fired. Harmless for roundrobin/random (they never
    % read it), but now consistent and actually functional everywhere
    % that checks it.
    st.cooldownCh=0;
    st.cooldownUntil=-inf;
    st.cooldownDuration=1.5e-3;

    % Predictive state.
    st.transitionCounts=0.25*ones(nCh,nCh);
    st.transitionProb=normalize_rows_v2(st.transitionCounts);

    % FIX#3/4: belief is now a continuously-maintained Bayes filter
    % (predict every action via scheduler_choose_v2, update every action
    % -- hit or miss -- via scheduler_update_v2), anchored by beliefTime,
    % not just a value that only changes at detection events.
    st.belief=ones(1,nCh)/nCh;
    st.beliefTime=0;

    st.lastDetCh=NaN;
    st.lastDetTime=-inf;

    % Sensor model parameters the belief filter needs. Passed in
    % explicitly (rather than hardcoded) so a future experiment can give
    % the scheduler a MISMATCHED Pd/Pfa vs the simulation's true values,
    % to study robustness to sensor-model error -- out of scope for this
    % pass, but the plumbing is now in place for it.
    st.pDet=pDet;
    st.pFA=pFA;

    % The receiver does NOT know the true 1 ms dwell.
    % Start with a deliberately imperfect generic prior and learn from data.
    st.dwellEstimate=0.75e-3;
    st.dwellMin=0.40e-3;
    st.dwellMax=2.00e-3;
    st.dwellEvidence=[];

    st.predictionCount=0;
    st.predictionCorrect=0;
    st.lastPrediction=NaN;
    st.lastPredictionTime=-inf;
end

function predBelief=propagate_belief_v2(belief,transitionProb,dt,dwellEstimate)
    % PREDICT step of the Bayes filter. nSteps is now usually 0 or 1,
    % because this runs every ~0.33ms sensing action instead of only
    % between detections (which could be many ms apart in the old code)
    % -- this is what keeps round(dt/dwellEstimate)'s rounding risk low
    % in practice, without needing a phase-aware model (per the project
    % spec's instruction not to add complexity without justifying it).
    nSteps=max(0,round(dt/dwellEstimate));
    predBelief=belief;
    for kk=1:nSteps
        predBelief=predBelief*transitionProb;
    end
    % Defensive renormalization against floating-point drift after
    % repeated multiplication by a row-stochastic matrix; not required
    % by the math (which preserves sum=1 exactly in exact arithmetic),
    % purely numerical hygiene per the project's own validation spec.
    s=sum(predBelief);
    if s>0, predBelief=predBelief/s; end
end

function [ch,isPred,st]=scheduler_choose_v2(st,tNow,retuneTime,rxDwell)
    nCh=st.nCh;
    nextSenseTime=tNow+retuneTime+rxDwell/2;

    switch st.kind
        case 'roundrobin'
            st.rrIndex=mod(st.rrIndex,nCh)+1;
            ch=st.rrIndex;
            isPred=false;

        case 'random'
            ch=randi(nCh);
            isPred=false;

        case 'reactive'
            age=tNow-st.lastDetectedTime;
            age(~isfinite(age))=0;
            recency=exp(-max(age,0)/3e-3);

            senseAge=tNow-st.lastSensedTime;
            senseAge(~isfinite(senseAge))=20e-3;
            exploration=min(max(senseAge,0),20e-3)/20e-3;

            score=recency+0.35*exploration;
            if st.cooldownCh>0 && tNow<st.cooldownUntil
                score(st.cooldownCh)=-inf;
            end

            if rand<0.10
                ch=randi(nCh);
            else
                [~,ch]=max(score);
            end
            isPred=false;

        case 'predictive'
            % ------------------------------------------------------------
            % TIME-AWARE PREDICTION -- now a proper PREDICT step of a
            % Bayes filter (FIX#3/4), not a one-off propagation anchored
            % to the last detection.
            % ------------------------------------------------------------
            dt=max(0,nextSenseTime-st.beliefTime);
            predBelief=propagate_belief_v2(st.belief,st.transitionProb,dt,st.dwellEstimate);
            st.belief=predBelief;
            st.beliefTime=nextSenseTime;

            % Mild exploration prevents permanent lock-in to one learned
            % transition, especially while the model is still immature.
            explorationWeight=0.08;
            uniformBelief=ones(1,nCh)/nCh;
            decisionBelief=(1-explorationWeight)*predBelief + ...
                           explorationWeight*uniformBelief;

            % If the predicted channel is still inside a short cooldown,
            % choose the next-best channel rather than immediately
            % hammering the same channel. This check is now actually
            % reachable (FIX#2 -- cooldown is set for every scheduler
            % kind in scheduler_update_v2, not only 'reactive').
            [~,order]=sort(decisionBelief,'descend');
            ch=order(1);
            if st.cooldownCh>0 && tNow<st.cooldownUntil && ch==st.cooldownCh
                nextIdx=find(order~=st.cooldownCh,1,'first');
                if ~isempty(nextIdx), ch=order(nextIdx); end
            end

            isPred=true;
            st.predictionCount=st.predictionCount+1;
            st.lastPrediction=ch;
            st.lastPredictionTime=nextSenseTime;
    end
end

function st=scheduler_update_v2(st,ch,tSense,trueDetection)
    st.lastSensedTime(ch)=tSense;

    % ------------------------------------------------------------------
    % FIX#3/4: UPDATE step of the Bayes filter. Runs for the predictive
    % scheduler on EVERY action -- detection or not -- using an explicit
    % Pd/Pfa observation-likelihood model. This replaces the old logic,
    % which did nothing at all on a miss and hard-collapsed belief to a
    % one-hot vector on a hit (vulnerable to false alarms teleporting
    % full confidence onto the wrong channel).
    % ------------------------------------------------------------------
    if strcmp(st.kind,'predictive')
        nCh=st.nCh;
        % Belief should already be predicted to tSense by
        % scheduler_choose_v2 (beliefTime==nextSenseTime==tSense in the
        % normal call sequence). Guard in case of an unusual call order.
        if st.beliefTime~=tSense
            dt=max(0,tSense-st.beliefTime);
            st.belief=propagate_belief_v2(st.belief,st.transitionProb,dt,st.dwellEstimate);
            st.beliefTime=tSense;
        end

        L=st.pFA*ones(1,nCh);
        if trueDetection
            L(ch)=st.pDet;
        else
            L=1-L;             % 1-Pfa everywhere...
            L(ch)=1-st.pDet;   % ...except 1-Pd on the inspected channel
        end
        post=st.belief.*L;
        s=sum(post);
        if s>0
            st.belief=post/s;
        end
        % If s==0 (degenerate, shouldn't occur with Pd,Pfa strictly
        % inside (0,1)), leave belief as-is rather than divide by zero.
    end

    if ~trueDetection
        return;  % no further transition/dwell learning from a non-detection
    end

    st.lastDetectedTime(ch)=tSense;

    % FIX#2: cooldown now set uniformly for every scheduler kind that
    % reads it (reactive and predictive both check cooldownCh in
    % scheduler_choose_v2; roundrobin/random never read it, so setting
    % it here for them is harmless).
    st.cooldownCh=ch;
    st.cooldownUntil=tSense+st.cooldownDuration;

    if ~isnan(st.lastDetCh)
        dt=tSense-st.lastDetTime;
        if dt>0
            q=max(1,round(dt/st.dwellEstimate));
            candidate=dt/q;
            residual=abs(dt-q*st.dwellEstimate);
            dwellConsistent = candidate>=st.dwellMin && candidate<=st.dwellMax && residual<0.35*st.dwellEstimate;

            if dwellConsistent
                st.dwellEvidence(end+1)=candidate;
                if numel(st.dwellEvidence)>30
                    st.dwellEvidence=st.dwellEvidence(end-29:end);
                end
                med=median(st.dwellEvidence);
                st.dwellEstimate=0.85*st.dwellEstimate+0.15*med;
                st.dwellEstimate=min(max(st.dwellEstimate,st.dwellMin),st.dwellMax);
            end

            % --------------------------------------------------------
            % FIX#1: only attribute this pair of detections to a
            % single-hop transition when there is reasonable confidence
            % that EXACTLY ONE hop occurred between them (q==1 AND the
            % dwell-consistency check passed). The old code updated
            % transitionCounts(lastDetCh,ch) unconditionally on every
            % pair of consecutive detections, regardless of q -- so a
            % pair separated by several missed hops (q>1, common given
            % realistic Pd and sensing budget) was silently logged as a
            % direct single-hop transition, contaminating the learned
            % Markov model. If q>1, we skip learning rather than guess.
            % --------------------------------------------------------
            if q==1 && dwellConsistent
                st.transitionCounts(st.lastDetCh,ch)=st.transitionCounts(st.lastDetCh,ch)+1;
                st.transitionProb=normalize_rows_v2(st.transitionCounts);
            end
        end
    end

    st.lastDetCh=ch;
    st.lastDetTime=tSense;
end

function log=simulate_scheduler_v2(hopSeq,hopDwell,schedKind,retuneTime,rxDwell,pDet,pFA,nCh)
    Ttotal=numel(hopSeq)*hopDwell;
    st=scheduler_init_v2(schedKind,nCh,pDet,pFA);
    cursor=0;
    k=0;

    log=struct('t',{},'ch',{},'detected',{},'isFalseAlarm',{}, ...
        'trueCh',{},'isPred',{},'predictedCh',{},'dwellEstimate',{}, ...
        'belief',{});

    while cursor<Ttotal
        [ch,isPred,st]=scheduler_choose_v2(st,cursor,retuneTime,rxDwell);
        tSense=cursor+retuneTime+rxDwell/2;
        trueCh=true_channel_at_v2(tSense,hopSeq,hopDwell);

        hit=(ch==trueCh) && (rand<pDet);
        fa=(~hit) && (rand<pFA);
        detected=hit || fa;

        k=k+1;
        log(k).t=tSense;
        log(k).ch=ch;
        log(k).detected=detected;
        log(k).isFalseAlarm=fa;
        log(k).trueCh=trueCh;
        log(k).isPred=isPred;
        log(k).predictedCh=ch;
        log(k).dwellEstimate=st.dwellEstimate;
        log(k).belief=st.belief;

        % The scheduler receives only its actual observation. trueCh is
        % retained in the simulation log strictly for offline evaluation.
        st=scheduler_update_v2(st,ch,tSense,detected && ~fa);

        cursor=cursor+retuneTime+rxDwell;
    end

    for ii=1:numel(log)
        log(ii).finalTransition=st.transitionProb;
        log(ii).finalDwellEstimate=st.dwellEstimate;
    end
end

function P=normalize_rows_v2(C)
    P=C./sum(C,2);
end

function m=compute_metrics_v2(log,hopSeq,hopDwell,nCh,retuneTime,rxDwell)
    % NOTE: signature now takes retuneTime,rxDwell explicitly (the old
    % version's trailing 'trueDwell' argument was never actually used in
    % the function body -- replaced here with the two parameters FIX#7's
    % new time-based metrics genuinely need).

    nHops=numel(hopSeq);
    nActions=numel(log);

    tAll=[log.t].';
    chAll=[log.ch].';
    trueChAll=[log.trueCh].';

    detectedAll=[log.detected].';
    falseAlarmAll=[log.isFalseAlarm].';
    predAll=[log.isPred].';

    trueDet = detectedAll & ~falseAlarmAll & (chAll==trueChAll);
    falseDet = falseAlarmAll;

    % ---------------------------------------------------------------
    % Hop coverage
    % ---------------------------------------------------------------
    hopCovered=false(nHops,1);
    for i=1:nActions
        if trueDet(i)
            idx=floor(tAll(i)/hopDwell)+1;
            idx=min(max(idx,1),nHops);
            hopCovered(idx)=true;
        end
    end
    m.continuity=mean(hopCovered);
    m.missedHops=sum(~hopCovered);

    % ---------------------------------------------------------------
    % Detection / sensing metrics
    % ---------------------------------------------------------------
    m.falseDetections=sum(falseDet);
    m.sensingEfficiency=sum(trueDet)/max(nActions,1);
    m.nActions=nActions;

    % FIX#7: false-alarm RATE (the old code only reported a raw count).
    m.falseAlarmRatePerAction = m.falseDetections/max(nActions,1);

    % ---------------------------------------------------------------
    % Retunes
    % ---------------------------------------------------------------
    if nActions>1
        m.nRetunes=sum(diff(chAll)~=0);
    else
        m.nRetunes=0;
    end

    % FIX#7: time-based retuning overhead and useful-sensing-fraction,
    % distinct from the action-count-based sensingEfficiency above (the
    % project spec explicitly wants both as separate metrics with
    % explicit denominators).
    totalElapsed = nActions*(retuneTime+rxDwell);
    m.retuningOverhead = (nActions*retuneTime)/max(totalElapsed,eps);
    m.usefulSensingFraction = (sum(trueDet)*rxDwell)/max(totalElapsed,eps);

    % ---------------------------------------------------------------
    % Channel coverage
    % ---------------------------------------------------------------
    if nActions>0
        m.channelCoverage=numel(unique(chAll))/nCh;
    else
        m.channelCoverage=0;
    end

    % ===============================================================
    % TRUE REACQUISITION TIME
    % ===============================================================
    reacq=NaN(nHops,1);
    for h=1:nHops
        hopStart=(h-1)*hopDwell;
        hopEnd=h*hopDwell;
        idx=find(trueDet & tAll>=hopStart & tAll<hopEnd, 1, 'first');
        if ~isempty(idx)
            reacq(h)=tAll(idx)-hopStart;
        end
    end
    if any(~isnan(reacq))
        m.avgReacqTime=mean(reacq,'omitnan');
    else
        m.avgReacqTime=NaN;
    end
    m.reacqPerHop=reacq;

    % ===============================================================
    % CHANNEL REVISIT INTERVAL -- mean AND max (FIX#7 adds max)
    % ===============================================================
    revisit=[];
    for ch=1:nCh
        channelMask=(chAll==ch);
        channelTimes=tAll(channelMask);
        if numel(channelTimes)>1
            revisit=[revisit; diff(channelTimes)]; %#ok<AGROW>
        end
    end
    if isempty(revisit)
        m.revisitInterval=NaN;
        m.maxRevisitInterval=NaN;
    else
        m.revisitInterval=mean(revisit);
        m.maxRevisitInterval=max(revisit);
    end

    % ===============================================================
    % FIX#6: prediction metrics split into two distinct questions --
    % (a) did the scheduler SELECT the channel the emitter was truly on
    %     at sensing time ("predictionAccuracy", selection-only), vs
    % (b) given that correct selection, did sensing actually SUCCEED
    %     there ("predictionToDetectionRate", which also depends on Pd
    %     and is NOT automatically 100% even for a perfect prediction).
    % The old code only computed (a) and called it "predictionAccuracy"
    % without ever separating out (b), which the project spec flagged
    % explicitly as a metric-definition problem.
    % ===============================================================
    if any(predAll)
        predCh=chAll(predAll);
        predTrue=trueChAll(predAll);
        predDetected=trueDet(predAll);

        correctSelection = (predCh==predTrue);
        m.predictionAccuracy = mean(correctSelection);
        m.predictionFraction = mean(predAll);

        if any(correctSelection)
            m.predictionToDetectionRate = mean(predDetected(correctSelection));
        else
            m.predictionToDetectionRate = NaN;
        end
    else
        m.predictionAccuracy=NaN;
        m.predictionFraction=0;
        m.predictionToDetectionRate=NaN;
    end

    if nActions > 0
        m.finalDwellEstimate = log(end).finalDwellEstimate;
    else
        m.finalDwellEstimate = NaN;
    end
end