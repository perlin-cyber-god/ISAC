%% Time-frequency attribution audit of overlapping emitters (diagnostic only)
% Run from polarfire root: run('evaluation/run_overlap_tf_audit.m')
% Oracle clean-source STFT power is used ONLY in evaluation; the detector,
% grouping and association see ONLY the composite noisy IQ.
rootOA=fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(rootOA));
run(fullfile(rootOA,'config.m'));

seedOA=610001; nTrialsOA=80;
nfftOA=512; hopOA=nfftOA/4; winOA=hann(nfftOA); UOA=sum(winOA.^2);
nGuardOA=10;nRefOA=12; designPfaOA=1e-4;minCellsOA=6;
nSamplesOA=round(Fs*4e-3);
validOA=(nGuardOA+nRefOA+1):(nfftOA-nGuardOA-nRefOA);
modeOA={'separate_frequency','overlapping_frequency'};
snrListOA=[6 12];
methodOA={'OS raw 4-connected','OS gap=0 time merge'};
% [mode,SNR,method], counts of detected components and source mixtures.
componentsOA=zeros(2,2,2); mixedOA=zeros(2,2,2);
pureWifiOA=zeros(2,2,2);pureToneOA=zeros(2,2,2);
fracSourceEnergyOA=zeros(2,2,2); % [mode,SNR,WiFi/Tone]
% A group counts as mixed if BOTH clean sources contribute at least 10%
% of the CLEAN source power sampled at that group's detected pixels.
% This is an exploratory, non-calibrated criterion, NOT precision/recall.
mixThresholdOA=0.10;

