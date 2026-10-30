%% Paired OS-CFAR temporal-merge + classifier ablation (NEW TEST)
% Run directly in MATLAB from project root:
%   run('evaluation/run_wifi_merge_classification.m')
% Runs independently of main.m and does not modify existing pipeline files.
% PRIMARY PREDECLARED COMPARISON: OS gap=1 vs CA raw, STRICT one-to-one
% correctly classified WiFi event recall; other OS gap choices exploratory.
% Scores event-level recall, fragmentation, cross-emitter merging, OOD and
% noise-only post-group false events on IDENTICAL scenes across methods.
% All signal-generation seeds differ from earlier experiments.
projectRootWM = fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(projectRootWM));
run(fullfile(projectRootWM,'config.m'));
test_temporal_merge();

nTrainWM=160; nTestWM=100; nNoiseWM=60;
seedTrainWM=280001; seedTestWM=290001; seedNoiseWM=300001;
methodWM={'CA raw','OS raw','OS gap=0','OS gap=1','OS gap=2'};
mergeGapWM=[-1,-1,0,1,2];
KWM=numel(methodWM);
classWM={'Hopping-tone','WiFi-like','Drone-ctrl-like','CHIRP'};
knownWM=classWM(1:3);
NguardWM=10; NrefWM=12; PfaWM=1e-4; minCellsWM=6;
fftLenWM=512; fftHopWM=fftLenWM/4;
winWM=hann(fftLenWM); UWM=sum(winWM.^2);
fftFeatWM=256; winFeatWM=hann(fftFeatWM); UFeatWM=sum(winFeatWM.^2);
NW=round(Fs*20e-3);
nColsWM=floor((NW-fftLenWM)/fftHopWM)+1;
tWM=((0:nColsWM-1)*fftHopWM + fftLenWM/2)/Fs;

% All five methods see the exact same training scene, one scene per seed.
trainXWM=cell(1,KWM); trainYWM=cell(1,KWM);
for mWM=1:KWM
    trainXWM{mWM}=zeros(0,5);trainYWM{mWM}=cell(0,1);
end
fprintf('=== NEW: end-to-end OS/CA comparison + temporal merging ===\n');
fprintf('Training %d identical random scenes per arm (seed %d onward)...\n',nTrainWM,seedTrainWM);
for scWM=1:nTrainWM
    [iqWM,truthWM]=make_scene_wm_(seedTrainWM+scWM-1,false,Fs,sigma2,NW);
    [masksWM,~]=masks_scene_wm_(iqWM,fftLenWM,fftHopWM,winWM,UWM,Fs,NguardWM,NrefWM,PfaWM);
    for mWM=1:KWM
        sourceWM=1+(mWM>1);
        [spansWM,~,~]=temporal_merge_cfar_regions(masksWM{sourceWM},tWM,fftLenWM,Fs,minCellsWM,mergeGapWM(mWM));
        [xWM,yWM]=region_features_wm_(iqWM,spansWM,truthWM,Fs,fftFeatWM,winFeatWM,UFeatWM,classWM);
        keepWM=ismember(yWM,knownWM);  % Train only on unambiguous detected known-class regions.
        trainXWM{mWM}=[trainXWM{mWM};xWM(keepWM,:)]; %#ok<AGROW>
        trainYWM{mWM}=[trainYWM{mWM};yWM(keepWM)]; %#ok<AGROW>
    end
    if mod(scWM,40)==0, fprintf('  %d/%d training scenes\n',scWM,nTrainWM); end
end

