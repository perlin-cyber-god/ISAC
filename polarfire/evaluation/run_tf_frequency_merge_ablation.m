%% Frequency-constrained vs time-only OS-CFAR grouping: diagnostic ablation.
% Run from polarfire/: run('evaluation/run_tf_frequency_merge_ablation.m')
% Independent synthetic IQ is passed to each grouping arm on each trial.
% Grouping uses ONLY composite noisy-IQ OS-CFAR binary mask, no oracle.
% Clean per-source STFT power is used ONLY afterward for evaluation.
% Does NOT claim source separation or operational classification.
rootTM=fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(rootTM));
run(fullfile(rootTM,'config.m'));
test_tf_band_merge();

seedTM=710001; nTrialsTM=80;
modesTM={'isolated_wifi','separate_frequency','overlapping_frequency'};
snrTM=[6 12];
labelsTM={'raw 4-connected','time-only gap=0','TF gap=25kHz','TF gap=75kHz','TF gap=150kHz'};
freqGapTM=[Inf Inf 25e3 75e3 150e3];
timeGapTM=[-1 0 0 0 0];
nFFTtm=512;hopTM=nFFTtm/4;winTM=hann(nFFTtm);uTM=sum(winTM.^2);
ngTM=10;nrTM=12;pfaTM=1e-4;minCellsTM=6;
nSamplesTM=round(Fs*4e-3);
nColsTM=floor((nSamplesTM-nFFTtm)/hopTM)+1;
tAxisTM=((0:nColsTM-1)*hopTM+nFFTtm/2)/Fs;
validRowsTM=(ngTM+nrTM+1):(nFFTtm-ngTM-nrTM);
validMaskTM=false(nFFTtm,nColsTM);validMaskTM(validRowsTM,:)=true;

% Dimensions [mode,SNR,grouping method].
numGroupsTM=zeros(3,2,5); wifiPureTM=zeros(3,2,5);
tonePureTM=zeros(3,2,5);mixedTM=zeros(3,2,5);
resolvedTM=zeros(3,2,5);isolatedOneTM=zeros(3,2,5);
coverWifiTM=zeros(3,2);coverToneTM=zeros(3,2);
% Detection-group "purity" metric uses oracle source STFT power shares.
% Minimum retained *source* power avoids credit for tiny weak fragments.
mixShareTM=0.10;minWifiPowerCoverageTM=0.05;minTonePowerCoverageTM=0.20;

fprintf('=== EXPERIMENT: TF-constrained grouping (NO classifier) ===\n');
fprintf('80 independent scenes per SNR per mode. OS-CFAR FFT=%d, target Pfa=%.0e.\n',nFFTtm,pfaTM);
fprintf('Grouping: binary detected cells only. Truth used exclusively for scoring.\n');
for modeIndexTM=1:numel(modesTM)
    for snIndexTM=1:numel(snrTM)
        fprintf('  %-22s SNR %d dB ...\n',modesTM{modeIndexTM},snrTM(snIndexTM));
        for trialTM=1:nTrialsTM
            rng(seedTM+trialTM+10000*modeIndexTM+100000*snIndexTM,'twister');
            noiseTM=sqrt(sigma2/2)*(randn(nSamplesTM,1)+1i*randn(nSamplesTM,1));
            srcWifiTM=zeros(nSamplesTM,1);
            srcToneTM=zeros(nSamplesTM,1);
            startTM=round(1.35e-3*Fs);
            switch modeIndexTM
                case 1
                    wifiWidthTM=350e3;toneFreqTM=NaN;
                case 2
                    wifiWidthTM=200e3;toneFreqTM=330e3;
                case 3
                    wifiWidthTM=400e3;toneFreqTM=40e3;
            end
            wifiTM=make_wifi_like(Fs,1.2e-3,wifiWidthTM,snrTM(snIndexTM),sigma2);
            idxWifiTM=startTM+(1:numel(wifiTM));
            srcWifiTM(idxWifiTM)=wifiTM;
            if modeIndexTM>1
                toneTM=make_hopping_tone(Fs,1.0e-3,toneFreqTM,snrTM(snIndexTM),sigma2);
                idxToneTM=startTM+round(0.15e-3*Fs)+(1:numel(toneTM));
                srcToneTM(idxToneTM)=toneTM;
            end
            rxTM=noiseTM+srcWifiTM+srcToneTM;
            pRxTM=stft_power_tm_(rxTM,nFFTtm,hopTM,winTM,Fs,uTM);
            pWifiTM=stft_power_tm_(srcWifiTM,nFFTtm,hopTM,winTM,Fs,uTM);
            pToneTM=stft_power_tm_(srcToneTM,nFFTtm,hopTM,winTM,Fs,uTM);
            [~,maskTM]=cfar_pair_spectrogram(pRxTM,ngTM,nrTM,pfaTM);
            denWiTM=max(sum(pWifiTM(validMaskTM)),eps);
            denToTM=max(sum(pToneTM(validMaskTM)),eps);
            coverWifiTM(modeIndexTM,snIndexTM)=coverWifiTM(modeIndexTM,snIndexTM)+...
                sum(pWifiTM(maskTM))/denWiTM;
            if modeIndexTM>1
                coverToneTM(modeIndexTM,snIndexTM)=coverToneTM(modeIndexTM,snIndexTM)+...
                    sum(pToneTM(maskTM))/denToTM;
            end
            for miTM=1:numel(labelsTM)
                [groupsTM,~]=tf_band_merge_cfar_regions(maskTM,tAxisTM,nFFTtm,Fs, ...
                    minCellsTM,timeGapTM(miTM),freqGapTM(miTM));
                numGroupsTM(modeIndexTM,snIndexTM,miTM)=...
                    numGroupsTM(modeIndexTM,snIndexTM,miTM)+numel(groupsTM);
                nWiTM=0;nToTM=0;nMixedTM=0;
                for giTM=1:numel(groupsTM)
                    pixTM=groupsTM(giTM).pixelIdx;
                    eWifiTM=sum(pWifiTM(pixTM));
                    eToneTM=sum(pToneTM(pixTM));
                    wifiShareTM=eWifiTM/max(eWifiTM+eToneTM,eps);
                    toneShareTM=eToneTM/max(eWifiTM+eToneTM,eps);
                    wifiCoverageTM=eWifiTM/denWiTM;
                    toneCoverageTM=eToneTM/denToTM;
                    if wifiShareTM>=1-mixShareTM && wifiCoverageTM>=minWifiPowerCoverageTM
                        nWiTM=nWiTM+1;
                    elseif toneShareTM>=1-mixShareTM && toneCoverageTM>=minTonePowerCoverageTM && modeIndexTM>1
                        nToTM=nToTM+1;
                    elseif wifiShareTM>=mixShareTM && toneShareTM>=mixShareTM
                        nMixedTM=nMixedTM+1;
                    end
                end
                wifiPureTM(modeIndexTM,snIndexTM,miTM)=wifiPureTM(modeIndexTM,snIndexTM,miTM)+nWiTM;
                tonePureTM(modeIndexTM,snIndexTM,miTM)=tonePureTM(modeIndexTM,snIndexTM,miTM)+nToTM;
                mixedTM(modeIndexTM,snIndexTM,miTM)=mixedTM(modeIndexTM,snIndexTM,miTM)+nMixedTM;
                if modeIndexTM==1
                    % Requires one retained group with >=5% oracle WiFi power.
                    isolatedOneTM(modeIndexTM,snIndexTM,miTM)=...
                        isolatedOneTM(modeIndexTM,snIndexTM,miTM)+(numel(groupsTM)==1 && nWiTM==1);
                else
                    % Diagnostic feasibility of separately attributed groups.
                    % NOT a measured classifier/source separation success rate.
                    resolvedTM(modeIndexTM,snIndexTM,miTM)=...
                        resolvedTM(modeIndexTM,snIndexTM,miTM)+(nWiTM>=1 && nToTM>=1 && nMixedTM==0);
                end
            end
        end
    end
