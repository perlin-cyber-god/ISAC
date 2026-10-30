%% IQ TONE LS vs PAIRED MULTI-EMITTER BASELINES
% Execute: run('evaluation/run_residual_gated_line_benchmark.m')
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
seedRG=910011;nTrialsRG=60;
conditionsRG={'isolated','separate_simultaneous','cochannel_simultaneous','adjacent_bursts','noise_only'};
methodsRG={'raw_components','time_only_gap0','frequency_gap75k','frequency_gap150k','hybrid_protected','conditional_outlier','edge_guarded','nmf_rank2','spectral_line','residual_gated_line','iq_tone_ls'};
gapsRG=[Inf Inf 75e3 150e3 Inf Inf];timeGapRG=[-1 0 0 0 0 0];
snrRG=[6 12];
nFFT=512;hop=nFFT/4;window=hann(nFFT);U=sum(window.^2);
N=round(5e-3*Fs);nCol=floor((N-nFFT)/hop)+1;
tAxis=((0:nCol-1)*hop+nFFT/2)/Fs;
minCells=6;ng=10;nr=12;pfa=1e-4;
validRows=(ng+nr+1):(nFFT-ng-nr);valid=false(nFFT,nCol);valid(validRows,:)=true;
% Each outcome row: [group count, mixed groups, pure group/source 1, pure group/source 2,
% strict one-to-one success, detected power coverage 1, coverage 2].
metricsRG=nan(numel(conditionsRG),numel(snrRG),numel(methodsRG),nTrialsRG,7);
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
    width=350e3;
    if ci==3,width=400e3;end
    wifi=make_wifi_like(Fs,1.1e-3,width,snrRG(si),sigma2);
    if ci==4
     % Two separated packets with a short idle gap.
     start1=round(1.15e-3*Fs);start2=round(2.55e-3*Fs);
     wifi2=make_wifi_like(Fs,1.1e-3,width,snrRG(si),sigma2);
     source1(start1+(1:numel(wifi)))=wifi;
     source2(start2+(1:numel(wifi2)))=wifi2;
    else
     start1=round(1.65e-3*Fs);
     source1(start1+(1:numel(wifi)))=wifi;
     if ci==2 || ci==3
      if ci==2,toneFreq=330e3;else,toneFreq=40e3;end
      tone=make_hopping_tone(Fs,1e-3,toneFreq,snrRG(si),sigma2);
      start2=start1+round(0.05e-3*Fs);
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
    if strcmp(methodsRG{mi},'iq_tone_ls')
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
fprintf('\n=== Source-aware held-out grouping diagnostic (oracle evaluation only) ===\n');
fprintf('Condition                  SNR  Method                groups mixed strict%%  coverage1%% coverage2%%\n');
for ci=1:numel(conditionsRG)
 for si=1:numel(snrRG)
  for mi=1:numel(methodsRG)
   v=squeeze(metricsRG(ci,si,mi,:,:));
   av=mean(v,1);
   fprintf('%-26s %2d  %-21s %6.2f %5.2f %6.1f    %6.1f   %6.1f\n',...
    conditionsRG{ci},snrRG(si),methodsRG{mi},av(1),av(2),100*av(5),100*av(6),100*av(7));
  end
 end