modelsWM=cell(1,KWM);
trainCountWM=zeros(KWM,3);
featureNamesWM={'centerFreq_kHz','BW_kHz','duration_ms','instBW_kHz','cyclicStrength'};
for mWM=1:KWM
    for kkWM=1:3,trainCountWM(mWM,kkWM)=sum(strcmp(trainYWM{mWM},knownWM{kkWM}));end
    if any(trainCountWM(mWM,:)==0)
        warning('%s has missing training classes: %s; classification metrics unavailable for this arm.',...
            methodWM{mWM},mat2str(trainCountWM(mWM,:)));
        modelsWM{mWM}=[];continue;
    end
    xWM=trainXWM{mWM};yWM=trainYWM{mWM};
    MWM.tree=fitctree(xWM,categorical(yWM),'MaxNumSplits',7,'PredictorNames',featureNamesWM);
    MWM.mu=mean(xWM,1);
    MWM.sd=std(xWM,0,1)+1e-9;
    MWM.z=(xWM-MWM.mu)./MWM.sd;
    distWM=pdist2(MWM.z,MWM.z);
    distWM(1:size(distWM,1)+1:end)=Inf;
    MWM.thr=prctile(min(distWM,[],2),99);
    modelsWM{mWM}=MWM;
    clear distWM;
end
fprintf('\nTraining regions: [hop WiFi drone]\n');
for mWM=1:KWM
    fprintf('%-10s : [%d %d %d]\n',methodWM{mWM},trainCountWM(mWM,:));
end

% Truth-level event accounting: an event is detected if any region overlaps
% >20%% of its true duration (historical recall criterion). An event counts
% as correctly classified only via a NON-AMBIGUOUS matching region.
totalWM=zeros(KWM,4); detectedWM=zeros(KWM,4); correctWM=zeros(KWM,4);
strictWM=zeros(KWM,4);
numRegionWM=zeros(KWM,1); spuriousWM=zeros(KWM,1); mergedWM=zeros(KWM,1);
wifiFragmentSumWM=zeros(KWM,1); wifiEventsWM=zeros(KWM,1);
wifiBoundaryErrWM=cell(KWM,1);
trialWifiDetWM=false(nTestWM,KWM);
trialWifiCorrectWM=false(nTestWM,KWM);
trialWifiStrictWM=false(nTestWM,KWM);
trialWifiPresentWM=false(nTestWM,1);
confRowsWM=[classWM,{'(no overlap)','(merged)'}];
confColsWM=[knownWM,{'UNKNOWN'}];
confusionWM=zeros(KWM,numel(confRowsWM),numel(confColsWM));

