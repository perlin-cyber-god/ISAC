% DAC_ADC_PERFORMANCE_DEMO Educational calculations; no hardware measurements.
% Run: run('communication_examples/dac_adc_performance_demo.m')
% Base MATLAB R2016b+, no toolboxes. rng seed fixes MATLAB random records.
% Quantizer: floor bins on [-1,1), midpoint reconstruction; error = input-output.
% DAC mapping example separately uses lower-edge straight-binary k*Vref/2^N.
% The high-rate grid and cascaded RC recursions APPROXIMATE analog filtering.
% Interpolation uses real-valued coefficients and adds no source information.
% No mismatch, glitches, thermal noise, actual ENOB test, or circuit simulation.

rng(121,'twister');
%% 1. DAC code mapping and staircase, volts and seconds.
Nbits = 8; Vref = 3.3; deltaDAC = Vref/2^Nbits;
assert(abs(deltaDAC-0.012890625)<1e-14);
assert(abs((2^Nbits-1)*deltaDAC-3.287109375)<1e-12);
Fs = 8000; gridFactor = 64; Fgrid = Fs*gridFactor;
count = 1024; n = 0:count-1; tone = 1000; amplitude = 0.8;
x = amplitude*sin(2*pi*tone*n/Fs);
[q,code,delta] = midpointQuantize(x,8);
assert(all(code>=0 & code<=255));
assert(max(abs(x-q))<=delta/2+1e-14);
zoh = repelem(q,gridFactor); tgrid = (0:numel(zoh)-1)/Fgrid;
figure('Name','1 DAC samples and staircase');
show = tgrid<0.003;
plot(tgrid(show)*1e3,amplitude*sin(2*pi*tone*tgrid(show)),'k--'); hold on;
stairs(tgrid(show)*1e3,zoh(show),'b');
stem(n(n/Fs<0.003)/Fs*1e3,q(n/Fs<0.003),'r.');
grid on; xlabel('Time (ms)'); ylabel('Voltage (V)');
legend('Unquantized source','8-bit midpoint-valued held samples','Samples');
title('Synthetic DAC hold: high-rate grid represents a staircase');

%% 2. Two analog RC stages approximated by sampled first-order recursions.
fc = 2000; a = exp(-2*pi*fc/Fgrid);
y = filter(1-a,[1 -a],zoh);
y = filter(1-a,[1 -a],y);
% Positive-frequency magnitude prediction at the chosen grid spacing.
region = numel(zoh)/4+1:3*numel(zoh)/4; % coherent central 64 cycles
baseAmp = toneAmplitude(zoh(region),tone,Fgrid);
filteredAmp = toneAmplitude(y(region),tone,Fgrid);
Hd = abs((1-a)/(1-a*exp(-1i*2*pi*tone/Fgrid)))^2;
assert(abs(filteredAmp/baseAmp-Hd)<1e-10);
Hanalog = 1/(1+(tone/fc)^2); % magnitude of two identical RC stages
assert(abs(20*log10(Hd/Hanalog))<0.01);
% Filter response converges in magnitude when grid rate is doubled.
a2 = exp(-2*pi*fc/(2*Fgrid));
Hd2 = abs((1-a2)/(1-a2*exp(-1i*2*pi*tone/(2*Fgrid))))^2;
assert(abs(Hd2-Hanalog)<abs(Hd-Hanalog));
imageAmp = toneAmplitude(zoh(region),Fs-tone,Fgrid);
imageFiltered = toneAmplitude(y(region),Fs-tone,Fgrid);
assert(imageFiltered/imageAmp<filteredAmp/baseAmp);
fprintf('RC approximation: base gain %.8f (analog %.8f); image gain %.8f\n', ...
    Hd,Hanalog,imageFiltered/imageAmp);
