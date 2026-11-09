% AUDIO_DSP_DEMO Synthetic audio filtering/enhancement and source-code arithmetic.
% Base MATLAB R2016b+, no toolboxes, downloads, playback or file writes.
% Run: run('communication_examples/audio_dsp_demo.m')
% rng fixes MATLAB random records, not matching random data in other languages.
% Default signal is harmonic/chirped test audio, NOT real speech.
% Set audioFile to a local WAV path to import; select a genuinely noise-only
% interval in that file before interpreting spectral subtraction results.
% No codec, psychoacoustic model, neural network or hardware implementation.
rng(123,'twister');
audioFile = ''; % e.g. 'my_recording.wav'; default remains fully reproducible
Fs = 16000; duration = 4; t = (0:round(duration*Fs)-1)'/Fs;
if isempty(audioFile)
    u = max(t-0.4,0);
    envelope = (t>=0.4).*(1-exp(-20*u)).*(0.65+0.35*sin(2*pi*1.5*u).^2);
    clean = envelope.*(0.35*sin(2*pi*180*u)+0.14*sin(2*pi*360*u) ...
        +0.07*sin(2*pi*720*u)+0.08*sin(2*pi*(700*u+75*u.^2)));
else
    [data,Fs] = audioread(audioFile);
    clean = mean(data,2); % explicit arithmetic channel downmix
    clean = clean/max(1,max(abs(clean))); t = (0:numel(clean)-1)'/Fs;
    assert(numel(clean)>Fs,'Imported record must exceed one second.');
    warning('Imported clean reference: choose a valid noise-only estimation interval below.');
end
noise = 0.06*randn(size(clean)); hum = 0.05*sin(2*pi*50*t);
noisy = clean+noise+hum; % retain floating headroom; do NOT clip to audio file range

%% FIR low-pass, causal filtering and explicit delay handling.
numTaps = 101; D = (numTaps-1)/2; fc = 3000;
assert(fc<Fs/2,'Choose a lower FIR cutoff for the imported sample rate.');
k = (-D:D)'; h = (2*fc/Fs)*nsinc(2*fc/Fs*k);
h = h.*(0.54+0.46*cos(pi*k/D)); h = h/sum(h);
assert(max(abs(h-flipud(h)))<1e-14 && abs(sum(h)-1)<1e-12);
lowpass = filter(h,1,noisy);
% Offline compensated view has no valid trailing D samples; never score them.
alignedLP = [lowpass(D+1:end); nan(D,1)];

%% IIR 50 Hz notch with DC normalization.
fhum = 50; radius = 0.999; omega0 = 2*pi*fhum/Fs; c = cos(omega0);
a = [1 -2*radius*c radius^2];
K = sum(a)/(2-2*c); b = K*[1 -2*c 1];
assert(all(abs(roots(a))<1));
assert(abs(sum(b)/sum(a)-1)<1e-10);
assert(abs(sum(b.*exp(-1i*omega0*(0:2))))<1e-12);
notched = filter(b,a,noisy); % causal startup transient is retained in plots

