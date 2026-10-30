%% Independent-calibration broadband branch vs OS-CFAR baseline
% Run: run('evaluation/run_dual_branch_detector_ablation.m')
% Single-event synthetic detector study, NOT classification or source separation.
rootDB=fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(rootDB));run(fullfile(rootDB,'config.m'));
% Frozen BEFORE calibration and testing; no test-set hyperparameter search.
seedCalDB=710001;seedTestDB=720001;seedNoiseDB=730001;
formsDB={'multitone_350k','multitone_750k','qpsk_ofdm_750k'};
snrDB=[0 3 6 9 12 15];nTrialsDB=100;nCalDB=300;nNoiseDB=300;
nfftDB=512;hopDB=128;winDB=hann(nfftDB);Udb=sum(winDB.^2);
Ndb=round(4e-3*Fs); startDB=round(1.5e-3*Fs);burstDB=round(1e-3*Fs);
tAxisDB=(((0:floor((Ndb-nfftDB)/hopDB))*hopDB)+nfftDB/2)/Fs;
% Global fixed wideband energy: no oracle frequency mask / no emitter labels.
bandDB=[-400e3,400e3];framePfaTargetDB=1e-3;minFramesDB=2;
% OS uses the historically established operating point; no retuning.
guardDB=10;refDB=12;designPfaDB=1e-4;minCellsDB=6;
fprintf('=== Dual-branch experiment (isolated events; paired scenes) ===\n');
fprintf('CALIBRATION: %d independent noise-only 4-ms records, target frame-tail %.4g\n',nCalDB,framePfaTargetDB);
fprintf('TEST: %d events/form/SNR, %d independent noise-only records\n',nTrialsDB,nNoiseDB);
calScoresDB=[];
for iDB=1:nCalDB
    rng(seedCalDB+iDB,'twister');noiseDB=sqrt(sigma2/2)*(randn(Ndb,1)+1i*randn(Ndb,1));
    Pdb=stft_dual_(noiseDB,nfftDB,hopDB,winDB,Fs,Udb);
    calScoresDB=[calScoresDB,broadband_energy_frames(Pdb,bandDB,Fs)]; %#ok<AGROW>
end
% Distribution-free empirical high quantile; validation noise is untouched.
calScoresDB=sort(calScoresDB); idxDB=max(1,ceil((1-framePfaTargetDB)*(numel(calScoresDB)+1)));
idxDB=min(idxDB,numel(calScoresDB)); thresholdDB=calScoresDB(idxDB);
fprintf('Energy threshold %.6g; calibration frames %d\n',thresholdDB,numel(calScoresDB));
% Methods: baseline OS gap0; broadband; union of candidates.
nHitDB=zeros(numel(formsDB),numel(snrDB),3);
nExactDB=zeros(size(nHitDB));nRegionsDB=zeros(size(nHitDB));
hitByTrialDB=false(numel(formsDB),numel(snrDB),3,nTrialsDB);
for wiDB=1:numel(formsDB)
 for siDB=1:numel(snrDB)
  for trialDB=1:nTrialsDB
   rng(seedTestDB+trialDB+1000*siDB+100000*wiDB,'twister');
   noiseDB=sqrt(sigma2/2)*(randn(Ndb,1)+1i*randn(Ndb,1));
   if wiDB<3
      bwDB=350e3;if wiDB==2,bwDB=750e3;end
      waveDB=make_wifi_like(Fs,burstDB/Fs,bwDB,snrDB(siDB),sigma2);
   else
      waveDB=qpsk_ofdm_dual_(burstDB,snrDB(siDB),sigma2);
   end
   iqDB=noiseDB;idx=(startDB+1):(startDB+numel(waveDB));iqDB(idx)=iqDB(idx)+waveDB(:);
   Pdb=stft_dual_(iqDB,nfftDB,hopDB,winDB,Fs,Udb);
   [~,osDB]=cfar_pair_spectrogram(Pdb,guardDB,refDB,designPfaDB);
   osSpansDB=temporal_merge_cfar_regions(osDB,tAxisDB,nfftDB,Fs,minCellsDB,0);
   scoreDB=broadband_energy_frames(Pdb,bandDB,Fs);
   energySpansDB=broadband_frame_spans(scoreDB,thresholdDB,tAxisDB,nfftDB,Fs,minFramesDB);
   unionSpansDB=fuse_candidate_spans(osSpansDB,energySpansDB);
   spansDB={osSpansDB,energySpansDB,unionSpansDB};
   truthDB=[startDB/Fs,(startDB+numel(waveDB))/Fs];
   for miDB=1:3
      sDB=spansDB{miDB};
      if isempty(sDB),nmDB=0;else
        overlapDB=max(0,min(sDB(:,2),truthDB(2))-max(sDB(:,1),truthDB(1)));
        nmDB=nnz(overlapDB>0.20*(truthDB(2)-truthDB(1)));
      end
      hDB=nmDB>0; hitByTrialDB(wiDB,siDB,miDB,trialDB)=hDB;
      nHitDB(wiDB,siDB,miDB)=nHitDB(wiDB,siDB,miDB)+hDB;
      nExactDB(wiDB,siDB,miDB)=nExactDB(wiDB,siDB,miDB)+(nmDB==1);
      nRegionsDB(wiDB,siDB,miDB)=nRegionsDB(wiDB,siDB,miDB)+size(sDB,1);
   end
  end
 end
 fprintf('  completed %s\n',formsDB{wiDB});
