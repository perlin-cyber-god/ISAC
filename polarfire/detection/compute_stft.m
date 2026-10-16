%% STFT and PSD spectrogram
% Refactored from the corresponding block of the original 1496-line script.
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

