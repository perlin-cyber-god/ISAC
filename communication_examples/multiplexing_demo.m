% MULTIPLEXING_DEMO Educational two-channel FDM and conceptual numeric TDM.
% Run from project root: run('communication_examples/multiplexing_demo.m')
% Base MATLAB R2016b+; no Communications/Signal Processing Toolbox dependency.
% FDM: real DSB-SC, coherent carriers, periodic coherent finite record,
% ideal FFT masks (zero-phase circular/block filtering, NOT a causal receiver).
% TDM: floating-point values in known slots, NOT binary PCM/G.711 transmission.
% No channel noise, clock recovery, frame search, DAC/ADC or protocol model.

%% 1. Two baseband signals and explicitly separated FDM allocations.
Fs = 256000; duration = 0.05; N = round(Fs*duration);
assert(mod(N,2)==0); t = (0:N-1)/Fs;
fm = [1000 2000]; fc = [20000 60000]; amplitude = [0.8 0.6];
W = 3000; % one-sided baseband allocation, +/-W about each positive carrier
assert(all(fc-W>0) && fc(2)-W>fc(1)+W);
assert(2*max(fc)+W<Fs/2); % even relevant coherent-mixer sums stay below Nyquist
assert(all(abs(fm*duration-round(fm*duration))<1e-12));
assert(all(abs(fc*duration-round(fc*duration))<1e-12));
x1 = amplitude(1)*cos(2*pi*fm(1)*t);
x2 = amplitude(2)*cos(2*pi*fm(2)*t);
fdm1 = x1.*cos(2*pi*fc(1)*t);
fdm2 = x2.*cos(2*pi*fc(2)*t);
fdm = fdm1+fdm2;
f = (-N/2:N/2-1)*(Fs/N); % Hz, FFTSHIFT ordering
spectrum = fftshift(fft(fdm));

figure('Name','FDM source signals and aggregate waveform');
subplot(3,1,1); plot(t*1000,x1); grid on; xlim([0 4]);
xlabel('Time (ms)'); ylabel('Amplitude'); title('Source 1: 0.8 cos, 1 kHz');
subplot(3,1,2); plot(t*1000,x2); grid on; xlim([0 4]);
xlabel('Time (ms)'); ylabel('Amplitude'); title('Source 2: 0.6 cos, 2 kHz');
subplot(3,1,3); plot(t*1000,fdm); grid on; xlim([0 0.5]);
xlabel('Time (ms)'); ylabel('Amplitude');
title('Simultaneous DSB-SC channels: carriers 20 kHz and 60 kHz');

figure('Name','FDM frequency allocation and calibrated FFT');
subplot(2,1,1); plot(f/1000,abs(spectrum)/N); grid on; xlim([-80 80]);
xlabel('Frequency (kHz)'); ylabel('Two-sided amplitude');
title(sprintf('Real signal: conjugate spectral partners; bin spacing %.0f Hz',Fs/N));
subplot(2,1,2);
[fPositive,oneSided] = oneSidedAmplitude(fdm,Fs);
plot(fPositive/1000,oneSided); grid on; xlim([0 80]);
xlabel('Frequency (kHz)'); ylabel('One-sided peak amplitude');
title('Peaks at 19/21 kHz (0.4 each), 58/62 kHz (0.3 each)');
% Coherent product cos(A)cos(B)=[cos(A-B)+cos(A+B)]/2.
expectedFrequencies = [fc(1)-fm(1),fc(1)+fm(1),fc(2)-fm(2),fc(2)+fm(2)];
bins = round(expectedFrequencies/(Fs/N))+1; % MATLAB index = bin k + 1
expectedAmplitudes = [0.4 0.4 0.3 0.3];
assert(max(abs(oneSided(bins)-expectedAmplitudes))<1e-10);
% Parseval verifies this finite-record FFT normalization.
assert(abs(sum(abs(fdm).^2)-sum(abs(fft(fdm)).^2)/N)<1e-8);

%% 2. Ideal frequency selection, coherent mixing and low-pass recovery.
mask1 = abs(abs(f)-fc(1))<=W;
mask2 = abs(abs(f)-fc(2))<=W;
assert(~any(mask1 & mask2));
band1 = real(ifft(ifftshift(spectrum.*mask1)));
band2 = real(ifft(ifftshift(spectrum.*mask2)));
mixed1 = 2*band1.*cos(2*pi*fc(1)*t);
mixed2 = 2*band2.*cos(2*pi*fc(2)*t);
lowMask = abs(f)<=W;
recovered1 = real(ifft(ifftshift(fftshift(fft(mixed1)).*lowMask)));
recovered2 = real(ifft(ifftshift(fftshift(fft(mixed2)).*lowMask)));
err1 = max(abs(recovered1-x1)); err2 = max(abs(recovered2-x2));
assert(err1<1e-10 && err2<1e-10,'Ideal FDM recovery or mask alignment failed.');
fprintf('FDM: Fs=%g samples/s, N=%d, duration=%.3f s, FFT bin spacing=%g Hz\n', ...
    Fs,N,duration,Fs/N);
