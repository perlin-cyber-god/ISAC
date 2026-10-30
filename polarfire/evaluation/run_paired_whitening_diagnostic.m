%% Paired target-present / target-absent spectral whitening diagnostic
% Non-deployable ORACLE diagnostic: the pair has shared interference/noise.
% A deployable receiver never observes the target-absent counterfactual.
% Run: run('evaluation/run_paired_whitening_diagnostic.m')
rootPW=fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(rootPW));run(fullfile(rootPW,'config.m'));
FsPW=Fs; Npw=4000;nfftPW=512;hopPW=128;
winPW=hann(nfftPW);Uwp=sum(winPW.^2);
tPW=((0:floor((Npw-nfftPW)/hopPW))*hopPW+nfftPW/2)/FsPW;
fPW=((0:nfftPW-1)'-floor(nfftPW/2))*FsPW/nfftPW;
analysisPW=abs(fPW)<=350e3;
condsPW={'white','white_plus3','colored','reference_tone','colored_reference'};
formsPW={'multitone_350k','qpsk_ofdm_750k'};
snrPW=[0 6 12]; nCalPW=150;nNoisePW=200;nSigPW=60;
% Estimate frequency-dependent noise profile on disjoint nominal AWGN calibration records.
PcalPW=zeros(nfftPW,nCalPW);
for jPW=1:nCalPW
 rng(170000+jPW,'twister'); xPW=noise_pw_(Npw,sigma2,'white',FsPW);
 ppPW=stft_pw_(xPW,nfftPW,hopPW,winPW,FsPW,Uwp);
 PcalPW(:,jPW)=median(ppPW,2);
end
psdPW=median(PcalPW,2);
% Smooth calibration profile slightly to avoid narrow numerical spikes.
psdPW=movmedian(psdPW,9);
psdPW=max(psdPW,max(median(psdPW)*1e-4,realmin));
% Score uses ANALYSIS-band whitened energy. This is not automatic adaptation
% to arbitrary changed colored PSD: calibration profile is deliberately frozen.
calScoresPW=[];
for jPW=1:nCalPW
 rng(172000+jPW,'twister');xPW=noise_pw_(Npw,sigma2,'white',FsPW);
 ppPW=stft_pw_(xPW,nfftPW,hopPW,winPW,FsPW,Uwp);
 scPW=mean(bsxfun(@rdivide,ppPW(analysisPW,:),psdPW(analysisPW)),1);
 calScoresPW=[calScoresPW scPW]; %#ok<AGROW>
end
calScoresPW=sort(calScoresPW);
idxPW=min(numel(calScoresPW),ceil((numel(calScoresPW)+1)*.999));
thresholdPW=calScoresPW(idxPW);
absentRatePW=zeros(numel(condsPW),1); falseCandidatePW=zeros(numel(condsPW),1);
pairedDeltaPW=zeros(numel(condsPW),numel(formsPW),numel(snrPW),nSigPW);
rawHitPW=false(size(pairedDeltaPW));
falseScorePW=cell(numel(condsPW),1);
fprintf('=== Paired target evidence and frozen spectral whitening diagnostic ===\n');
fprintf('Calibration: %d records; threshold %.4g; noise holdouts %d/condition\n',nCalPW,thresholdPW,nNoisePW);
for ciPW=1:numel(condsPW)
 condPW=condsPW{ciPW};
 for jPW=1:nNoisePW
  rng(173000+10000*ciPW+jPW,'twister');
  xPW=noise_pw_(Npw,sigma2,condPW,FsPW);
  ppPW=stft_pw_(xPW,nfftPW,hopPW,winPW,FsPW,Uwp);
  scPW=mean(bsxfun(@rdivide,ppPW(analysisPW,:),psdPW(analysisPW)),1);
  candPW=broadband_frame_spans(scPW,thresholdPW,tPW,nfftPW,FsPW,2);
  absentRatePW(ciPW)=absentRatePW(ciPW)+(size(candPW,1)>0);
  falseCandidatePW(ciPW)=falseCandidatePW(ciPW)+size(candPW,1);
  falseScorePW{ciPW}(jPW)=max(scPW);
 end
 for fiPW=1:numel(formsPW)
  for siPW=1:numel(snrPW)
   for jPW=1:nSigPW
    rng(174000+100000*ciPW+10000*fiPW+1000*siPW+jPW,'twister');
    x0PW=noise_pw_(Npw,sigma2,condPW,FsPW);
    if fiPW==1
      sigPW=make_wifi_like(FsPW,.001,350e3,snrPW(siPW),sigma2);
    else
      sigPW=ofdm_pw_(1000,snrPW(siPW),sigma2);
    end
    x1PW=x0PW;x1PW(1501:2500)=x1PW(1501:2500)+sigPW(:);
    P0PW=stft_pw_(x0PW,nfftPW,hopPW,winPW,FsPW,Uwp);
    P1PW=stft_pw_(x1PW,nfftPW,hopPW,winPW,FsPW,Uwp);
    score0PW=mean(bsxfun(@rdivide,P0PW(analysisPW,:),psdPW(analysisPW)),1);
    score1PW=mean(bsxfun(@rdivide,P1PW(analysisPW,:),psdPW(analysisPW)),1);
    inPW=tPW>=.0015 & tPW<=.0025;
    pairedDeltaPW(ciPW,fiPW,siPW,jPW)=mean(score1PW(inPW)-score0PW(inPW));
    % Actual target-present detector output remains confounded by interference;
    % paired score increment is an oracle-only diagnostic, not deployable Pd.
    c1PW=broadband_frame_spans(score1PW,thresholdPW,tPW,nfftPW,FsPW,2);
    ovPW=max(0,min(c1PW(:,2),.0025)-max(c1PW(:,1),.0015));
    rawHitPW(ciPW,fiPW,siPW,jPW)=any(ovPW>.0002);
   end
  end
 end
 fprintf('%-19s: noise-only P(any) %.3f, candidates/record %.3f\n',condPW,absentRatePW(ciPW)/nNoisePW,falseCandidatePW(ciPW)/nNoisePW);
 for fiPW=1:numel(formsPW)
  for siPW=1:numel(snrPW)
   dPW=reshape(pairedDeltaPW(ciPW,fiPW,siPW,:),[],1);
   fprintf('  %-17s SNR %2d: paired increment mean %+9.3g, >0 %.1f%%, raw temporal hit %.1f%%\n',formsPW{fiPW},snrPW(siPW),mean(dPW),100*mean(dPW>0),100*mean(reshape(rawHitPW(ciPW,fiPW,siPW,:),[],1)));
  end
 end
end
fprintf('WARNING: paired increment uses target-absent COUNTERFACTUAL and MUST NOT be reported as deployable detection.\n');
fprintf('The whitened PSD is calibrated on WHITE noise and FROZEN during evaluation; colored-noise robustness is a test, not an assumption.\n');
outPW=fullfile(rootPW,'evaluation','paired_whitening_diagnostic_results.mat');
save(outPW,'condsPW','formsPW','snrPW','nCalPW','nNoisePW','nSigPW','thresholdPW','psdPW','absentRatePW','falseCandidatePW','pairedDeltaPW','rawHitPW');
fprintf('Saved %s\n',outPW);
function x=noise_pw_(n,p,c,Fs)
 x=sqrt(p/2)*(randn(n,1)+1i*randn(n,1));
 if contains(c,'colored'),x=filter([1 .65],1,x)/sqrt(1+.65^2);end
 if strcmp(c,'white_plus3'),x=x*sqrt(2);end
 if contains(c,'reference_tone')||contains(c,'colored_reference')
  t=(0:n-1)'/Fs;x=x+sqrt(3*p)*exp(1i*(2*pi*420e3*t+2*pi*rand));
 end
end
function P=stft_pw_(x,nfft,hop,w,Fs,U)
 nc=floor((numel(x)-nfft)/hop)+1;P=zeros(nfft,nc);
 for k=1:nc
  v=x((k-1)*hop+(1:nfft)).*w;
  P(:,k)=abs(fftshift(fft(v))).^2/(Fs*U);
 end
end
function s=ofdm_pw_(n,snr,p)
 nf=64;cp=16;ns=ceil(n/(nf+cp));s=zeros(ns*(nf+cp),1);
 ix=mod([-24:-1 1:24],nf)+1;
 for j=1:ns
  q=(2*randi([0,1],numel(ix),1)-1)+1i*(2*randi([0,1],numel(ix),1)-1);
  b=zeros(nf,1);b(ix)=q/sqrt(2);v=ifft(b);
  s((j-1)*(nf+cp)+(1:nf+cp))=[v(end-cp+1:end);v];
 end
 s=s(1:n);s=s*sqrt(p*10^(snr/10)/max(mean(abs(s).^2),eps));
end
