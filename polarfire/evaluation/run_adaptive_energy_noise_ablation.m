%% Fixed-power vs out-of-band normalized broadband energy detector.
% Run: run('evaluation/run_adaptive_energy_noise_ablation.m')
% Five paired methods: OS, fixed energy, adaptive energy, fixed reconciliation,
% adaptive reconciliation. Isolated synthetic bursts; NO source-separation claim.
rootAN=fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(rootAN));run(fullfile(rootAN,'config.m'));
NAN=4000;fftAN=512;hopAN=128;winAN=hann(fftAN);UAN=sum(winAN.^2);
FsAN=Fs;startAN=1500;durAN=1000;
tAN=(((0:floor((NAN-fftAN)/hopAN))*hopAN)+fftAN/2)/FsAN;
analysisBandAN=[-350e3 350e3];
referenceBandsAN=[-480e3 -375e3;375e3 480e3];
% IMPORTANT: Changed from earlier +/-400k band to reserve disjoint noise-only bins.
% 750-kHz waveforms partially exceed the analysis band; they remain test cases.
formsAN={'multitone_350k','qpsk_ofdm_750k'};
shiftAN=[-3 0 3];snrAN=[0 6 12];
nCalAN=300;nTrialsAN=60;nNoiseAN=200;frameTailAN=1e-3;
seedCalAN=910000;seedSigAN=920000;seedNoiseAN=930000;
nFramesAN=numel(tAN); calFixedAN=zeros(1,nCalAN*nFramesAN);
calNormAN=zeros(1,nCalAN*nFramesAN);
for kAN=1:nCalAN
 rng(seedCalAN+kAN,'twister');xAN=awgn_an_(NAN,sigma2);
 PAN=stft_an_(xAN,fftAN,hopAN,winAN,FsAN,UAN);
 eaAN=broadband_energy_frames(PAN,analysisBandAN,FsAN);
 naAN=normalized_broadband_energy_frames(PAN,analysisBandAN,FsAN,referenceBandsAN);
 ixAN=(kAN-1)*nFramesAN+(1:nFramesAN);
 calFixedAN(ixAN)=eaAN;calNormAN(ixAN)=naAN;
end
calFixedAN=sort(calFixedAN);calNormAN=sort(calNormAN);
indAN=min(numel(calFixedAN),ceil((numel(calFixedAN)+1)*(1-frameTailAN)));
thresholdFixedAN=calFixedAN(indAN);thresholdNormAN=calNormAN(indAN);
methodsAN={'OS-gap0','Fixed-energy','Normalized-energy','Fixed-reconciled','Normalized-reconciled'};
nhitAN=zeros(numel(formsAN),numel(shiftAN),numel(snrAN),5);
noneAN=zeros(size(nhitAN));nfalseAN=zeros(numel(shiftAN),5);
falseRecordsAN=zeros(numel(shiftAN),5);
trialsHitAN=false(numel(formsAN),numel(shiftAN),numel(snrAN),5,nTrialsAN);
truthAN=[startAN/FsAN (startAN+durAN)/FsAN];
fprintf('=== Adaptive energy detector noise-uncertainty ablation ===\n');
fprintf('Analysis [%g,%g] kHz; reference bins outside +/-375 kHz\n',analysisBandAN/1e3);
fprintf('Fixed threshold %.5g; normalized threshold %.5g\n',thresholdFixedAN,thresholdNormAN);
fprintf('Calibration %d records, signal %d per point, noise %d per shift.\n',nCalAN,nTrialsAN,nNoiseAN);
for qAN=1:numel(shiftAN)
 npAN=sigma2*10^(shiftAN(qAN)/10);
 for fAN=1:numel(formsAN)
  for sAN=1:numel(snrAN)
   for kAN=1:nTrialsAN
    rng(seedSigAN+100000*qAN+10000*fAN+1000*sAN+kAN,'twister');
    xAN=awgn_an_(NAN,npAN);
    if fAN==1
     sigAN=make_wifi_like(FsAN,durAN/FsAN,350e3,snrAN(sAN),npAN);
    else
     sigAN=ofdm_an_(durAN,snrAN(sAN),npAN);
    end
    xAN(startAN+(1:durAN))=xAN(startAN+(1:durAN))+sigAN(:);
    PAN=stft_an_(xAN,fftAN,hopAN,winAN,FsAN,UAN);
    candAN=candidates_an_(PAN,tAN,fftAN,FsAN,analysisBandAN,referenceBandsAN,thresholdFixedAN,thresholdNormAN);
    for mAN=1:5
     spansAN=candAN{mAN};matchedAN=0;
     if ~isempty(spansAN)
      ovAN=max(0,min(spansAN(:,2),truthAN(2))-max(spansAN(:,1),truthAN(1)));
      matchedAN=nnz(ovAN>0.2*(truthAN(2)-truthAN(1)));
     end
     nhitAN(fAN,qAN,sAN,mAN)=nhitAN(fAN,qAN,sAN,mAN)+(matchedAN>0);
     noneAN(fAN,qAN,sAN,mAN)=noneAN(fAN,qAN,sAN,mAN)+(matchedAN==1);
     trialsHitAN(fAN,qAN,sAN,mAN,kAN)=(matchedAN>0);
    end
   end
  end
 end
 for kAN=1:nNoiseAN
  rng(seedNoiseAN+10000*qAN+kAN,'twister');
  xAN=awgn_an_(NAN,npAN);
  PAN=stft_an_(xAN,fftAN,hopAN,winAN,FsAN,UAN);
  candAN=candidates_an_(PAN,tAN,fftAN,FsAN,analysisBandAN,referenceBandsAN,thresholdFixedAN,thresholdNormAN);
  for mAN=1:5
   countAN=size(candAN{mAN},1);
   nfalseAN(qAN,mAN)=nfalseAN(qAN,mAN)+countAN;
   falseRecordsAN(qAN,mAN)=falseRecordsAN(qAN,mAN)+(countAN>0);
  end
 end
 fprintf('Noise shift %+d dB: mean false candidates/4ms ',shiftAN(qAN));
 fprintf('%6.3f ',nfalseAN(qAN,:)/nNoiseAN);fprintf('\n');
