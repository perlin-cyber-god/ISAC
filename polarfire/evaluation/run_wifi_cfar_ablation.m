%% WiFi detection diagnostic: CA-CFAR vs median OS-CFAR
% Fresh diagnostic, not a confirmatory claim. Standalone after config.m.
% Uses exactly the same synthetic WiFi generator, STFT and reference geometry
% as the existing pipeline. Evaluates detection and fragmentation only;
% DOES NOT assess classification, and does not merge or relabel regions.
% Execute from project root: run('evaluation/run_wifi_cfar_ablation.m')
% Assumptions: complex Gaussian iid time-domain noise and Hann window;
% analytic CFAR thresholds presume independent exponential spectral cells.
% Measured noise-only false alarm is reported separately.
if ~exist('Fs','var') || ~exist('sigma2','var')
    run(fullfile(fileparts(fileparts(mfilename('fullpath'))),'config.m'));
end
wifiTrials = 100;
noiseTrials = 50;
seedWifi = 190001;
seedNoise = 195001;
NguardW = 10; NrefW = 12; pfaW = 1e-4;
minCellsW = 6;
numRefW = 2*NrefW; orderW = numRefW/2;
alphaCAW = numRefW*(pfaW^(-1/numRefW)-1);
% For kth-smallest exponential reference value, the exact idealised OS
% false alarm probability is product_{j=0}^{k-1} (N-j)/(N-j+alpha).
funW = @(a) sum(log((numRefW-(0:orderW-1))./(numRefW-(0:orderW-1)+a))) - log(pfaW);
alphaOSW = fzero(funW,[0 1e5]);
lenW=512; hopW=lenW/4; winW=hann(lenW); UW=sum(winW.^2);
NW=round(Fs*20e-3); colsW=floor((NW-lenW)/hopW)+1;
tW=((0:colsW-1)*hopW+lenW/2)/Fs;
validW=(NguardW+NrefW+1):(lenW-(NguardW+NrefW));
offW=[-(NguardW+NrefW):-NguardW-1, NguardW+1:NguardW+NrefW];
nRunW=wifiTrials+noiseTrials;
% Event recall is duration overlap of at least one post-size-filter
% region, directly analogous to the existing evaluation's >20% criterion.
hitW=zeros(2,wifiTrials); regionW=zeros(2,wifiTrials);
noiseCountsW=zeros(2,1); noiseCellsW=0;
rngBeforeW=rng; cleanupW=onCleanup(@() rng(rngBeforeW)); %#ok<NASGU>
for trialW=1:nRunW
    isNoiseW=trialW>wifiTrials;
    if isNoiseW, rng(seedNoise+trialW-wifiTrials-1,'twister');
    else, rng(seedWifi+trialW-1,'twister'); end
    iqW=sqrt(sigma2/2)*(randn(NW,1)+1i*randn(NW,1));
    if ~isNoiseW
        wifiStartW=6e-3;
        wifiSNRW=8+7*rand;
        signalW=make_wifi_like(Fs,0.8e-3,(200+300*rand)*1e3,wifiSNRW,sigma2);
        startSampleW=round(wifiStartW*Fs);
        iqW(startSampleW+(1:numel(signalW)))=iqW(startSampleW+(1:numel(signalW)))+signalW;
        wifiEndW=wifiStartW+numel(signalW)/Fs;
    end
    pwW=zeros(lenW,colsW);
    for cW=1:colsW
        frameW=iqW((cW-1)*hopW+(1:lenW)).*winW;
        pwW(:,cW)=abs(fftshift(fft(frameW))).^2/(Fs*UW);
    end
    % CA and OS use exactly the same 24 reference cells per CUT.
    maskCAW=false(lenW,colsW); maskOSW=false(lenW,colsW);
    csW=[zeros(1,colsW);cumsum(pwW,1)];
    refSumW=csW(validW-NguardW,:)-csW(validW-(NguardW+NrefW),:) + ...
        csW(validW+(NguardW+NrefW)+1,:)-csW(validW+NguardW+1,:);
    maskCAW(validW,:)=pwW(validW,:)>alphaCAW*refSumW/numRefW;
    refIdxW=validW(:)+offW;
    sortedRefW=sort(reshape(pwW(refIdxW(:),:),numel(validW),numRefW,colsW),2);
    medRefW=reshape(sortedRefW(:,orderW,:),numel(validW),colsW);
    maskOSW(validW,:)=pwW(validW,:)>alphaOSW*medRefW;
    masksW={maskCAW,maskOSW};
    if isNoiseW
        noiseCellsW=noiseCellsW+numel(validW)*colsW;
        for aiW=1:2, noiseCountsW(aiW)=noiseCountsW(aiW)+nnz(masksW{aiW}); end
    else
        for aiW=1:2
            [spansW, nRegionsW]=wifi_regions_(masksW{aiW},tW,lenW,Fs,minCellsW);
            regionW(aiW,trialW)=nRegionsW;
            if ~isempty(spansW)
                overlapW=min(spansW(:,2),wifiEndW)-max(spansW(:,1),wifiStartW);
                hitW(aiW,trialW)=any(overlapW>0.2*(wifiEndW-wifiStartW));
            end
        end
    end
    if mod(trialW,25)==0 || trialW==nRunW
        fprintf('WiFi CFAR diagnostic: %d/%d scenes\n',trialW,nRunW);
    end
