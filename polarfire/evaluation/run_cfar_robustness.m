%% CFAR robustness experiment: fresh seeds, fixed training, shifted test scenes
% Run from the polarfire/ root: run('evaluation/run_cfar_robustness.m')
% This is a stand-alone script. It does not modify main.m or earlier results.
% Predeclared focus: strict one-to-one, unambiguous, correctly classified WiFi
% events and false multi-emitter merges under NEW held-out scene conditions.
% Do not change methods, seeds or scenarios after seeing full-run outcomes.
projectRootRB = fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(projectRootRB));
run(fullfile(projectRootRB,'config.m'));
test_temporal_merge();

% Configuration: default counts are intended for a reportable run.
% A reduced count is a smoke test only; do not report it as confirmation.
nTrainRB = 160; nTestRB = 100; nNoiseRB = 100;
seedTrainRB = 410001; seedTestRB = [420001,430001,440001,450001,460001,470001];
seedNoiseRB = 480001;
scenarioRB = {'baseline','low_snr','variable_dwell','ofdm_shift','overlap','adjacent_wifi'};
methodRB = {'CA raw','OS raw','OS gap=0','OS gap=1'};
gapRB = [-1,-1,0,1]; nMethodRB = numel(methodRB); nScenarioRB = numel(scenarioRB);
classRB = {'Hopping-tone','WiFi-like','Drone-ctrl-like','CHIRP'};
knownRB = classRB(1:3);
nGuardRB = 10; nRefSideRB = 12; designPfaRB=1e-4; minCellsRB=6;
nfftRB=512; hopRB=nfftRB/4; winRB=hann(nfftRB); uRB=sum(winRB.^2);
nfftFeatRB=256; winFeatRB=hann(nfftFeatRB); uFeatRB=sum(winFeatRB.^2);
nSamRB=round(Fs*20e-3);
nColsRB=floor((nSamRB-nfftRB)/hopRB)+1;
tRB=((0:nColsRB-1)*hopRB+nfftRB/2)/Fs;

% One clean-generator training corpus for ALL test scenarios. The same IQ
% recording is supplied to all four methods. Each trains its own pipeline-
% matched classifier. Test-only shifts NEVER affect model training.
trainXRB=cell(1,nMethodRB); trainYRB=cell(1,nMethodRB);
for mRB=1:nMethodRB,trainXRB{mRB}=zeros(0,5);trainYRB{mRB}=cell(0,1);end
fprintf('=== NEW: robustness and domain-shift test, OS-CFAR vs CA-CFAR ===\n');
fprintf('Training %d NEW clean synthetic scenes (seed %d onward) ...\n',nTrainRB,seedTrainRB);
for sRB=1:nTrainRB
    [iqRB,truthRB]=make_scene_rb_(seedTrainRB+sRB-1,'baseline',false,Fs,sigma2,nSamRB);
    maskRB=make_masks_rb_(iqRB,nfftRB,hopRB,winRB,uRB,Fs,nGuardRB,nRefSideRB,designPfaRB);
    for mRB=1:nMethodRB
        sourceRB=1+(mRB>1);
        spansRB=temporal_merge_cfar_regions(maskRB{sourceRB},tRB,nfftRB,Fs,minCellsRB,gapRB(mRB));
        [xRB,yRB]=features_rb_(iqRB,spansRB,truthRB,Fs,nfftFeatRB,winFeatRB,uFeatRB,classRB);
        okRB=ismember(yRB,knownRB);
        trainXRB{mRB}=[trainXRB{mRB}; xRB(okRB,:)]; %#ok<AGROW>
        trainYRB{mRB}=[trainYRB{mRB}; yRB(okRB)]; %#ok<AGROW>
    end
    if mod(sRB,40)==0, fprintf('  train %d/%d\n',sRB,nTrainRB);end
end

modelsRB=cell(1,nMethodRB); trainCountRB=zeros(nMethodRB,3);
featNamesRB={'centerFreq_kHz','BW_kHz','duration_ms','instBW_kHz','cyclicStrength'};
for mRB=1:nMethodRB
    for cRB=1:3,trainCountRB(mRB,cRB)=sum(strcmp(trainYRB{mRB},knownRB{cRB}));end
    if any(trainCountRB(mRB,:)==0)
        warning('Not enough training samples for %s, counts=%s.',methodRB{mRB},mat2str(trainCountRB(mRB,:)));
        continue;
    end
    modelRB=struct();
    modelRB.tree=fitctree(trainXRB{mRB},categorical(trainYRB{mRB}),...
        'MaxNumSplits',7,'PredictorNames',featNamesRB);
    modelRB.mu=mean(trainXRB{mRB},1);
    modelRB.sd=std(trainXRB{mRB},0,1)+1e-9;
    modelRB.z=(trainXRB{mRB}-modelRB.mu)./modelRB.sd;
    distanceRB=pdist2(modelRB.z,modelRB.z);
    distanceRB(1:size(distanceRB,1)+1:end)=Inf;
    modelRB.thr=prctile(min(distanceRB,[],2),99);
    modelsRB{mRB}=modelRB;
