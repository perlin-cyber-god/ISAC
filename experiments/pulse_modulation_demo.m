% PULSE_MODULATION_DEMO Educational PAM, PWM, and simplified first-order PDM.
% Base MATLAB; run('experiments/pulse_modulation_demo.m') from project root.
% NOT a standards-compliant PDM converter, G.711 codec, or hardware model.
% Ideal switches/edges; no analog noise, clock jitter, or fixed-point effects.
% Does not modify files. See README Chapter 9 for assumptions and derivations.

%% PAM: dense time grid is a display approximation to continuous time.
Fgrid = 200000; FsPam = 2000; samplesPerGate = Fgrid/FsPam;
t = (0:round(0.015*Fgrid)-1)/Fgrid;
x = 0.8*sin(2*pi*100*t); % voltage, bandlimited analytic test input
pulseFraction = 0.25;
phaseIndex = mod(0:numel(t)-1,samplesPerGate);
gate = phaseIndex < round(pulseFraction*samplesPerGate);
sampleIndex = floor((0:numel(t)-1)/samplesPerGate);
held = 0.8*sin(2*pi*100*sampleIndex/FsPam);
pamNatural = x.*gate; pamFlat = held.*gate;
figure('Name','PAM: analog sampled amplitudes');
subplot(2,1,1); plot(t*1000,x,'k--',t*1000,pamNatural,'b');
grid on; xlabel('Time (ms)'); ylabel('Voltage (V)');
title('Natural PAM: pulse tops follow input'); legend('Input','Natural PAM');
subplot(2,1,2); plot(t*1000,x,'k--',t*1000,pamFlat,'r');
grid on; xlabel('Time (ms)'); ylabel('Voltage (V)');
title('Flat-top PAM: sample then gate held value'); legend('Input','Flat-top PAM');

%% PWM: integer grid avoids floating-point ambiguity at the 30% crossing.
fSw = 20000; pointsPerCycle = 200; cycles = 20;
kPwm = 0:cycles*pointsPerCycle-1;
tPwm = kPwm/(fSw*pointsPerCycle);
ramp = mod(kPwm,pointsPerCycle)/pointsPerCycle; % ideal ramp in [0,1)
D = 0.30; Vhigh = 5;
pwmFixed = Vhigh*(mod(kPwm,pointsPerCycle)<60);
assert(abs(mean(pwmFixed)-1.5)<1e-12,'Fixed PWM average mismatch.');
command = 0.5+0.4*sin(2*pi*1000*tPwm); % slowly varying normalized command
pwmVariable = Vhigh*(command>ramp); % comparator; grid quantizes edge display
fprintf('PWM: duty %.0f%%, average %.3f V, switching rate %.0f Hz\n', ...
    100*D,mean(pwmFixed),fSw);
fprintf('PAM-4: log2(4) = %g bits/symbol; PCM: 8000*8 = %g bit/s\n', ...
    log2(4),8000*8);
figure('Name','PWM: duty and comparator generation');
show = tPwm<4/fSw;
subplot(3,1,1); stairs(tPwm(show)*1e6,pwmFixed(show)); hold on;
plot(tPwm(show)*1e6,1.5*ones(1,sum(show)),'r--');
ylim([-0.3 5.3]); grid on; xlabel('Time (us)'); ylabel('Voltage (V)');
title('30% PWM at 5 V: cycle average 1.5 V'); legend('PWM','Cycle average');
subplot(3,1,2); plot(tPwm*1000,ramp,tPwm*1000,command,'LineWidth',1);
grid on; xlabel('Time (ms)'); ylabel('Normalized voltage');
title('Comparator inputs'); legend('Sawtooth','Command');
subplot(3,1,3); stairs(tPwm*1000,pwmVariable);
grid on; xlabel('Time (ms)'); ylabel('Voltage (V)');
title('PWM high when command exceeds ramp');

%% PDM: same timing convention as README Section 4.7 / Chapter 9.
% u[n] = u[n-1] + x[n] - y[n-1]; y[n] = sign(u[n]), tie -> +1.
% State and previous feedback reset to zero; normalized DAC levels are +/-1.
Fm = 3072000; Fout = 48000; R = Fm/Fout;
assert(R==64 && R==floor(R));
duration = 0.03; n = 0:round(duration*Fm)-1; tm = n/Fm;
fTone = 1000; xPdm = 0.6*sin(2*pi*fTone*tm);
u = 0; previousY = 0;
y = zeros(size(xPdm)); bits = false(size(xPdm));
for k = 1:numel(xPdm)
    u = u+xPdm(k)-previousY;
    bits(k) = (u>=0);
    y(k) = 2*double(bits(k))-1;
    previousY = y(k);