%% Explicit STFT and normalized overlap-add inverse (no stft/istft toolbox).
M = 512; hop = 128; w = sqrt(0.5-0.5*cos(2*pi*(0:M-1)'/M));
[S,meta] = analysisSTFT(noisy,M,hop,w);
roundTrip = synthesisSTFT(S,meta,w);
assert(max(abs(noisy-roundTrip))<1e-12);
frameTime = (meta.starts+M/2-meta.pad)/Fs;
freq = (0:M/2)'*Fs/M;
% All selected full analysis windows lie within the synthetic silent prefix.
noiseOnly = frameTime>=0.05 & frameTime<=0.30;
assert(any(noiseOnly),'Need a noise-only analysis interval.');
noisePower = mean(abs(S(:,noiseOnly)).^2,2);
alpha = 1.5; beta = 0.02; power = abs(S).^2;
% Power subtraction, floor relative to estimated noise, cap gain at unity.
estimated = max(power-alpha*noisePower,beta*noisePower);
gain = min(1,sqrt(estimated./max(power,eps)));
enhancedS = gain.*S;
enhanced = synthesisSTFT(enhancedS,meta,w);
assert(all(isfinite(enhanced)) && all(gain(:)>=0 & gain(:)<=1));
% Preserve conjugate symmetry for real audio, including even-length Nyquist.
assert(max(max(abs(enhancedS(2:M/2,:)-conj(enhancedS(M:-1:M/2+2,:)))))<1e-10);

%% Six figures: all panels describe constructed finite records.
figure('Name','1 Synthetic audio and filters');
show = t>=0.7 & t<0.75;
subplot(3,1,1); plot(t(show),clean(show),t(show),noisy(show)); grid on;
xlabel('Time (s)'); ylabel('Normalized amplitude'); legend('Clean test source','Gaussian noise + hum added');
subplot(3,1,2); plot(t(show),clean(show),t(show),alignedLP(show)); grid on;
xlabel('Time (s)'); ylabel('Amplitude'); legend('Clean','FIR, offline delay aligned');
subplot(3,1,3); plot(t(show),noisy(show),t(show),notched(show)); grid on;
xlabel('Time (s)'); ylabel('Amplitude'); legend('Noisy','Causal notch output');

figure('Name','2 FIR and notch frequency responses');
fgrid = linspace(0,Fs/2,8193)'; E = exp(-1i*2*pi*fgrid/Fs*(0:numTaps-1));
Hfir = E*h; En = exp(-1i*2*pi*fgrid/Fs*(0:2)); Hnotch = (En*b')./(En*a');
subplot(2,1,1); plot(fgrid,20*log10(max(abs(Hfir),1e-8))); grid on;
xlabel('Frequency (Hz)'); ylabel('FIR gain (dB)');
subplot(2,1,2); plot(fgrid,20*log10(max(abs(Hnotch),1e-8))); hold on;
plot(fhum,-160,'rx'); xlim([0 150]); ylim([-160 5]); grid on;
xlabel('Frequency (Hz)'); ylabel('Notch gain (dB)'); title('Red marker: analytic zero at 50 Hz');

figure('Name','3 Windowed FFT amplitude spectra');
Nfft = numel(clean); win = 0.5-0.5*cos(2*pi*(0:Nfft-1)'/Nfft);
[ff,originalSpec] = spectrum(noisy,win,Fs);
[~,notchSpec] = spectrum(notched,win,Fs); [~,enhancedSpec] = spectrum(enhanced,win,Fs);
plot(ff,20*log10(max(originalSpec,1e-8)),ff,20*log10(max(notchSpec,1e-8)), ...
    ff,20*log10(max(enhancedSpec,1e-8))); xlim([0 min(4000,Fs/2)]); grid on;
xlabel('Frequency (Hz)'); ylabel('Amplitude (dB re 1 peak unit)');
legend('Noisy','Notch','Spectral subtraction'); title('Finite-record Hann coherent-gain normalization');

figure('Name','4 STFT spectrograms');
[cleanS,~] = analysisSTFT(clean,M,hop,w);
arrays = {cleanS,S,enhancedS}; names = {'Clean synthetic source','Noisy','Spectral subtraction'};
for j = 1:3
    subplot(3,1,j);
    imagesc(frameTime,freq,20*log10(max(abs(arrays{j}(1:M/2+1,:))/sum(w),1e-6)));
    axis xy; ylim([0 min(4000,Fs/2)]); caxis([-100 -10]); colorbar;
    xlabel('Frame-center time (s)'); ylabel('Frequency (Hz)'); title(names{j});
end

figure('Name','5 Window duration and time-frequency tradeoff');
for j = 1:2
    lengths = [128 1024]; lengthJ = lengths(j); stepJ = lengthJ/4;
    windowJ = sqrt(0.5-0.5*cos(2*pi*(0:lengthJ-1)'/lengthJ));
    [Sj,mj] = analysisSTFT(noisy,lengthJ,stepJ,windowJ);
    subplot(2,1,j); timesJ=(mj.starts+lengthJ/2-mj.pad)/Fs;
    imagesc(timesJ,(0:lengthJ/2)*Fs/lengthJ, ...
        20*log10(max(abs(Sj(1:lengthJ/2+1,:))/sum(windowJ),1e-6)));
    axis xy; ylim([0 min(2000,Fs/2)]); caxis([-100 -10]); colorbar;
    xlabel('Time (s)'); ylabel('Frequency (Hz)');
    title(sprintf('Window %.1f ms; bin spacing %.3f Hz',1000*lengthJ/Fs,Fs/lengthJ));
end

figure('Name','6 Spectral subtraction output');
subplot(2,1,1); plot(t,clean,t,enhanced); grid on;
xlabel('Time (s)'); ylabel('Amplitude'); legend('Clean test reference','Enhanced estimate');
subplot(2,1,2); imagesc(frameTime,freq,gain(1:M/2+1,:)); axis xy;
ylim([0 min(4000,Fs/2)]); caxis([0 1]); colorbar;
xlabel('Time (s)'); ylabel('Frequency (Hz)'); title('Time-varying amplitude gain, not a quality score');

%% Objective reference errors, with stated alignment and boundaries.
% These output-dependent values are calculated only if this script runs.
active = t>=0.7 & t<t(end)-0.1;
activeLP = active & isfinite(alignedLP);
snrIn = ratioDB(clean(active),noisy(active)-clean(active));
snrSS = ratioDB(clean(active),enhanced(active)-clean(active));
snrLP = ratioDB(clean(activeLP),alignedLP(activeLP)-clean(activeLP));
snrNotch = ratioDB(clean(active),notched(active)-clean(active));
fprintf('Synthetic reference-error ratios (dB), t>=0.7 s to end-0.1 s:\n');
fprintf('Input %.6f; FIR aligned %.6f; causal notch %.6f; subtraction %.6f\n', ...
    snrIn,snrLP,snrNotch,snrSS);
fprintf('Notch pole radius %.6f; approximate bandwidth %.6f Hz; FIR delay %.6f ms\n', ...
    radius,(1-radius)*Fs/pi,1000*D/Fs);
fprintf('STFT unchanged-spectrum round-trip max error %.3g\n',max(abs(noisy-roundTrip)));

%% Bit rates, empirical marginal entropy and exact integer residual round trip.
assert(48000*16*2==1536000 && 16000*16==256000);
fprintf('48 kHz stereo 16-bit PCM: %d bit/s, %.3f MB/min (decimal)\n', ...
    48000*16*2,48000*16*2*60/8/1e6);
pcm = round(max(-1,min(1,clean))*32767); % integer-valued double, no overflow
residual = [pcm(1); diff(pcm)]; recovered = cumsum(residual);
assert(isequal(pcm,recovered));
Hpcm = empiricalEntropy(pcm); Hres = empiricalEntropy(residual);
fprintf('Clean PCM empirical marginal entropy %.6f; first-difference residual %.6f bits/symbol\n',Hpcm,Hres);
% Toy Huffman code: 0,10,110,111 with exact 4:2:1:1 counts.
symbols = [1 1 1 1 2 2 3 4]; words = {'0','10','110','111'};
stream = ''; for j=1:numel(symbols), stream=[stream words{symbols(j)}]; end %#ok<AGROW>
output=[]; token='';
for j=1:numel(stream)
    token=[token stream(j)]; %#ok<AGROW>
    found=find(strcmp(token,words),1);
    if ~isempty(found), output(end+1)=found; token=''; end %#ok<AGROW>
end
assert(isempty(token) && isequal(output,symbols));
assert(abs(empiricalEntropy(symbols)-1.75)<1e-14 && numel(stream)==14);
fprintf('Toy Huffman: entropy 1.75 bits/symbol; 14 bits / 8 symbols; exact decode passed.\n');
fprintf('PASS: FIR symmetry, notch stability/zero, STFT inversion, real synthesis, bitrate and residual/Huffman checks.\n');
fprintf('No listening test, audio codec compression ratio, neural enhancement or measured performance is claimed.\n');

function y=nsinc(x)
    y=ones(size(x)); nz=x~=0; y(nz)=sin(pi*x(nz))./(pi*x(nz));
end
function [S,meta]=analysisSTFT(x,M,hop,w)
    x=x(:); pad=M; padded=[zeros(pad,1);x;zeros(pad,1)];
    extra=mod(-(numel(padded)-M),hop); padded=[padded;zeros(extra,1)];
    starts=0:hop:numel(padded)-M; S=zeros(M,numel(starts));
    for j=1:numel(starts)
        ix=starts(j)+(1:M); S(:,j)=fft(padded(ix).*w);
    end
    meta=struct('starts',starts,'pad',pad,'length',numel(x),'total',numel(padded));
end
function x=synthesisSTFT(S,meta,w)
    M=numel(w); accum=zeros(meta.total,1); weight=accum;
    for j=1:numel(meta.starts)
        ix=meta.starts(j)+(1:M); frame=real(ifft(S(:,j)));
        accum(ix)=accum(ix)+frame.*w; weight(ix)=weight(ix)+w.^2;
    end
    wanted=meta.pad+(1:meta.length);
    assert(all(weight(wanted)>1e-12),'Uncovered inverse-STFT samples.');
    x=accum(wanted)./weight(wanted);
end
function [f,a]=spectrum(x,w,Fs)
    N=numel(x); values=fft(x.*w)/sum(w);
    a=abs(values(1:floor(N/2)+1));
    if mod(N,2)==0, a(2:end-1)=2*a(2:end-1); else, a(2:end)=2*a(2:end); end
    f=(0:floor(N/2))'*Fs/N;
end
function H=empiricalEntropy(x)
    [~,~,indices]=unique(x(:)); counts=accumarray(indices,1);
    p=counts/sum(counts); H=-sum(p.*log2(p));
end
function r=ratioDB(signal,error)
    r=10*log10(sum(signal.^2)/sum(error.^2));
end
