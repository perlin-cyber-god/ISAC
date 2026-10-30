function [groups,diag] = spectral_line_separate_groups(P,mask,tAxis,nfft,Fs,minCells,opts)
%SPECTRAL_LINE_SEPARATE_GROUPS Exploratory model-based narrowband extractor.
% Separates a persistent spectral line from a broadband CFAR detection group.
% Unlike edge-guarded splitting, estimates a line from observed spectral power,
% and uses a contrast relative to neighboring spectral bins, not mask edges.
% No source labels, simulated frequencies, or clean components are accessed.
% Intended for single approximately stationary sinusoid plus broadband source;
% NOT a general co-channel source separator or an implementation of gr-inspector.
if nargin<7,opts=struct();end
if ~isfield(opts,'minFrames'),opts.minFrames=5;end
if ~isfield(opts,'minRatio'),opts.minRatio=5;end
if ~isfield(opts,'minLinePixels'),opts.minLinePixels=minCells;end
if ~isfield(opts,'notchBins'),opts.notchBins=1;end
if ~isfield(opts,'minBroadSpanHz'),opts.minBroadSpanHz=100e3;end
if ~isfield(opts,'minResidualPixels'),opts.minResidualPixels=minCells;end
if ~isequal(size(P),size(mask)),error('P and mask must have matching dimensions');end
[groups,~]=tf_band_merge_cfar_regions(mask,tAxis,nfft,Fs,minCells,0,Inf);
diag=struct('attempted',0,'accepted',0,'lineFrequencyHz',[],'contrast',[]);
[nR,nC]=size(mask);
for b=numel(groups):-1:1
 pix=groups(b).pixelIdx;
 if numel(pix)<minCells*2,continue;end
 [rr,cc]=ind2sub(size(P),pix);
 if (max(rr)-min(rr))*Fs/nfft < opts.minBroadSpanHz,continue;end
 diag.attempted=diag.attempted+1;
 activeCols=unique(cc);
 % Estimate persistence and contrast using only observed STFT bins.
 bestScore=-Inf;bestRow=0;bestCols=[];
 for r=max(5,min(rr)):min(nR-4,max(rr))
  nearRows=[r-4:r-2,r+2:r+4];
  local=P(r,activeCols);
  background=median(P(nearRows,activeCols),1);
  ratio=local./max(background,eps);
  good=(ratio>=opts.minRatio) & (mask(r,activeCols) | mask(max(1,r-1),activeCols) | mask(min(nR,r+1),activeCols));
  if sum(good)<opts.minFrames,continue;end
  % Require a persistent ridge, not a solitary high peak.
  frameCols=activeCols(good);
  if numel(frameCols)<opts.minFrames,continue;end
  score=median(ratio(good))*sqrt(numel(frameCols));
  if score>bestScore,bestScore=score;bestRow=r;bestCols=frameCols;end
 end
 if bestRow==0,continue;end
 lineRows=abs(rr-bestRow)<=opts.notchBins & ismember(cc,bestCols);
 linePix=pix(lineRows);residual=pix(~lineRows);
 if numel(linePix)<opts.minLinePixels || numel(residual)<opts.minResidualPixels,continue;end
 % Guard against artificial splitting into a tiny broadband remainder.
 [rR,~]=ind2sub(size(P),residual);
 if (max(rR)-min(rR))*Fs/nfft<opts.minBroadSpanHz,continue;end
 groups(b)=[];
 groups(end+1)=build_group_(linePix,size(mask),tAxis,nfft,Fs);
 groups(end+1)=build_group_(residual,size(mask),tAxis,nfft,Fs);
 diag.accepted=diag.accepted+1;
 diag.lineFrequencyHz(end+1)=(bestRow-1-floor(nfft/2))*Fs/nfft;
 diag.contrast(end+1)=bestScore;
end
if numel(groups)>1
 [~,idx]=sort(arrayfun(@(g)g.timeFrames(1),groups));groups=groups(idx);
end
end
function g=build_group_(pix,sz,tAxis,nfft,Fs)
[r,c]=ind2sub(sz,pix);tr=[min(c) max(c)];fr=[min(r) max(r)];
g=struct('pixelIdx',pix(:),'timeFrames',tr,'frequencyRows',fr,...
 'tSpanSeconds',[tAxis(tr(1))-nfft/(2*Fs),tAxis(tr(2))+nfft/(2*Fs)],...
 'fSpanHz',(fr-1-floor(nfft/2))*Fs/nfft,'nPixels',numel(pix),'nOriginalComponents',1);
end
