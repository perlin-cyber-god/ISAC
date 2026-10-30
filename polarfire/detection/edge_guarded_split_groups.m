function [groups, diag] = edge_guarded_split_groups(mask,tAxis,fftLen,Fs,minCells,opts)
% EDGE_GUARDED_SPLIT_GROUPS Experimental external-tone gating.
% Preserve time-only grouping unless a compact raw component is OUTSIDE
% the robust frequency envelope of the residual broadband detections.
% No class labels or oracle source signals are used. Not cochannel separation.
if nargin<6,opts=struct();end
if ~isfield(opts,'minEdgeGapHz'),opts.minEdgeGapHz=35e3;end
if ~isfield(opts,'maxToneWidthHz'),opts.maxToneWidthHz=12e3;end
if ~isfield(opts,'minFrames'),opts.minFrames=5;end
if ~isfield(opts,'minBroadSpanHz'),opts.minBroadSpanHz=100e3;end
if ~isfield(opts,'edgeQuantile'),opts.edgeQuantile=0.02;end
[base,~]=tf_band_merge_cfar_regions(mask,tAxis,fftLen,Fs,minCells,0,Inf);
[raw,~]=tf_band_merge_cfar_regions(mask,tAxis,fftLen,Fs,minCells,-1,0);
groups=base;diag=struct('attempted',0,'accepted',0,'rejected',0);
for b=numel(base):-1:1
 pix=base(b).pixelIdx;if numel(pix)<2*minCells,continue;end
 best=-Inf; tonePix=[]; restPix=[];
 for i=1:numel(raw)
  rp=raw(i).pixelIdx;
  if ~all(ismember(rp,pix)),continue;end
  fr=raw(i).frequencyRows; tf=raw(i).timeFrames;
  if (fr(2)-fr(1)+1)*Fs/fftLen>opts.maxToneWidthHz || diff(tf)+1<opts.minFrames,continue;end
  diag.attempted=diag.attempted+1;
  rest=setdiff(pix,rp);if numel(rest)<minCells,continue;end
  [rTone,cTone]=ind2sub(size(mask),rp);[rRest,cRest]=ind2sub(size(mask),rest);
  if numel(intersect(unique(cTone),unique(cRest)))<opts.minFrames,continue;end
  lo=local_q_(rRest,opts.edgeQuantile);hi=local_q_(rRest,1-opts.edgeQuantile);
  if (hi-lo)*Fs/fftLen<opts.minBroadSpanHz,continue;end
  center=median(rTone);
  gap=max(lo-center,center-hi)*Fs/fftLen;
  if gap<opts.minEdgeGapHz,continue;end
  % Do not drop or fill mask pixels; candidate groups must partition input.
  if gap>best,best=gap;tonePix=rp;restPix=rest;end
 end
 if isempty(tonePix),diag.rejected=diag.rejected+1;continue;end
 groups(b)=[];
 groups(end+1)=local_group_(tonePix,mask,tAxis,fftLen,Fs);
 groups(end+1)=local_group_(restPix,mask,tAxis,fftLen,Fs);
 diag.accepted=diag.accepted+1;
end
if numel(groups)>1
 starts=arrayfun(@(g)g.timeFrames(1),groups);[~,idx]=sort(starts);groups=groups(idx);
end
end
function g=local_group_(pix,mask,tAxis,nfft,Fs)
[r,c]=ind2sub(size(mask),pix);tr=[min(c),max(c)];fr=[min(r),max(r)];
g=struct('pixelIdx',pix(:),'timeFrames',tr,'frequencyRows',fr,...
 'tSpanSeconds',[tAxis(tr(1))-nfft/(2*Fs),tAxis(tr(2))+nfft/(2*Fs)],...
 'fSpanHz',(fr-1-floor(nfft/2))*Fs/nfft,'nPixels',numel(pix),...
 'nOriginalComponents',1);
end
function v=local_q_(a,q)
a=sort(a(:));idx=1+(numel(a)-1)*q;lo=floor(idx);hi=ceil(idx);
v=a(lo)+(idx-lo)*(a(hi)-a(lo));
end