end
fprintf('Training region counts [hop WiFi drone]:\n');
for mRB=1:nMethodRB,fprintf('%-10s %s\n',methodRB{mRB},mat2str(trainCountRB(mRB,:)));end

nEventsRB=zeros(nScenarioRB,nMethodRB,4);
nDetectedRB=zeros(nScenarioRB,nMethodRB,4);
nClassifiedRB=zeros(nScenarioRB,nMethodRB,4);
nStrictRB=zeros(nScenarioRB,nMethodRB,4);
nMergedRB=zeros(nScenarioRB,nMethodRB);
nSpuriousRB=zeros(nScenarioRB,nMethodRB);
nWiFiRegionsRB=zeros(nScenarioRB,nMethodRB);
nWiFiEventsRB=zeros(nScenarioRB,nMethodRB);
startErrorRB=cell(nScenarioRB,nMethodRB);endErrorRB=cell(nScenarioRB,nMethodRB);
sceneWifiStrictRB=nan(nScenarioRB,nTestRB,nMethodRB);
sceneWifiCountRB=zeros(nScenarioRB,nTestRB);
% Report WiFi class confusions only for uniquely matched regions.
% Columns: Hopping-tone, WiFi-like, Drone-ctrl-like, UNKNOWN.
wifiPredCountRB=zeros(nScenarioRB,nMethodRB,4);

for scRB=1:nScenarioRB
    fprintf('\nEvaluating %-15s: %d NEW paired scenes, seed %d onward ...\n',...
        scenarioRB{scRB},nTestRB,seedTestRB(scRB));
    for sRB=1:nTestRB
        [iqRB,truthRB]=make_scene_rb_(seedTestRB(scRB)+sRB-1,scenarioRB{scRB},true,Fs,sigma2,nSamRB);
        nWifiHereRB=sum(truthRB(:,1)==2);
        % A rare final event may not fit the 20-ms sequential baseline.
        % Such a scene stays in the record but is excluded from WiFi paired CI.
        sceneWifiCountRB(scRB,sRB)=nWifiHereRB;
        maskRB=make_masks_rb_(iqRB,nfftRB,hopRB,winRB,uRB,Fs,nGuardRB,nRefSideRB,designPfaRB);
        for mRB=1:nMethodRB
            sourceRB=1+(mRB>1);
            spansRB=temporal_merge_cfar_regions(maskRB{sourceRB},tRB,nfftRB,Fs,minCellsRB,gapRB(mRB));
            [xRB,yRB,matchedRB]=features_rb_(iqRB,spansRB,truthRB,Fs,nfftFeatRB,winFeatRB,uFeatRB,classRB);
            predRB=predict_rb_(xRB,modelsRB{mRB});
            nMergedRB(scRB,mRB)=nMergedRB(scRB,mRB)+sum(cellfun(@numel,matchedRB)>1);
            nSpuriousRB(scRB,mRB)=nSpuriousRB(scRB,mRB)+sum(cellfun(@isempty,matchedRB));
            correctWiFiHereRB=0;
            for rRB=1:numel(matchedRB)
                if numel(matchedRB{rRB})==1 && truthRB(matchedRB{rRB},1)==2
                    colRB=find(strcmp([knownRB,{'UNKNOWN'}],predRB{rRB}),1);
                    if ~isempty(colRB)
                        wifiPredCountRB(scRB,mRB,colRB)=wifiPredCountRB(scRB,mRB,colRB)+1;
                    end
                end
            end
            for eRB=1:size(truthRB,1)
                kRB=truthRB(eRB,1);
                nEventsRB(scRB,mRB,kRB)=nEventsRB(scRB,mRB,kRB)+1;
                candidatesRB=find(cellfun(@(j) any(j==eRB),matchedRB));
                nDetectedRB(scRB,mRB,kRB)=nDetectedRB(scRB,mRB,kRB)+~isempty(candidatesRB);
                unambiguousRB=candidatesRB(cellfun(@numel,matchedRB(candidatesRB))==1);
                expectedRB=classRB{kRB};if kRB==4,expectedRB='UNKNOWN';end
                correctRB=any(strcmp(predRB(unambiguousRB),expectedRB));
                nClassifiedRB(scRB,mRB,kRB)=nClassifiedRB(scRB,mRB,kRB)+correctRB;
                strictOKRB=false;
                if numel(candidatesRB)==1
                    indexRB=candidatesRB(1);
                    strictOKRB=(numel(matchedRB{indexRB})==1 && strcmp(predRB{indexRB},expectedRB));
                end
                nStrictRB(scRB,mRB,kRB)=nStrictRB(scRB,mRB,kRB)+strictOKRB;
                if kRB==2
                    nWiFiRegionsRB(scRB,mRB)=nWiFiRegionsRB(scRB,mRB)+numel(candidatesRB);
                    nWiFiEventsRB(scRB,mRB)=nWiFiEventsRB(scRB,mRB)+1;
                    correctWiFiHereRB=correctWiFiHereRB+strictOKRB;
                    if ~isempty(unambiguousRB)
                        ovRB=max(0,min(spansRB(unambiguousRB,2),truthRB(eRB,3))-...
                            max(spansRB(unambiguousRB,1),truthRB(eRB,2)));
                        [~,jRB]=max(ovRB);
                        rBestRB=unambiguousRB(jRB);
                        startErrorRB{scRB,mRB}(end+1)=1e3*(spansRB(rBestRB,1)-truthRB(eRB,2)); %#ok<AGROW>
                        endErrorRB{scRB,mRB}(end+1)=1e3*(spansRB(rBestRB,2)-truthRB(eRB,3)); %#ok<AGROW>
                    end
                end
            end
            if nWifiHereRB>0
                sceneWifiStrictRB(scRB,sRB,mRB)=correctWiFiHereRB/nWifiHereRB;
            end
        end
        if mod(sRB,25)==0,fprintf('  test %d/%d\n',sRB,nTestRB);end
    end
