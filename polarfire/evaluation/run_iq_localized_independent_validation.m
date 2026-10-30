%% INDEPENDENT DOMAIN-SHIFT VALIDATION: WINDOW-LOCALIZED IQ vs BASELINES
% Execute: run('evaluation/run_iq_localized_independent_validation.m')
% Data-driven algorithms NEVER receive clean per-source signals or labels.
% Source STFT powers are held back exclusively for post-hoc attribution.
% Experimental methods, NOT validated source separators.
rootRG=fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(rootRG));
run(fullfile(rootRG,'config.m'));
test_tf_band_merge();
test_hybrid_narrowband_protected();
test_conditional_outlier_split();
test_edge_guarded_split();
test_nmf_reconstruction();
test_spectral_line_separation();
test_residual_gated_line();
test_iq_tone_residual();
test_iq_tone_localized();
seedRG=1729001;nTrialsRG=60; % Fresh seeds, not used to develop the methods
conditionsRG={'isolated','separate_simultaneous','cochannel_simultaneous','adjacent_bursts','noise_only','drifting_simultaneous'};
methodsRG={'time_only_gap0','edge_guarded','iq_tone_ls','iq_tone_localized'};
gapsRG=[Inf Inf Inf Inf];timeGapRG=[0 0 0 0];
snrRG=[6 12];
nFFT=512;hop=nFFT/4;window=hann(nFFT);U=sum(window.^2);
N=round(5e-3*Fs);nCol=floor((N-nFFT)/hop)+1;
tAxis=((0:nCol-1)*hop+nFFT/2)/Fs;
minCells=6;ng=10;nr=12;pfa=1e-4;
validRows=(ng+nr+1):(nFFT-ng-nr);valid=false(nFFT,nCol);valid(validRows,:)=true;
% Each outcome row: [group count, mixed groups, pure group/source 1, pure group/source 2,
% strict one-to-one success, detected power coverage 1, coverage 2].
metricsRG=nan(numel(conditionsRG),numel(snrRG),numel(methodsRG),nTrialsRG,7);
localDiagRG=nan(numel(conditionsRG),numel(snrRG),nTrialsRG,5);
% diagnostic columns: attempted, accepted, maximum coherence, rejection-coherence, rejection-pixels.
% True-source match: >90% clean oracle power in retained pixels from one source,
% >=5% (broadband) / >=20% (tone) of clean source STFT power covered.
% These are diagnostic attribution thresholds, not calibrated detection thresholds.
for ci=1:numel(conditionsRG)
 for si=1:numel(snrRG)
  fprintf('Condition %-25s SNR=%d dB (%d trials)\n',conditionsRG{ci},snrRG(si),nTrialsRG);
  for ti=1:nTrialsRG
   rng(seedRG+100000*ci+10000*si+ti,'twister');
   source1=zeros(N,1);source2=zeros(N,1);
   if ci~=5
    % Shifted held-out domain: frequency, bandwidth, timing and duration vary.
    % No ground-truth signal parameter is passed to a reconstruction method.
    width=280e3+155e3*rand;
    packetDur=(0.85+0.35*rand)*1e-3;
    wifi=make_wifi_like(Fs,packetDur,width,snrRG(si),sigma2);
    if ci==4
     % Two separated packets with a short idle gap.
     start1=round((0.95+0.25*rand)*1e-3*Fs);
     start2=round((2.55+0.25*rand)*1e-3*Fs);
     wifi2=make_wifi_like(Fs,(0.85+0.35*rand)*1e-3,width,snrRG(si),sigma2);
     source1(start1+(1:numel(wifi)))=wifi;
     source2(start2+(1:numel(wifi2)))=wifi2;
    else
     start1=round((1.35+0.5*rand)*1e-3*Fs);
     source1(start1+(1:numel(wifi)))=wifi;
     if ci==2 || ci==3 || ci==6
      if ci==3
       toneFreq=(-65e3+130e3*rand);
      else
       toneFreq=(260e3+140e3*rand)*(2*(rand>0.5)-1);
      end
      toneDur=(0.75+0.4*rand)*1e-3;
      tone=make_hopping_tone(Fs,toneDur,toneFreq,snrRG(si),sigma2);
      if ci==6
       % Deliberately outside stationary-tone model: 30--60 kHz sweep
       % during one short packet; phase is accumulated continuously.
       L=numel(tone);n=(0:L-1)';df=(30e3+30e3*rand)*(2*(rand>0.5)-1);
       instFreq=toneFreq+df*n/max(L-1,1);
       tone=sqrt(sigma2*10^(snrRG(si)/10))*exp(1i*2*pi/Fs*cumsum(instFreq));
      end
      start2=start1+round((0.02+0.17*rand)*1e-3*Fs);
      source2(start2+(1:numel(tone)))=tone;
     end
    end
   end
   noise=sqrt(sigma2/2)*(randn(N,1)+1i*randn(N,1));
   composite=noise+source1+source2;
   p=rg_stft_(composite,nFFT,hop,window,Fs,U);
   p1=rg_stft_(source1,nFFT,hop,window,Fs,U);
   p2=rg_stft_(source2,nFFT,hop,window,Fs,U);
   [~,mask]=cfar_pair_spectrogram(p,ng,nr,pfa);
   den1=max(sum(p1(valid)),eps);den2=max(sum(p2(valid)),eps);
   for mi=1:numel(methodsRG)
    if strcmp(methodsRG{mi},'iq_tone_localized')
     [groups,dd]=iq_tone_localized_groups(composite,p,mask,tAxis,nFFT,Fs,minCells);
     cs=dd.coherence(isfinite(dd.coherence));
     if isempty(cs),mc=NaN;else,mc=max(cs);end
     localDiagRG(ci,si,ti,:)=[dd.attempted dd.accepted mc dd.rejectedCoherence dd.rejectedPixels];
    elseif strcmp(methodsRG{mi},'iq_tone_ls')
     [groups,~]=iq_tone_residual_groups(composite,p,mask,tAxis,nFFT,Fs,minCells);
    elseif strcmp(methodsRG{mi},'residual_gated_line')
     [groups,~]=residual_gated_line_groups(p,mask,tAxis,nFFT,Fs,minCells);
    elseif strcmp(methodsRG{mi},'spectral_line')
     [groups,~]=spectral_line_separate_groups(p,mask,tAxis,nFFT,Fs,minCells);
    elseif strcmp(methodsRG{mi},'nmf_rank2')
     [groups,~]=nmf_reconstruct_groups(p,mask,tAxis,nFFT,Fs,minCells);
    elseif strcmp(methodsRG{mi},'edge_guarded')
     [groups,~]=edge_guarded_split_groups(mask,tAxis,nFFT,Fs,minCells);
    elseif strcmp(methodsRG{mi},'conditional_outlier')
     [groups,~]=conditional_outlier_split_groups(mask,tAxis,nFFT,Fs,minCells);
    elseif strcmp(methodsRG{mi},'hybrid_protected')
     [groups,~]=hybrid_narrowband_protected_groups(mask,tAxis,nFFT,Fs,minCells);
    else
     [groups,~]=tf_band_merge_cfar_regions(mask,tAxis,nFFT,Fs,minCells,timeGapRG(mi),gapsRG(mi));
    end
    nG=numel(groups);pure1=0;pure2=0;mixed=0;
    cover1=0;cover2=0;
    for gi=1:nG
     pix=groups(gi).pixelIdx;
     e1=sum(p1(pix));e2=sum(p2(pix));
     share1=e1/max(e1+e2,eps);share2=e2/max(e1+e2,eps);
     cov1=e1/den1;cov2=e2/den2;
     cover1=cover1+cov1;cover2=cover2+cov2;
     if ci==5
      % No source: any retained group is a false candidate.
     elseif ci==1
      if cov1>=0.05,pure1=pure1+1;end
     elseif share1>=0.9 && cov1>=0.05
      pure1=pure1+1;
     elseif share2>=0.9 && cov2>=rg_min_cov2_(ci)
      pure2=pure2+1;
     elseif share1>=0.1 && share2>=0.1
      mixed=mixed+1;
     end
    end
    if ci==5,strict=(nG==0);
    elseif ci==1,strict=(nG==1 && pure1==1);
    else,strict=(nG==2 && pure1==1 && pure2==1 && mixed==0);end
    metricsRG(ci,si,mi,ti,:)=[nG mixed pure1 pure2 strict cover1 cover2];
   end
  end
 end
