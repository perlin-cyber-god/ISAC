%% RECORD-LOCAL PSD OCCUPANCY VERIFICATION (synthetic, exploratory)
% Tests failure boundaries of batch 20th-percentile per-frequency PSD model.
% No counterfactual is used by either detector. Paired target-absent scenes
% are used solely for retrospective diagnostic comparisons.
% Reproducible independent calibration and holdouts. MATLAB R2019b+.
rootOV=fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(rootOV)); run(fullfile(rootOV,'config.m'));
FsOV=Fs; N_OV=4000; nfftOV=512; hopOV=128;
winOV=hann(nfftOV); uOV=sum(winOV.^2);
fOV=((0:nfftOV-1)'-nfftOV/2)*FsOV/nfftOV;
bandOV=abs(fOV)<=350e3;
tOV=((0:floor((N_OV-nfftOV)/hopOV))*hopOV+nfftOV/2)/FsOV;
occupanciesOV=[.25 .50 .75 .90 1.00];
backgroundsOV={'white','plus3','colored','colored_plus3','step_noise'};
formsOV={'multitone','ofdm'};
snrsOV=[0 6 12];
nCalOV=250;nNoiseOV=200;nTrialsOV=60;
% Independent baseline calibration: record-level MAX statistic.
calOV=zeros(nCalOV,1);
for jOV=1:nCalOV
 rng(910000+jOV,'twister');
 pOV=stft_ov_(noise_ov_(N_OV,sigma2,'white'),nfftOV,hopOV,winOV,FsOV,uOV);
 calOV(jOV)=max(score_ov_(pOV,bandOV));
end
thresholdOV=prctile(calOV,99);
noiseAnyOV=zeros(numel(backgroundsOV),1);
noiseCandidatesOV=zeros(size(noiseAnyOV));
% arrays: background x waveform x occupancy x snr
shapeOV=[numel(backgroundsOV),numel(formsOV),numel(occupanciesOV),numel(snrsOV)];
recallOV=zeros(shapeOV);oneOV=zeros(shapeOV);scoreDeltaOV=zeros(shapeOV);
scorePositiveOV=zeros(shapeOV);scoreTargetOV=zeros(shapeOV);scoreAbsentOV=zeros(shapeOV);
startBiasOV=zeros(shapeOV);endBiasOV=zeros(shapeOV);
for cOV=1:numel(backgroundsOV)
 for jOV=1:nNoiseOV
  rng(920000+cOV*10000+jOV,'twister');
  xOV=noise_ov_(N_OV,sigma2,backgroundsOV{cOV});
  pOV=stft_ov_(xOV,nfftOV,hopOV,winOV,FsOV,uOV);
  candOV=broadband_frame_spans(score_ov_(pOV,bandOV),thresholdOV,tOV,nfftOV,FsOV,2);
  noiseAnyOV(cOV)=noiseAnyOV(cOV)+~isempty(candOV);
  noiseCandidatesOV(cOV)=noiseCandidatesOV(cOV)+size(candOV,1);
 end
 for wOV=1:numel(formsOV)
  for oOV=1:numel(occupanciesOV)
   durOV=round(N_OV*occupanciesOV(oOV));
   for sOV=1:numel(snrsOV)
    hitOV=0;exactOV=0;deltaOV=0;positiveOV=0;
    targetMaxOV=0;absentMaxOV=0;bStartOV=0;bEndOV=0;nBoundsOV=0;
    for jOV=1:nTrialsOV
     rng(930000+cOV*100000+wOV*10000+oOV*1000+sOV*100+jOV,'twister');
     noiseOV=noise_ov_(N_OV,sigma2,backgroundsOV{cOV});
     if durOV==N_OV
      startOV=1;
     else
      startOV=randi([1,N_OV-durOV+1]);
     end
     if wOV==1
      sigOV=make_wifi_like(FsOV,durOV/FsOV,350e3,snrsOV(sOV),sigma2);
     else
      sigOV=ofdm_ov_(durOV,snrsOV(sOV),sigma2);
     end
     xOV=noiseOV;xOV(startOV:startOV+durOV-1)=xOV(startOV:startOV+durOV-1)+sigOV(:);
     pTargetOV=stft_ov_(xOV,nfftOV,hopOV,winOV,FsOV,uOV);
     pAbsentOV=stft_ov_(noiseOV,nfftOV,hopOV,winOV,FsOV,uOV);
     scoresOV=score_ov_(pTargetOV,bandOV);
     scoresAbsentOV=score_ov_(pAbsentOV,bandOV);
     tStartOV=(startOV-1)/FsOV;tEndOV=(startOV+durOV-1)/FsOV;
     candsOV=broadband_frame_spans(scoresOV,thresholdOV,tOV,nfftOV,FsOV,2);
     overlapOV=max(0,min(candsOV(:,2),tEndOV)-max(candsOV(:,1),tStartOV));
     % Require at least 20% of true duration AND at least 0.15ms overlap.
     nHitOV=sum(overlapOV>=max(.00015,.2*(tEndOV-tStartOV)));
     hitOV=hitOV+(nHitOV>=1);exactOV=exactOV+(nHitOV==1);
     if nHitOV==1
      idxOV=find(overlapOV>=max(.00015,.2*(tEndOV-tStartOV)),1);
      bStartOV=bStartOV+candsOV(idxOV,1)-tStartOV;
      bEndOV=bEndOV+candsOV(idxOV,2)-tEndOV;nBoundsOV=nBoundsOV+1;
     end
     % Diagnostic only; not a deployable target-detection statistic.
     % Compare mean frame energy in the KNOWN injection interval.
     centerOV=(tOV>=tStartOV)&(tOV<=tEndOV);
     if ~any(centerOV),centerOV=abs(tOV-(tStartOV+tEndOV)/2)==min(abs(tOV-(tStartOV+tEndOV)/2));end
     dOV=mean(scoresOV(centerOV))-mean(scoresAbsentOV(centerOV));
     deltaOV=deltaOV+dOV;positiveOV=positiveOV+(dOV>0);
     targetMaxOV=targetMaxOV+max(scoresOV);
     absentMaxOV=absentMaxOV+max(scoresAbsentOV);
    end
    recallOV(cOV,wOV,oOV,sOV)=100*hitOV/nTrialsOV;
    oneOV(cOV,wOV,oOV,sOV)=100*exactOV/nTrialsOV;
    scoreDeltaOV(cOV,wOV,oOV,sOV)=deltaOV/nTrialsOV;
    scorePositiveOV(cOV,wOV,oOV,sOV)=100*positiveOV/nTrialsOV;
    scoreTargetOV(cOV,wOV,oOV,sOV)=targetMaxOV/nTrialsOV;
    scoreAbsentOV(cOV,wOV,oOV,sOV)=absentMaxOV/nTrialsOV;
    if nBoundsOV>0
     startBiasOV(cOV,wOV,oOV,sOV)=1000*bStartOV/nBoundsOV;
     endBiasOV(cOV,wOV,oOV,sOV)=1000*bEndOV/nBoundsOV;
    else
     startBiasOV(cOV,wOV,oOV,sOV)=NaN;endBiasOV(cOV,wOV,oOV,sOV)=NaN;
    end
   end
  end
 end
 fprintf('Completed %s\n',backgroundsOV{cOV});
end
noiseAnyOV=noiseAnyOV/nNoiseOV;noiseCandidatesOV=noiseCandidatesOV/nNoiseOV;
fprintf('\n=== PSD OCCUPANCY & BACKGROUND CHANGE VERIFICATION ===\n');
fprintf('Batch quantile PSD=20th percentile; threshold=%.4f; calibrated on %d white-noise records\n',thresholdOV,nCalOV);
fprintf('Noise-only holdouts=%d/condition, target trials=%d/point\n',nNoiseOV,nTrialsOV);
for cOV=1:numel(backgroundsOV)
 fprintf('\n%-16s P(any false candidate)=%.3f; candidates/record=%.3f\n',backgroundsOV{cOV},noiseAnyOV(cOV),noiseCandidatesOV(cOV));
 for wOV=1:numel(formsOV)
  for sOV=1:numel(snrsOV)
   fprintf('  %-10s SNR %2d | occupancy  ',formsOV{wOV},snrsOV(sOV));
   fprintf('%4.0f%% ',occupanciesOV*100);fprintf('\n');
   fprintf('    temporal recall %%           :');fprintf(' %5.1f',squeeze(recallOV(cOV,wOV,:,sOV)));fprintf('\n');
   fprintf('    exactly one matching event %%:');fprintf(' %5.1f',squeeze(oneOV(cOV,wOV,:,sOV)));fprintf('\n');
   fprintf('    paired score increment       :');fprintf(' %+5.2f',squeeze(scoreDeltaOV(cOV,wOV,:,sOV)));fprintf('\n');
  end
 end
end
fprintf('\nCAUTIONS: Pairwise score increments are oracle-only diagnostics.\n');
fprintf('Temporal matching does not prove target identity; 100%% duty cycle cannot yield a complete burst interval inside a 4ms record.\n');
fprintf('The adaptive PSD uses future frames (batch processing), not online/causal.\n');
fprintf('This experiment does not verify multi-emitter separation.\n');
outOV=fullfile(rootOV,'evaluation','psd_occupancy_verification_results.mat');
save(outOV,'backgroundsOV','formsOV','occupanciesOV','snrsOV','nCalOV','nNoiseOV','nTrialsOV','thresholdOV','noiseAnyOV','noiseCandidatesOV', 'recallOV','oneOV','scoreDeltaOV','scorePositiveOV','scoreTargetOV','scoreAbsentOV','startBiasOV','endBiasOV');
fprintf('Saved %s\n',outOV);
function score=score_ov_(P,band)
 q=prctile(P,20,2);q=movmedian(q,9);
 q=max(q,max(median(q)*1e-4,realmin));
 score=mean(bsxfun(@rdivide,P(band,:),q(band)),1);
end
function x=noise_ov_(n,p,kind)
 x=sqrt(p/2)*(randn(n,1)+1i*randn(n,1));
 if contains(kind,'colored'),x=filter([1 .65],1,x)/sqrt(1+.65^2);end
 if contains(kind,'plus3'),x=x*sqrt(2);end
 if strcmp(kind,'step_noise'),x(floor(n/2)+1:end)=x(floor(n/2)+1:end)*sqrt(2);end
end
function P=stft_ov_(x,nfft,hop,w,Fs,U)
 ncols=floor((numel(x)-nfft)/hop)+1;P=zeros(nfft,ncols);
 for k=1:ncols
  v=x((k-1)*hop+(1:nfft)).*w;
  P(:,k)=abs(fftshift(fft(v))).^2/(Fs*U);
 end
end
function v=ofdm_ov_(n,snr,p)
 nf=64;cp=16;ns=ceil(n/(nf+cp));v=zeros(ns*(nf+cp),1);
 idx=mod([-24:-1 1:24],nf)+1;
 for j=1:ns
  q=((2*randi([0,1],numel(idx),1)-1)+1i*(2*randi([0,1],numel(idx),1)-1))/sqrt(2);
  b=zeros(nf,1);b(idx)=q;u=ifft(b);
  v((j-1)*(nf+cp)+(1:nf+cp))=[u(end-cp+1:end);u];
 end
 v=v(1:n);v=v*sqrt(p*10^(snr/10)/max(mean(abs(v).^2),eps));
end
