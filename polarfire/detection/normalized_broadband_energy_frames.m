function [score, noiseReference, valid] = normalized_broadband_energy_frames(P, bandHz, Fs, referenceBandHz)
%NORMALIZED_BROADBAND_ENERGY_FRAMES Band energy / independent reference-band energy.
% P is FFT-shifted STFT power. Reference band must be signal-free for CFAR-like
% noise normalization to be meaningful. This function does not use truth.
% Output valid=false if bands overlap or contain too few frequency bins.
[nfft,~]=size(P);
f=((0:nfft-1)'-floor(nfft/2))*Fs/nfft;
inBand=f>=bandHz(1) & f<=bandHz(2);
refBand=false(nfft,1);
for i=1:size(referenceBandHz,1)
 refBand=refBand | (f>=referenceBandHz(i,1) & f<=referenceBandHz(i,2));
end
valid=nnz(inBand)>=3 && nnz(refBand)>=8 && ~any(inBand & refBand);
if ~valid, error('Invalid/overlapping analysis or noise-reference bands');end
energy=mean(P(inBand,:),1);
noiseReference=median(P(refBand,:),1); % robust within each time frame
score=energy./max(noiseReference,realmin);
end