fprintf('FDM allocated bands: [%g,%g] Hz and [%g,%g] Hz; internal gap %g Hz\n', ...
    fc(1)-W,fc(1)+W,fc(2)-W,fc(2)+W,fc(2)-fc(1)-2*W);
fprintf('Ideal periodic-record maximum reconstruction errors: %.6g and %.6g\n',err1,err2);
figure('Name','FDM ideal demultiplexing');
subplot(2,1,1); plot(t*1000,x1,'k--',t*1000,recovered1,'b');
xlim([0 4]); grid on; xlabel('Time (ms)'); ylabel('Amplitude');
legend('Original 1','Recovered 1'); title('Coherent receive branch at 20 kHz');
subplot(2,1,2); plot(t*1000,x2,'k--',t*1000,recovered2,'r');
xlim([0 4]); grid on; xlabel('Time (ms)'); ylabel('Amplitude');
legend('Original 2','Recovered 2'); title('Coherent receive branch at 60 kHz');
% FFT masks assume periodic data and impose no causal FIR latency here.
% Exact recovery is special to this noiseless, coherent-tone block model.

%% 3. Two source streams, one floating-point value per fixed slot.
FsSource = 8000; frames = 64; n = 0:frames-1;
tSource = n/FsSource; frameInterval = 1/FsSource;
A = 0.8*sin(2*pi*500*tSource);
B = 0.6*cos(2*pi*1000*tSource);
% MATLAB column-major reshape: A0,B0,A1,B1,..., not all A then all B.
tdm = reshape([A;B],1,[]);
FsValues = 2*FsSource; slotInterval = 1/FsValues;
tSlot = (0:numel(tdm)-1)/FsValues;
assert(isequal(tdm(1:2:end),A) && isequal(tdm(2:2:end),B));
recoveredA = tdm(1:2:end); recoveredB = tdm(2:2:end);
assert(isequal(recoveredA,A) && isequal(recoveredB,B));
assert(max(abs(recoveredA-A))==0 && max(abs(recoveredB-B))==0);
assert(abs(frameInterval-125e-6)<1e-15 && abs(slotInterval-62.5e-6)<1e-15);
% Losing the assumed slot phase can misassign B samples as A samples.
misaligned = tdm(2:end);
assert(isequal(misaligned(1:2:end),B));
assert(~isequal(misaligned(1:2:end),A));
fprintf('TDM: %g source samples/s/channel, frame interval %.3f us\n', ...
    FsSource,frameInterval*1e6);
fprintf('TDM: %g VALUES/s total, slot interval %.3f us (NOT bits/s)\n', ...
    FsValues,slotInterval*1e6);
fprintf('If independently encoded as 8 bits/value: %g bit/s before framing/coding.\n', ...
    2*8*FsSource);
figure('Name','Conceptual numeric TDM slots and exact separation');
subplot(3,1,1);
stem(tSlot(1:2:end)*1e6,tdm(1:2:end),'b','filled'); hold on;
stem(tSlot(2:2:end)*1e6,tdm(2:2:end),'r','filled'); grid on; xlim([0 1000]);
xlabel('Serial slot time (us)'); ylabel('Stored numeric value');
legend('Slot A','Slot B'); title('A0,B0,A1,B1,...; known frame phase, no binary PCM');
subplot(3,1,2); plot(tSource*1000,A,'k--'); hold on;
stem(tSource*1000,recoveredA,'b'); grid on;
xlabel('Original source/frame time (ms)'); ylabel('Numeric value');
legend('Original A','Recovered A'); title('Return slot A values to their source index grid');
subplot(3,1,3); plot(tSource*1000,B,'k--'); hold on;
stem(tSource*1000,recoveredB,'r'); grid on;
xlabel('Original source/frame time (ms)'); ylabel('Numeric value');
legend('Original B','Recovered B'); title('B value waits for second slot; no new source sampling implied');
fprintf('All deterministic assertions pass only if MATLAB execution reaches here.\n');
fprintf('No real-time filter, physical PCM, clock/frame recovery or channel simulation.\n');

function [f,amplitude] = oneSidedAmplitude(x,Fs)
    N = numel(x); assert(mod(N,2)==0);
    X = fft(x); amplitude = abs(X(1:N/2+1))/N;
    amplitude(2:end-1) = 2*amplitude(2:end-1); % never double DC or Nyquist
    f = (0:N/2)*Fs/N;
end
