%% PIECEWISE PSD EXPERIMENT -- whole-record vs locally adaptive noise spectra
% MATLAB R2019b+; synthetic independent holds. Neither algorithm uses target
% location or a target-absent signal. Batch processing; not deployable streaming.
rootPW=fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(rootPW)); run(fullfile(rootPW,'config.m'));
FsPW=Fs; N_PW=4000; nfftPW=512; hopPW=128; wPW=hann(nfftPW);
UPW=sum(wPW.^2); fPW=((0:nfftPW-1)'-nfftPW/2)*FsPW/nfftPW;
bandPW=abs(fPW)<=350e3;
tPW=((0:floor((N_PW-nfftPW)/hopPW))*hopPW+nfftPW/2)/FsPW;
methodsPW={'whole_record','half_record'}; backgroundsPW={'white','plus3','colored','colored_plus3','step_noise'};
formsPW={'multitone','ofdm'}; occPW=[.25 .50 .75 .90 1]; snrPW=[0 6];
nCalPW=250;nNoisePW=200;nSignalPW=40;
thresholdPW=zeros(1,2);
calMaxPW=zeros(nCalPW,2);
for jPW=1:nCalPW
 rng(981000+jPW,'twister');
 Ppw=psd_pw_(noise_pw_(N_PW,sigma2,'white'),nfftPW,hopPW,wPW,FsPW,UPW);
 for mPW=1:2
  scPW=score_pw_(Ppw,bandPW,mPW);
  calMaxPW(jPW,mPW)=max(scPW);
 end
end
thresholdPW=prctile(calMaxPW,99,1);
shapePW=[numel(backgroundsPW) 2 numel(formsPW) numel(occPW) numel(snrPW)];
recallPW=zeros(shapePW);onePW=zeros(shapePW);
noiseAnyPW=zeros(numel(backgroundsPW),2);noiseCandPW=zeros(numel(backgroundsPW),2);
for cPW=1:numel(backgroundsPW)
 for jPW=1:nNoisePW
  rng(982000+cPW*10000+jPW,'twister');
  Ppw=psd_pw_(noise_pw_(N_PW,sigma2,backgroundsPW{cPW}),nfftPW,hopPW,wPW,FsPW,UPW);
  for mPW=1:2
   scPW=score_pw_(Ppw,bandPW,mPW);
   spansPW=broadband_frame_spans(scPW,thresholdPW(mPW),tPW,nfftPW,FsPW,2);
   noiseAnyPW(cPW,mPW)=noiseAnyPW(cPW,mPW)+~isempty(spansPW);
   noiseCandPW(cPW,mPW)=noiseCandPW(cPW,mPW)+size(spansPW,1);
  end
 end
 for fwPW=1:2
  for ocPW=1:numel(occPW)
   durPW=round(N_PW*occPW(ocPW));
   for sPW=1:numel(snrPW)
    hitPW=zeros(1,2);oneHitPW=zeros(1,2);
    for jPW=1:nSignalPW
     rng(983000+cPW*100000+fwPW*10000+ocPW*1000+sPW*100+jPW,'twister');
     xPW=noise_pw_(N_PW,sigma2,backgroundsPW{cPW});
     if durPW==N_PW, startPW=1; else, startPW=randi([1,N_PW-durPW+1]);end
     if fwPW==1
      sigPW=make_wifi_like(FsPW,durPW/FsPW,350e3,snrPW(sPW),sigma2);
     else
      sigPW=ofdm_pw_(durPW,snrPW(sPW),sigma2);
     end
     xPW(startPW:startPW+durPW-1)=xPW(startPW:startPW+durPW-1)+sigPW(:);
     Ppw=psd_pw_(xPW,nfftPW,hopPW,wPW,FsPW,UPW);
     begPW=(startPW-1)/FsPW;finPW=(startPW+durPW-1)/FsPW;
     for mPW=1:2
      scPW=score_pw_(Ppw,bandPW,mPW);
      spansPW=broadband_frame_spans(scPW,thresholdPW(mPW),tPW,nfftPW,FsPW,2);
      if isempty(spansPW),nhPW=0;
      else
       overlapPW=max(0,min(spansPW(:,2),finPW)-max(spansPW(:,1),begPW));
       nhPW=sum(overlapPW>=max(.00015,.2*(finPW-begPW)));
      end
      hitPW(mPW)=hitPW(mPW)+(nhPW>=1);oneHitPW(mPW)=oneHitPW(mPW)+(nhPW==1);
     end
    end
    recallPW(cPW,:,fwPW,ocPW,sPW)=100*hitPW/nSignalPW;
    onePW(cPW,:,fwPW,ocPW,sPW)=100*oneHitPW/nSignalPW;
   end
  end
 end
 fprintf('Finished %s\n',backgroundsPW{cPW});
end
noiseAnyPW=noiseAnyPW/nNoisePW;noiseCandPW=noiseCandPW/nNoisePW;
fprintf('\n=== Whole-record vs half-record PSD (batch, exploratory) ===\n');
fprintf('Independent white-noise calibration %d records; thresholds: %.4f, %.4f\n',nCalPW,thresholdPW);
for cPW=1:numel(backgroundsPW)
 fprintf('%-16s false record P(any): whole %.3f half %.3f | candidates/record: %.3f %.3f\n', ...
  backgroundsPW{cPW},noiseAnyPW(cPW,1),noiseAnyPW(cPW,2),noiseCandPW(cPW,1),noiseCandPW(cPW,2));
 for fwPW=1:2
  for sPW=1:numel(snrPW)
   fprintf(' %-10s SNR %2d: occupancy ',formsPW{fwPW},snrPW(sPW));fprintf('%3.0f ',occPW*100);fprintf('\n');
   fprintf('   whole Pd:');fprintf(' %5.1f',squeeze(recallPW(cPW,1,fwPW,:,sPW)));fprintf('\n');
   fprintf('   half  Pd:');fprintf(' %5.1f',squeeze(recallPW(cPW,2,fwPW,:,sPW)));fprintf('\n');
   fprintf('   whole one:');fprintf(' %5.1f',squeeze(onePW(cPW,1,fwPW,:,sPW)));fprintf('\n');
   fprintf('   half  one:');fprintf(' %5.1f',squeeze(onePW(cPW,2,fwPW,:,sPW)));fprintf('\n');
  end
 end
end
fprintf('CAUTION: scoring uses temporal overlap, not source identity. 100%% occupancy boundaries are censored.\n');
fprintf('Half-record estimation may suppress persistent emissions; no method is assumed superior.\n');
outPW=fullfile(rootPW,'evaluation','piecewise_psd_ablation_results.mat');
save(outPW,'thresholdPW','calMaxPW','noiseAnyPW','noiseCandPW','recallPW','onePW','backgroundsPW','formsPW','occPW','snrPW','nCalPW','nNoisePW','nSignalPW');
fprintf('Saved %s\n',outPW);

function score=score_pw_(P,band,method)
 n=size(P,2);score=zeros(1,n);
 if method==1
  q=prctile(P,20,2);q=movmedian(q,9);
  q=max(q,max(median(q)*1e-4,realmin));
  score=mean(bsxfun(@rdivide,P(band,:),q(band)),1);
 else
  segments={1:floor(n/2),floor(n/2)+1:n};
  for z=1:2
   col=segments{z};q=prctile(P(:,col),20,2);q=movmedian(q,9);
   q=max(q,max(median(q)*1e-4,realmin));
   score(col)=mean(bsxfun(@rdivide,P(band,col),q(band)),1);
  end
 end
end
function x=noise_pw_(n,p,kind)
 x=sqrt(p/2)*(randn(n,1)+1i*randn(n,1));
 if contains(kind,'colored'),x=filter([1 .65],1,x)/sqrt(1+.65^2);end
 if contains(kind,'plus3'),x=x*sqrt(2);end
 if strcmp(kind,'step_noise'),x(floor(n/2)+1:end)=x(floor(n/2)+1:end)*sqrt(2);end
end
function P=psd_pw_(x,nfft,hop,w,fs,U)
 ncols=floor((numel(x)-nfft)/hop)+1;P=zeros(nfft,ncols);
 for k=1:ncols
  v=x((k-1)*hop+(1:nfft)).*w;
  P(:,k)=abs(fftshift(fft(v))).^2/(fs*U);
 end
end
function v=ofdm_pw_(n,snr,p)
 nf=64;cp=16;ns=ceil(n/(nf+cp));v=zeros(ns*(nf+cp),1);
 idx=mod([-24:-1 1:24],nf)+1;
 for j=1:ns
  q=((2*randi([0,1],numel(idx),1)-1)+1i*(2*randi([0,1],numel(idx),1)-1))/sqrt(2);
  b=zeros(nf,1);b(idx)=q;u=ifft(b);
  v((j-1)*(nf+cp)+(1:nf+cp))=[u(end-cp+1:end);u];
 end
 v=v(1:n);v=v*sqrt(p*10^(snr/10)/max(mean(abs(v).^2),eps));
end
