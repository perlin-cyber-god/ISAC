%% =====================================================================
%  PCM (Pulse Code Modulation) - Step-by-step visual demo
%  Step A: Sampling  (flat-top PAM / sample-and-hold)
%  Step B: Quantization (rounding to a uniform grid)
%  Step C: Encoding  (integer step number -> binary bits)
%  Bonus : Decoding + reconstruction, and SQNR vs bit depth
%
%  No toolboxes required. Tested logic for MATLAB R2016b+ (local
%  functions at the bottom of a script).
%  =====================================================================
clear; clc; close all;

%% ------------------------- PARAMETERS --------------------------------
fm    = 5;          % base message frequency (Hz)
fs    = 50;         % sampling rate (Hz)  -> well above Nyquist (2*10 Hz)
T     = 1;          % duration (s)  (integer # of cycles -> clean FFT filter)
n     = 3;          % ADC bits (kept LOW so the staircase is clearly visible)
Vmax  =  1.5;       % ADC input range
Vmin  = -1.5;
duty  = 0.4;        % fraction of each sample period the S/H switch is "on"
fsim  = 10000;      % "analog" simulation rate (fine grid to fake continuous time)

L     = 2^n;                    % number of quantization levels
Delta = (Vmax - Vmin) / L;      % step size  (Delta = (Vmax-Vmin)/2^n)
fprintf('n = %d bits -> L = %d levels, step size Delta = %.4f V\n', n, L, Delta);

%% ------------------- "CONTINUOUS" MESSAGE m(t) ------------------------
t = 0:1/fsim:T-1/fsim;
m = 1.0*sin(2*pi*fm*t) + 0.4*sin(2*pi*2*fm*t + pi/4);   % analog message

%% =====================================================================
%  STEP A : SAMPLING  (flat-top PAM)
%  =====================================================================
tk  = (0:round(fs*T)-1) / fs;                            % sampling instants
mk  = 1.0*sin(2*pi*fm*tk) + 0.4*sin(2*pi*2*fm*tk + pi/4);% sampled values
N   = numel(mk);

% Flat-top PAM: for each period, hold the sampled value for duty*Ts, else 0
idx      = floor(t*fs + 1e-9) + 1;            % which sample period each t is in
phase    = t*fs - (idx-1);                    % 0..1 position inside the period
pam_flat = mk(idx) .* (phase < duty);

figure('Name','Step A - Sampling','Color','w','Position',[50 50 900 650]);
subplot(2,1,1);
plot(t, m, 'b', 'LineWidth', 1.3); hold on;
stem(tk, mk, 'r', 'filled', 'MarkerSize', 4);
grid on; xlabel('Time (s)'); ylabel('Voltage (V)');
title(sprintf('Analog m(t) and its samples (f_s = %d Hz)', fs));
legend('m(t)', 'Samples m(kT_s)', 'Location', 'northeast');

subplot(2,1,2);
plot(t, m, 'Color', [0.7 0.7 1], 'LineWidth', 1); hold on;
plot(t, pam_flat, 'r', 'LineWidth', 1.5);
grid on; xlabel('Time (s)'); ylabel('Voltage (V)');
title(sprintf('Flat-top PAM (sample-and-hold, duty = %.0f%%)', duty*100));
legend('m(t)', 'Flat-top PAM', 'Location', 'northeast');

%% =====================================================================
%  STEP B : QUANTIZATION
%  =====================================================================
[mq, kq] = quantize(mk, Vmin, Vmax, n);   % quantized voltage, step index
Qe       = mk - mq;                       % quantization error (actual - quantized)

levels = Vmin + ((0:L-1) + 0.5)*Delta;    % the L reconstruction voltages
edges  = Vmin + (0:L)*Delta;              % decision boundaries (grid lines)

% ---- Figure: the grid, the samples, and where each sample gets rounded
figure('Name','Step B - Quantization','Color','w','Position',[100 50 900 700]);
subplot(2,1,1);
plot(t, m, 'b', 'LineWidth', 1.1); hold on;
for e = edges, yline_compat(e, [0.8 0.8 0.8], '-'); end       % grid lines
for lv = levels, yline_compat(lv, [1 0.6 0.6], ':'); end      % output levels
stem(tk, mk, 'r', 'filled', 'MarkerSize', 4);
stem(tk, mq, 'g', 'filled', 'MarkerSize', 4);
grid off; xlabel('Time (s)'); ylabel('Voltage (V)'); ylim([Vmin Vmax]);
title(sprintf('Quantizer grid: %d levels, \\Delta = %.3f V  (grey = boundaries, dotted = output levels)', L, Delta));
legend('m(t)', 'Actual samples', 'Quantized samples', 'Location', 'northeast');

% ---- Quantizer transfer characteristic (input -> output staircase)
subplot(2,1,2);
xin = linspace(Vmin, Vmax, 2000);
plot(xin, quantize(xin, Vmin, Vmax, n), 'k', 'LineWidth', 1.5); hold on;
plot(xin, xin, 'r--');
grid on; xlabel('Input voltage (V)'); ylabel('Quantized output (V)');
title('Quantizer transfer curve (staircase) vs ideal straight line');
legend('Quantizer', 'Ideal (no quantization)', 'Location', 'northwest');
axis tight;

% ---- Figure: quantization error
figure('Name','Quantization Error','Color','w','Position',[150 50 900 700]);
subplot(3,1,1);
stem(tk, Qe, 'm', 'filled', 'MarkerSize', 4); hold on;
yline_compat( Delta/2, 'k', '--'); yline_compat(-Delta/2, 'k', '--');
grid on; xlabel('Time (s)'); ylabel('Q_e (V)');
title('Quantization error at the sample instants (bounded by \pm\Delta/2)');

% error of the *continuous* signal to show its sawtooth-like shape
[mq_c, ~] = quantize(m, Vmin, Vmax, n);
subplot(3,1,2);
plot(t, m - mq_c, 'm'); hold on;
yline_compat( Delta/2, 'k', '--'); yline_compat(-Delta/2, 'k', '--');
grid on; xlabel('Time (s)'); ylabel('Q_e (V)');
title('Same error if we quantized the whole continuous waveform (sawtooth-like = "hiss")');

subplot(3,1,3);
histogram(m - mq_c, 30, 'Normalization', 'pdf', 'FaceColor', [0.8 0.3 0.8]); hold on;
plot([-Delta/2 Delta/2], [1/Delta 1/Delta], 'k', 'LineWidth', 2);
grid on; xlabel('Q_e (V)'); ylabel('Probability density');
title('Error distribution ~ uniform on [-\Delta/2, +\Delta/2]  (black = theory)');

%% =====================================================================
%  STEP C : ENCODING  (step number -> binary)
%  =====================================================================
bits_char = dec2bin(kq, n);                        % N x n char matrix
bitstream = reshape(bits_char.', 1, []) - '0';     % 1 x (N*n) row of 0/1

fprintf('\n--- First 10 samples: voltage -> step -> binary ---\n');
fprintf('%4s %10s %10s %6s %8s\n', 'k', 'actual(V)', 'quant(V)', 'step', 'code');
for i = 1:min(10, N)
    fprintf('%4d %10.4f %10.4f %6d %8s\n', i-1, mk(i), mq(i), kq(i), bits_char(i,:));
end
fprintf('\nTotal bits sent: %d  (bit rate = fs*n = %d bit/s)\n', numel(bitstream), fs*n);

% ---- Figure: encoded bitstream for first few samples
Nshow = 8;
figure('Name','Step C - Encoding','Color','w','Position',[200 50 950 650]);
subplot(2,1,1);
stem(tk(1:Nshow), kq(1:Nshow), 'g', 'filled'); hold on;
for i = 1:Nshow
    text(tk(i), kq(i)+0.4, bits_char(i,:), 'HorizontalAlignment', 'center', ...
         'FontWeight', 'bold', 'Color', [0 0.4 0]);
end
grid on; ylim([-0.5 L+0.5]); xlabel('Time (s)'); ylabel('Step number');
title(sprintf('Quantized step numbers and their %d-bit codes (first %d samples)', n, Nshow));

subplot(2,1,2);
b   = bitstream(1:Nshow*n);
tb  = 0:numel(b);                                  % bit-time axis
stairs(tb, [b b(end)], 'LineWidth', 2, 'Color', [0 0.3 0.8]); hold on;
for i = 1:numel(b)
    text(i-0.5, 0.5, num2str(b(i)), 'HorizontalAlignment', 'center', 'FontSize', 11);
end
for i = 0:Nshow                                    % separators between samples
    xline_compat(i*n, [0.6 0.6 0.6], '--');
end
ylim([-0.3 1.3]); grid on; xlabel('Bit index'); ylabel('Logic level');
title('Resulting PCM bitstream (dashed lines separate each sample''s codeword, MSB first)');

%% =====================================================================
%  RECEIVER : DECODE + RECONSTRUCT
%  =====================================================================
k_rx  = bin2dec(bits_char).';                       % bits -> step numbers
mq_rx = Vmin + (k_rx + 0.5)*Delta;                  % step numbers -> voltages
assert(isequal(k_rx, kq), 'Decoding mismatch!');

% Zero-order hold, then ideal low-pass (FFT brick-wall) to smooth the staircase
zoh = mq_rx(idx);
fc  = 15;                                           % cutoff: a bit above 2*fm = 10 Hz
Nf  = numel(zoh);
Z   = fft(zoh);
f   = (0:Nf-1)*fsim/Nf;  f(f > fsim/2) = f(f > fsim/2) - fsim;
Z(abs(f) > fc) = 0;
rec = real(ifft(Z));

figure('Name','Reconstruction','Color','w','Position',[250 50 900 650]);
subplot(2,1,1);
plot(t, m, 'b', 'LineWidth', 1.3); hold on;
plot(t, zoh, 'g', 'LineWidth', 1.1);
grid on; xlabel('Time (s)'); ylabel('Voltage (V)');
title('Receiver step 1: decoded values held (zero-order hold) vs original');
legend('Original m(t)', 'Decoded staircase', 'Location', 'northeast');

subplot(2,1,2);
plot(t, m, 'b', 'LineWidth', 1.3); hold on;
plot(t, rec, 'r--', 'LineWidth', 1.3);
grid on; xlabel('Time (s)'); ylabel('Voltage (V)');
title(sprintf('Receiver step 2: low-pass filter (%d Hz) -> recovered signal (n = %d bits)', fc, n));
legend('Original m(t)', 'Recovered', 'Location', 'northeast');
% (small time shift/amplitude droop is expected from the hold + filter)

%% =====================================================================
%  EFFECT OF BIT DEPTH  (why 16-bit CD audio sounds clean)
%  =====================================================================
figure('Name','Bit depth comparison','Color','w','Position',[300 50 950 700]);
bitList = [2 3 4 8];
for i = 1:numel(bitList)
    nb = bitList(i);
    subplot(2,2,i);
    plot(t, m, 'b', 'LineWidth', 1); hold on;
    plot(t, quantize(m, Vmin, Vmax, nb), 'r', 'LineWidth', 1);
    grid on; ylim([Vmin Vmax]); xlabel('Time (s)'); ylabel('V');
    title(sprintf('%d bits  (%d levels, \\Delta = %.4f V)', nb, 2^nb, (Vmax-Vmin)/2^nb));
    if i == 1, legend('Analog', 'Quantized', 'Location', 'northeast'); end
end

%% =====================================================================
%  SQNR vs BITS  (the "6 dB per bit" rule)
%  =====================================================================
theta = linspace(0, 2*pi*137.31, 2e5);   % non-commensurate -> avoids fake patterns
x     = sin(theta);                      % full-scale sine, range [-1, 1]
nList = 1:16;
sqnr  = zeros(size(nList));
for i = 1:numel(nList)
    q       = quantize(x, -1, 1, nList(i));
    sqnr(i) = 10*log10( mean(x.^2) / mean((x - q).^2) );
end
sqnr_theory = 6.02*nList + 1.76;

figure('Name','SQNR vs bits','Color','w','Position',[350 50 800 500]);
plot(nList, sqnr, 'bo-', 'LineWidth', 1.5, 'MarkerFaceColor', 'b'); hold on;
plot(nList, sqnr_theory, 'r--', 'LineWidth', 1.5);
grid on; xlabel('Bits per sample (n)'); ylabel('SQNR (dB)');
title('Signal-to-quantization-noise ratio: each extra bit adds ~6 dB');
legend('Simulated (full-scale sine)', 'Theory: 6.02n + 1.76 dB', 'Location', 'northwest');
text(16, sqnr(16)-8, sprintf('16-bit (CD): %.1f dB', sqnr(16)), 'HorizontalAlignment', 'right');

%% ============================= FUNCTIONS =============================
function [q, k] = quantize(x, Vmin, Vmax, n)
% Uniform mid-rise quantizer.
%   k = step number (0 ... 2^n - 1), q = voltage at the centre of that step
    L     = 2^n;
    Delta = (Vmax - Vmin) / L;
    k     = floor((x - Vmin) / Delta);
    k     = min(max(k, 0), L-1);          % clip anything outside the ADC range
    q     = Vmin + (k + 0.5) * Delta;
end

function yline_compat(y, col, ls)
% Horizontal line that works on any MATLAB version
    xl = xlim; plot(xl, [y y], 'Color', col, 'LineStyle', ls, 'HandleVisibility', 'off');
end

function xline_compat(x, col, ls)
% Vertical line that works on any MATLAB version
    yl = ylim; plot([x x], yl, 'Color', col, 'LineStyle', ls, 'HandleVisibility', 'off');
end