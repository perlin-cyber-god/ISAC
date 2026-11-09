% OFDM_TRANSCEIVER_DEMO Educational uncoded OFDM link and separate illustrations.
% Run from root: run('communication_examples/ofdm_transceiver_demo.m')
% Base MATLAB R2016b+; no Communications/Signal Processing Toolbox required.
% Perfect timing, fixed known channel, no CFO/SCO/phase noise in the BER link.
% MATLAB IFFT: 1/N; FFT: no scaling. All 64 bins (including DC) carry QPSK.
% No standards frame, practical synchronization, FEC, antenna or RF model.
% Separate pilot/CFO/radar figures do NOT alter the BER link.
rng(116,'twister');
N=64; Ncp=16; Nsym=4000; Fs=960000; Es=1;
Tu=N/Fs; Tcp=Ncp/Fs; Tsym=Tu+Tcp; deltaF=Fs/N;
assert(Ncp<N && deltaF==15000);

%% Exact worked examples, dimensions, QPSK mapping and normalization.
X4=[1 1 -1 -1]; x4=ifft(X4);
assert(max(abs(x4-[0 (1+1j)/2 0 (1-1j)/2]))<1e-14);
assert(max(abs(fft(x4)-X4))<1e-14);
x8=1:8; cp8=[x8(end-1:end) x8]; h8=[1 .5 .25];
linear8=conv(cp8,h8); y8=linear8(3:10);
assert(max(abs(y8-[6.75 4.5 4.25 6 7.75 9.5 11.25 13]))<1e-14);
assert(max(abs(y8-ifft(fft(x8).*fft(h8,8))))<1e-12);
% Dimension 1: bit coordinate (I or Q); dimension 2: bin; dimension 3: block.
bits=randi([0 1],2,N,Nsym);
bI=reshape(bits(1,:,:),N,Nsym); bQ=reshape(bits(2,:,:),N,Nsym);
X=((1-2*bI)+1j*(1-2*bQ))/sqrt(2); % Gray QPSK, Es=1
assert(isequal(size(X),[N Nsym]));
assert(max(abs(abs(X(:)).^2-Es))<1e-14);
% Verify all four mapping states: 00 -> (+,+), 01 -> (+,-), etc.
for i=0:1
    for q=0:1
        z=((1-2*i)+1j*(1-2*q))/sqrt(2);
        assert((real(z)<0)==i && (imag(z)<0)==q);
    end
end
x=ifft(X,N,1); % NO sqrt(N) scaling in this chapter
energyError=abs(sum(abs(x).^2,1)-sum(abs(X).^2,1)/N);
assert(max(energyError)<1e-12);
assert(max(abs(mean(abs(x).^2,1)-Es/N))<1e-14);
txBlocks=[x(end-Ncp+1:end,:);x]; tx=txBlocks(:); % columnwise serialization
assert(isequal(size(txBlocks),[N+Ncp Nsym]));

%% Fixed complex multipath, memory 5 samples; prefix covers it.
h=zeros(6,1); h([1 3 6])=[1; .45*exp(1j*.6); .2*exp(-1j*.9)];
h=h/norm(h); H=fft(h,N);
assert(Ncp>=numel(h)-1 && abs(sum(abs(h).^2)-1)<1e-14);
assert(min(abs(H))>0.1); % avoid an exact/null-near inversion in this demo
rxClean=filter(h,1,tx); % continuous serialized stream, zero initial memory
cleanBlocks=reshape(rxClean,N+Ncp,Nsym);
Yclean=fft(cleanBlocks(Ncp+1:end,:),N,1);
modelError=max(abs(reshape(Yclean-H.*X,[],1)));
assert(modelError<1e-11); % includes first block and all subsequent boundaries
Zclean=Yclean./H;
assert(max(abs(Zclean(:)-X(:)))<1e-11);
cleanBits=false(size(bits));
cleanBits(1,:,:)=reshape(real(Zclean)<0,1,N,Nsym);
cleanBits(2,:,:)=reshape(imag(Zclean)<0,1,N,Nsym);
assert(nnz(cleanBits~=bits)==0);

