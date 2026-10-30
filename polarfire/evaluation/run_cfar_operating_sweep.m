%% Standalone diagnostic: CA/OS operating curves by SNR, waveform, STFT and design-Pfa
% Run from polarfire root: run('evaluation/run_cfar_operating_sweep.m')
% NOT a classifier experiment and NOT a calibrated real-RF receiver measurement.
rootSW = fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(rootSW));
run(fullfile(rootSW,'config.m'));

% Freeze these settings BEFORE reporting results. This experiment is exploratory.
seedSW=520001; noiseSeedSW=530001;
formsSW={'multitone_350k','multitone_750k','qpsk_ofdm_750k'};
snrDbSW=[0 3 6 9 12 15];
nfftSW=[256 512 1024];
pfaSW=[1e-4 1e-3];
nTrialsSW=30; nNoiseSW=50;
Nsw=round(Fs*4e-3); % 4-ms controlled record with one centered 1-ms event
burstStartSW=round(Fs*1.5e-3); burstNsw=round(Fs*1e-3);
minCellsSW=6;
% [form,SNR,FFT,Pfa,method] where method: 1=CA,2=OS
nHitSW=zeros(numel(formsSW),numel(snrDbSW),numel(nfftSW),numel(pfaSW),2);
nOneSW=zeros(size(nHitSW)); % exactly one detected region overlapping event
nRegionsSW=zeros(size(nHitSW));
noiseRegionsSW=zeros(numel(nfftSW),numel(pfaSW),2);
noiseCellsSW=zeros(numel(nfftSW),numel(pfaSW),2);
noiseTestedSW=zeros(numel(nfftSW),numel(pfaSW));

fprintf('=== Exploratory CA/OS waveform x SNR x FFT x design-Pfa sweep ===\n');
fprintf('Bandwidth control: 350-kHz multitone, 750-kHz multitone, 750-kHz OFDM-like.\n');
fprintf('%d paired noisy scenes per point; %d noise-only records per detector geometry.\n',nTrialsSW,nNoiseSW);
for fiSW=1:numel(nfftSW)
    nfft= nfftSW(fiSW); hop=nfft/4; win=hann(nfft); U=sum(win.^2);
    nCols=floor((Nsw-nfft)/hop)+1;
    tAxis=((0:nCols-1)*hop+nfft/2)/Fs;
    % Preserve approximately the same physical guard / training bandwidth as
    % original 512-point geometry. Note count changes -> CFAR statistics change.
    guard=max(2,round(10*nfft/512));
    ref=max(3,round(12*nfft/512));
    validRows=(guard+ref+1):(nfft-guard-ref);
    for piSW=1:numel(pfaSW)
        pfa=pfaSW(piSW);
        fprintf('  FFT=%d, design Pfa=%.0e, guard=%d, refSide=%d\n',nfft,pfa,guard,ref);
        for wiSW=1:numel(formsSW)
            for siSW=1:numel(snrDbSW)
                for trial=1:nTrialsSW
                    % Same IQ realization for CA and OS within each trial.
                    % Independent seeds across conditions, no adaptive tuning.
                    rng(seedSW+trial+100*siSW+10000*wiSW+100000*fiSW+1000000*piSW,'twister');
                    noise=sqrt(sigma2/2)*(randn(Nsw,1)+1i*randn(Nsw,1));
                    if wiSW<=2
                        if wiSW==1, widthSW=350e3; else, widthSW=750e3; end
                        wave=make_wifi_like(Fs,burstNsw/Fs,widthSW,snrDbSW(siSW),sigma2);
                    else
                        wave=make_qpsk_ofdm_sw_(Fs,burstNsw,snrDbSW(siSW),sigma2);
                    end
                    mixed=noise;
                    idx=burstStartSW+(1:numel(wave)); mixed(idx)=mixed(idx)+wave;
                    P=stft_power_sw_(mixed,nfft,hop,win,Fs,U);
                    [maskCA,maskOS]=cfar_pair_spectrogram(P,guard,ref,pfa);
                    masks={maskCA,maskOS};
                    truth=[burstStartSW/Fs,(burstStartSW+numel(wave))/Fs];
                    for miSW=1:2
                        spans=temporal_merge_cfar_regions(masks{miSW},tAxis,nfft,Fs,minCellsSW,0);
                        olap=max(0,min(spans(:,2),truth(2))-max(spans(:,1),truth(1)));
                        matched=nnz(olap>0.20*(truth(2)-truth(1)));
                        nHitSW(wiSW,siSW,fiSW,piSW,miSW)=nHitSW(wiSW,siSW,fiSW,piSW,miSW)+(matched>0);
                        nOneSW(wiSW,siSW,fiSW,piSW,miSW)=nOneSW(wiSW,siSW,fiSW,piSW,miSW)+(matched==1);
                        nRegionsSW(wiSW,siSW,fiSW,piSW,miSW)=nRegionsSW(wiSW,siSW,fiSW,piSW,miSW)+size(spans,1);
                    end
                end
            end
        end
        for trial=1:nNoiseSW
            rng(noiseSeedSW+trial+100000*fiSW+1000000*piSW,'twister');
            pureNoise=sqrt(sigma2/2)*(randn(Nsw,1)+1i*randn(Nsw,1));
            P=stft_power_sw_(pureNoise,nfft,hop,win,Fs,U);
            [maskCA,maskOS]=cfar_pair_spectrogram(P,guard,ref,pfa);
            masks={maskCA,maskOS};
            noiseTestedSW(fiSW,piSW)=noiseTestedSW(fiSW,piSW)+numel(validRows)*nCols;
            for miSW=1:2
                noiseCellsSW(fiSW,piSW,miSW)=noiseCellsSW(fiSW,piSW,miSW)+nnz(masks{miSW});
                spans=temporal_merge_cfar_regions(masks{miSW},tAxis,nfft,Fs,minCellsSW,0);
                noiseRegionsSW(fiSW,piSW,miSW)=noiseRegionsSW(fiSW,piSW,miSW)+size(spans,1);
            end
        end
    end
