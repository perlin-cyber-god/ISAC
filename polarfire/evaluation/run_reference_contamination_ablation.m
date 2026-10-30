%% Reference-band contamination and colored-noise stress test.
% Run from project root: run('evaluation/run_reference_contamination_ablation.m')
% Isolated 1ms events; results are temporal detection only.
% IMPORTANT: Same reference contamination is present in signal and noise-only
% held-out scenes. Thresholds are calibrated ONLY on clean nominal AWGN.
rootRC=fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(rootRC)); run(fullfile(rootRC,'config.m'));
FsRC=Fs; Nrc=4000; nfftRC=512; hopRC=128; winRC=hann(nfftRC);
URC=sum(winRC.^2); tRC=((0:floor((Nrc-nfftRC)/hopRC))*hopRC+nfftRC/2)/FsRC;
analysisRC=[-350e3 350e3]; refRC=[-480e3 -375e3;375e3 480e3];
conditionsRC={'white_nominal','white_plus3dB','colored_noise','reference_tone','colored_plus_reference_tone'};
formsRC={'multitone_350k','qpsk_ofdm_750k'};
snrRC=[0 6 12]; nCalRC=300;nNoiseRC=200;nSigRC=60;
seedCalRC=1210000;seedNoiseRC=1220000;seedSigRC=1230000;
frameTailRC=1e-3; truthRC=[.0015 .0025];
calFixRC=[];calNormRC=[];
for k=1:nCalRC
 rng(seedCalRC+k,'twister');
 x=noise_rc_(Nrc,sigma2,'white_nominal',FsRC);
 P=stft_rc_(x,nfftRC,hopRC,winRC,FsRC,URC);
 calFixRC=[calFixRC broadband_energy_frames(P,analysisRC,FsRC)]; %#ok<AGROW>
 calNormRC=[calNormRC normalized_broadband_energy_frames(P,analysisRC,FsRC,refRC)]; %#ok<AGROW>
end
calFixRC=sort(calFixRC);calNormRC=sort(calNormRC);
ixRC=min(numel(calFixRC),ceil((numel(calFixRC)+1)*(1-frameTailRC)));
fixThrRC=calFixRC(ixRC); normThrRC=calNormRC(ixRC);
methodsRC={'OS','fixed_energy','normalized_energy','OS_fixed_reconciled','OS_normalized_reconciled'};
pdRC=zeros(numel(conditionsRC),numel(formsRC),numel(snrRC),5);
falseEventsRC=zeros(numel(conditionsRC),5);
falseCandidateRC=zeros(numel(conditionsRC),5);
matchedOneRC=zeros(size(pdRC));
indivRC=false(numel(conditionsRC),numel(formsRC),numel(snrRC),5,nSigRC);
fprintf('=== Independent reference-contamination / colored-noise ablation ===\n');
fprintf('Calibrate on %d white-noise records; fixed %.5g, normalized %.5g\n',nCalRC,fixThrRC,normThrRC);
fprintf('%d independent noise records/condition; %d paired signal trials/point\n',nNoiseRC,nSigRC);
for ci=1:numel(conditionsRC)
 name=conditionsRC{ci};
 for k=1:nNoiseRC
  rng(seedNoiseRC+10000*ci+k,'twister');
  x=noise_rc_(Nrc,sigma2,name,FsRC);
  P=stft_rc_(x,nfftRC,hopRC,winRC,FsRC,URC);
  candidates=candidates_rc_(P,tRC,nfftRC,FsRC,analysisRC,refRC,fixThrRC,normThrRC);
  for m=1:5
   count=size(candidates{m},1);
   falseEventsRC(ci,m)=falseEventsRC(ci,m)+(count>0);
   falseCandidateRC(ci,m)=falseCandidateRC(ci,m)+count;
  end
 end
 fprintf('\n%-27s | false-event records [OS Fix Norm FixRec NormRec] = ',name);
 fprintf('%.3f ',falseEventsRC(ci,:)/nNoiseRC); fprintf('\n');
 for fi=1:numel(formsRC)
  for si=1:numel(snrRC)
   for k=1:nSigRC
    rng(seedSigRC+100000*ci+10000*fi+1000*si+k,'twister');
    x=noise_rc_(Nrc,sigma2,name,FsRC);
    % Signal SNR references thermal noise, NOT reference-band interference power.
    noisePow=sigma2;
    if strcmp(name,'white_plus3dB'), noisePow=2*sigma2; end
    if fi==1
     sig=make_wifi_like(FsRC,.001,350e3,snrRC(si),noisePow);
    else
     sig=ofdm_rc_(1000,snrRC(si),noisePow);
    end
    x(1501:2500)=x(1501:2500)+sig(:);
    P=stft_rc_(x,nfftRC,hopRC,winRC,FsRC,URC);
    candidates=candidates_rc_(P,tRC,nfftRC,FsRC,analysisRC,refRC,fixThrRC,normThrRC);
    for m=1:5
     spans=candidates{m}; hits=0;
     if ~isempty(spans)
      overlaps=max(0,min(spans(:,2),truthRC(2))-max(spans(:,1),truthRC(1)));
      hits=nnz(overlaps>0.2*(truthRC(2)-truthRC(1)));
     end
     pdRC(ci,fi,si,m)=pdRC(ci,fi,si,m)+(hits>0);
     matchedOneRC(ci,fi,si,m)=matchedOneRC(ci,fi,si,m)+(hits==1);
     indivRC(ci,fi,si,m,k)=(hits>0);
    end
   end
   vals=100*reshape(pdRC(ci,fi,si,:),1,5)/nSigRC;
   fprintf('  %-17s SNR %+2ddB: OS %5.1f Fixed %5.1f Norm %5.1f FixRec %5.1f NormRec %5.1f\n',formsRC{fi},snrRC(si),vals);
  end
 end
