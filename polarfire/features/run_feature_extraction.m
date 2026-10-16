%% Per-burst features, ridge plots and occupancy timeline
% Refactored from the corresponding block of the original 1496-line script.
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

