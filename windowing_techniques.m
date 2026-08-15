% =========================================================================
% MATLAB Code: Windowing Techniques - Characteristics and Trade-offs
% =========================================================================
clear; clc; close all;

%% 1. Define Window Parameters
N = 64; % Length of the window (number of samples)
n = 0:N-1;

% Generate Windows using Signal Processing Toolbox functions
w_rect  = rectwin(N);
w_hann  = hann(N);
w_hamm  = hamming(N);
w_black = blackman(N);
w_kaiser= kaiser(N, 6); % Kaiser with beta=6 (tunable tradeoff)

%% 2. Plot Window Frequency Responses (Main Lobe vs. Sidelobes)
% We zero-pad the FFT to get a high-resolution, smooth frequency plot
N_fft = 2048;

% Compute normalized FFT in dB for clear visualization
W_rect  = 20*log10(abs(fftshift(fft(w_rect, N_fft)))/sum(w_rect));
W_hann  = 20*log10(abs(fftshift(fft(w_hann, N_fft)))/sum(w_hann));
W_hamm  = 20*log10(abs(fftshift(fft(w_hamm, N_fft)))/sum(w_hamm));
W_black = 20*log10(abs(fftshift(fft(w_black, N_fft)))/sum(w_black));
W_kaiser= 20*log10(abs(fftshift(fft(w_kaiser, N_fft)))/sum(w_kaiser));

% Frequency axis normalized from -0.5 to 0.5 (cycles/sample)
f_norm = linspace(-0.5, 0.5 - 1/N_fft, N_fft);

figure('Name', 'Window Frequency Responses', 'Position', [100, 100, 900, 600]);
plot(f_norm, W_rect, 'LineWidth', 1.5); hold on;
plot(f_norm, W_hann, 'LineWidth', 1.5);
plot(f_norm, W_hamm, 'LineWidth', 1.5);
plot(f_norm, W_black, 'LineWidth', 1.5);
plot(f_norm, W_kaiser, 'LineWidth', 1.5);

grid on;
ylim([-120 5]);
xlim([-0.2 0.2]);
title('Frequency Response of Different Windows');
xlabel('Normalized Frequency (cycles/sample)');
ylabel('Magnitude (dB)');
legend('Rectangular (Advantage: Narrow Main Lobe | Drawback: High Sidelobes)', ...
    'Hann (Moderate Main Lobe, Good Sidelobe Falloff)', ...
    'Hamming (Moderate Main Lobe, Low First Sidelobe)', ...
    'Blackman (Advantage: Very Low Sidelobes | Drawback: Wide Main Lobe)', ...
    'Kaiser (\beta=6) (Tunable Trade-off)', 'Location', 'south');

%% 3. Practical Example: Masking of a Weak Target
% Here we demonstrate WHY sidelobes matter. 
% We create a strong signal and a weak signal nearby.
Fs = 1000;          % Sampling frequency
t = (0:N-1) / Fs;   % Time vector

f_strong = 150;     % Frequency of strong target
A_strong = 1.0;     % High Amplitude

f_weak = 190;       % Frequency of weak target (close to strong target)
A_weak = 0.01;      % Weak amplitude (-40 dB relative to strong)

% Combined signal
x = A_strong*cos(2*pi*f_strong*t) + A_weak*cos(2*pi*f_weak*t);

% Apply Rectangular and Blackman windows for comparison
x_rect = x(:) .* w_rect(:);
x_black = x(:) .* w_black(:);

% Compute Spectra in dB
X_rect  = 20*log10(abs(fft(x_rect, N_fft))/(N/2));
X_black = 20*log10(abs(fft(x_black, N_fft))/(sum(w_black)/2));

f_axis = (0:N_fft-1)*(Fs/N_fft); % Frequency axis in Hz

% Plot
figure('Name', 'Weak Target Masking Trade-off', 'Position', [150, 150, 900, 500]);
plot(f_axis, X_rect, 'r', 'LineWidth', 1.5); hold on;
plot(f_axis, X_black, 'b', 'LineWidth', 1.5);
xline(f_strong, 'k--', 'Strong Target', 'LabelVerticalAlignment', 'bottom');
xline(f_weak, 'k--', 'Weak Target', 'LabelVerticalAlignment', 'bottom');

grid on;
xlim([50 300]);
ylim([-80 10]);
title('Advantage & Drawback: Spectral Leakage and Weak Target Masking');
xlabel('Frequency (Hz)');
ylabel('Magnitude (dB)');
legend('Rectangular: Weak target masked by high sidelobes', ...
    'Blackman: Weak target revealed (sidelobes pushed down)', ...
    'Location', 'southwest');

% Add text annotations to make it explicitly clear
text(192, -45, '\leftarrow Weak Target visible! (Blackman advantage)', 'Color', 'b', 'FontWeight', 'bold');
text(192, -25, '\leftarrow Weak Target MASKED! (Rectangular drawback)', 'Color', 'r', 'FontWeight', 'bold');