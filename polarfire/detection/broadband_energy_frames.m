function [score, bandRows] = broadband_energy_frames(P, bandHz, Fs)
%BROADBAND_ENERGY_FRAMES Mean STFT power in a fixed, predeclared band.
% Uses absolute energy, not local CFAR contrasts. Threshold MUST be learned
% from independent noise-only calibration records. No scene labels required.
% P is fftshifted STFT power [frequency x time].
[nfft,~]=size(P);
freq=((0:nfft-1)'-floor(nfft/2))*Fs/nfft;
bandRows=(freq>=bandHz(1) & freq<=bandHz(2));
if ~any(bandRows), error('No FFT rows within broadband-energy band'); end
score=mean(P(bandRows,:),1);
end