end
fprintf('\nWaveform           Shift SNR | OS  Fixed  Normalized  FixedRec  NormRec  (Pd%%)\n');
for fAN=1:numel(formsAN)
 for qAN=1:numel(shiftAN)
  for sAN=1:numel(snrAN)
   rowAN=100*reshape(nhitAN(fAN,qAN,sAN,:),1,5)/nTrialsAN;
   fprintf('%-18s %+3d %3d | %5.1f %6.1f %8.1f %9.1f %8.1f\n',formsAN{fAN},shiftAN(qAN),snrAN(sAN),rowAN);
  end
 end
end
fprintf('\nIMPORTANT: reference bands assumed signal-free. Evaluation is TEMPORAL only.\n');
fprintf('Noises vary power but remain white; no interferer/colored-noise tests.\n');
fprintf('Zero positives in 200 trials => upper 95%% event Pfa ~1.49%%.\n');
outputAN=fullfile(rootAN,'evaluation','adaptive_energy_noise_ablation_results.mat');
save(outputAN,'formsAN','shiftAN','snrAN','methodsAN','nCalAN','nTrialsAN','nNoiseAN',...
 'analysisBandAN','referenceBandsAN','thresholdFixedAN','thresholdNormAN','frameTailAN',...
 'nhitAN','noneAN','nfalseAN','falseRecordsAN','trialsHitAN',...
 'seedCalAN','seedSigAN','seedNoiseAN');
fprintf('Saved: %s\n',outputAN);

function x=awgn_an_(N,p)
 x=sqrt(p/2)*(randn(N,1)+1i*randn(N,1));
end
function P=stft_an_(iq,nfft,hop,win,Fs,U)
 nc=floor((numel(iq)-nfft)/hop)+1;P=zeros(nfft,nc);
 for c=1:nc
  seg=iq((c-1)*hop+(1:nfft)).*win;
  P(:,c)=abs(fftshift(fft(seg))).^2/(Fs*U);
 end
end
function out=candidates_an_(P,t,nfft,Fs,band,refBands,fixedThr,normThr)
 [~,os]=cfar_pair_spectrogram(P,10,12,1e-4);
 a=temporal_merge_cfar_regions(os,t,nfft,Fs,6,0);
 eb=broadband_energy_frames(P,band,Fs);
 nb=normalized_broadband_energy_frames(P,band,Fs,refBands);
 b=broadband_frame_spans(eb,fixedThr,t,nfft,Fs,2);
 c=broadband_frame_spans(nb,normThr,t,nfft,Fs,2);
 d=reconcile_dual_candidates(a,b,.20);
 e=reconcile_dual_candidates(a,c,.20);
 out={a,b,c,d,e};
end
function sig=ofdm_an_(n,snrDb,noisePower)
 nfft=64;cp=16;nsym=ceil(n/(nfft+cp));sig=zeros(nsym*(nfft+cp),1);
 ix=mod([-24:-1 1:24],nfft)+1;
 for k=1:nsym
  q=(2*randi([0,1],numel(ix),1)-1)+1i*(2*randi([0,1],numel(ix),1)-1);
  bins=zeros(nfft,1);bins(ix)=q/sqrt(2);tt=ifft(bins);
  sig((k-1)*(nfft+cp)+(1:nfft+cp))=[tt(end-cp+1:end);tt];
 end
 sig=sig(1:n);sig=sig*sqrt(noisePower*10^(snrDb/10)/max(mean(abs(sig).^2),eps));
end
