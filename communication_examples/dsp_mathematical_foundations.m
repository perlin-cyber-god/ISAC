% DSP_MATHEMATICAL_FOUNDATIONS Deterministic educational calculations.
% Run from project root: run('communication_examples/dsp_mathematical_foundations.m')
% Base MATLAB; optional zplane display only if available and licensed.
% No measured data, standards-compliant converters, or hardware timing claims.
% Frequencies: omega (continuous time) rad/s; Omega (discrete time) rad/sample.
% fft uses unnormalized forward DFT; finite impulse plots do not prove stability.

%% 1. Complex-number geometry: use 1j so a variable named j cannot alter results.
zExample = 3+4*1j;
rExample = abs(zExample); phaseExample = angle(zExample);
assert(abs(rExample-5)<1e-12);
fprintf('3+j4: magnitude %.6f; phase %.6f rad (%.6f degrees)\n', ...
    rExample,phaseExample,phaseExample*180/pi);
figure('Name','Complex-number magnitude and phase');
quiver(0,0,real(zExample),imag(zExample),0,'LineWidth',1.5); hold on;
plot([0 3 3],[0 0 4],'k--');
thArc = linspace(0,phaseExample,100);
plot(cos(thArc),sin(thArc),'r');
axis equal; xlim([-1 6]); ylim([-1 6]); grid on;
xlabel('Real component'); ylabel('Imaginary component');
title('3+j4: magnitude 5, phase 53.1301 degrees');

%% 2. Rotating complex exponential: static trajectory and projections vs time.
fRotate = 2; tRotate = linspace(0,1/fRotate,501);
rotating = exp(1j*2*pi*fRotate*tRotate);
figure('Name','Rotating complex exponential');
subplot(1,2,1); plot(real(rotating),imag(rotating),'b'); hold on;
selected = 1:50:451;
quiver(zeros(size(selected)),zeros(size(selected)), ...
    real(rotating(selected)),imag(rotating(selected)),0);
axis equal; grid on; xlabel('Real'); ylabel('Imaginary');
title('Counterclockwise rotation at +2 Hz');
subplot(1,2,2); plot(tRotate,real(rotating),tRotate,imag(rotating));
grid on; xlabel('Time (s)'); ylabel('Normalized amplitude');
legend('Real: cosine','Imaginary: sine'); title('Phasor projections');

%% 3. A 1 kHz cosine sampled at 8 kHz, with no amplitude quantization.
Fs = 8000; f0 = 1000; nSample = 0:16; tSample = nSample/Fs;
tFine = linspace(0,tSample(end),2001);
xSample = cos(2*pi*f0*tSample);
assert(max(abs(xSample(1:9)-[1 sqrt(2)/2 0 -sqrt(2)/2 -1 ...
    -sqrt(2)/2 0 sqrt(2)/2 1]))<1e-12);
figure('Name','Sampling 1 kHz at 8 kHz');
plot(tFine*1000,cos(2*pi*f0*tFine),'b'); hold on;
stem(tSample*1000,xSample,'r','filled'); grid on;
xlabel('Time (ms)'); ylabel('Voltage (V)');
title('Ts = 125 us; Omega = pi/4 rad/sample; eight samples per period');
legend('Continuous-time reference','Samples');

