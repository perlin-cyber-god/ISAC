function [caMask, osMask, alphaCA, alphaOS] = cfar_pair_spectrogram(P, nGuard, nRefSide, designPfa)
%CFAR_PAIR_SPECTROGRAM Paired 1D frequency CFAR on every STFT time column.
%   Identical reference-cell geometry for CA and 12/24 median OS as in
%   evaluation/run_wifi_cfar_ablation.m. No ground-truth input is used.
%   Ideal alpha formulas assume independent exponential-power cells.
[nRows,nCols] = size(P);
nRef = 2*nRefSide;
k = nRef/2;
margin = nGuard+nRefSide;
valid = (margin+1):(nRows-margin);
caMask = false(nRows,nCols);
osMask = false(nRows,nCols);
alphaCA = nRef*(designPfa^(-1/nRef)-1);
logPfa = @(a) sum(log((nRef-(0:k-1))./(nRef-(0:k-1)+a)))-log(designPfa);
alphaOS = fzero(logPfa,[0 1e5]);
if isempty(valid), return; end
cs = [zeros(1,nCols); cumsum(P,1)];
leftSum  = cs(valid-nGuard,:) - cs(valid-margin,:);
rightSum = cs(valid+margin+1,:) - cs(valid+nGuard+1,:);
caMask(valid,:) = P(valid,:) > alphaCA*(leftSum+rightSum)/nRef;
offsets = [-margin:-nGuard-1, nGuard+1:margin];
refIndex = valid(:)+offsets;
refPower = sort(reshape(P(refIndex(:),:),numel(valid),nRef,nCols),2);
kPower = reshape(refPower(:,k,:),numel(valid),nCols);
osMask(valid,:) = P(valid,:) > alphaOS*kPower;
end