%% BER vs expected received useful-sample SNR; explicit complex-noise variance.
% Es=1; unit channel tap energy; all N bins active => ensemble signal power 1/N.
% gamma=Psignal/sigma_t^2. FFT noise variance is N*sigma_t^2=1/gamma.
snrDb=0:3:24; ber=zeros(size(snrDb)); predicted=ber; errorCounts=ber;
numBits=numel(bits); plotSnrDb=12;
for ii=1:numel(snrDb)
    gamma=10^(snrDb(ii)/10);
    sigmaTime2=Es*sum(abs(h).^2)/(N*gamma);
    noise=sqrt(sigmaTime2/2)*(randn(size(tx))+1j*randn(size(tx)));
    rx=rxClean+noise;
    rxBlocks=reshape(rx,N+Ncp,Nsym);
    useful=rxBlocks(Ncp+1:end,:);
    Y=fft(useful,N,1); Z=Y./H; % true H, exact timing
    bitsHat=false(size(bits));
    bitsHat(1,:,:)=reshape(real(Z)<0,1,N,Nsym);
    bitsHat(2,:,:)=reshape(imag(Z)<0,1,N,Nsym);
    errorCounts(ii)=nnz(bitsHat~=bits); ber(ii)=errorCounts(ii)/numBits;
    predicted(ii)=mean(0.5*erfc(sqrt(abs(H).^2*gamma/2)));
    % Conservative finite-record statistical check, not an exact BER guarantee.
    tolerance=6*sqrt(predicted(ii)*(1-predicted(ii))/numBits)+10/numBits;
    assert(abs(ber(ii)-predicted(ii))<tolerance);
    if snrDb(ii)==plotSnrDb
        Yplot=Y; Zplot=Z; rxPlot=rx;
    end
end
fprintf('SNR_dB  errors  tested_bits  BER  fixed-channel prediction\n');
for ii=1:numel(snrDb)
    fprintf('%6.1f %8d %12d %.6g %.6g\n', ...
        snrDb(ii),errorCounts(ii),numBits,ber(ii),predicted(ii));
end
figure('Name','OFDM BER versus expected useful-sample SNR');
hTheory=semilogy(snrDb,predicted,'k-','LineWidth',1.4); hold on;
positive=ber>0;
hSim=semilogy(snrDb(positive),ber(positive),'bo','LineWidth',1.3);
berHandles=[hTheory hSim];
berLabels={'Fixed-channel coherent QPSK prediction','Simulated BER'};
if any(~positive)
    hBound=semilogy(snrDb(~positive),repmat(3/numBits,1,nnz(~positive)), 'rv');
    berHandles(end+1)=hBound;
    berLabels{end+1}='Zero errors: approximate 95% upper bound 3/Nbits';
end
grid on; xlabel('Expected received useful-sample SNR (dB)'); ylabel('Bit error probability / estimate');
legend(berHandles,berLabels,'Location','southwest');
title(sprintf('Uncoded OFDM; %d bits per SNR; perfect timing and known channel',numBits));

figure('Name','OFDM constellations before and after equalization');
subplot(1,2,1); z=Yplot(:,1:100); plot(real(z(:)),imag(z(:)),'.');
axis equal; grid on; xlabel('I'); ylabel('Q'); title('Received FFT bins before ZF, 12 dB');
subplot(1,2,2); z=Zplot(:,1:100); plot(real(z(:)),imag(z(:)),'.');
hold on; plot([-1 -1 1 1]/sqrt(2),[-1 1 -1 1]/sqrt(2),'kx','LineWidth',2);
axis equal; grid on; xlabel('I'); ylabel('Q'); title('After known-channel ZF: noise remains');

