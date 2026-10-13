%% GMSK Full Pipeline: Bits -> Frequency Domain -> Phase -> Signal -> Decoded Bits
clear; clc; close all;

%% 1. System Parameters
bits = [1 0 1 1 0 1 0 0 1 1 0 0 1 0 1 0];  % Input binary stream (16 bits)
sps  = 16;      % Samples per symbol
BT   = 0.3;     % Bandwidth-Time product (GSM standard)
L    = 4;       % Filter truncation length (symbols)
Fs   = sps;     % Normalized sample rate (samples per bit period = 1)

N = length(bits);

%% 2. Convert to Bipolar NRZ
nrz = kron(2*bits - 1, ones(1, sps));

%% 3. Design Gaussian Filter
t = (-L/2 : 1/sps : L/2);
alpha = sqrt(log(2)/2) / BT;
h = (alpha / sqrt(pi)) * exp(-(alpha * t).^2);
h = h / sum(h);   % Normalize filter gain

%% 4. Shape the Frequency Pulse (this IS the "frequency domain" signal -> instantaneous freq)
freq_pulse = conv(nrz, h, 'same');

%% 5. Integrate Frequency to get Phase Trajectory (modulation index h = 0.5)
phase = cumsum(freq_pulse) * (pi / (2 * sps));

%% 6. Generate Baseband I/Q GMSK Signal
I = cos(phase);
Q = sin(phase);
gmsk_signal = I + 1i*Q;

%% 7. Compute Spectrum (true "frequency domain" view via FFT)
Nfft = 2048;
spec = fftshift(fft(gmsk_signal, Nfft));
spec_mag_dB = 20*log10(abs(spec) / max(abs(spec)) + eps);
freq_axis = (-Nfft/2 : Nfft/2-1) * (Fs / Nfft);   % normalized freq (cycles/sample * sps)

%% 8. DEMODULATION - Recover instantaneous frequency by differentiating phase
inst_freq = diff(phase) / (pi / (2*sps));   % undo the scaling from step 5
inst_freq = [inst_freq, inst_freq(end)];    % pad to keep same length

%% 9. Sample at bit centers and threshold-decode
sample_points = round(sps/2 : sps : sps*N);
sample_points(sample_points > length(inst_freq)) = length(inst_freq);
decoded_samples = inst_freq(sample_points);
decoded_bits = decoded_samples > 0;   % threshold at zero

%% 10. Compare original vs decoded
fprintf('Original bits : %s\n', num2str(bits));
fprintf('Decoded  bits : %s\n', num2str(decoded_bits));
num_errors = sum(bits ~= decoded_bits);
fprintf('Bit errors    : %d out of %d\n', num_errors, N);

%% ================= PLOTS =================

figure('Position',[100 100 900 900]);

% Plot 1: Original bits (sharp NRZ)
subplot(5,1,1);
stairs(nrz, 'LineWidth', 1.5, 'Color', '#D95319');
title('1. Original Bits (Bipolar NRZ) - sharp transitions');
xlabel('Samples'); ylabel('Amplitude'); grid on;
ylim([-1.5 1.5]);

% Plot 2: Smoothed frequency pulse (after Gaussian filter)
subplot(5,1,2);
plot(freq_pulse, 'LineWidth', 1.5, 'Color', '#0072BD');
title('2. Smoothed Frequency Pulse (after Gaussian filter, BT=0.3)');
xlabel('Samples'); ylabel('Freq pulse amplitude'); grid on;

% Plot 3: Phase trajectory (integrated frequency)
subplot(5,1,3);
plot(phase, 'LineWidth', 1.5, 'Color', '#77AC30');
title('3. Continuous Phase Trajectory \phi(t)');
xlabel('Samples'); ylabel('Phase (radians)'); grid on;

% Plot 4: Recovered instantaneous frequency (demod step) with decision points
subplot(5,1,4);
plot(inst_freq, 'LineWidth', 1.2, 'Color', '#7E2F8E'); hold on;
stem(sample_points, decoded_samples, 'k', 'filled', 'MarkerSize', 4);
yline(0, '--r');
title('4. Recovered Instantaneous Frequency + Bit-Center Samples');
xlabel('Samples'); ylabel('Freq (a.u.)'); grid on;
legend('Instantaneous freq','Sampled decision points','Zero threshold','Location','best');

% Plot 5: Decoded bits vs original bits
subplot(5,1,5);
stairs(kron(bits,ones(1,sps)), 'LineWidth', 1.5, 'Color', '#D95319'); hold on;
stairs(kron(double(decoded_bits),ones(1,sps)), '--', 'LineWidth', 1.5, 'Color', 'k');
title(sprintf('5. Original vs Decoded Bits (%d errors)', num_errors));
xlabel('Samples'); ylabel('Bit value'); grid on;
legend('Original bits','Decoded bits','Location','best');
ylim([-0.5 1.5]);

sgtitle('GMSK: Bit \rightarrow Frequency \rightarrow Phase \rightarrow Signal \rightarrow Decoded Bit');

%% Separate figure: Frequency-domain spectrum (why GMSK is narrowband)
figure('Position',[100 100 800 400]);
plot(freq_axis, spec_mag_dB, 'LineWidth', 1.5, 'Color', '#0072BD');
title('GMSK Signal Spectrum (Frequency Domain) - narrowband shape');
xlabel('Normalized Frequency (cycles/symbol)'); ylabel('Magnitude (dB)');
grid on; ylim([-60 5]); xlim([-4 4]);