end

% Noise-only control: avoid presenting zero REGION false alarms as Pfa=0.
noiseRegionRB=zeros(1,nMethodRB);noiseCellsRB=zeros(1,2);
nTestedCellsRB=0;
validRB=(nGuardRB+nRefSideRB+1):(nfftRB-(nGuardRB+nRefSideRB));
for sRB=1:nNoiseRB
    rng(seedNoiseRB+sRB-1,'twister');
    noiseIQ_RB=sqrt(sigma2/2)*(randn(nSamRB,1)+1i*randn(nSamRB,1));
    maskRB=make_masks_rb_(noiseIQ_RB,nfftRB,hopRB,winRB,uRB,Fs,nGuardRB,nRefSideRB,designPfaRB);
    noiseCellsRB=noiseCellsRB+[nnz(maskRB{1}),nnz(maskRB{2})];
    nTestedCellsRB=nTestedCellsRB+numel(validRB)*nColsRB;
    for mRB=1:nMethodRB
        sourceRB=1+(mRB>1);
        spansRB=temporal_merge_cfar_regions(maskRB{sourceRB},tRB,nfftRB,Fs,minCellsRB,gapRB(mRB));
        noiseRegionRB(mRB)=noiseRegionRB(mRB)+size(spansRB,1);
    end
end

fprintf('\n=== STRICT WiFi reconstruction + correct class: fresh holdouts ===\n');
headerRB=sprintf('%-17s','Scenario');
for mRB=1:nMethodRB,headerRB=[headerRB,sprintf(' | %-10s',methodRB{mRB})];end %#ok<AGROW>
fprintf('%s\n',headerRB);
for scRB=1:nScenarioRB
    lineRB=sprintf('%-17s',scenarioRB{scRB});
    for mRB=1:nMethodRB
        nRB=nWiFiEventsRB(scRB,mRB);
        lineRB=[lineRB,sprintf(' | %5.1f%%    ',100*nStrictRB(scRB,mRB,2)/max(nRB,1))]; %#ok<AGROW>
    end
    fprintf('%s\n',lineRB);
end
fprintf('\nWiFi true-event counts by scenario (per method, identical):\n');
for scRB=1:nScenarioRB
    fprintf('  %-16s %d WiFi events in %d scenes\n',scenarioRB{scRB},nWiFiEventsRB(scRB,1),nTestRB);