figure('Name','OFDM waveform and effective channel');
subplot(3,1,1); t=(0:N+Ncp-1)/Fs*1e6;
plot(t,real(txBlocks(:,1)),t,imag(txBlocks(:,1))); grid on;
hold on; yl=ylim; plot([Tcp Tcp]*1e6,yl,'k--');
xlabel('Time from CP start (microseconds)'); ylabel('Amplitude');
legend('I','Q','Useful block starts'); title('First transmitted block, including copied prefix');
subplot(3,1,2); count=2*(N+Ncp); tr=(0:count-1)/Fs*1e6;
plot(tr,real(tx(1:count)),tr,real(rxClean(1:count)),tr,real(rxPlot(1:count)));
grid on; xlabel('Stream time (microseconds)'); ylabel('Real amplitude');
legend('Transmit','Channel, no noise','Receive at 12 dB'); title('Two serialized OFDM blocks');
subplot(3,1,3); stem((0:numel(h)-1)/Fs*1e6,abs(h),'filled'); grid on;
xlabel('Path delay (microseconds)'); ylabel('Tap magnitude'); title('Known normalized complex FIR channel');

%% PAPR: useful blocks only; 4x interpolation via centered zero padding.
paprNative=max(abs(x).^2,[],1)./mean(abs(x).^2,1);
L=4; Xpad=zeros(L*N,Nsym); first=(L*N-N)/2+1;
Xpad(first:first+N-1,:)=fftshift(X,1);
xOver=L*ifft(ifftshift(Xpad,1),[],1); % L compensates new 1/(L*N) scaling
assert(max(abs(reshape(xOver(1:L:end,:)-x,[],1)))<1e-12);
paprOver=max(abs(xOver).^2,[],1)./mean(abs(xOver).^2,1);
assert(all(paprOver>=paprNative-1e-11));
xAligned=ifft(ones(N,1));
assert(abs(max(abs(xAligned).^2)/mean(abs(xAligned).^2)-N)<1e-12);
figure('Name','OFDM PAPR estimates: native samples versus 4x interpolation');
subplot(2,1,1); plot((0:N-1)/Fs*1e6,abs(x(:,1)).^2,'o'); hold on;
plot((0:L*N-1)/(L*Fs)*1e6,abs(xOver(:,1)).^2,'-'); grid on;
xlabel('Useful-block time (microseconds)'); ylabel('Instantaneous power');
legend('Native samples','4x periodic interpolation'); title('Intersample peaks may be missed');
subplot(2,1,2); thresholds=0:.2:15;
ccdf1=arrayfun(@(v) mean(10*log10(paprNative)>v),thresholds);
ccdf4=arrayfun(@(v) mean(10*log10(paprOver)>v),thresholds);
semilogy(thresholds(ccdf1>0),ccdf1(ccdf1>0),'o-', ...
    thresholds(ccdf4>0),ccdf4(ccdf4>0),'-'); grid on;
xlabel('PAPR threshold (dB)'); ylabel('Empirical probability PAPR > threshold');
legend('Native','4x interpolation'); title('Finite useful-block record; no CP or RF reconstruction filter');
fprintf('PAPR native max %.4f dB; 4x max %.4f dB, over %d useful blocks\n', ...
    10*log10(max(paprNative)),10*log10(max(paprOver)),Nsym);

%% Separate analytical pulse spectra, not transmitted PSDs or spectral masks.
fNorm=linspace(-3,7,4001); carriers=0:3;
figure('Name','Conventional separated FDM versus orthogonal overlapping spectra');
for panel=1:2
    subplot(2,1,panel); hold on;
    if panel==1, spacing=2; else, spacing=1; end
    for k=carriers
        v=fNorm-spacing*k; a=ones(size(v)); nz=abs(v)>1e-12;
        a(nz)=sin(pi*v(nz))./(pi*v(nz));
        plot(fNorm,abs(a).^2,'LineWidth',1.1);
    end
    grid on; xlabel('Frequency times useful duration, f Tu'); ylabel('Normalized pulse |sinc|^2');
    if panel==1
        title('Illustrative conventional wider spacing; practical FDM uses band-selection filters');
    else
        title('OFDM spacing 1/Tu: overlapping sinc spectra with zeros at other centers');
    end
end
n=(0:N-1).'; k=0:N-1; basis=exp(1j*2*pi*n*k/N)/sqrt(N);
gram=basis'*basis; assert(norm(gram-eye(N),'fro')<1e-11);
figure('Name','Subcarrier orthogonality'); imagesc(0:N-1,0:N-1,abs(gram));
axis xy; colorbar; xlabel('Reference-bin index'); ylabel('Subcarrier index');
title('Magnitude of normalized inner products: identity at exact grid spacing');

