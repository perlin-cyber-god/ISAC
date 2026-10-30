function [groups,diag]=nmf_reconstruct_groups(P,mask,tAxis,nfft,Fs,minCells,opts)
% NMF_RECONSTRUCT_GROUPS exploratory spectral factorization event grouping.
% Uses Lee-Seung KL NMF on noise-subtracted OBSERVED STFT power within each
% time-only CFAR group. Defaults to one group unless 2 factors show sufficient
% frequency separation and independent activation. Does NOT use source truth.
% The factorization is not a guaranteed physical separation, particularly for
% cochannel mixtures, continuous signals and correlated OFDM subcarriers.
if nargin<7,opts=struct();end
if ~isfield(opts,'iterations'),opts.iterations=80;end
if ~isfield(opts,'minSpectralSeparationHz'),opts.minSpectralSeparationHz=100e3;end
if ~isfield(opts,'minImprovement'),opts.minImprovement=0.12;end
if ~isfield(opts,'minComponentPixels'),opts.minComponentPixels=minCells;end
if ~isfield(opts,'seed'),opts.seed=57;end
if ~isequal(size(P),size(mask)) || size(P,1)~=nfft,error('P and mask must match STFT dimensions');end
[base,~]=tf_band_merge_cfar_regions(mask,tAxis,nfft,Fs,minCells,0,Inf);
groups=base;
diag=struct('attempted',0,'accepted',0,'rejected',0,'relativeRankGain',[],'peakSeparationHz',[],'factorRelFro',[]);
for b=numel(base):-1:1
 pix=base(b).pixelIdx; if numel(pix)<2*minCells,continue;end
 [rr,cc]=ind2sub(size(mask),pix); cols=min(cc):max(cc);
 % Restrict decomposition to rows containing detected cells in current group.
 rows=min(rr):max(rr);if numel(rows)<4 || numel(cols)<3,continue;end
 % Subtract binwise stationary background estimate from all frames.  This
 % estimate is noncausal (whole-record median) and is an experimental choice.
 back=median(P(rows,:),2);V=max(bsxfun(@minus,P(rows,cols),back),0);
 if all(V(:)==0),continue;end
 scale=max(V(:));V=V/scale;
 [w1,h1,inf1]=nmf_mu_kl(V,1,struct('maxIter',opts.iterations,'seed',opts.seed));
 [w2,h2,inf2]=nmf_mu_kl(V,2,struct('maxIter',opts.iterations,'seed',opts.seed));
 %#ok<NASGU> 
 gain=(inf1.relFro-inf2.relFro)/max(inf1.relFro,eps);
 [~,peak]=max(w2,[],1);sep=abs(diff(peak))*Fs/nfft;
 diag.attempted=diag.attempted+1;
 diag.relativeRankGain(end+1)=gain;diag.peakSeparationHz(end+1)=sep;
 diag.factorRelFro(end+1)=inf2.relFro;
 if gain<opts.minImprovement || sep<opts.minSpectralSeparationHz,diag.rejected=diag.rejected+1;continue;end
 % Assign ONLY pre-existing CFAR-positive pixels, preserving all pixel IDs.
 relr=rr-rows(1)+1; relc=cc-cols(1)+1;
 % Evaluate each observed pixel as a PAIRED (row,column) coordinate.
 % MATLAB implicit expansion otherwise forms an N-by-N array from a column
 % vector and a row vector, corrupting logical indexing into pix.
 relr=relr(:);relc=relc(:);pix=pix(:);
 score1=w2(relr,1).*transpose(h2(1,relc));
 score2=w2(relr,2).*transpose(h2(2,relc));
 assert(numel(score1)==numel(pix) && numel(score2)==numel(pix), ...
   'NMF pixel attribution dimension mismatch');
 choose1=score1>=score2;
 p1=pix(choose1);p2=pix(~choose1);
 if numel(p1)<opts.minComponentPixels || numel(p2)<opts.minComponentPixels
   diag.rejected=diag.rejected+1;continue;
 end
 groups(b)=[];
 groups(end+1)=local_group(p1,mask,tAxis,nfft,Fs);
 groups(end+1)=local_group(p2,mask,tAxis,nfft,Fs);
 diag.accepted=diag.accepted+1;
end
if numel(groups)>1
 [~,order]=sort(arrayfun(@(g)g.timeFrames(1),groups));groups=groups(order);
end
end
function g=local_group(pix,mask,tAxis,nfft,Fs)
[r,c]=ind2sub(size(mask),pix);tr=[min(c),max(c)];fr=[min(r),max(r)];
g=struct('pixelIdx',pix(:),'timeFrames',tr,'frequencyRows',fr,...
 'tSpanSeconds',[tAxis(tr(1))-nfft/(2*Fs),tAxis(tr(2))+nfft/(2*Fs)],...
 'fSpanHz',(fr-1-floor(nfft/2))*Fs/nfft,'nPixels',numel(pix),...
 'nOriginalComponents',1);
end
