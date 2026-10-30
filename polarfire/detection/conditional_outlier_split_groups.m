function [groups,diag] = conditional_outlier_split_groups(mask,tAxis,fftLen,Fs,minCells,opts)
% CONDITIONAL_OUTLIER_SPLIT_GROUPS Conservative experimental event grouping.
% Begin from time-only connected candidate groups. Split at most one narrow,
% persistent, spectrally isolated cluster inside each time group, otherwise
% preserve the time-only result. No clean source/ground truth is accessed.
% This is not cochannel source separation; thresholds are exploratory.
if nargin<6,opts=struct();end
if ~isfield(opts,'minSeparationHz'),opts.minSeparationHz=220e3;end
if ~isfield(opts,'maxNarrowWidthHz'),opts.maxNarrowWidthHz=14e3;end
if ~isfield(opts,'minDurationFrames'),opts.minDurationFrames=5;end
if ~isfield(opts,'guardHz'),opts.guardHz=6e3;end
if ~isfield(opts,'minResidualSpanHz'),opts.minResidualSpanHz=90e3;end
[base,~]=tf_band_merge_cfar_regions(mask,tAxis,fftLen,Fs,minCells,0,Inf);
[raw,~]=tf_band_merge_cfar_regions(mask,tAxis,fftLen,Fs,minCells,-1,0);
groups=base;diag=struct('attempted',0,'accepted',0,'rejected',0);
for b=numel(base):-1:1
 B=base(b); pixels=B.pixelIdx;
 if numel(pixels)<2*minCells,continue;end
 bestScore=-Inf; chosen=[]; residue=[];
 for i=1:numel(raw)
  rp=raw(i).pixelIdx;
  if ~all(ismember(rp,pixels)),continue;end
  widths=(raw(i).frequencyRows(2)-raw(i).frequencyRows(1)+1)*Fs/fftLen;
  dur=diff(raw(i).timeFrames)+1;
  if widths>opts.maxNarrowWidthHz || dur<opts.minDurationFrames,continue;end
  diag.attempted=diag.attempted+1;
  % Only preserve a candidate if the residual spectrally extends beyond it.
  % Never subtract broad frequency bands: subtract the actual component cells.
  leftover=setdiff(pixels,rp);
  if numel(leftover)<minCells,continue;end
  [r1,c1]=ind2sub(size(mask),rp);[r2,c2]=ind2sub(size(mask),leftover);
  % Robust spectral center/spread: detected pixels, not an oracle PSD.
  center1=median(r1);center2=median(r2);
  separation=abs(center1-center2)*Fs/fftLen;
  span=(local_quantile_(r2,0.90)-local_quantile_(r2,0.10))*Fs/fftLen;
  concurrent=nnz(ismember(unique(c1),unique(c2)));
  if separation<opts.minSeparationHz || span<opts.minResidualSpanHz || concurrent<opts.minDurationFrames,continue;end
  % Eliminate near-tone residual cells by a guard, retaining farther pixels.
  guardBins=ceil(opts.guardHz*fftLen/Fs);
  [~,near]=min(abs(r2(:)-center1)); %#ok<ASGLU>
  keep=abs(r2-center1)>guardBins;
  leftover=leftover(keep);
  if numel(leftover)<minCells,continue;end
  score=separation;
  if score>bestScore,bestScore=score;chosen=rp;residue=leftover;end
 end
 if isempty(chosen),diag.rejected=diag.rejected+1;continue;end
 % Form canonical group structures without calling source-specific code.
 g1=group_from_pixels_(chosen,mask,tAxis,fftLen,Fs);
 g2=group_from_pixels_(residue,mask,tAxis,fftLen,Fs);
 groups(b)=[];
 groups(end+1)=g1;groups(end+1)=g2;
 diag.accepted=diag.accepted+1;
end
if numel(groups)>1
 v=arrayfun(@(g)g.timeFrames(1),groups);[~,o]=sort(v);groups=groups(o);
end
end
function g=group_from_pixels_(pix,mask,tAxis,fftLen,Fs)
 [r,c]=ind2sub(size(mask),pix);
 tr=[min(c) max(c)];fr=[min(r) max(r)];
 g=struct('pixelIdx',pix(:),'timeFrames',tr,'frequencyRows',fr,...
  'tSpanSeconds',[tAxis(tr(1))-fftLen/(2*Fs),tAxis(tr(2))+fftLen/(2*Fs)],...
  'fSpanHz',(fr-1-floor(fftLen/2))*Fs/fftLen,'nPixels',numel(pix),...
  'nOriginalComponents',1);
end
function x=local_quantile_(v,q)
 v=sort(v(:));ind=1+(numel(v)-1)*q;a=floor(ind);b=ceil(ind);
 x=v(a)+(ind-a)*(v(b)-v(a));
end
