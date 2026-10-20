%% CA-CFAR detection, validation and threshold illustrations
% Refactored from the corresponding block of the original 1496-line script.
%% ====================================================================
%  PART D: CA-CFAR DETECTION (Nguard widened to fix the earlier
%  false-alarm bug -- see the detailed explanation in the previous script)
%  ====================================================================
Nguard = 10; Nref = 12; Pfa_design = 1e-4;
% FIX (2026-10-18): CA-CFAR scale factor for N reference cells is
%   alpha = N*(Pfa^(-1/N) - 1), with N = TOTAL reference cells = 2*Nref
% (leading + lagging). The previous line used Nref as the prefactor, which
% halves alpha and gave empirical Pfa ~6.4e-3 vs the 1e-4 design target.
NrefTotal = 2*Nref;
alpha_cfar = NrefTotal*(Pfa_design^(-1/NrefTotal)-1);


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