%% Separate known-pilot LS illustration with noise and complex interpolation.
pilotBins=unique([1:4:N N]); pilotX=ones(numel(pilotBins),1);
sigmaPilot2=0.01;
pilotNoise=sqrt(sigmaPilot2/2)*(randn(size(pilotX))+1j*randn(size(pilotX)));
pilotY=H(pilotBins).*pilotX+pilotNoise; Hls=pilotY./pilotX;
Hinterp=interp1(pilotBins,Hls,1:N,'linear').';
figure('Name','Separate pilot LS estimation illustration');
subplot(2,1,1); plot(0:N-1,real(H),'k-',pilotBins-1,real(Hls),'bo',0:N-1,real(Hinterp),'r--');
grid on; xlabel('Unshifted bin index'); ylabel('Real channel coefficient');
legend('True H','Noisy LS pilots','Complex linear interpolation');
subplot(2,1,2); plot(0:N-1,imag(H),'k-',pilotBins-1,imag(Hls),'bo',0:N-1,imag(Hinterp),'r--');
grid on; xlabel('Unshifted bin index'); ylabel('Imaginary channel coefficient');
title('Fixed channel, independent pilot noise; NOT used for main-link BER');

%% Separate CFO/ICI illustration: one tone, no channel or noise.
epsilon=0.1; toneBin=7; oneTone=zeros(N,1); oneTone(toneBin+1)=1;
tone=ifft(oneTone); offsetTone=tone.*exp(1j*2*pi*epsilon*(0:N-1)'/N);
Yoffset=fft(offsetTone);
q=epsilon; C0=exp(1j*pi*q*(N-1)/N)*sin(pi*q)/(N*sin(pi*q/N));
assert(abs(Yoffset(toneBin+1)-C0)<1e-12);
assert(abs(sum(abs(Yoffset).^2)-1)<1e-12);
figure('Name','Separate fractional CFO and ICI illustration');
stem(0:N-1,abs(Yoffset).^2,'filled'); grid on;
xlabel('Received FFT-bin index'); ylabel('Bin energy');
title('Single bin 7 with epsilon = 0.1: fractional CFO leaks into other bins');

%% Separate ideal OFDM radar response matrix (no physical propagation model).
% Monostatic geometry, uniformly occupied bins, zero noise, known symbols.
% Prescribed delay/Doppler phases; within-symbol Doppler ICI is neglected.
Nr=64; Mr=128; c=3e8; dBin=3; dopplerBin=5;
tau=dBin/(Nr*deltaF); fD=dopplerBin/(Mr*Tsym);
kr=(0:Nr-1).'; mr=0:Mr-1;
reference=X(:,1:Mr);
response=exp(-1j*2*pi*kr*deltaF*tau).*exp(1j*2*pi*fD*mr*Tsym);
echo=reference.*response; responseHat=echo./reference;
rangeDoppler=fftshift(fft(ifft(responseHat,[],1),[],2),2);
[~,peakIndex]=max(abs(rangeDoppler(:)));
[rangeIndex,dopplerIndex]=ind2sub([Nr Mr],peakIndex);
assert(rangeIndex==dBin+1 && dopplerIndex==Mr/2+dopplerBin+1);
rangeAxis=(0:Nr-1)*c/(2*Nr*deltaF);
dopplerAxis=(-Mr/2:Mr/2-1)/(Mr*Tsym);
figure('Name','Separate ideal synthetic range-Doppler illustration');
map=abs(rangeDoppler); imagesc(dopplerAxis,rangeAxis, ...
    20*log10(max(map/max(map(:)),1e-6))); axis xy; colorbar;
xlabel('Doppler frequency (Hz)'); ylabel('Monostatic range (m)');
title('Prescribed grid-aligned echo response; relative magnitude (dB), not radar measurements');
fprintf('Noiseless model error: %.3g; synthetic radar target R %.6g m, fD %.6g Hz\n', ...
    modelError,c*tau/2,fD);