fprintf('=== Time-frequency overlap and ownership audit (NOT source localization) ===\n');
for mo=1:2
    for sn=1:2
        fprintf('  %-22s SNR %g dB; %d noisy paired trials\n',modeOA{mo},snrListOA(sn),nTrialsOA);
        for tr=1:nTrialsOA
            rng(seedOA+tr+10000*mo+100000*sn,'twister');
            noise=sqrt(sigma2/2)*(randn(nSamplesOA,1)+1i*randn(nSamplesOA,1));
            srcWifi=zeros(nSamplesOA,1);srcTone=zeros(nSamplesOA,1);
            start=round(1.35e-3*Fs);
            if mo==1
                wifiBW=200e3; toneFreq=330e3; % nonoverlapping nominal bands
            else
                wifiBW=400e3; toneFreq=40e3;  % tone inside nominal WiFi band
            end
            wifi=make_wifi_like(Fs,1.2e-3,wifiBW,snrListOA(sn),sigma2);
            tone=make_hopping_tone(Fs,1.0e-3,toneFreq,snrListOA(sn),sigma2);
            srcWifi(start+(1:numel(wifi)))=wifi;
            srcTone(start+round(0.15e-3*Fs)+(1:numel(tone)))=tone;
            rx=noise+srcWifi+srcTone;
            P=stft_power_oa_(rx,nfftOA,hopOA,winOA,Fs,UOA);
            pw=stft_power_oa_(srcWifi,nfftOA,hopOA,winOA,Fs,UOA);
            pt=stft_power_oa_(srcTone,nfftOA,hopOA,winOA,Fs,UOA);
            [~,mask]=cfar_pair_spectrogram(P,nGuardOA,nRefOA,designPfaOA);
            % Energy coverage is computed against ideal source STFT powers,
            % not against time-overlap labels (which cannot distinguish bands).
            mValid=false(size(mask));mValid(validOA,:)=true;
            fracSourceEnergyOA(mo,sn,1)=fracSourceEnergyOA(mo,sn,1)+...
                sum(pw(mask))/max(sum(pw(mValid)),eps);
            fracSourceEnergyOA(mo,sn,2)=fracSourceEnergyOA(mo,sn,2)+...
                sum(pt(mask))/max(sum(pt(mValid)),eps);

            % The same 4-connected components are used in both arms;
            % time-only merging combines components with overlapping frames.
            [pixels,spans]=components_oa_(mask,minCellsOA);
            for arm=1:2
                if arm==1
                    groups=num2cell((1:numel(pixels)).');
                else
                    groups=time_merge_groups_oa_(spans,0);
                end
                componentsOA(mo,sn,arm)=componentsOA(mo,sn,arm)+numel(groups);
                for g=1:numel(groups)
                    ix=vertcat(pixels{groups{g}});
                    ew=sum(pw(ix)); et=sum(pt(ix));
                    if ew+et < eps, continue; end
                    wShare=ew/(ew+et); tShare=1-wShare;
                    mixedOA(mo,sn,arm)=mixedOA(mo,sn,arm)+...
                        (wShare>=mixThresholdOA && tShare>=mixThresholdOA);
                    pureWifiOA(mo,sn,arm)=pureWifiOA(mo,sn,arm)+(wShare>0.90);
                    pureToneOA(mo,sn,arm)=pureToneOA(mo,sn,arm)+(tShare>0.90);
                end
            end
        end
    end
end
componentsOA=componentsOA/nTrialsOA;
mixedOA=mixedOA/nTrialsOA;
pureWifiOA=pureWifiOA/nTrialsOA;
pureToneOA=pureToneOA/nTrialsOA;
fracSourceEnergyOA=fracSourceEnergyOA/nTrialsOA;

fprintf('\n=== Mean candidate groups per scene and clean-signal mixture ===\n');
fprintf('Mode                    SNR  Grouping              groups  mixed   pureWiFi pureTone\n');
for mo=1:2
    for sn=1:2
        for arm=1:2
            fprintf('%-23s %3g  %-21s %6.2f %6.2f  %6.2f   %6.2f\n',...
                modeOA{mo},snrListOA(sn),methodOA{arm},...
                componentsOA(mo,sn,arm),mixedOA(mo,sn,arm),...
                pureWifiOA(mo,sn,arm),pureToneOA(mo,sn,arm));
        end
        fprintf('  Detected-cell coverage of CLEAN STFT power: WiFi %.1f%%, Tone %.1f%%\n',...
            100*fracSourceEnergyOA(mo,sn,1),100*fracSourceEnergyOA(mo,sn,2));
    end
end
fprintf(['CAUTION: power-overlap is an oracle-based attribution diagnostic, NOT independent\n',...
    'classification or deployable source separation. Time-only event labels cannot\n',...
    'measure frequency-wise emitter ownership. Clean STFT energies are non-additive\n',...
    'in coherent mixtures; the metric is descriptive, not a statistical proof.\n']);
outOA=fullfile(rootOA,'evaluation','overlap_tf_audit_results.mat');
save(outOA,'seedOA','nTrialsOA','modeOA','snrListOA','methodOA',...
    'componentsOA','mixedOA','pureWifiOA','pureToneOA','fracSourceEnergyOA','mixThresholdOA');
fprintf('Saved: %s\n',outOA);

function P=stft_power_oa_(iq,nfft,hop,win,Fs,U)
    nCols=floor((numel(iq)-nfft)/hop)+1;
    P=zeros(nfft,nCols);
    for c=1:nCols
        P(:,c)=abs(fftshift(fft(iq((c-1)*hop+(1:nfft)).*win))).^2/(Fs*U);
    end
end
function [pixels,spans]=components_oa_(mask,minCells)
    [nr,nc]=size(mask);allOn=find(mask);visited=false(nr,nc);
    q=zeros(numel(allOn),1);
    pixels=cell(0,1);spans=zeros(0,2);
    for k=1:numel(allOn)
        first=allOn(k);
        if visited(first),continue;end
        head=1;tail=1;q(1)=first;visited(first)=true;
        c0=floor((first-1)/nr)+1;cmin=c0;cmax=c0;
        while head<=tail
            u=q(head);head=head+1;
            c=floor((u-1)/nr)+1;r=u-(c-1)*nr;
            cmin=min(cmin,c);cmax=max(cmax,c);
            neigh=[];
            if r>1,neigh(end+1)=u-1;end %#ok<AGROW>
            if r<nr,neigh(end+1)=u+1;end %#ok<AGROW>
            if c>1,neigh(end+1)=u-nr;end %#ok<AGROW>
            if c<nc,neigh(end+1)=u+nr;end %#ok<AGROW>
            for ii=1:numel(neigh)
                v=neigh(ii);
                if mask(v) && ~visited(v)
                    tail=tail+1;q(tail)=v;visited(v)=true;
                end
            end
        end
        if tail>=minCells
            pixels{end+1,1}=q(1:tail); %#ok<AGROW>
            spans(end+1,:)=[cmin cmax]; %#ok<AGROW>
        end
    end
end
function groups=time_merge_groups_oa_(spans,gap)
    if isempty(spans),groups=cell(0,1);return;end
    [~,ord]=sortrows(spans,[1 2]);
    groups=cell(0,1);members=ord(1);right=spans(ord(1),2);
    for j=2:numel(ord)
        ix=ord(j);
        if spans(ix,1)<=right+gap
            members(end+1)=ix; %#ok<AGROW>
            right=max(right,spans(ix,2));
        else
            groups{end+1,1}=members; %#ok<AGROW>
            members=ix;right=spans(ix,2);
        end
    end
    groups{end+1,1}=members;
end