end
fprintf('\n=== More diagnostic detail, method by scenario ===\n');
fprintf('%-16s %-10s WiFi det/correct/strict %%  fragments/event  merged  spurious  hop cls %%  drone cls %%  OOD %%\n','Scenario','Method');
for scRB=1:nScenarioRB
    for mRB=1:nMethodRB
        nRB=max(1,nEventsRB(scRB,mRB,2));
        fprintf('%-16s %-10s %5.1f/%5.1f/%5.1f          %6.2f        %5d     %5d      %5.1f      %5.1f      %5.1f\n',...
            scenarioRB{scRB},methodRB{mRB},100*nDetectedRB(scRB,mRB,2)/nRB,...
            100*nClassifiedRB(scRB,mRB,2)/nRB,100*nStrictRB(scRB,mRB,2)/nRB,...
            nWiFiRegionsRB(scRB,mRB)/max(1,nWiFiEventsRB(scRB,mRB)),...
            nMergedRB(scRB,mRB),nSpuriousRB(scRB,mRB),...
            100*nClassifiedRB(scRB,mRB,1)/max(1,nEventsRB(scRB,mRB,1)),...
            100*nClassifiedRB(scRB,mRB,3)/max(1,nEventsRB(scRB,mRB,3)),...
            100*nClassifiedRB(scRB,mRB,4)/max(1,nEventsRB(scRB,mRB,4)));
    end
end
fprintf('\n=== WiFi region-level predicted classes (uniquely matched only) ===\n');
fprintf('Per row: [hop, WiFi, drone, UNKNOWN]. Not a strict event-level metric.\n');
for scRB=1:nScenarioRB
    fprintf('  %s\n',scenarioRB{scRB});
    for mRB=1:nMethodRB
        fprintf('    %-10s %s\n',methodRB{mRB},mat2str(reshape(wifiPredCountRB(scRB,mRB,:),1,4)));
    end
end
fprintf('\n=== Signed time-boundary biases in ms for matched WiFi regions ===\n');
for scRB=1:nScenarioRB
    for mRB=1:nMethodRB
        if isempty(startErrorRB{scRB,mRB}),stRB=NaN;enRB=NaN;
        else,stRB=median(startErrorRB{scRB,mRB});enRB=median(endErrorRB{scRB,mRB});end
        fprintf('%-16s %-10s start %+7.3f end %+7.3f\n',scenarioRB{scRB},methodRB{mRB},stRB,enRB);
    end
end
fprintf('\n=== NEW holdout paired-scene comparisons ===\n');
% Primary: new baseline, OS gap=0 versus gap=1; avoids reusing prior test seeds.
% Secondary: OS gap=0 versus CA raw on new baseline and on domain shifts.
for scRB=[1,5,6]
    fprintf('  Scenario: %s\n',scenarioRB{scRB});
    paired_compare_rb_(reshape(sceneWifiStrictRB(scRB,:,3)-sceneWifiStrictRB(scRB,:,4),[],1),...
        'OS gap=0 minus OS gap=1',seedNoiseRB+scRB);
    paired_compare_rb_(reshape(sceneWifiStrictRB(scRB,:,3)-sceneWifiStrictRB(scRB,:,1),[],1),...
        'OS gap=0 minus CA raw',seedNoiseRB+100+scRB);
end
fprintf('\n=== Pure noise ===\n');
for mRB=1:nMethodRB
    fprintf('%-10s %.4f false kept regions/scene; cell Pfa=%.5g (design 1e-4)\n',...
        methodRB{mRB},noiseRegionRB(mRB)/nNoiseRB,...
        noiseCellsRB(1+(mRB>1))/nTestedCellsRB);
end
if all(noiseRegionRB==0)
    fprintf('  All zero; Poisson upper 95%% bound for each arm is about %.4f false regions/scene.\n',-log(0.05)/nNoiseRB);
end
fprintf('NOTE: Fixed classifiers trained on the original synthetic generator.\n');
fprintf('NOTE: OFDM is a generic QPSK-OFDM-like burst, NOT 802.11-compliant.\n');
fprintf('NOTE: Samples are synthetic and no RF hardware was tested.\n');

