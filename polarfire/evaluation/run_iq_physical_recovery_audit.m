%% PHYSICAL IQ TONE RECOVERY AUDIT (NO ORACLE DETECTOR INPUT)
% Run: run('evaluation/run_iq_physical_recovery_audit.m')
% Fresh synthetic tones; source arrays are used ONLY after estimation for scoring.
% Reports model frequency error, timing overlap, tone energy removed, and
% broadband damage. This is an audit, not proof of generic source separation.
rootPA=fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(rootPA)); run(fullfile(rootPA,'config.m'));
seedPA=2801101; nTrialPA=40; snrsPA=[6 12];
conditionsPA={'isolated','separate_simultaneous','cochannel_simultaneous','drifting_simultaneous'};
nfftPA=512; hopPA=nfftPA/4; NPA=round(5e-3*Fs); nColPA=floor((NPA-nfftPA)/hopPA)+1;
tAxisPA=((0:nColPA-1)*hopPA+nfftPA/2)/Fs;
winPA=0.5-0.5*cos(2*pi*(0:nfftPA-1)'/(nfftPA-1)); UPA=sum(winPA.^2);
% columns: attempted, accepted, coherence, freqErrHz, timeIoU,
% relative tone error reduction (dB), broadband removed fraction,
% residual-to-clean broadband NMSE (dB), strict time-frequency pixel score.
resultsPA=nan(numel(conditionsPA),numel(snrsPA),nTrialPA,9);
% Explicitly track CFAR pixels discarded by the standard minCells filter.
% Conservation applies to RETAINED baseline pixels, not all raw CFAR hits.
pixelAuditPA=zeros(numel(conditionsPA),numel(snrsPA),nTrialPA,3); % raw, retained, grouped
for ciPA=1:numel(conditionsPA)
 for siPA=1:numel(snrsPA)
  fprintf('PHYSICAL AUDIT %-24s SNR=%2d dB (%d trials)\n',conditionsPA{ciPA},snrsPA(siPA),nTrialPA);
  for tiPA=1:nTrialPA
   rng(seedPA+100000*ciPA+10000*siPA+tiPA,'twister');
   srcB=zeros(NPA,1); srcT=zeros(NPA,1);
   bwPA=280e3+155e3*rand; durBPA=(0.85+0.35*rand)*1e-3;
   b=make_wifi_like(Fs,durBPA,bwPA,snrsPA(siPA),sigma2);
   startBPA=round((1.35+0.5*rand)*1e-3*Fs);
   srcB(startBPA+(1:numel(b)))=b;
   if ciPA~=1
    if ciPA==3,fPA=-65e3+130e3*rand;
    else,fPA=(260e3+140e3*rand)*(2*(rand>0.5)-1);end
    toneDurPA=(0.75+0.4*rand)*1e-3;
    LLPA=round(toneDurPA*Fs); nsPA=(0:LLPA-1)';
    if ciPA==4
     dfPA=(30e3+30e3*rand)*(2*(rand>0.5)-1);
     instPA=fPA+dfPA*nsPA/max(LLPA-1,1);
     phasePA=2*pi/Fs*cumsum(instPA);
    else
     instPA=fPA+zeros(LLPA,1);
     phasePA=2*pi*fPA*nsPA/Fs;
    end
    tonePA=sqrt(sigma2*10^(snrsPA(siPA)/10))*exp(1i*phasePA);
    startTPA=startBPA+round((0.02+0.17*rand)*1e-3*Fs);
    idxTPA=startTPA+(1:LLPA); srcT(idxTPA)=tonePA;
    fTruePA=mean(instPA);
   else
    idxTPA=[];fTruePA=NaN;
   end
   noisePA=sqrt(sigma2/2)*(randn(NPA,1)+1i*randn(NPA,1));
   xPA=srcB+srcT+noisePA;
   powerPA=zeros(nfftPA,nColPA);
   for kkPA=1:nColPA
    segPA=xPA((kkPA-1)*hopPA+(1:nfftPA)).*winPA;
    powerPA(:,kkPA)=abs(fftshift(fft(segPA))).^2/(Fs*UPA);
   end
   [~,maskPA]=cfar_pair_spectrogram(powerPA,10,12,1e-4);
   [baselinePA,~]=tf_band_merge_cfar_regions(maskPA,tAxisPA,nfftPA,Fs,6,0,Inf);
   [groupsPA,ddPA]=iq_tone_localized_groups(xPA,powerPA,maskPA,tAxisPA,nfftPA,Fs,6);
   % The grouping contract preserves retained components, not CFAR pixels
   % belonging to 4-connected components smaller than minCells (6 here).
   % Verify conservation even when no tone fit was attempted.
   rawPxPA=find(maskPA);
   keptPxPA=pa_group_pixels_(baselinePA);
   groupedPxPA=pa_group_pixels_(groupsPA);
   assert(numel(keptPxPA)==numel(unique(keptPxPA)), 'Baseline duplicated retained pixels');
   assert(numel(groupedPxPA)==numel(unique(groupedPxPA)), 'IQ grouping duplicated retained pixels');
   assert(isequal(sort(groupedPxPA),sort(keptPxPA)), ...
       'IQ grouping lost or added pixels relative to the retained baseline');
   assert(all(ismember(keptPxPA,rawPxPA)), 'Baseline includes pixels outside the CFAR mask');
   pixelAuditPA(ciPA,siPA,tiPA,:)=[numel(rawPxPA),numel(keptPxPA),numel(groupedPxPA)];
   resultsPA(ciPA,siPA,tiPA,9)=numel(groupsPA);
   nFoundPA=numel(ddPA.coherence);
   if nFoundPA==0
    resultsPA(ciPA,siPA,tiPA,1:2)=[ddPA.attempted ddPA.accepted];
    continue;
   end
   [bestC_PA,biPA]=max(ddPA.coherence);
   fHatPA=ddPA.freqHz(biPA);wsPA=ddPA.windowStart(biPA);wlenPA=ddPA.windowSamples(biPA);
   resultsPA(ciPA,siPA,tiPA,1:3)=[ddPA.attempted ddPA.accepted bestC_PA];
   if ~isfinite(fHatPA)||~isfinite(wsPA)||~isfinite(wlenPA),continue;end
   ixPA=round(wsPA)+(0:round(wlenPA)-1);
   if min(ixPA)<1||max(ixPA)>NPA,error('Estimator produced an invalid IQ window');end
   basisPA=exp(1i*2*pi*fHatPA*(0:numel(ixPA)-1)'/Fs);
   coeffPA=mean(xPA(ixPA).*conj(basisPA));
   toneHatPA=zeros(NPA,1);toneHatPA(ixPA)=coeffPA*basisPA;
   if ciPA~=1
    % Ground truth is used *only below this point*, after all fitting.
    errHzPA=abs(fHatPA-fTruePA);
    overlapPA=numel(intersect(ixPA,idxTPA));
    iouPA=overlapPA/(numel(ixPA)+numel(idxTPA)-overlapPA);
    % Actual reduction of clean-tone estimation error by subtracting estimate:
    % improvement > 0 means estimated tone is closer than a zero estimate.
    toneGainPA=10*log10(max(sum(abs(srcT).^2),eps)/max(sum(abs(srcT-toneHatPA).^2),eps));
    broadbandDamagePA=sum(abs(toneHatPA-srcT).^2)/max(sum(abs(srcB).^2),eps);
    % Broadband residual NMSE includes noise and tone cancellation error.
    residPA=xPA-toneHatPA;
    nmsePA=10*log10(max(sum(abs(residPA-srcB).^2),eps)/max(sum(abs(srcB).^2),eps));
    resultsPA(ciPA,siPA,tiPA,4:8)=[errHzPA iouPA toneGainPA broadbandDamagePA nmsePA];
   else
    % False tone extraction in an isolated broadband scene (ratio to source energy).
    resultsPA(ciPA,siPA,tiPA,7)=sum(abs(toneHatPA).^2)/max(sum(abs(srcB).^2),eps);
   end
   % Pixel conservation was checked above on every trial, even without a fit.
  end
 end
end
fprintf('\n=== PHYSICAL IQ AUDIT (NEW SEEDS; NOT GROUPING ACCURACY) ===\n');
for ciPA=1:numel(conditionsPA)
 for siPA=1:numel(snrsPA)
  vPA=squeeze(resultsPA(ciPA,siPA,:,:));
  fprintf('%-25s SNR %2d | fit %.1f%% split %.1f%% | med C %.3f', ...
   conditionsPA{ciPA},snrsPA(siPA),100*mean(vPA(:,1)>0),100*mean(vPA(:,2)>0),pa_med_(vPA(:,3)));
  if ciPA~=1
   fprintf(' | med freq error %.0f Hz | IoU %.3f | tone error improvement %.2f dB | residual NMSE %.2f dB', ...
    pa_med_(vPA(:,4)),pa_med_(vPA(:,5)),pa_med_(vPA(:,6)),pa_med_(vPA(:,8)));
  else
   fprintf(' | median false-tone extracted energy fraction %.4f',pa_med_(vPA(:,7)));
  end
  rawCountsPA=squeeze(pixelAuditPA(ciPA,siPA,:,1));
  retainedCountsPA=squeeze(pixelAuditPA(ciPA,siPA,:,2));
  fprintf(' | retained CFAR pixels %.1f%%',100*sum(retainedCountsPA)/max(sum(rawCountsPA),1));
  fprintf('\n');
 end
end
save(fullfile(rootPA,'evaluation','iq_physical_recovery_audit_results.mat'), ...
 'resultsPA','pixelAuditPA','conditionsPA','snrsPA','seedPA','nTrialPA');
fidPA=fopen(fullfile(rootPA,'evaluation','iq_physical_recovery_audit_summary.csv'),'w');
fprintf(fidPA,'condition,snr_db,ntrials,fit_pct,split_pct,median_coherence,median_freq_error_hz,median_timing_iou,median_tone_error_improvement_db,median_broadband_damage,median_residual_nmse_db\n');
for ciPA=1:numel(conditionsPA)
 for siPA=1:numel(snrsPA)
  vPA=squeeze(resultsPA(ciPA,siPA,:,:));
  fprintf(fidPA,'%s,%g,%d,%.6g,%.6g,%.6g,%.6g,%.6g,%.6g,%.6g,%.6g\n', ...
   conditionsPA{ciPA},snrsPA(siPA),nTrialPA,100*mean(vPA(:,1)>0), ...
   100*mean(vPA(:,2)>0),pa_med_(vPA(:,3)),pa_med_(vPA(:,4)), ...
   pa_med_(vPA(:,5)),pa_med_(vPA(:,6)),pa_med_(vPA(:,7)),pa_med_(vPA(:,8)));
 end
end
fclose(fidPA);
fprintf('Saved evaluation/iq_physical_recovery_audit_results.mat and _summary.csv\n');
fprintf('NOTE: Tone estimates use a rectangular selected window; this is NOT full packet recovery.\n');
fprintf('NOTE: Frequency-error column uses mean instantaneous frequency for drifting tones; this is diagnostic only.\n');
function v=pa_med_(a)
 a=a(isfinite(a));if isempty(a),v=NaN;else,v=median(a);end
end

function px=pa_group_pixels_(groups)
 if isempty(groups),px=zeros(0,1);else,px=vertcat(groups.pixelIdx);px=px(:);end
end
