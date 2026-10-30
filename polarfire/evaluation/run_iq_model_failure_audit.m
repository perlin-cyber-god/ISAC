%% IQ model failure audit — intentionally diagnostic, NOT a separator performance claim.
% Estimate why the stationary-tone LS model never produces valid emitter groups.
% Ground truth is used only in the retrospective diagnostic columns.
root=fileparts(fileparts(mfilename('fullpath')));addpath(genpath(root));
run(fullfile(root,'config.m'));
FsLocal=Fs; nfft=512;hop=nfft/4;w=hann(nfft);U=sum(w.^2);
N=round(5e-3*FsLocal);T=floor((N-nfft)/hop)+1;
tAxis=((0:T-1)*hop+nfft/2)/FsLocal;
ng=10;nr=12;pfa=1e-4;minCells=6;
conds={'isolated','separate_simultaneous','cochannel_simultaneous','adjacent_bursts','noise_only'};
snrs=[6 12];nTrial=40; seed=1951001;
rows=struct('condition',{},'snr',{},'trial',{},'numGroups',{},'attempted',{},'accepted',{}, ...
 'rejectedCoherence',{},'rejectedResidual',{},'rejectedPixels',{}, ...
 'bestCoherence',{},'bestPeakRatio',{},'estimatedFrequency',{}, ...
 'oracleToneCoherence',{},'oracleToneFrequency',{},'oracleTonePresent',{});
for ci=1:numel(conds)
 for si=1:numel(snrs)
  for ti=1:nTrial
   rng(seed+ci*100000+si*10000+ti,'twister');
   s1=zeros(N,1);s2=zeros(N,1);tonePresent=false;trueF=NaN;trueStart=NaN;trueLength=NaN;
   if ci~=5
    width=350e3;if ci==3,width=400e3;end
    wifi=make_wifi_like(FsLocal,1.1e-3,width,snrs(si),sigma2);
    if ci==4
     wifi2=make_wifi_like(FsLocal,1.1e-3,width,snrs(si),sigma2);
     q1=round(1.15e-3*FsLocal);q2=round(2.55e-3*FsLocal);
     s1(q1+(1:numel(wifi)))=wifi;s2(q2+(1:numel(wifi2)))=wifi2;
    else
     q1=round(1.65e-3*FsLocal);s1(q1+(1:numel(wifi)))=wifi;
     if ci==2||ci==3
      trueF=330e3;if ci==3,trueF=40e3;end
      tone=make_hopping_tone(FsLocal,1e-3,trueF,snrs(si),sigma2);
      q2=q1+round(0.05e-3*FsLocal);s2(q2+(1:numel(tone)))=tone;
      tonePresent=true;trueStart=q2+1;trueLength=numel(tone);
     end
    end
   end
   noise=sqrt(sigma2/2)*(randn(N,1)+1i*randn(N,1));x=noise+s1+s2;
   p=stft_audit_(x,nfft,hop,w,FsLocal,U);
   [~,mask]=cfar_pair_spectrogram(p,ng,nr,pfa);
   [g,d]=iq_tone_residual_groups(x,p,mask,tAxis,nfft,FsLocal,minCells);
   oracleC=NaN;
   if tonePresent
    % Diagnostic oracle window; never supplied to the detector.
    seg=x(trueStart+(0:trueLength-1));n=(0:trueLength-1)';
    b=exp(1i*2*pi*trueF*n/FsLocal);
    train=mod(n,2)==0;valid=~train;
    amplitude=mean(seg(train).*conj(b(train)));
    oracleC=1-sum(abs(seg(valid)-amplitude*b(valid)).^2)/max(sum(abs(seg(valid)).^2),eps);
   end
   r.condition=conds{ci};r.snr=snrs(si);r.trial=ti;r.numGroups=numel(g);
   r.attempted=d.attempted;r.accepted=d.accepted;
   r.rejectedCoherence=d.rejectedCoherence;r.rejectedResidual=d.rejectedResidual;r.rejectedPixels=d.rejectedPixels;
   r.bestCoherence=NaN;r.bestPeakRatio=NaN;r.estimatedFrequency=NaN;
   if ~isempty(d.coherence)
    [r.bestCoherence,k]=max(d.coherence);r.estimatedFrequency=d.freqHz(k);r.bestPeakRatio=d.peakRatio(k);
   end
   r.oracleToneCoherence=oracleC;r.oracleToneFrequency=trueF;r.oracleTonePresent=tonePresent;
   rows(end+1)=r; %#ok<SAGROW>
  end
  subset=rows(end-nTrial+1:end);
  attempts=[subset.attempted];accepts=[subset.accepted];
  fprintf('%-25s %2ddB: attempted %.2f, accepted %.2f, rejectCoherence %.2f, rejectResidual %.2f, rejectPixels %.2f\n', ...
   conds{ci},snrs(si),mean(attempts),mean(accepts),mean([subset.rejectedCoherence]),mean([subset.rejectedResidual]),mean([subset.rejectedPixels]));
  a=[subset.bestCoherence];a=a(isfinite(a)); if ~isempty(a),fprintf('  fitted coherence median %.3f, max %.3f\n',median(a),max(a));end
  a=[subset.oracleToneCoherence];a=a(isfinite(a));if ~isempty(a),fprintf('  DIAGNOSTIC true-tone-window coherence median %.3f, max %.3f (oracle only)\n',median(a),max(a));end
 end
end
out=fullfile(root,'evaluation','iq_model_failure_audit_results.mat');
save(out,'rows','seed','nTrial','conds','snrs');
try
 writetable(struct2table(rows),fullfile(root,'evaluation','iq_model_failure_audit_results.csv'));
catch ex
 fprintf('CSV export not available: %s\n',ex.message);
end
fprintf('Saved: %s\n',out);
fprintf('CAUTION: oracle columns are retrospective only. This script does not prove emitter separation.\n');
function P=stft_audit_(x,nfft,hop,w,fs,U)
 nframes=floor((numel(x)-nfft)/hop)+1;P=zeros(nfft,nframes);
 for k=1:nframes
  v=x((k-1)*hop+(1:nfft));q=fftshift(fft(v.*w,nfft));P(:,k)=abs(q).^2/(fs*U);
 end
end