end
fprintf('\n=== WINDOW-LOCALIZED IQ: FRESH-SEED DOMAIN-SHIFT VALIDATION ===\n');
for ci=1:numel(conditionsRG)
 for si=1:numel(snrRG)
  fprintf('%-26s %2ddB ',conditionsRG{ci},snrRG(si));
  for mi=1:numel(methodsRG)
   v=reshape(metricsRG(ci,si,mi,:,5),[],1);
   fprintf('%s %.1f%%  ',methodsRG{mi},100*mean(v));
  end
  baseline=reshape(metricsRG(ci,si,2,:,5),[],1);
  candidate=reshape(metricsRG(ci,si,4,:,5),[],1);
  d=candidate-baseline;boots=zeros(500,1);
  for j=1:500,idx=randi(nTrialsRG,nTrialsRG,1);boots(j)=mean(d(idx));end
  diagSlice=squeeze(localDiagRG(ci,si,:,:));
  attemptMean=mean(diagSlice(:,1)); acceptRate=mean(diagSlice(:,2)>0);
  cohFinite=diagSlice(isfinite(diagSlice(:,3)),3);
  if isempty(cohFinite),medC=NaN;else,medC=median(cohFinite);end
  fprintf('LOCAL - EDGE %+5.1fpp CI95 [%+5.1f,%+5.1f]  attempt %.2f accept %.1f%% medianMaxC %.3f\n', ...
   100*mean(d),100*rg_percentile_(boots,2.5),100*rg_percentile_(boots,97.5), ...
   attemptMean,100*acceptRate,medC);
 end
end
outRG=fullfile(rootRG,'evaluation','iq_localized_independent_validation_results.mat');
save(outRG,'seedRG','nTrialsRG','conditionsRG','methodsRG','snrRG','metricsRG','localDiagRG');
fprintf('Saved: %s\n',outRG);
fprintf('CAUTION: retrospective oracle-power scoring is not physical waveform demixing; coherent-source powers are non-additive.\n');

function P=rg_stft_(x,nfft,hop,win,Fs,U)
 nc=floor((numel(x)-nfft)/hop)+1;P=zeros(nfft,nc);
 for k=1:nc
  z=x((k-1)*hop+(1:nfft)).*win;
  P(:,k)=abs(fftshift(fft(z))).^2/(Fs*U);
 end
end
function c=rg_min_cov2_(condition)
 if condition==4,c=0.05;else,c=0.20;end
end
function x=rg_percentile_(a,p)
 a=sort(a(:));idx=1+(numel(a)-1)*p/100;lo=floor(idx);hi=ceil(idx);
 x=a(lo)+(idx-lo)*(a(hi)-a(lo));
end