%% 4. Coherent FFT: 64 actual samples, bin spacing 125 Hz.
% Choose nonzero phase to make the phase spectrum interpretable.
N = 64; nFft = 0:N-1; phi = pi/6;
xFft = cos(2*pi*f0*nFft/Fs+phi); X = fft(xFft);
fTwo = (-N/2:N/2-1)*Fs/N;
Xtwo = fftshift(X)/N; magTwo = abs(Xtwo);
phaseTwo = angle(Xtwo);
phaseTwo(magTwo<1e-10*max(magTwo)) = NaN; % phase at spectral zero is undefined
assert(abs(2*abs(X(9))/N-1)<1e-12); % MATLAB index 9 is bin k=8
assert(abs(angle(X(9))-phi)<1e-12);
assert(max(abs(ifft(X)-xFft))<1e-12);
assert(abs(sum(abs(xFft).^2)-sum(abs(X).^2)/N)<1e-10);
figure('Name','FFT two-sided magnitude and phase');
subplot(2,1,1); stem(fTwo,magTwo,'filled'); grid on;
xlabel('Frequency (Hz)'); ylabel('Two-sided amplitude (V)');
title('DFT computed by FFT: cosine has two 0.5 V components');
subplot(2,1,2); stem(fTwo,phaseTwo,'filled'); grid on;
xlabel('Frequency (Hz)'); ylabel('Phase (rad)');
title('Phase shown only where magnitude is significant');
% One-sided amplitude: double interior bins only, retain DC/Nyquist scaling.
oneSided = abs(X(1:N/2+1))/N;
oneSided(2:end-1) = 2*oneSided(2:end-1);
figure('Name','FFT one-sided calibrated amplitude');
stem((0:N/2)*Fs/N,oneSided,'filled'); grid on;
xlabel('Frequency (Hz)'); ylabel('One-sided peak amplitude (V)');
title('Coherent real cosine: 1 V peak at 1 kHz');

%% 5. Leakage, explicit Hamming window, and zero padding.
% The 1050 Hz tone has 8.4 cycles in 64 samples, so it is not bin-centered.
xOff = cos(2*pi*1050*nFft/Fs+phi);
w = 0.54-0.46*cos(2*pi*nFft/(N-1)); % symmetric Hamming, no toolbox needed
Npad = 4096; fPad = (-Npad/2:Npad/2-1)*Fs/Npad;
rectSpectrum = abs(fftshift(fft(xOff,Npad)))/N;
windowSpectrum = abs(fftshift(fft(xOff.*w,Npad)))/sum(w);
figure('Name','Finite-record leakage and windowing');
plot(fPad,20*log10(max(rectSpectrum,1e-12)), ...
    fPad,20*log10(max(windowSpectrum,1e-12))); grid on;
xlim([0 3000]); ylim([-100 0]); xlabel('Frequency (Hz)');
ylabel('Two-sided amplitude (dB re 1 V)');
title('64 acquired samples; 4096-point evaluation does not extend observation');
legend('Rectangular window','Hamming window, coherent-gain corrected');

%% 6. Moving-average filtering: compare to exact steady-state response.
tFilter = (0:159)/Fs; xFilter = cos(2*pi*f0*tFilter);
bMa = [0.5 0.5]; aMa = 1;
yMa = filter(bMa,aMa,xFilter); % zero initial state
Omega0 = 2*pi*f0/Fs;
yExpected = cos(Omega0/2)*cos(2*pi*f0*tFilter-Omega0/2);
assert(max(abs(yMa(2:end)-yExpected(2:end)))<1e-12);
figure('Name','Moving-average filtering');
plot(tFilter*1000,xFilter,'k--',tFilter*1000,yMa,'b', ...
    tFilter*1000,yExpected,'r:'); grid on; xlim([0 4]);
xlabel('Time (ms)'); ylabel('Voltage (V)');
title('Two-tap mean: first sample includes zero-state boundary transient');
legend('Input','filter output','Steady-state prediction');

%% 7. FIR, IIR and accumulator impulse responses, evaluated for a finite record.
nImpulse = 0:39; impulse = [1 zeros(1,numel(nImpulse)-1)];
bIir = 1; aIir = [1 -0.8]; bAcc = 1; aAcc = [1 -1];
hMa = filter(bMa,aMa,impulse);
hIir = filter(bIir,aIir,impulse);
hAcc = filter(bAcc,aAcc,impulse);
assert(max(abs(hIir-0.8.^nImpulse))<1e-12);
assert(isequal(hMa,[0.5 0.5 zeros(1,38)]));
assert(all(hAcc==1));
stepIir = filter(bIir,aIir,ones(size(impulse)));
assert(max(abs(stepIir-5*(1-0.8.^(nImpulse+1))))<1e-12);
figure('Name','Impulse responses: FIR IIR accumulator');
subplot(3,1,1); stem(nImpulse,hMa,'filled'); grid on;
xlabel('Sample n'); ylabel('h[n]'); title('FIR: [0.5, 0.5]');
subplot(3,1,2); stem(nImpulse,hIir,'filled'); grid on;
xlabel('Sample n'); ylabel('h[n]'); title('Causal IIR: 0.8^n for n >= 0');
subplot(3,1,3); stem(nImpulse,hAcc,'filled'); grid on;
xlabel('Sample n'); ylabel('h[n]');
title('Accumulator: finite displayed interval of an infinite unit step');

