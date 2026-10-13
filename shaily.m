%% Clear Environment
clear; clc; close all;

%% 1. Setup Simulation Parameters
rng(42);                    % For reproducible results
N = 1024;                   % Number of time samples per realization
fs = 1000.0;                % Sampling frequency (Hz)
num_realizations = 300;     % Number of random process sample functions
t = (0:N-1) / fs;           % Time vector

% --- Frequency vector for Direct Method (Length N) ---
num_freqs_direct = floor(N/2) + 1;
freqs_direct = (0:num_freqs_direct-1) * (fs / N);

% --- Frequency vector for Wiener-Khinchin (Length 2N-1) ---
N_wk = 2 * N - 1;
num_freqs_wk = floor(N_wk/2) + 1;
freqs_wk = (0:num_freqs_wk-1) * (fs / N_wk);

% Define moving average filter window for creating colored noise
window_size = 5;
h_filter = ones(1, window_size) / window_size;
generate_realization = @() conv(randn(1, N), h_filter, 'same');

%% 2. Process 1: Single Realization (No Expectation)
y_single = generate_realization();
Y_single_fft = fft(y_single);
Y_single_fft = Y_single_fft(1:num_freqs_direct); 
psd_single = (1.0 / (N * fs)) * (abs(Y_single_fft) .^ 2);

%% 3. Process 2: Direct Method with Expectation (Ensemble Average)
psd_ensemble_sum = zeros(1, num_freqs_direct);
for r = 1:num_realizations
    y_r = generate_realization();
    Y_r_fft = fft(y_r);
    Y_r_fft = Y_r_fft(1:num_freqs_direct);
    psd_ensemble_sum = psd_ensemble_sum + (1.0 / (N * fs)) * (abs(Y_r_fft) .^ 2);
end
psd_ensemble = psd_ensemble_sum / num_realizations;

%% 4. Process 3: Wiener-Khinchin Theorem (Autocorrelation -> FT)
r_yy_sum = zeros(1, N_wk);
for r = 1:num_realizations
    y_r = generate_realization();
    r_yy_sum = r_yy_sum + xcorr(y_r, 'biased'); 
end
r_yy_avg = r_yy_sum / num_realizations;

% Correct shifting and scaling for the 2N-1 length FFT
psd_wk_full = abs(fft(fftshift(r_yy_avg))) / fs;
psd_wk = psd_wk_full(1:num_freqs_wk);

%% 5. Visualization
figure('Position', [100, 100, 900, 700]);

% Subplot 1: Single Realization
subplot(3, 1, 1);
plot(freqs_direct, psd_single, 'r', 'LineWidth', 1);
title('1. Direct FT Squared of a Single Realization (No Expectation)');
ylabel('Power / Frequency');
xlim([0 500]); grid on;

% Subplot 2: Ensemble Average (Expectation)
subplot(3, 1, 2);
plot(freqs_direct, psd_ensemble, 'b', 'LineWidth', 2);
title(sprintf('2. Direct Method WITH Expectation: E[|FT(Y_t)|^2 / T] over %d runs', num_realizations));
ylabel('Power / Frequency');
xlim([0 500]); grid on;

% Subplot 3: Wiener-Khinchin Theorem (Using corrected freqs_wk)
subplot(3, 1, 3);
plot(freqs_wk, psd_wk, 'g', 'LineWidth', 2);
title('3. Wiener-Khinchin Theorem: FT(E[Y(t)Y(t+\tau)]) [CORRECTED AXIS]');
xlabel('Frequency (Hz)');
ylabel('Power / Frequency');
xlim([0 500]); grid on;