fprintf('\nEvaluating %d FRESH paired mixed-signal scenes (seed %d onward)...\n',nTestWM,seedTestWM);
for scWM=1:nTestWM
    [iqWM,truthWM]=make_scene_wm_(seedTestWM+scWM-1,true,Fs,sigma2,NW);
    trialWifiPresentWM(scWM)=any(truthWM(:,1)==2);
    [masksWM,~]=masks_scene_wm_(iqWM,fftLenWM,fftHopWM,winWM,UWM,Fs,NguardWM,NrefWM,PfaWM);
    for mWM=1:KWM
        sourceWM=1+(mWM>1);
        [spansWM,~,~]=temporal_merge_cfar_regions(masksWM{sourceWM},tWM,fftLenWM,Fs,minCellsWM,mergeGapWM(mWM));
        [xWM,yWM,regionMatchedWM]=region_features_wm_(iqWM,spansWM,truthWM,Fs,fftFeatWM,winFeatWM,UFeatWM,classWM);
        predWM=repmat({'NOT_TRAINED'},size(xWM,1),1);
        if ~isempty(modelsWM{mWM}) && ~isempty(xWM)
            modelWM=modelsWM{mWM};
            predWM=cellstr(predict(modelWM.tree,xWM));
            zWM=(xWM-modelWM.mu)./modelWM.sd;
            % NN distances, chunked to avoid an nRegions x nTrain x 5 array.
            nnWM=min(pdist2(zWM,modelWM.z),[],2);
            outlierWM=(nnWM > modelWM.thr);
            predWM(outlierWM)=repmat({'UNKNOWN'},nnz(outlierWM),1);
        end
        numRegionWM(mWM)=numRegionWM(mWM)+size(spansWM,1);
        spuriousWM(mWM)=spuriousWM(mWM)+sum(strcmp(yWM,'(no overlap)'));
        mergedWM(mWM)=mergedWM(mWM)+sum(strcmp(yWM,'(merged)'));
        for rWM=1:numel(yWM)
            rowWM=find(strcmp(confRowsWM,yWM{rWM}),1);
            colWM=find(strcmp(confColsWM,predWM{rWM}),1);
            if ~isempty(rowWM)&&~isempty(colWM)
                confusionWM(mWM,rowWM,colWM)=confusionWM(mWM,rowWM,colWM)+1;
            end
        end
        for eWM=1:size(truthWM,1)
            kkWM=truthWM(eWM,1);
            totalWM(mWM,kkWM)=totalWM(mWM,kkWM)+1;
            candidateIdxWM=find(cellfun(@(ids)any(ids==eWM),regionMatchedWM));
            eventDetectedWM=~isempty(candidateIdxWM);
            detectedWM(mWM,kkWM)=detectedWM(mWM,kkWM)+eventDetectedWM;
            if kkWM==2
                wifiFragmentSumWM(mWM)=wifiFragmentSumWM(mWM)+numel(candidateIdxWM);
                wifiEventsWM(mWM)=wifiEventsWM(mWM)+1;
                trialWifiDetWM(scWM,mWM)=eventDetectedWM;
            end
            if ~isempty(modelsWM{mWM})
                labelWM=classWM{kkWM};
                if kkWM==4,labelWM='UNKNOWN';end
                acceptableWM=candidateIdxWM(cellfun(@numel,regionMatchedWM(candidateIdxWM))==1);
                successWM=any(strcmp(predWM(acceptableWM),labelWM));
                correctWM(mWM,kkWM)=correctWM(mWM,kkWM)+successWM;
                strictSuccessWM=(numel(candidateIdxWM)==1 && ...
                    numel(regionMatchedWM{candidateIdxWM})==1 && ...
                    strcmp(predWM{candidateIdxWM},labelWM));
                strictWM(mWM,kkWM)=strictWM(mWM,kkWM)+strictSuccessWM;
                if kkWM==2
                    trialWifiCorrectWM(scWM,mWM)=successWM;
                    trialWifiStrictWM(scWM,mWM)=strictSuccessWM;
                    if ~isempty(acceptableWM)
                        [~,jjWM]=max(overlap_with_truth_wm_(spansWM(acceptableWM,:),truthWM(eWM,2:3)));
                        spanWM=spansWM(acceptableWM(jjWM),:);
                        wifiBoundaryErrWM{mWM}(end+1,1)=mean(abs(spanWM-truthWM(eWM,2:3)))*1e3; %#ok<AGROW>
                    end
                end
            end
        end
    end
    if mod(scWM,25)==0, fprintf('  %d/%d testing scenes\n',scWM,nTestWM); end
end

% Fresh NOISE-ONLY scenes: event-level false-positive rate (not cell Pfa).
falseEventNoiseWM=zeros(KWM,1); falseCellNoiseWM=zeros(2,1);
noiseTestedCellsWM=0;
validRowsWM=(NguardWM+NrefWM+1):(fftLenWM-(NguardWM+NrefWM));
fprintf('\nEvaluating %d fresh noise-only scenes...\n',nNoiseWM);
for scWM=1:nNoiseWM
    rng(seedNoiseWM+scWM-1,'twister');
    iqWM=sqrt(sigma2/2)*(randn(NW,1)+1i*randn(NW,1));
    [masksWM,~]=masks_scene_wm_(iqWM,fftLenWM,fftHopWM,winWM,UWM,Fs,NguardWM,NrefWM,PfaWM);
    noiseTestedCellsWM=noiseTestedCellsWM+numel(validRowsWM)*nColsWM;
    falseCellNoiseWM=falseCellNoiseWM+[nnz(masksWM{1});nnz(masksWM{2})];
    for mWM=1:KWM
        sourceWM=1+(mWM>1);
        spansWM=temporal_merge_cfar_regions(masksWM{sourceWM},tWM,fftLenWM,Fs,minCellsWM,mergeGapWM(mWM));
        falseEventNoiseWM(mWM)=falseEventNoiseWM(mWM)+size(spansWM,1);
    end
end

