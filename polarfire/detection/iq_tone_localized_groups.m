function [groups,diag] = iq_tone_localized_groups(x,P,mask,tAxis,nfft,Fs,minCells,opts)
%IQ_TONE_LOCALIZED_GROUPS Window-localized held-out single-tone fitting.
% Research prototype: candidate periods are obtained only from observed mask;
% model estimates are made solely from received complex samples x.
% Uses spectral peak / complex LS, validates on interleaved heldout samples,
% and splits original CFAR pixels only (strict pixel conservation).
% Does NOT claim arbitrary cochannel emitter separation.
if nargin<8,opts=struct();end
if ~isfield(opts,'minCoherence'),opts.minCoherence=0.38;end
if ~isfield(opts,'windowDurationsMs'),opts.windowDurationsMs=[0.65 1.0 1.4];end
if ~isfield(opts,'windowStepFraction'),opts.windowStepFraction=0.25;end
if ~isfield(opts,'minResidualBandwidthHz'),opts.minResidualBandwidthHz=100e3;end
if ~isfield(opts,'lineHalfBins'),opts.lineHalfBins=1;end
if ~isfield(opts,'minTonePixels'),opts.minTonePixels=minCells;end
if ~isfield(opts,'minPeakRatio'),opts.minPeakRatio=3;end
[groups,~]=tf_band_merge_cfar_regions(mask,tAxis,nfft,Fs,minCells,0,Inf);
diag=struct('attempted',0,'accepted',0,'freqHz',[],'coherence',[], ...
 'peakRatio',[],'windowSamples',[],'windowStart',[],'rejectedCoherence',0,'rejectedResidual',0,'rejectedPixels',0);
x=x(:); [nR,~]=size(mask);binHz=Fs/nfft;
for gi=numel(groups):-1:1
 pix=groups(gi).pixelIdx(:);
 [rr,cc]=ind2sub(size(mask),pix);
 if numel(pix)<2*minCells || range_local_(rr)*binHz<opts.minResidualBandwidthHz,continue;end
 % Extract a padded IQ interval implied by CFAR-positive STFT frames.
 first=max(1,round((min(cc)-1)*nfft/4)+1);
 last=min(numel(x),round((max(cc)-1)*nfft/4)+nfft);
 if last-first+1<128,continue;end
 diag.attempted=diag.attempted+1;
 % Blind search over several fixed observation windows. The true tone interval
 % is NEVER supplied to this estimator. This addresses inactive-sample dilution.
 best=-Inf;f=NaN;peakRatio=NaN;bestFirst=NaN;bestLength=NaN;
 for wm=opts.windowDurationsMs
  segLen=min(last-first+1,max(128,round(wm*1e-3*Fs)));
  step=max(1,round(segLen*opts.windowStepFraction));
  starts=first:step:(last-segLen+1);
  if isempty(starts),starts=first;end
  if starts(end)~=last-segLen+1,starts(end+1)=last-segLen+1;end
  for ws=starts
   z=x(ws:ws+segLen-1);L=numel(z);
   w=0.5-0.5*cos(2*pi*(0:L-1)'/max(1,L-1));
   nSpec=2^nextpow2(8*L);
   mag=abs(fftshift(fft(z.*w,nSpec))).^2;
   [peak,k]=max(mag);
   exclude=max(2,ceil(nSpec/L)*3);
   outside=true(nSpec,1);outside(max(1,k-exclude):min(nSpec,k+exclude))=false;
   bg=median(mag(outside));pr=peak/max(bg,eps);
   if pr<opts.minPeakRatio,continue;end
   ff=(k-1-floor(nSpec/2))*Fs/nSpec;
   if k>1 && k<nSpec
    v=log(max(mag(k-1:k+1),realmin));den=v(1)-2*v(2)+v(3);
    if abs(den)>eps
     dd=max(-0.5,min(0.5,0.5*(v(1)-v(3))/den));ff=ff+dd*Fs/nSpec;
    end
   end
   n=(0:L-1)';basis=exp(1i*2*pi*ff*n/Fs);
   train=mod(n,2)==0;check=~train;
   aa=mean(z(train).*conj(basis(train)));
   fit=aa*basis(check);obs=z(check);
   score=1-sum(abs(obs-fit).^2)/max(sum(abs(obs).^2),eps);
   if score>best,best=score;f=ff;peakRatio=pr;bestFirst=ws;bestLength=L;end
  end
 end
 coh=best;
 diag.freqHz(end+1)=f;diag.coherence(end+1)=coh;
 diag.peakRatio(end+1)=peakRatio;
 diag.windowStart(end+1)=bestFirst;diag.windowSamples(end+1)=bestLength;
 if ~isfinite(coh) || coh<opts.minCoherence
  diag.rejectedCoherence=diag.rejectedCoherence+1;continue;
 end
 % Preserve detected pixels but partition near the estimated line.
 toneRow=round(f/binHz)+1+floor(nfft/2);
 isTone=abs(rr-toneRow)<=opts.lineHalfBins;
 pTone=pix(isTone);pResidual=pix(~isTone);
 if numel(pTone)<opts.minTonePixels || numel(pResidual)<minCells
  diag.rejectedPixels=diag.rejectedPixels+1;continue;
 end
 residualRows=rr(~isTone);
 if range_local_(residualRows)*binHz<opts.minResidualBandwidthHz
  diag.rejectedResidual=diag.rejectedResidual+1;continue;
 end
 aG=make_group_iq_(pTone,size(mask),tAxis,nfft,Fs);
 bG=make_group_iq_(pResidual,size(mask),tAxis,nfft,Fs);
 % Strict no loss / duplication in the assignment.
 if ~isequal(sort([aG.pixelIdx;bG.pixelIdx]),sort(pix)),error('IQ split lost pixels');end
 groups(gi)=[];groups(end+1)=aG;groups(end+1)=bG;
 diag.accepted=diag.accepted+1;
end
if numel(groups)>1
 [~,idx]=sort(arrayfun(@(g)g.timeFrames(1),groups));groups=groups(idx);
end
end
function v=range_local_(x)
if isempty(x),v=0;else,v=max(x)-min(x);end
end
function g=make_group_iq_(pix,sz,tAxis,nfft,Fs)
[r,c]=ind2sub(sz,pix);tr=[min(c) max(c)];fr=[min(r) max(r)];
g=struct('pixelIdx',pix(:),'timeFrames',tr,'frequencyRows',fr,...
 'tSpanSeconds',[tAxis(tr(1))-nfft/(2*Fs),tAxis(tr(2))+nfft/(2*Fs)],...
 'fSpanHz',(fr-1-floor(nfft/2))*Fs/nfft,'nPixels',numel(pix),'nOriginalComponents',1);
end
