%% Dual-branch noise uncertainty + conservative candidate reconciliation
% Run: run('evaluation/run_dual_branch_stress.m')
% Synthetic isolated events + simultaneous-event ambiguity counterexample.
% No source labels enter either detector or candidate reconciliation.
rootDS=fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(rootDS));run(fullfile(rootDS,'config.m'));
test_reconcile_dual_candidates();
NDS=4000;NfftDS=512;hopDS=128;winDS=hann(NfftDS);UDS=sum(winDS.^2);
startsDS=1500;durationDS=1000; tDS=(((0:floor((NDS-NfftDS)/hopDS))*hopDS)+NfftDS/2)/Fs;
formsDS={'multitone_350k','qpsk_ofdm_750k'};
snrDS=[0 6 12];noiseShiftDS=[-3 0 3];
nCalDS=300;nTrialsDS=60;nNoiseDS=200;
seedCalDS=810000;seedSignalDS=820000;seedNoiseDS=830000;
frameTailDS=1e-3;bandDS=[-400e3 400e3];
minFramesDS=2;guardDS=10;refDS=12;designPfaDS=1e-4;minCellsDS=6;
methodsDS={'OS-gap0','Energy','Raw-union','Reconciled'};
% Threshold calibration at FIXED NOMINAL noise power.
calScoresDS=zeros(1,nCalDS*numel(tDS));cursorDS=0;
for iDS=1:nCalDS
 rng(seedCalDS+iDS,'twister'); xDS=complex_awgn_ds_(NDS,sigma2);
 PDS=stft_ds_(xDS,NfftDS,hopDS,winDS,Fs,UDS);
 scoresDS=broadband_energy_frames(PDS,bandDS,Fs);
 calScoresDS(cursorDS+(1:numel(scoresDS)))=scoresDS;cursorDS=cursorDS+numel(scoresDS);
end
calScoresDS=sort(calScoresDS);
indexDS=min(numel(calScoresDS),ceil((numel(calScoresDS)+1)*(1-frameTailDS)));
thresholdDS=calScoresDS(indexDS);
% hit, exactly-one-matched, number candidates on paired records
nHitDS=zeros(numel(formsDS),numel(snrDS),numel(noiseShiftDS),4);
nOneDS=zeros(size(nHitDS));nCandDS=zeros(size(nHitDS));
hitTrialsDS=false(numel(formsDS),numel(snrDS),numel(noiseShiftDS),4,nTrialsDS);
falseEventsDS=zeros(numel(noiseShiftDS),4);falseRecordDS=zeros(numel(noiseShiftDS),4);
ambiguousDS=zeros(numel(noiseShiftDS),4);
fprintf('=== Dual-branch noise uncertainty / candidate reconciliation ===\n');
fprintf('Calibration nominal noise: %d records; fixed threshold %.6g\n',nCalDS,thresholdDS);
fprintf('Paired signals: %d trials/point; noise holdouts: %d/shift\n',nTrialsDS,nNoiseDS);
for qDS=1:numel(noiseShiftDS)
 shiftDS=noiseShiftDS(qDS);actualNoiseDS=sigma2*10^(shiftDS/10);
 for fDS=1:numel(formsDS)
  for sDS=1:numel(snrDS)
   for kDS=1:nTrialsDS
    rng(seedSignalDS+100000*qDS+10000*fDS+1000*sDS+kDS,'twister');
    xDS=complex_awgn_ds_(NDS,actualNoiseDS);
    if fDS==1
     sigDS=make_wifi_like(Fs,durationDS/Fs,350e3,snrDS(sDS),actualNoiseDS);
    else
     sigDS=ofdm_ds_(durationDS,snrDS(sDS),actualNoiseDS);
    end
    xDS(startsDS+(1:durationDS))=xDS(startsDS+(1:durationDS))+sigDS(:);
    PDS=stft_ds_(xDS,NfftDS,hopDS,winDS,Fs,UDS);
    candidatesDS=get_candidates_ds_(PDS,tDS,NfftDS,Fs,thresholdDS,bandDS,minFramesDS,guardDS,refDS,designPfaDS,minCellsDS);
    truthDS=[startsDS/Fs (startsDS+durationDS)/Fs];
    for mDS=1:4
     spanDS=candidatesDS{mDS}; nmDS=0;
     if ~isempty(spanDS)
      overlapDS=max(0,min(spanDS(:,2),truthDS(2))-max(spanDS(:,1),truthDS(1)));
      nmDS=nnz(overlapDS>.20*(truthDS(2)-truthDS(1)));
     end
     nHitDS(fDS,sDS,qDS,mDS)=nHitDS(fDS,sDS,qDS,mDS)+(nmDS>0);
     nOneDS(fDS,sDS,qDS,mDS)=nOneDS(fDS,sDS,qDS,mDS)+(nmDS==1);
     nCandDS(fDS,sDS,qDS,mDS)=nCandDS(fDS,sDS,qDS,mDS)+size(spanDS,1);
     hitTrialsDS(fDS,sDS,qDS,mDS,kDS)=nmDS>0;
    end
   end
  end
 end
 for kDS=1:nNoiseDS
  rng(seedNoiseDS+10000*qDS+kDS,'twister');
  xDS=complex_awgn_ds_(NDS,actualNoiseDS);
  PDS=stft_ds_(xDS,NfftDS,hopDS,winDS,Fs,UDS);
  candidatesDS=get_candidates_ds_(PDS,tDS,NfftDS,Fs,thresholdDS,bandDS,minFramesDS,guardDS,refDS,designPfaDS,minCellsDS);
  for mDS=1:4
   nDS=size(candidatesDS{mDS},1);
   falseEventsDS(qDS,mDS)=falseEventsDS(qDS,mDS)+nDS;
   falseRecordDS(qDS,mDS)=falseRecordDS(qDS,mDS)+(nDS>0);
  end
 end
 fprintf('Noise shift %+d dB: false events per 4ms record [OS Energy Union Reconciled] = ',shiftDS);
 fprintf('%.3f ',falseEventsDS(qDS,:)/nNoiseDS);fprintf('\n');