end
fprintf('\nLimitations: time-only truth association; narrowband interferer may contaminate reference;\n');
fprintf('colored noise simulated with a two-tap FIR, not a measured RF noise spectrum.\n');
fprintf('Interferer amplitude is fixed relative to nominal noise. No emitter separation assessed.\n');
outputRC=fullfile(rootRC,'evaluation','reference_contamination_ablation_results.mat');
save(outputRC,'conditionsRC','formsRC','snrRC','methodsRC','nCalRC','nNoiseRC','nSigRC',...
 'fixThrRC','normThrRC','analysisRC','refRC','pdRC','matchedOneRC','falseEventsRC',...
 'falseCandidateRC','indivRC','seedCalRC','seedNoiseRC','seedSigRC','frameTailRC');
fprintf('Saved %s\n',outputRC);

function x=noise_rc_(n,p,condition,Fs)
 x=sqrt(p/2)*(randn(n,1)+1i*randn(n,1));
 if contains(condition,'colored')
  x=filter([1 .65],1,x)/sqrt(1+.65^2);
 end
 if strcmp(condition,'white_plus3dB')
  x=x*sqrt(2);
 end
 if contains(condition,'reference_tone')
  tt=(0:n-1)'/Fs;
  % Strong CW interferer in positive noise-reference band (+420kHz).
  x=x+sqrt(3*p)*exp(1i*(2*pi*420e3*tt+2*pi*rand));
 end
end
function P=stft_rc_(iq,nfft,hop,win,Fs,U)
 nc=floor((numel(iq)-nfft)/hop)+1;P=zeros(nfft,nc);
 for col=1:nc
  seg=iq((col-1)*hop+(1:nfft)).*win;
  P(:,col)=abs(fftshift(fft(seg))).^2/(Fs*U);
 end
end
function out=candidates_rc_(P,t,nfft,Fs,band,refs,ft,nt)
 [~,os]=cfar_pair_spectrogram(P,10,12,1e-4);
 a=temporal_merge_cfar_regions(os,t,nfft,Fs,6,0);
 f=broadband_energy_frames(P,band,Fs);
 n=normalized_broadband_energy_frames(P,band,Fs,refs);
 b=broadband_frame_spans(f,ft,t,nfft,Fs,2);
 c=broadband_frame_spans(n,nt,t,nfft,Fs,2);
 out={a,b,c,reconcile_dual_candidates(a,b,.2),reconcile_dual_candidates(a,c,.2)};
end
function sig=ofdm_rc_(n,snrDb,noisePower)
 nf=64;cp=16;ns=ceil(n/(nf+cp));sig=zeros(ns*(nf+cp),1);
 ix=mod([-24:-1 1:24],nf)+1;
 for j=1:ns
  q=(2*randi([0,1],numel(ix),1)-1)+1i*(2*randi([0,1],numel(ix),1)-1);
  bins=zeros(nf,1);bins(ix)=q/sqrt(2);tt=ifft(bins);
  sig((j-1)*(nf+cp)+(1:nf+cp))=[tt(end-cp+1:end);tt];
 end
 sig=sig(1:n);sig=sig*sqrt(noisePower*10^(snrDb/10)/max(mean(abs(sig).^2),eps));
end