outRB=fullfile(projectRootRB,'evaluation','cfar_robustness_results.mat');
save(outRB,'scenarioRB','methodRB','gapRB','seedTrainRB','seedTestRB','seedNoiseRB',...
    'nTrainRB','nTestRB','nNoiseRB','trainCountRB','nEventsRB','nDetectedRB',...
    'nClassifiedRB','nStrictRB','nMergedRB','nSpuriousRB','nWiFiRegionsRB',...
    'nWiFiEventsRB','sceneWifiStrictRB','sceneWifiCountRB','wifiPredCountRB',...
    'startErrorRB','endErrorRB','noiseRegionRB','noiseCellsRB','nTestedCellsRB');
fprintf('Saved: %s\n',outRB);

%% Local helper functions. Ground truth is *never* an input to detector or classifier.
function [iq,truth]=make_scene_rb_(seed,mode,includeChirp,Fs,sigma2,N)
    rng(seed,'twister');
    iq=sqrt(sigma2/2)*(randn(N,1)+1i*randn(N,1));
    truth=zeros(0,3);
    if strcmp(mode,'overlap') || strcmp(mode,'adjacent_wifi')
        for i=1:2
            waveform=make_hopping_tone(Fs,1e-3,(rand-0.5)*400e3,8+7*rand,sigma2);
            [iq,truth]=place_rb_(iq,truth,waveform,1,(1.7+(i-1)*1.6)*1e-3,Fs);
        end
        wDur=(0.8+0.4*rand)*1e-3;
        wifi1=make_wifi_like(Fs,wDur,(200+300*rand)*1e3,8+7*rand,sigma2);
        wifiStart=5.7e-3;
        [iq,truth]=place_rb_(iq,truth,wifi1,2,wifiStart,Fs);
        if strcmp(mode,'overlap')
            waveform=make_hopping_tone(Fs,1e-3,(rand-0.5)*400e3,8+7*rand,sigma2);
            [iq,truth]=place_rb_(iq,truth,waveform,1,wifiStart+0.15e-3,Fs);
        else
            wifi2=make_wifi_like(Fs,(0.8+0.4*rand)*1e-3,(200+300*rand)*1e3,8+7*rand,sigma2);
            [iq,truth]=place_rb_(iq,truth,wifi2,2,wifiStart+wDur+(0.10+0.15*rand)*1e-3,Fs);
            waveform=make_hopping_tone(Fs,1e-3,(rand-0.5)*400e3,8+7*rand,sigma2);
            [iq,truth]=place_rb_(iq,truth,waveform,1,9.0e-3,Fs);
        end
        drone=make_drone_ctrl_like(Fs,3e-3,(rand-0.5)*300e3,(3+4*rand)*1e3,8+7*rand,sigma2);
        [iq,truth]=place_rb_(iq,truth,drone,3,12.0e-3,Fs);
        if includeChirp
            chirp=make_chirp(Fs,3e-3,-100e3,250e3,8+7*rand,sigma2);
            [iq,truth]=place_rb_(iq,truth,chirp,4,16.0e-3,Fs);
        end
        return;
    end
    kind=[1 1 1 2 3];if includeChirp,kind=[kind 4];end
    kind=kind(randperm(numel(kind)));
    if strcmp(mode,'variable_dwell'),cur=round(1.1e-3*Fs);
    else,cur=round(1.5e-3*Fs);end
    for k=kind
        if strcmp(mode,'low_snr'),snr=6*rand;else,snr=8+7*rand;end
        if strcmp(mode,'variable_dwell')
            durHop=(0.4+1.2*rand)*1e-3;
            durWifi=(0.3+1.5*rand)*1e-3;
            durDrone=(2+1.5*rand)*1e-3;
        else
            durHop=1e-3;durWifi=(0.5+rand)*1e-3;durDrone=(2+2*rand)*1e-3;
        end
        switch k
            case 1,s=make_hopping_tone(Fs,durHop,(rand-0.5)*400e3,snr,sigma2);
            case 2
                bw=(200+300*rand)*1e3;
                if strcmp(mode,'ofdm_shift'),s=make_qpsk_ofdm_rb_(Fs,durWifi,snr,sigma2);
                else,s=make_wifi_like(Fs,durWifi,bw,snr,sigma2);end
            case 3,s=make_drone_ctrl_like(Fs,durDrone,(rand-0.5)*300e3,(3+4*rand)*1e3,snr,sigma2);
            case 4,s=make_chirp(Fs,3e-3,-100e3,250e3,snr,sigma2);
        end
        if cur+numel(s)>N-500
            % Match the previous experiment's 20-ms sequential scene: if
            % the next event does not fit, do not insert a truncated event.
            break;
        end
        iq(cur+(1:numel(s)))=iq(cur+(1:numel(s)))+s;
        truth(end+1,:)=[k,cur/Fs,(cur+numel(s))/Fs]; %#ok<AGROW>
        if strcmp(mode,'variable_dwell'),cur=cur+numel(s)+round(350+350*rand);
        else,cur=cur+numel(s)+round(500+1000*rand);end
    end