figure('Name','2 Reconstruction and analog approximation');
subplot(2,1,1); plot(tgrid(show)*1e3,zoh(show),tgrid(show)*1e3,y(show));
grid on; xlabel('Time (ms)'); ylabel('Voltage (V)');
legend('Held samples','Two RC stages on grid'); title('Includes startup and filter delay');
subplot(2,1,2); [freq,s0]=amplitudeSpectrum(zoh(region),Fgrid);
[~,s1]=amplitudeSpectrum(y(region),Fgrid);
plot(freq/1e3,20*log10(max(s0,1e-12)),freq/1e3,20*log10(max(s1,1e-12)));
xlim([0 20]); ylim([-120 5]); grid on;
xlabel('Frequency (kHz)'); ylabel('Amplitude (dBV, peak)'); legend('ZOH','RC approximation');

%% 3. Zero insertion and finite windowed-sinc interpolation by four.
L = 4; FsHigh = L*Fs; m = -64:64;
h = nsinc(m/L).*(0.54+0.46*cos(pi*m/64)); h = L*h/sum(h);
assert(abs(sum(h)-L)<1e-12); % interpolation filter DC gain L
up = zeros(1,count*L); up(1:L:end) = q;
full = conv(up,h); delay = (numel(h)-1)/2;
interpolated = full(delay+1:delay+numel(up)); % offline delay compensation
thigh = (0:numel(up)-1)/FsHigh;
interior = 129:numel(up)-128;
interpRMS = sqrt(mean((interpolated(interior)- ...
    amplitude*sin(2*pi*tone*thigh(interior))).^2));
assert(interpRMS<0.01);
% No re-quantization: isolate interpolation/hold-rate effects from word length.
zohHigh = repelem(interpolated,gridFactor/L);
assert(numel(zohHigh)==numel(zoh));
assert(abs(nsinc(tone/FsHigh))>abs(nsinc(tone/Fs)));
figure('Name','3 Interpolation and image spacing');
subplot(2,1,1); selected = thigh>=0.02 & thigh<0.023;
plot(thigh(selected)*1e3,interpolated(selected)); hold on;
selectedLow = n/Fs>=0.02 & n/Fs<0.023;
stem(n(selectedLow)/Fs*1e3,q(selectedLow),'.'); grid on;
xlabel('Time (ms)'); ylabel('Voltage (V)'); legend('4x interpolated','Original samples');
subplot(2,1,2); [~,sHigh]=amplitudeSpectrum(zohHigh(region),Fgrid);
plot(freq/1e3,20*log10(max(s0,1e-12)),freq/1e3,20*log10(max(sHigh,1e-12)));
xlim([0 40]); ylim([-120 5]); grid on; xlabel('Frequency (kHz)');
ylabel('Amplitude (dBV, peak)'); legend('8 ksample/s DAC','32 ksample/s DAC, interpolated');
fprintf('Finite 4x interpolation RMS error %.8g V (includes source quantization)\n',interpRMS);

%% 4. Quantization error: stratified ramp uniformly exercises all bins.
points = 2^18; ramp = -1 + 2*((0:points-1)+0.5)/points;
[qr,~,step] = midpointQuantize(ramp,8); err = ramp-qr;
noiseModel = step^2/12; mse = mean(err.^2);
assert(abs(mean(err))<1e-14);
assert(abs(mse/noiseModel-1)<1e-5);
assert(all(abs(err)<=step/2));
figure('Name','4 Quantization error');
subplot(2,1,1); plot(ramp(1:4096),err(1:4096)/step); grid on;
xlabel('Input voltage (V)'); ylabel('Error (LSB)'); title('Centered error x - Q(x)');
subplot(2,1,2); histogram(err/step,40); grid on;
xlabel('Error (LSB)'); ylabel('Sample count'); title('Stratified ramp, not a whiteness test');
fprintf('Ramp MSE %.10g V^2; Delta^2/12 %.10g V^2\n',mse,noiseModel);