end
% Completely separate noise-only holdout: report event FAR, not only cell FAR.
falseEventsDB=zeros(1,3);anyFalseDB=zeros(1,3);osCellsDB=0;osTestedDB=0;energyFramesDB=0;energyTestedDB=0;
for iDB=1:nNoiseDB
 rng(seedNoiseDB+iDB,'twister');noiseDB=sqrt(sigma2/2)*(randn(Ndb,1)+1i*randn(Ndb,1));
 Pdb=stft_dual_(noiseDB,nfftDB,hopDB,winDB,Fs,Udb);
 [~,osDB]=cfar_pair_spectrogram(Pdb,guardDB,refDB,designPfaDB);
 s1=temporal_merge_cfar_regions(osDB,tAxisDB,nfftDB,Fs,minCellsDB,0);
 scoreDB=broadband_energy_frames(Pdb,bandDB,Fs);
 s2=broadband_frame_spans(scoreDB,thresholdDB,tAxisDB,nfftDB,Fs,minFramesDB);
 s3=fuse_candidate_spans(s1,s2);
 sDB={s1,s2,s3};
 for miDB=1:3
   falseEventsDB(miDB)=falseEventsDB(miDB)+size(sDB{miDB},1);
   anyFalseDB(miDB)=anyFalseDB(miDB)+~isempty(sDB{miDB});
 end
 osCellsDB=osCellsDB+nnz(osDB);osTestedDB=osTestedDB+numel(osDB);
 energyFramesDB=energyFramesDB+nnz(scoreDB>thresholdDB);
 energyTestedDB=energyTestedDB+numel(scoreDB);
end
methodDB={'OS gap0','Energy','Union'};
fprintf('\nWaveform           SNR  OS Pd  Energy Pd  Union Pd | OS one Energy one Union one\n');
for wiDB=1:numel(formsDB)
 for siDB=1:numel(snrDB)
 fprintf('%-18s %2d   %5.1f    %5.1f     %5.1f  | %5.1f     %5.1f     %5.1f\n',...
   formsDB{wiDB},snrDB(siDB),100*reshape(nHitDB(wiDB,siDB,:),1,3)/nTrialsDB,...
   100*reshape(nExactDB(wiDB,siDB,:),1,3)/nTrialsDB);
 end
end
fprintf('\nIndependent noise-only holdout (%d x 4ms):\n',nNoiseDB);
for miDB=1:3
 fprintf('  %-8s false candidates/record %.4f; P(any false candidate) %.4f\n',methodDB{miDB},falseEventsDB(miDB)/nNoiseDB,anyFalseDB(miDB)/nNoiseDB);
end
fprintf('OS positive cell fraction %.6g; energy positive frame fraction %.6g\n',osCellsDB/osTestedDB,energyFramesDB/energyTestedDB);
fprintf('NOTE: Union includes duplicate candidates from two branches; one-hit recall is NOT unique reconstruction.\n');
fprintf('NOTE: Fixed clean-noise calibration assumes stationary additive white Gaussian noise.\n');
outputDB=fullfile(rootDB,'evaluation','dual_branch_detector_ablation_results.mat');
save(outputDB,'formsDB','snrDB','nTrialsDB','nCalDB','nNoiseDB','nfftDB','designPfaDB',...
 'framePfaTargetDB','bandDB','minFramesDB','thresholdDB','nHitDB','nExactDB','nRegionsDB',...
 'hitByTrialDB','falseEventsDB','anyFalseDB','osCellsDB','osTestedDB','energyFramesDB','energyTestedDB',...
 'seedCalDB','seedTestDB','seedNoiseDB');
fprintf('Saved: %s\n',outputDB);

function P=stft_dual_(iq,nfft,hop,win,Fs,U)
 ncols=floor((numel(iq)-nfft)/hop)+1;P=zeros(nfft,ncols);
 for c=1:ncols
  seg=iq((c-1)*hop+(1:nfft)).*win;
  P(:,c)=abs(fftshift(fft(seg))).^2/(Fs*U);
 end
end
function sig=qpsk_ofdm_dual_(n,snrDb,sigma2)
 Nfft=64;cp=16;nsym=ceil(n/(Nfft+cp));sig=zeros(nsym*(Nfft+cp),1);
 ix=mod([-24:-1,1:24],Nfft)+1;
 for sym=1:nsym
  bits=(2*randi([0,1],numel(ix),1)-1)+1i*(2*randi([0,1],numel(ix),1)-1);
  bins=zeros(Nfft,1);bins(ix)=bits/sqrt(2);td=ifft(bins);
  sig((sym-1)*(Nfft+cp)+(1:Nfft+cp))=[td(end-cp+1:end);td];
 end
 sig=sig(1:n);sig=sig*sqrt(sigma2*10^(snrDb/10)/max(mean(abs(sig).^2),eps));
end