end
function [iq,truth]=place_rb_(iq,truth,waveform,k,startSec,Fs)
    startSample=round(startSec*Fs);
    idx=startSample+(1:numel(waveform));
    assert(idx(1)>=1 && idx(end)<=numel(iq),'Fixed placement outside recording.');
    iq(idx)=iq(idx)+waveform;
    truth(end+1,:)=[k,startSample/Fs,(startSample+numel(waveform))/Fs];
end
function sig=make_qpsk_ofdm_rb_(Fs,dur,snrDb,sigma2)
    % Alternative generator: 64 subcarriers, 16-sample CP, independent QPSK
    % symbols on 48 occupied bins. It is deliberately NOT 802.11-compliant.
    n=round(Fs*dur);Nfft=64;cp=16;nSym=ceil(n/(Nfft+cp));
    seq=zeros(nSym*(Nfft+cp),1);
    used=[-24:-1,1:24]; % excludes DC, centered at baseband
    for i=1:nSym
        q=(2*randi([0,1],numel(used),1)-1)+...
          1i*(2*randi([0,1],numel(used),1)-1);
        xf=zeros(Nfft,1);
        ix=mod(used,Nfft)+1;
        xf(ix)=q/sqrt(2);
        td=ifft(xf,Nfft);
        sym=[td(end-cp+1:end);td];
        ixSym=(i-1)*(Nfft+cp)+(1:(Nfft+cp));
        seq(ixSym)=sym;
    end
    sig=seq(1:n);
    sig=sig*sqrt(sigma2*10^(snrDb/10)/max(mean(abs(sig).^2),eps));
end
function masks=make_masks_rb_(iq,nfft,hop,win,U,Fs,nGuard,nRef,pfa)
    nCols=floor((numel(iq)-nfft)/hop)+1;
    P=zeros(nfft,nCols);
    for c=1:nCols
        block=iq((c-1)*hop+(1:nfft)).*win;
        P(:,c)=abs(fftshift(fft(block))).^2/(Fs*U);
    end
    [ca,os]=cfar_pair_spectrogram(P,nGuard,nRef,pfa);
    masks={ca,os};
end
function [X,Y,matched]=features_rb_(iq,spans,truth,Fs,nfftF,winF,UF,classNames)
    n=size(spans,1);X=zeros(n,5);Y=cell(n,1);matched=cell(n,1);
    for r=1:n
        a=max(1,round(spans(r,1)*Fs));b=min(numel(iq),round(spans(r,2)*Fs));
        X(r,:)=extract_features_from_burst(iq(a:b),Fs,nfftF,winF,UF);
        overlap=max(0,min(spans(r,2),truth(:,3))-max(spans(r,1),truth(:,2)));
        ix=find(overlap>0.2*(truth(:,3)-truth(:,2)));
        matched{r}=ix(:).';
        if isempty(ix),Y{r}='(no overlap)';
        elseif numel(ix)>1,Y{r}='(merged)';
        else,Y{r}=classNames{truth(ix,1)};end
    end
end
function labels=predict_rb_(X,model)
    labels=repmat({'NOT_TRAINED'},size(X,1),1);
    if isempty(model) || isempty(X),return;end
    labels=cellstr(predict(model.tree,X));
    z=(X-model.mu)./model.sd;
    nearest=min(pdist2(z,model.z),[],2);
    ood=(nearest>model.thr);
    labels(ood)=repmat({'UNKNOWN'},nnz(ood),1);
end
function paired_compare_rb_(d,label,seed)
    d=d(isfinite(d));
    if isempty(d)
        fprintf('    %s: unavailable (no paired WiFi events).\n',label);
        return;
    end
    rng(seed,'twister');boot=zeros(2000,1);
    for j=1:2000
        idx=randi(numel(d),numel(d),1);
        boot(j)=100*mean(d(idx));
    end
    ci=prctile(boot,[2.5 97.5]);
    fprintf('    %s: %+5.1f pp, 95%% paired scene bootstrap [%+5.1f,%+5.1f] pp (n=%d)\n',...
        label,100*mean(d),ci(1),ci(2),numel(d));
end
