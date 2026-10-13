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