%% 8. Frequency responses without requiring freqz.
Omega = linspace(0,pi,1001);
Hma = 0.5*(1+exp(-1j*Omega));
Hiir = 1./(1-0.8*exp(-1j*Omega));
assert(max(abs(Hma-exp(-1j*Omega/2).*cos(Omega/2)))<1e-12);
figure('Name','FIR and IIR frequency response');
plot(Omega*Fs/(2*pi),20*log10(max(abs(Hma),1e-12)), ...
    Omega*Fs/(2*pi),20*log10(abs(Hiir))); grid on; ylim([-60 20]);
xlabel('Frequency (Hz) at Fs = 8 kHz'); ylabel('Gain (dB)');
title('IIR input coefficient is 1: its DC gain is 5, not 1');
legend('Two-tap mean','IIR with pole 0.8');

%% 9. Pole-zero diagrams: base-MATLAB roots and a unit-circle reference.
% Express in positive powers of z: MA = (0.5*z+0.5)/z,
% IIR = z/(z-0.8), accumulator = z/(z-1). Include origin zeros/poles.
numZ = {[0.5 0.5],[1 0],[1 0]};
denZ = {[1 0],[1 -0.8],[1 -1]};
modelNames = {'Moving average','First-order IIR','Accumulator'};
thetaCircle = linspace(0,2*pi,401);
figure('Name','Pole-zero geometry with base MATLAB');
for k = 1:3
    subplot(1,3,k);
    plot(cos(thetaCircle),sin(thetaCircle),'k:'); hold on;
    zerosZ = roots(numZ{k}); polesZ = roots(denZ{k});
    plot(real(zerosZ),imag(zerosZ),'bo','MarkerSize',9);
    plot(real(polesZ),imag(polesZ),'rx','MarkerSize',10,'LineWidth',1.5);
    axis equal; xlim([-1.3 1.3]); ylim([-1.3 1.3]); grid on;
    xlabel('Real z'); ylabel('Imaginary z'); title(modelNames{k});
    legend('Unit circle','Zeros','Poles');
end
% zplane uses coefficient vectors in z^-1; this optional display is supplementary.
if exist('zplane','file')==2 && license('test','Signal_Toolbox')
    figure('Name','Optional toolbox pole-zero display');
    zplane(bIir,aIir); title('Optional zplane: first-order IIR');
end

%% 10. First-order sigma-delta noise-transfer magnitude: linear model only.
NTF = 1-exp(-1j*Omega);
ntfExpected = 2*abs(sin(Omega/2));
assert(max(abs(abs(NTF)-ntfExpected))<1e-12);
figure('Name','First-order sigma-delta NTF');
subplot(2,1,1); plot(Omega/pi,abs(NTF)); grid on;
xlabel('Omega / pi (rad/sample normalized to pi)'); ylabel('|NTF|');
title('DC zero, magnitude 2 at Nyquist; not a measured noise spectrum');
subplot(2,1,2); plot(Omega/pi,20*log10(max(abs(NTF),1e-12))); grid on;
xlabel('Omega / pi'); ylabel('NTF magnitude (dB)'); ylim([-80 10]);
title('Ideal first-order noise shaping; display floor applied at zero');
fprintf('Analytic checks passed within script; no hardware or converter-conformance claims.\n');