%% 5. Finite-record total-error SQNR, NOT harmonic-excluding spectral SNR.
records = 2^18; k = 12347; index = 0:records-1;
sine = 0.999*sin(2*pi*k*index/records); bitDepths = 6:16;
sqnr = zeros(size(bitDepths)); theory = sqnr;
for b = 1:numel(bitDepths)
    [quantized,~,stepN] = midpointQuantize(sine,bitDepths(b));
    error = sine-quantized;
    assert(max(abs(error))<=stepN/2+1e-14);
    sqnr(b) = 10*log10(mean(sine.^2)/mean(error.^2));
    theory(b) = 20*log10(2)*bitDepths(b)+10*log10(1.5)+20*log10(0.999);
end
assert(max(abs(sqnr-theory))<0.3);
figure('Name','5 SQNR versus bit depth'); plot(bitDepths,sqnr,'o-',bitDepths,theory,'--');
grid on; xlabel('Nominal bit depth N'); ylabel('Total-error SQNR (dB)');
legend('Finite coherent sine calculation','Uniform-error benchmark, amplitude corrected');
fprintf('SQNR maximum deviation from benchmark: %.6f dB\n',max(abs(sqnr-theory)));
fprintf('74 dB SINAD -> %.6f conventional ENOB\n',(74-1.76)/6.02);

%% 6. Sampling jitter isolated from quantization and analog noise.
FsJ = 20e6; len = 200000; tj = (0:len-1)/FsJ;
frequencies = [0.1e6 1e6 5e6]; sigma = [1e-12 1e-11 1e-10];
observed = zeros(numel(frequencies),numel(sigma)); predicted = observed;
for fidx = 1:numel(frequencies)
    f = frequencies(fidx); ideal = sin(2*pi*f*tj);
    unitJitter = randn(1,len); % independent timing errors, no quantizer
    for j = 1:numel(sigma)
        actual = sin(2*pi*f*(tj+sigma(j)*unitJitter));
        observed(fidx,j) = 10*log10(mean(ideal.^2)/mean((actual-ideal).^2));
        predicted(fidx,j) = -20*log10(2*pi*f*sigma(j));
    end
end
assert(max(abs(observed(:)-predicted(:)))<0.15);
figure('Name','6 Jitter-limited sine SNR');
for fidx = 1:numel(frequencies)
    subplot(1,3,fidx);
    semilogx(sigma*1e12,observed(fidx,:),'o-',sigma*1e12,predicted(fidx,:),'--');
    grid on; xlabel('RMS timing jitter (ps)'); ylabel('SNR (dB)');
    title(sprintf('Input %.1f MHz',frequencies(fidx)/1e6));
    legend('Synthetic jitter','Small-error theory');
end
fprintf('Jitter maximum deviation from theory: %.6f dB\n',max(abs(observed(:)-predicted(:))));
fprintf('PASS: source conventions, filtering, interpolation, quantization, SQNR and jitter checks.\n');
fprintf('Six figures are synthetic demonstrations, not measured ADC/DAC performance.\n');

function [values,code,delta] = midpointQuantize(x,bits)
    delta = 2/2^bits;
    code = min(max(floor((x+1)/delta),0),2^bits-1);
    values = -1+(code+0.5)*delta;
end

function y = nsinc(x)
    y = ones(size(x)); nonzero = x~=0;
    y(nonzero) = sin(pi*x(nonzero))./(pi*x(nonzero));
end

function a = toneAmplitude(x,f,Fs)
    t = (0:numel(x)-1)'/Fs;
    coefficients = [cos(2*pi*f*t) sin(2*pi*f*t) ones(size(t))]\x(:);
    a = hypot(coefficients(1),coefficients(2));
end

function [f,a] = amplitudeSpectrum(x,Fs)
    count = numel(x); spectrum = fft(x)/count;
    a = abs(spectrum(1:floor(count/2)+1));
    a(2:end-1) = 2*a(2:end-1); f = (0:floor(count/2))*Fs/count;
end