end

numGroupsTM=numGroupsTM/nTrialsTM;
wifiPureTM=wifiPureTM/nTrialsTM;
tonePureTM=tonePureTM/nTrialsTM;
mixedTM=mixedTM/nTrialsTM;
coverWifiTM=coverWifiTM/nTrialsTM;
coverToneTM=coverToneTM/nTrialsTM;

fprintf('\n=== Grouping results (means over %d trials; not classification) ===\n',nTrialsTM);
fprintf('Scenario                 SNR  method                groups   WiPure  TonePure  mixed  diagnostic%%\n');
for moTM=1:numel(modesTM)
    for snTM=1:numel(snrTM)
        for armTM=1:numel(labelsTM)
            if moTM==1
                rateTM=100*isolatedOneTM(moTM,snTM,armTM)/nTrialsTM;
            else
                rateTM=100*resolvedTM(moTM,snTM,armTM)/nTrialsTM;
            end
            fprintf('%-23s  %2d  %-20s %5.2f     %5.2f   %5.2f    %5.2f  %6.1f\n', ...
                modesTM{moTM},snrTM(snTM),labelsTM{armTM},...
                numGroupsTM(moTM,snTM,armTM),wifiPureTM(moTM,snTM,armTM), ...
                tonePureTM(moTM,snTM,armTM),mixedTM(moTM,snTM,armTM),rateTM);
        end
        if moTM==1
            fprintf('  OS detected-cell oracle WiFi energy coverage: %5.1f%%\n',...
                100*coverWifiTM(moTM,snTM));
        else
            fprintf('  OS detected-cell oracle power coverage: WiFi %5.1f%%, tone %5.1f%%\n',...
                100*coverWifiTM(moTM,snTM),100*coverToneTM(moTM,snTM));
        end
    end
end
fprintf(['diagnostic%%: isolated case = exactly one eligible WiFi group; ',...
    'two-source case = >=1 pure group/source and zero mixed groups.\n']);
fprintf(['This oracle-powered GROUPING metric is not event-level classification, ',...
    'not an operational source separation score, and must not select a ',...
    'configuration without fresh held-out test data.\n']);
outputTM=fullfile(rootTM,'evaluation','tf_frequency_merge_ablation_results.mat');
save(outputTM,'seedTM','nTrialsTM','modesTM','snrTM','labelsTM',...
    'freqGapTM','timeGapTM','numGroupsTM','wifiPureTM','tonePureTM',...
    'mixedTM','coverWifiTM','coverToneTM','resolvedTM','isolatedOneTM',...
    'mixShareTM','minWifiPowerCoverageTM','minTonePowerCoverageTM');
fprintf('Saved: %s\n',outputTM);

function P=stft_power_tm_(iq,nfft,hop,win,Fs,U)
    nCols=floor((numel(iq)-nfft)/hop)+1;
    P=zeros(nfft,nCols);
    for col=1:nCols
        frame=iq((col-1)*hop+(1:nfft)).*win;
        P(:,col)=abs(fftshift(fft(frame))).^2/(Fs*U);
    end
end
