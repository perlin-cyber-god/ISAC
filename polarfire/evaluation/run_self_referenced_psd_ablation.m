%% Causal self-referenced spectral normalization — independent held-out evaluation
% This is an exploratory detector, NOT an online streaming implementation.
% All scores use only the observed IQ record. No target-absent counterfactual.
% A lower temporal quantile per frequency bin estimates background PSD, then
% whitened in-band frame energy is scored against a noise-calibrated threshold.
% Limitation: needs noise-dominant frames and can learn persistent emitters as noise.
rootSR=fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(rootSR)); run(fullfile(rootSR,'config.m'));
FsSR=Fs; NSR=4000; nfftSR=512; hopSR=128;
winSR=hann(nfftSR); USR=sum(winSR.^2);
tSR=((0:floor((NSR-nfftSR)/hopSR))*hopSR+nfftSR/2)/FsSR;
fSR=((0:nfftSR-1)'-floor(nfftSR/2))*FsSR/nfftSR;
bandSR=abs(fSR)<=350e3;
condsSR={'white','white_plus3','colored','reference_tone','colored_reference'};
formsSR={'multitone_350k','qpsk_ofdm_750k'}; snrsSR=[0 6 12];
nCalSR=250; nNoiseSR=200; nSigSR=40;
% Evaluate separately: frozen white-noise spectral calibration versus causal
% self-reference. Use MAX RECORD SCORE to calibrate event-level FPR, rather
% than independent-frame exceedance probability.
refCalSR=zeros(nfftSR,nCalSR);
for jSR=1:nCalSR
 rng(610000+jSR,'twister'); xSR=noise_sr_(NSR,sigma2,'white',FsSR);
 pSR=stft_sr_(xSR,nfftSR,hopSR,winSR,FsSR,USR);
 refCalSR(:,jSR)=median(pSR,2);
end
frozenPSD_SR=movmedian(median(refCalSR,2),9);
frozenPSD_SR=max(frozenPSD_SR,median(frozenPSD_SR)*1e-4);
calFrozenSR=zeros(nCalSR,1);calAdaptiveSR=zeros(nCalSR,1);
for jSR=1:nCalSR
 rng(620000+jSR,'twister'); xSR=noise_sr_(NSR,sigma2,'white',FsSR);
 pSR=stft_sr_(xSR,nfftSR,hopSR,winSR,FsSR,USR);
 calFrozenSR(jSR)=max(mean(bsxfun(@rdivide,pSR(bandSR,:),frozenPSD_SR(bandSR)),1));
 calAdaptiveSR(jSR)=max(score_sr_(pSR,bandSR));
end
% Empirical order statistic: 99th percentile of record maxima, calibrated
% on an independent set, with no guarantee beyond tested scene distributions.
thFrozenSR=prctile(calFrozenSR,99);
thAdaptiveSR=prctile(calAdaptiveSR,99);
noiseAnySR=zeros(numel(condsSR),2);noiseCountSR=zeros(numel(condsSR),2);
detSR=zeros(numel(condsSR),numel(formsSR),numel(snrsSR),2);
oneSR=zeros(size(detSR));
for cSR=1:numel(condsSR)
 for jSR=1:nNoiseSR
  rng(630000+cSR*10000+jSR,'twister');
  pSR=stft_sr_(noise_sr_(NSR,sigma2,condsSR{cSR},FsSR),nfftSR,hopSR,winSR,FsSR,USR);
  aSR=mean(bsxfun(@rdivide,pSR(bandSR,:),frozenPSD_SR(bandSR)),1);
  bSR=score_sr_(pSR,bandSR);
  candidatesSR={broadband_frame_spans(aSR,thFrozenSR,tSR,nfftSR,FsSR,2), ...
                broadband_frame_spans(bSR,thAdaptiveSR,tSR,nfftSR,FsSR,2)};
  for mSR=1:2
   noiseAnySR(cSR,mSR)=noiseAnySR(cSR,mSR)+~isempty(candidatesSR{mSR});
   noiseCountSR(cSR,mSR)=noiseCountSR(cSR,mSR)+size(candidatesSR{mSR},1);
  end
 end
 for fIdxSR=1:numel(formsSR)
  for sIdxSR=1:numel(snrsSR)
   for jSR=1:nSigSR
    rng(640000+cSR*100000+fIdxSR*10000+sIdxSR*1000+jSR,'twister');
    xSR=noise_sr_(NSR,sigma2,condsSR{cSR},FsSR);
    if fIdxSR==1
     vSR=make_wifi_like(FsSR,.001,350e3,snrsSR(sIdxSR),sigma2);
    else
     vSR=ofdm_sr_(1000,snrsSR(sIdxSR),sigma2);
    end
    xSR(1501:2500)=xSR(1501:2500)+vSR(:);
    pSR=stft_sr_(xSR,nfftSR,hopSR,winSR,FsSR,USR);
    scoresSR={mean(bsxfun(@rdivide,pSR(bandSR,:),frozenPSD_SR(bandSR)),1),score_sr_(pSR,bandSR)};
    thSR=[thFrozenSR thAdaptiveSR];
    for mSR=1:2
     candSR=broadband_frame_spans(scoresSR{mSR},thSR(mSR),tSR,nfftSR,FsSR,2);
     ovSR=max(0,min(candSR(:,2),.0025)-max(candSR(:,1),.0015));
     nhitSR=sum(ovSR>.0002);
     detSR(cSR,fIdxSR,sIdxSR,mSR)=detSR(cSR,fIdxSR,sIdxSR,mSR)+(nhitSR>0);
     oneSR(cSR,fIdxSR,sIdxSR,mSR)=oneSR(cSR,fIdxSR,sIdxSR,mSR)+(nhitSR==1);
    end
   end
  end
 end
end
noiseAnySR=noiseAnySR/nNoiseSR;noiseCountSR=noiseCountSR/nNoiseSR;
detSR=100*detSR/nSigSR;oneSR=100*oneSR/nSigSR;
fprintf('=== SELF-REFERENCED PSD vs FROZEN PSD (target-absent control NOT used) ===\n');
fprintf('Cal %d independent records (max-score event threshold, 99th pct), noise %d/condition, signal %d/point\n',nCalSR,nNoiseSR,nSigSR);
fprintf('Frozen threshold %.3f, self-referenced threshold %.3f\n',thFrozenSR,thAdaptiveSR);
for cSR=1:numel(condsSR)
 fprintf('%-20s noise P(any): frozen %.3f adaptive %.3f; false candidates/record: frozen %.3f adaptive %.3f\n', ...
  condsSR{cSR},noiseAnySR(cSR,1),noiseAnySR(cSR,2),noiseCountSR(cSR,1),noiseCountSR(cSR,2));
 for fIdxSR=1:numel(formsSR)
  for sIdxSR=1:numel(snrsSR)
   fprintf('  %-18s SNR %2d: Pd frozen %5.1f adaptive %5.1f; exactly one frozen %5.1f adaptive %5.1f\n', ...
    formsSR{fIdxSR},snrsSR(sIdxSR),detSR(cSR,fIdxSR,sIdxSR,1),detSR(cSR,fIdxSR,sIdxSR,2), ...
    oneSR(cSR,fIdxSR,sIdxSR,1),oneSR(cSR,fIdxSR,sIdxSR,2));
  end
 end
end
fprintf('WARNING: temporal association only; continuous interference may cause false target credit.\n');
fprintf('Self-referenced PSD is NONCAUSAL WITHIN the 4ms record (batch estimator), not suitable for streaming without redesign.\n');
fprintf('Calibration at 99th percentile of maxima does not guarantee 1%% FPR across shifted domains.\n');
outSR=fullfile(rootSR,'evaluation','self_referenced_psd_ablation_results.mat');
save(outSR,'condsSR','formsSR','snrsSR','nCalSR','nNoiseSR','nSigSR','thFrozenSR','thAdaptiveSR','noiseAnySR','noiseCountSR','detSR','oneSR');
fprintf('Saved %s\n',outSR);
function sc=score_sr_(P,band)
 % 20th percentile in time suppresses transient occupancy <80%% per bin;
 % persistent signals, bursts lasting most of record, or rapidly changing
 % background can corrupt this estimate.
 q=prctile(P,20,2);
 q=movmedian(q,9);
 q=max(q,max(median(q)*1e-4,realmin));
 sc=mean(bsxfun(@rdivide,P(band,:),q(band)),1);
end
function x=noise_sr_(n,p,c,Fs)
 x=sqrt(p/2)*(randn(n,1)+1i*randn(n,1));
 if contains(c,'colored'),x=filter([1 .65],1,x)/sqrt(1+.65^2);end
 if strcmp(c,'white_plus3'),x=x*sqrt(2);end
 if contains(c,'reference_tone')
  t=(0:n-1)'/Fs;x=x+sqrt(3*p)*exp(1i*(2*pi*420e3*t+2*pi*rand));
 end
end
function P=stft_sr_(x,nfft,hop,w,Fs,U)
 nc=floor((numel(x)-nfft)/hop)+1;P=zeros(nfft,nc);
 for k=1:nc
  v=x((k-1)*hop+(1:nfft)).*w;
  P(:,k)=abs(fftshift(fft(v))).^2/(Fs*U);
 end
end
function s=ofdm_sr_(n,snr,p)
 nf=64;cp=16;ns=ceil(n/(nf+cp));s=zeros(ns*(nf+cp),1);
 ix=mod([-24:-1 1:24],nf)+1;
 for j=1:ns
  q=(2*randi([0,1],numel(ix),1)-1)+1i*(2*randi([0,1],numel(ix),1)-1);
  b=zeros(nf,1);b(ix)=q/sqrt(2);v=ifft(b);
  s((j-1)*(nf+cp)+(1:nf+cp))=[v(end-cp+1:end);v];
 end
 s=s(1:n);s=s*sqrt(p*10^(snr/10)/max(mean(abs(s).^2),eps));
end