end
% Paired bootstrap difference in strict reconstruction: frequency 150k minus time-only.
pairedDiffRG=zeros(numel(conditionsRG),numel(snrRG),3);
pairedHybridRG=zeros(numel(conditionsRG),numel(snrRG),3);
pairedConditionalRG=zeros(numel(conditionsRG),numel(snrRG),3);
pairedEdgeRG=zeros(numel(conditionsRG),numel(snrRG),3);
rng(seedRG+88888,'twister');
for ci=1:numel(conditionsRG)
 for si=1:numel(snrRG)
  a=reshape(metricsRG(ci,si,4,:,5),[],1);
  b=reshape(metricsRG(ci,si,2,:,5),[],1);
  d=a-b;B=1000;boot=zeros(B,1);
  for bi=1:B
   draw=randi(nTrialsRG,nTrialsRG,1);
   boot(bi)=mean(d(draw));
  end
  pairedDiffRG(ci,si,:)=[mean(d) rg_percentile_(boot,2.5) rg_percentile_(boot,97.5)];
  fprintf('PAIRED %-26s SNR=%2d: TF150 - time-only strict = %+5.1f pp, bootstrap 95%% [%+5.1f,%+5.1f]\n',...
     conditionsRG{ci},snrRG(si),100*pairedDiffRG(ci,si,1),...
     100*pairedDiffRG(ci,si,2),100*pairedDiffRG(ci,si,3));
 end
end
% Paired hybrid improvement relative to both legacy baselines.
for ci=1:numel(conditionsRG)
 for si=1:numel(snrRG)
  a=reshape(metricsRG(ci,si,5,:,5),[],1);
  b=reshape(metricsRG(ci,si,2,:,5),[],1);
  d=a-b; B=1000;boot=zeros(B,1);
  for bi=1:B,draw=randi(nTrialsRG,nTrialsRG,1);boot(bi)=mean(d(draw));end
  pairedHybridRG(ci,si,:)=[mean(d),rg_percentile_(boot,2.5),rg_percentile_(boot,97.5)];
  fprintf('PAIRED HYBRID %-25s SNR=%2d vs time-only: %+5.1f pp [ %+5.1f,%+5.1f ]\n', ...
   conditionsRG{ci},snrRG(si),100*pairedHybridRG(ci,si,1), ...
   100*pairedHybridRG(ci,si,2),100*pairedHybridRG(ci,si,3));
 end
end
% Conditional splitter, compared with the same paired time-only scenes.
for ci=1:numel(conditionsRG)
 for si=1:numel(snrRG)
  a=reshape(metricsRG(ci,si,6,:,5),[],1);
  b=reshape(metricsRG(ci,si,2,:,5),[],1);
  d=a-b;boot=zeros(1000,1);
  for bi=1:1000, draw=randi(nTrialsRG,nTrialsRG,1);boot(bi)=mean(d(draw));end
  pairedConditionalRG(ci,si,:)=[mean(d),rg_percentile_(boot,2.5),rg_percentile_(boot,97.5)];
  fprintf('PAIRED CONDITIONAL %-23s SNR=%2d vs time-only: %+5.1f pp [%+5.1f,%+5.1f]\n',...
   conditionsRG{ci},snrRG(si),100*pairedConditionalRG(ci,si,1),...
   100*pairedConditionalRG(ci,si,2),100*pairedConditionalRG(ci,si,3));
 end
end
% Paired edge-guarded method vs time-only, on identical scenes.
for ci=1:numel(conditionsRG)
 for si=1:numel(snrRG)
  a=reshape(metricsRG(ci,si,7,:,5),[],1);
  b=reshape(metricsRG(ci,si,2,:,5),[],1);
  d=a-b;boot=zeros(1000,1);
  for bi=1:1000,draw=randi(nTrialsRG,nTrialsRG,1);boot(bi)=mean(d(draw));end
  pairedEdgeRG(ci,si,:)=[mean(d),rg_percentile_(boot,2.5),rg_percentile_(boot,97.5)];
  fprintf('PAIRED EDGE-GUARDED %-20s SNR=%2d vs time-only: %+5.1f pp [%+5.1f,%+5.1f]\n',...
    conditionsRG{ci},snrRG(si),100*pairedEdgeRG(ci,si,1),...
    100*pairedEdgeRG(ci,si,2),100*pairedEdgeRG(ci,si,3));
 end
end
fprintf(['CAUTION: clean-source STFT used ONLY for retrospective attribution. ',...
 'Pure power shares are non-additive for coherent mixtures.\n']);
