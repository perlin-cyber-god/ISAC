% =========================================================================
% MATLAB Code: Visualizing OFDM Orthogonality
% =========================================================================
clear; clc; close all;

%% 1. Define Parameters
N = 64;             % Number of samples in one OFDM symbol
n = 0:N-1;          % Time index
k = 1;              % Frequency index for Subcarrier 1
l = 2;              % Frequency index for Subcarrier 2

% Generate the two complex sinusoidal subcarriers
s_k = exp(1j * 2 * pi * k * n / N);
s_l = exp(1j * 2 * pi * l * n / N);

%% Figure 1: The Subcarriers in the Time Domain
figure('Name', 'Step 1: The Subcarriers', 'Position', [100, 500, 800, 400]);
plot(n, real(s_k), 'b', 'LineWidth', 1.5); hold on;
plot(n, real(s_l), 'r', 'LineWidth', 1.5);
grid on;
title('Real Part of Subcarriers: k=1 (Blue) and l=2 (Red)');
xlabel('Sample Index (n)');
ylabel('Amplitude');
legend('Subcarrier k=1 (1 cycle per symbol)', 'Subcarrier l=2 (2 cycles per symbol)');

%% Figure 2: The Multiplication (Inner Product)
% Multiply s_k by the complex conjugate of s_l
product_signal = s_k .* conj(s_l);

figure('Name', 'Step 2: The Multiplication', 'Position', [150, 450, 800, 400]);
plot(n, real(product_signal), 'k', 'LineWidth', 1.5); hold on;
yline(0, 'k--');
grid on;
title('Real Part of the Product: s_k[n] * s_l^*[n]');
xlabel('Sample Index (n)');
ylabel('Amplitude');

%% Figure 3: The Integration (Summation)
% Calculate the cumulative sum as we move across the N samples
cumulative_sum = cumsum(product_signal);

figure('Name', 'Step 3: Summing to Zero', 'Position', [200, 400, 800, 400]);
plot(n, real(cumulative_sum), 'm', 'LineWidth', 2); hold on;
plot(n(end), real(cumulative_sum(end)), 'ko', 'MarkerSize', 8, 'MarkerFaceColor', 'k');
grid on;
title('Cumulative Sum of the Product Over the Symbol Window');
xlabel('Sample Index (n)');
ylabel('Running Sum Value');
legend('Running Sum', 'Final Value at N-1 (Exactly 0!)', 'Location', 'northwest');

%% Figure 4: Frequency Domain Overlap (The "Trick")
% Zero-pad the FFT to clearly see the overlapping sinc shapes
N_fft = 1024; 
S_k_fft = abs(fftshift(fft(s_k, N_fft)));
S_l_fft = abs(fftshift(fft(s_l, N_fft)));
f_axis = linspace(-N/2, N/2 - 1/N_fft, N_fft);

figure('Name', 'Step 4: Frequency Domain', 'Position', [250, 350, 800, 400]);
plot(f_axis, S_k_fft, 'b', 'LineWidth', 1.5); hold on;
plot(f_axis, S_l_fft, 'r', 'LineWidth', 1.5);
xline(k, 'k--', 'Label', 'Peak k=1');
xline(l, 'k--', 'Label', 'Peak l=2');
grid on;
xlim([-2 5]);
title('Frequency Spectrum: Overlapping but Orthogonal');
xlabel('Normalized Frequency Bin');
ylabel('Magnitude');
legend('Spectrum of k=1', 'Spectrum of l=2');