fprintf('\n=== HELD-OUT RESULTS: classification event recall on whole pipeline ===\n');
fprintf('%-11s  %-20s %-20s %-20s %-20s\n','Method','Hop det/cls (%)','WiFi det/cls (%)','Drone det/cls (%)','CHIRP det/OOD (%)');
for mWM=1:KWM
    valsWM=cell(1,4);
    for kWM=1:4
        valsWM{kWM}=sprintf('%4.1f / %4.1f',100*detectedWM(mWM,kWM)/max(1,totalWM(mWM,kWM)),...
            100*correctWM(mWM,kWM)/max(1,totalWM(mWM,kWM)));
    end
    fprintf('%-11s  %-20s %-20s %-20s %-20s\n',methodWM{mWM},valsWM{:});
end
fprintf('\n=== STRICT one-region, one-emitter, correct-label WiFi reconstruction (primary) ===\n');
for mWM=1:KWM
    fprintf('  %-11s %3d/%3d (%.1f%%)\n',methodWM{mWM},strictWM(mWM,2),totalWM(mWM,2),...
        100*strictWM(mWM,2)/max(1,totalWM(mWM,2)));
end
fprintf('\n=== Fragmentation / emitter cross-merges / false events ===\n');
fprintf('%-11s  WiFi regions/event | ambiguous merges | spurious mixed-scene | noise-only false events/scene | noise cell Pfa\n','Method');
for mWM=1:KWM
    sourceWM=1+(mWM>1);
    fprintf('%-11s  %7.2f           | %6d           | %6d             | %10.4f                  | %.4g\n',...
        methodWM{mWM},wifiFragmentSumWM(mWM)/max(wifiEventsWM(mWM),1),...
        mergedWM(mWM),spuriousWM(mWM),falseEventNoiseWM(mWM)/nNoiseWM,...
        falseCellNoiseWM(sourceWM)/noiseTestedCellsWM);
end
fprintf('\nWiFi median absolute boundary error per end (ms; best unambiguous matched region):\n');
for mWM=1:KWM
    if isempty(wifiBoundaryErrWM{mWM}),medWM=NaN;else,medWM=median(wifiBoundaryErrWM{mWM});end
    fprintf('  %-11s %.3f\n',methodWM{mWM},medWM);
end

% Paired 95%% bootstrap CI at the SCENE level. Exactly one WiFi event is
% present in most scenes, but use the actual per-trial indicators for the CI;
% missing WiFi events (if any) must be identified in the saved raw data.
rng(seedNoiseWM+500,'twister');
pairedDWM=double(trialWifiStrictWM(trialWifiPresentWM,4))-...
          double(trialWifiStrictWM(trialWifiPresentWM,1));
nPairedWM=numel(pairedDWM);
assert(nPairedWM>0,'No WiFi events in evaluation set');
bootWM=zeros(2000,1);
for bWM=1:numel(bootWM)
    ixWM=randi(nPairedWM,nPairedWM,1);
    bootWM(bWM)=100*mean(pairedDWM(ixWM));
end
ciWM=prctile(bootWM,[2.5 97.5]);
fprintf('\nPREDECLARED comparison OS gap=1 minus CA raw (STRICT WiFi reconstructed+correct recall): %+0.1f percentage points\n',100*mean(pairedDWM));
fprintf('Paired scene bootstrap 95%% interval: [%+.1f, %+.1f] pp (n=%d paired WiFi events)\n',ciWM(1),ciWM(2),nPairedWM);
fprintf('IMPORTANT: This does NOT show performance on captured over-the-air signals.\n');
fprintf('IMPORTANT: Candidate merged across >=2 emitters cannot earn correct-event credit.\n');
fprintf('IMPORTANT: Gap=0 and gap=2 are exploratory; select one only on a NEW holdout set.\n');
fprintf('Per-arm region-level confusion matrices (rows: true classes + spurious + merged; cols: known + UNKNOWN):\n');
for mWM=1:KWM
    fprintf('  %s\n',methodWM{mWM});
    disp(squeeze(confusionWM(mWM,:,:)));