end
assert(all(y==1 | y==-1));
% Separate DC check: bounded-state averaging should give density 0.6 at x=0.2.
uDc = 0; feedbackDc = 0; onesDc = 0; W = 10000;
for k = 1:W
    uDc = uDc+0.2-feedbackDc;
    bitDc = (uDc>=0); feedbackDc = 2*double(bitDc)-1;
    onesDc = onesDc+double(bitDc);
end
rhoDc = onesDc/W;
assert(abs((2*rhoDc-1)-0.2)<4/W);

%% Educational finite FIR: explicit windowed sinc, no toolbox functions.
% Cutoff 18 kHz, 2049 taps, Hamming window. This is NOT a verified 20 kHz
% audio specification: transition attenuation and ripple need a design budget.
% Filtering precedes downsampling; normalization gives unity DC gain.
numTaps = 2049; delay = (numTaps-1)/2;
q = -delay:delay; fc = 18000; a = 2*fc/Fm*q;
sincValues = ones(size(a)); nonzero = (a~=0);
sincValues(nonzero) = sin(pi*a(nonzero))./(pi*a(nonzero));
window = 0.54-0.46*cos(2*pi*(0:numTaps-1)/(numTaps-1));
h = (2*fc/Fm)*sincValues.*window; h = h/sum(h);
filtered = filter(h,1,y);
% Physical output occurs at m*R/Fm. Subtract FIR group delay only for display.
outputIndex = 1:R:numel(filtered);
tAligned = (outputIndex-1-delay)/Fm;
pcmEstimate = filtered(outputIndex); % multibit amplitude, not packed PCM words
% Exclude FIR startup and both display endpoints rather than pad an ideal tail.
valid = tAligned>=delay/Fm & tAligned<duration-delay/Fm;
tValid = tAligned(valid); pcmValid = pcmEstimate(valid);
reference = 0.6*sin(2*pi*fTone*tValid);
assert(numel(pcmValid)>0 && all(isfinite(pcmValid)));
rmsError = sqrt(mean((pcmValid-reference).^2));
fprintf('PDM: %.3f MHz / %d = %.0f Hz; DC density %.4f\n', ...
    Fm/1e6,R,Fout,rhoDc);
fprintf('Educational FIR: %d taps; aligned sine RMS error %.6g\n', ...
    numTaps,rmsError);
figure('Name','Simplified PDM and filtered amplitude');
bitShow = 1:256;
subplot(3,1,1); stairs(tm(bitShow)*1e6,double(bits(bitShow)));
ylim([-0.1 1.1]); grid on; xlabel('Time (us)'); ylabel('Bit');
title('First-order PDM: one bit per clock, not one accurate sample per bit');
% 64-bit block density is illustrative, NOT the FIR conversion above.
blocks = floor(numel(bits)/R);
rhoBlock = mean(reshape(double(bits(1:blocks*R)),R,blocks),1);
tBlock = ((0:blocks-1)*R+(R-1)/2)/Fm;
subplot(3,1,2); plot(tBlock*1000,2*rhoBlock-1,'.-',tm*1000,xPdm,'k--');
xlim([0 5]); grid on; xlabel('Time (ms)'); ylabel('Normalized amplitude');
title('Short block density: noisy amplitude estimate'); legend('2*density-1','Input');
subplot(3,1,3); plot(tValid*1000,reference,'k--',tValid*1000,pcmValid,'b');
xlim([1 5]); grid on; xlabel('Delay-aligned time (ms)'); ylabel('Amplitude');
title('Low-pass THEN decimate by 64: floating-point PCM amplitude estimate');
legend('Reference','Filtered and decimated');

%% CIC prediction only: no hardware or fixed-point CIC is implemented here.
L = 3; d = 1; f = linspace(0,24000,1201);
mag = ones(size(f)); nz = (f~=0);
mag(nz) = abs(sin(pi*f(nz)*R*d/Fm)./ ...
    (R*d*sin(pi*f(nz)/Fm))).^L;
mag20k = abs(sin(pi*20000*R*d/Fm)/(R*d*sin(pi*20000/Fm)))^L;
fprintf('CIC L=3, R=64, d=1: gain %g; 20 kHz magnitude %.6f (%.3f dB)\n', ...
    (R*d)^L,mag20k,20*log10(mag20k));
figure('Name','CIC normalized passband prediction');
plot(f/1000,20*log10(max(mag,1e-12))); grid on;
xlabel('Frequency (kHz)'); ylabel('Normalized magnitude (dB)');
title('Third-order CIC, R=64, d=1: compensation and alias budget required');