end
fprintf('\n=== WiFi-only diagnostic (NOT full-scene classification) ===\n');
fprintf('Parameters: %d WiFi, %d noise-only, pfa design=%.1e, order=%d/%d\n',wifiTrials,noiseTrials,pfaW,orderW,numRefW);
fprintf('Analytical CA alpha %.4f, OS alpha %.4f\n',alphaCAW,alphaOSW);
for aiW=1:2
    if aiW==1, nameW='CA-CFAR'; else, nameW='OS-CFAR'; end
    fprintf('%s: WiFi temporal recall %d/%d (%.1f%%), mean kept regions %.2f, median kept regions %.1f, noise-only cell false alarm %.4g (%d / %d)\n', ...
        nameW,sum(hitW(aiW,:)),wifiTrials,100*mean(hitW(aiW,:)),mean(regionW(aiW,:)),median(regionW(aiW,:)), ...
        noiseCountsW(aiW)/noiseCellsW,noiseCountsW(aiW),noiseCellsW);
end
fprintf('NOTE: Region counts include all kept isolated WiFi-scene regions; they are NOT classified WiFi instances.\n');
fprintf('NOTE: Hann/STFT correlation and multiple tests mean empirical Pfa can differ from design.\n');
fprintf('NEXT: If OS wins detection, test temporal merging and retrain/evaluate classifier on identical scenes.\n');
rootW=fileparts(fileparts(mfilename('fullpath')));
save(fullfile(rootW,'evaluation','wifi_cfar_ablation_results.mat'), ...
    'hitW','regionW','noiseCountsW','noiseCellsW','alphaCAW','alphaOSW', ...
    'wifiTrials','noiseTrials','seedWifi','seedNoise','NguardW','NrefW','pfaW','minCellsW');

function [spans,numKept]=wifi_regions_(mask,timeAxis,nfft,fs,minCells)
% 4-connectivity without image toolbox; an explicit queue avoids deep stack.
[nRows,nCols]=size(mask); visited=false(nRows,nCols);
spans=zeros(0,2); numKept=0;
for row=1:nRows
    for col=1:nCols
        if ~mask(row,col) || visited(row,col), continue; end
        q=zeros(nnz(mask),1); head=1; tail=1;
        idx=sub2ind([nRows,nCols],row,col);q(1)=idx;visited(idx)=true;
        firstC=col;lastC=col;
        while head<=tail
            u=q(head);head=head+1;
            [r,c]=ind2sub([nRows,nCols],u);
            firstC=min(firstC,c);lastC=max(lastC,c);
            if r>1,   v=u-1; if mask(v)&&~visited(v),tail=tail+1;q(tail)=v;visited(v)=true;end,end
            if r<nRows,v=u+1; if mask(v)&&~visited(v),tail=tail+1;q(tail)=v;visited(v)=true;end,end
            if c>1,   v=u-nRows;if mask(v)&&~visited(v),tail=tail+1;q(tail)=v;visited(v)=true;end,end
            if c<nCols,v=u+nRows;if mask(v)&&~visited(v),tail=tail+1;q(tail)=v;visited(v)=true;end,end
        end
        if tail>=minCells
            numKept=numKept+1;
            spans(end+1,:)=[timeAxis(firstC)-nfft/(2*fs),timeAxis(lastC)+nfft/(2*fs)]; %#ok<AGROW>
        end
    end
end
end