end

save(fullfile(projectRootWM,'evaluation','wifi_merge_classification_results.mat'),...
    'methodWM','mergeGapWM','trainCountWM','totalWM','detectedWM','correctWM',...
    'numRegionWM','spuriousWM','mergedWM','wifiFragmentSumWM','wifiEventsWM','strictWM',...
    'wifiBoundaryErrWM','trialWifiDetWM','trialWifiCorrectWM','trialWifiStrictWM','trialWifiPresentWM','confusionWM',...
    'confRowsWM','confColsWM','falseEventNoiseWM','falseCellNoiseWM',...
    'noiseTestedCellsWM','pairedDWM','ciWM','nTrainWM','nTestWM','nNoiseWM',...
    'seedTrainWM','seedTestWM','seedNoiseWM');

%% Local functions (MATLAB R2016b+ script-local functions)
function [iq,truth]=make_scene_wm_(seed,withChirp,Fs,sigma2,N)
    rng(seed,'twister');
    iq=sqrt(sigma2/2)*(randn(N,1)+1i*randn(N,1));
    kinds=[1 1 1 2 3];if withChirp,kinds=[kinds 4];end
    kinds=kinds(randperm(numel(kinds)));
    cur=round(1.5e-3*Fs);
    truth=zeros(0,3);
    for kk=kinds
        snr=8+7*rand;
        switch kk
            case 1,s=make_hopping_tone(Fs,1e-3,(rand-0.5)*400e3,snr,sigma2);
            case 2,s=make_wifi_like(Fs,(0.5+rand)*1e-3,(200+300*rand)*1e3,snr,sigma2);
            case 3,s=make_drone_ctrl_like(Fs,(2+2*rand)*1e-3,(rand-0.5)*300e3,(3+4*rand)*1e3,snr,sigma2);
            case 4,s=make_chirp(Fs,3e-3,-100e3,250e3,snr,sigma2);
        end
        ns=numel(s);
        if cur+ns >= N-500,break;end
        iq(cur+(1:ns))=iq(cur+(1:ns))+s;
        truth(end+1,:)=[kk,cur/Fs,(cur+ns)/Fs]; %#ok<AGROW>
        cur=cur+ns+round(500+1000*rand);
    end
end

function [masks,P]=masks_scene_wm_(iq,segLen,hop,win,U,Fs,Nguard,Nref,pfa)
    cols=floor((numel(iq)-segLen)/hop)+1;
    P=zeros(segLen,cols);
    for col=1:cols
        f=iq((col-1)*hop+(1:segLen)).*win;
        P(:,col)=abs(fftshift(fft(f))).^2/(Fs*U);
    end
    [ca,os]=cfar_pair_spectrogram(P,Nguard,Nref,pfa);
    masks={ca,os};
end

function [X,Y,matched]=region_features_wm_(iq,spans,truth,Fs,segLenF,winF,UF,classNames)
    n=size(spans,1);
    X=zeros(n,5);Y=cell(n,1);matched=cell(n,1);
    for j=1:n
        span=spans(j,:);
        ia=max(1,round(span(1)*Fs));ib=min(numel(iq),round(span(2)*Fs));
        X(j,:)=extract_features_from_burst(iq(ia:ib),Fs,segLenF,winF,UF);
        overlaps=overlap_with_truth_wm_(span,truth(:,2:3));
        idx=find(overlaps > 0.2*(truth(:,3)-truth(:,2)));
        matched{j}=idx(:).';
        if isempty(idx),Y{j}='(no overlap)';
        elseif numel(idx)>1,Y{j}='(merged)';
        else,Y{j}=classNames{truth(idx,1)};
        end
    end
end

function v=overlap_with_truth_wm_(span,truthSpans)
    if isempty(truthSpans),v=zeros(0,1);return;end
    if size(span,1)>1
        v=max(0,min(span(:,2),truthSpans(2))-max(span(:,1),truthSpans(1)));
    else
        v=max(0,min(span(2),truthSpans(:,2))-max(span(1),truthSpans(:,1)));
    end
end