end

fprintf('\n=== Single-event temporal detection rates (not classification) ===\n');
fprintf('Waveform             SNR  FFT    targetPfa   CA Pd%%  OS Pd%%    CA one%% OS one%%\n');
for wiSW=1:numel(formsSW)
    for siSW=1:numel(snrDbSW)
        for fiSW=1:numel(nfftSW)
            for piSW=1:numel(pfaSW)
                fprintf('%-20s %3d  %4d   %.0e    %6.1f  %6.1f    %6.1f  %6.1f\n',...
                    formsSW{wiSW},snrDbSW(siSW),nfftSW(fiSW),pfaSW(piSW),...
                    100*nHitSW(wiSW,siSW,fiSW,piSW,1)/nTrialsSW,...
                    100*nHitSW(wiSW,siSW,fiSW,piSW,2)/nTrialsSW,...
                    100*nOneSW(wiSW,siSW,fiSW,piSW,1)/nTrialsSW,...
                    100*nOneSW(wiSW,siSW,fiSW,piSW,2)/nTrialsSW);
            end
        end
    end
end
fprintf('\n=== Pure-noise control: measured, NOT nominal, false alarms ===\n');
fprintf('FFT    targetPfa   method   empiricalCellPfa    retainedFalseRegions/4ms\n');
for fiSW=1:numel(nfftSW)
    for piSW=1:numel(pfaSW)
        for miSW=1:2
            namesSW={'CA','OS'};
            fprintf('%4d   %.0e        %-3s      %.6g           %.4f\n',...
                nfftSW(fiSW),pfaSW(piSW),namesSW{miSW},...
                noiseCellsSW(fiSW,piSW,miSW)/max(1,noiseTestedSW(fiSW,piSW)),...
                noiseRegionsSW(fiSW,piSW,miSW)/nNoiseSW);
        end
    end
end
fprintf(['CA/OS are compared on paired signals, but different FFT sizes use different\n',...
         'guard/ref sample counts. This is an exploratory resolution trade-off.\n']);
outputSW=fullfile(rootSW,'evaluation','cfar_operating_sweep_results.mat');
save(outputSW,'formsSW','snrDbSW','nfftSW','pfaSW','nTrialsSW','nNoiseSW',...
    'seedSW','noiseSeedSW','nHitSW','nOneSW','nRegionsSW',...
    'noiseRegionsSW','noiseCellsSW','noiseTestedSW');
fprintf('Saved: %s\n',outputSW);
% Optional visual summary at the historical 512-point, 1e-4 operating point.
% Plotted detection is temporal-event overlap, NOT strict classification.
try
    [~,idxFFTsw]=min(abs(nfftSW-512));
    [~,idxPFAsw]=min(abs(pfaSW-1e-4));
    for miSW=1:2
        figSW=figure('Visible','off');hold on;
        for wiSW=1:numel(formsSW)
            yy=reshape(nHitSW(wiSW,:,idxFFTsw,idxPFAsw,miSW),1,[]);
            plot(snrDbSW,100*yy/nTrialsSW,'-o','LineWidth',1.25);
        end
        grid on;ylim([0 100]);
        xlabel('Synthetic waveform SNR (dB)');ylabel('Temporal-event detection (%)');
        namesSW={'CA','OS'};
        title(sprintf('%s-CFAR: %d-point STFT, design Pfa=%.0e',...
            namesSW{miSW},nfftSW(idxFFTsw),pfaSW(idxPFAsw)));
        legend(formsSW,'Location','southeast','Interpreter','none');
        figPathSW=fullfile(rootSW,'evaluation',sprintf('cfar_snr_%s.png',namesSW{miSW}));
        saveas(figSW,figPathSW);close(figSW);
        fprintf('Saved plot: %s\n',figPathSW);
    end
catch graphErrorSW
    warning('Optional plot generation unavailable: %s',graphErrorSW.message);
end

function P=stft_power_sw_(iq,nfft,hop,win,Fs,U)
    nCols=floor((numel(iq)-nfft)/hop)+1;
    P=zeros(nfft,nCols);
    for c=1:nCols
        seg=iq((c-1)*hop+(1:nfft)).*win;
        P(:,c)=abs(fftshift(fft(seg))).^2/(Fs*U);
    end
end
function sig=make_qpsk_ofdm_sw_(Fs,n,snrDb,sigma2)
    Nfft=64; cp=16; nSym=ceil(n/(Nfft+cp));
    sig=zeros(nSym*(Nfft+cp),1);
    used=[-24:-1,1:24]; ix=mod(used,Nfft)+1;
    for sym=1:nSym
        bits=(2*randi([0,1],numel(used),1)-1)+1i*(2*randi([0,1],numel(used),1)-1);
        bins=zeros(Nfft,1); bins(ix)=bits/sqrt(2);
        td=ifft(bins);
        block=[td(end-cp+1:end);td];
        sig((sym-1)*(Nfft+cp)+(1:Nfft+cp))=block;
    end
    sig=sig(1:n);
    sig=sig*sqrt(sigma2*10^(snrDb/10)/max(mean(abs(sig).^2),eps));
end