fprintf(['No classifier or calibrated source identity is included. ',...
 'This is NOT proof of deployable emitter separation.\n']);
pairedNMF=zeros(numel(conditionsRG),numel(snrRG),3);
for ci=1:numel(conditionsRG)
 for si=1:numel(snrRG)
  a=reshape(metricsRG(ci,si,8,:,5),[],1);b=reshape(metricsRG(ci,si,2,:,5),[],1);
  d=a-b;boot=zeros(1000,1);
  for bi=1:1000,draw=randi(nTrialsRG,nTrialsRG,1);boot(bi)=mean(d(draw));end
  pairedNMF(ci,si,:)=[mean(d),rg_percentile_(boot,2.5),rg_percentile_(boot,97.5)];
  fprintf('PAIRED NMF %-24s SNR=%2d vs time-only: %+5.1f pp [%+5.1f,%+5.1f]\n',...
   conditionsRG{ci},snrRG(si),100*pairedNMF(ci,si,1),100*pairedNMF(ci,si,2),100*pairedNMF(ci,si,3));
 end
end
pairedLine=zeros(numel(conditionsRG),numel(snrRG),3);
for ci=1:numel(conditionsRG)
 for si=1:numel(snrRG)
  d=reshape(metricsRG(ci,si,9,:,5),[],1)-reshape(metricsRG(ci,si,7,:,5),[],1);
  boot=zeros(1000,1);
  for bi=1:1000,draw=randi(nTrialsRG,nTrialsRG,1);boot(bi)=mean(d(draw));end
  pairedLine(ci,si,:)=[mean(d),rg_percentile_(boot,2.5),rg_percentile_(boot,97.5)];
  fprintf('PAIRED SPECTRAL LINE %-21s SNR=%2d vs edge-guarded: %+5.1f pp [%+5.1f,%+5.1f]\n',...
   conditionsRG{ci},snrRG(si),100*pairedLine(ci,si,1),100*pairedLine(ci,si,2),100*pairedLine(ci,si,3));
 end
end
pairedGated=zeros(numel(conditionsRG),numel(snrRG),3);
for ci=1:numel(conditionsRG)
 for si=1:numel(snrRG)
  d=reshape(metricsRG(ci,si,10,:,5),[],1)-reshape(metricsRG(ci,si,7,:,5),[],1);
  boot=zeros(1000,1);
  for bi=1:1000,draw=randi(nTrialsRG,nTrialsRG,1);boot(bi)=mean(d(draw));end
  pairedGated(ci,si,:)=[mean(d),rg_percentile_(boot,2.5),rg_percentile_(boot,97.5)];
  fprintf('PAIRED RESIDUAL-GATED %-19s SNR=%2d vs edge: %+5.1f pp [%+5.1f,%+5.1f]\n',...
   conditionsRG{ci},snrRG(si),100*pairedGated(ci,si,1),100*pairedGated(ci,si,2),100*pairedGated(ci,si,3));
 end
end
outRG=fullfile(rootRG,'evaluation','iq_tone_ls_benchmark_results.mat');
save(outRG,'seedRG','nTrialsRG','conditionsRG','methodsRG','snrRG','metricsRG','pairedDiffRG','pairedHybridRG','pairedConditionalRG','pairedEdgeRG','pairedNMF','pairedLine','pairedGated');
for ci=1:numel(conditionsRG)
 for si=1:numel(snrRG)
  a=reshape(metricsRG(ci,si,11,:,5),[],1);
  b=reshape(metricsRG(ci,si,7,:,5),[],1);
  fprintf('IQ_LS vs EDGE %-24s %2ddB: IQ %.1f%% EDGE %.1f%% difference %+.1fpp\n', ...
    conditionsRG{ci},snrRG(si),100*mean(a),100*mean(b),100*mean(a-b));
 end
end
fprintf('Saved: %s\n',outRG);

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