end
fprintf('\nWaveform           Noise  SNR | OS Pd Energy Pd Union Pd Reconciled Pd | Union one Reconciled one\n');
for fDS=1:numel(formsDS)
 for qDS=1:numel(noiseShiftDS)
  for sDS=1:numel(snrDS)
   pdDS=100*reshape(nHitDS(fDS,sDS,qDS,:),1,4)/nTrialsDS;
   oneDS=100*reshape(nOneDS(fDS,sDS,qDS,:),1,4)/nTrialsDS;
   fprintf('%-18s %+3d   %2d | %5.1f %6.1f %7.1f %13.1f | %9.1f %14.1f\n',...
    formsDS{fDS},noiseShiftDS(qDS),snrDS(sDS),pdDS,oneDS(3),oneDS(4));
  end
 end
end
fprintf('\nIMPORTANT: threshold calibrated at nominal noise only, noise shifts affect absolute power.\n');
fprintf('Event matching is TEMPORAL only. Exactly one matching candidate is not correct source separation.\n');
fprintf('0 noise-only false records from %d implies a one-sided 95%% upper bound ~%.3f.\n',nNoiseDS,1-.05^(1/nNoiseDS));
outputDS=fullfile(rootDS,'evaluation','dual_branch_stress_results.mat');
save(outputDS,'formsDS','snrDS','noiseShiftDS','nCalDS','nTrialsDS','nNoiseDS','thresholdDS','bandDS','frameTailDS','methodsDS','nHitDS','nOneDS','nCandDS','hitTrialsDS','falseEventsDS','falseRecordDS','seedCalDS','seedSignalDS','seedNoiseDS');
fprintf('Saved: %s\n',outputDS);

function x=complex_awgn_ds_(N,power)
 x=sqrt(power/2)*(randn(N,1)+1i*randn(N,1));
end
function P=stft_ds_(iq,nfft,hop,win,Fs,U)
 ncols=floor((numel(iq)-nfft)/hop)+1;P=zeros(nfft,ncols);
 for c=1:ncols
  seg=iq((c-1)*hop+(1:nfft)).*win;
  P(:,c)=abs(fftshift(fft(seg))).^2/(Fs*U);
 end
end
function candidates=get_candidates_ds_(P,t,nfft,Fs,threshold,band,minFrames,guard,ref,pfa,minCells)
 [~,os]=cfar_pair_spectrogram(P,guard,ref,pfa);
 osSpans=temporal_merge_cfar_regions(os,t,nfft,Fs,minCells,0);
 energy=broadband_energy_frames(P,band,Fs);
 enSpans=broadband_frame_spans(energy,threshold,t,nfft,Fs,minFrames);
 unionSpans=fuse_candidate_spans(osSpans,enSpans);
 reconciled=reconcile_dual_candidates(osSpans,enSpans,.20);
 candidates={osSpans,enSpans,unionSpans,reconciled};
end
function sig=ofdm_ds_(n,snrDb,noisePower)
 nfft=64;cp=16;nsym=ceil(n/(nfft+cp));sig=zeros(nsym*(nfft+cp),1);
 ix=mod([-24:-1 1:24],nfft)+1;
 for k=1:nsym
  q=(2*randi([0,1],numel(ix),1)-1)+1i*(2*randi([0,1],numel(ix),1)-1);
  bins=zeros(nfft,1);bins(ix)=q/sqrt(2);time=ifft(bins);
  sig((k-1)*(nfft+cp)+(1:nfft+cp))=[time(end-cp+1:end);time];
 end
 sig=sig(1:n);sig=sig*sqrt(noisePower*10^(snrDb/10)/max(mean(abs(sig).^2),eps));
end
