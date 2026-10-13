% MATLAB Script: Visualizing Aliasing in Time and Frequency Domains
clear; clc; close all;

%% 1. Parameter Setup
fs = 1000;                    % Sampling rate (1000 samples per second)
t_sample = 0 : 1/fs : 0.015;  % Discrete sampling times (short window for clarity)
t_fine = 0 : 1/100000 : 0.015;% Fine timeline to draw smooth continuous analog waves

f_nyquist = fs / 2;           % Nyquist Limit = 500 Hz
f_noise = 800;                % High-frequency noise (Above Nyquist!)
f_alias = abs(f_noise - fs);  % Expected ghost frequency (|800 - 1000| = 200 Hz)

%% 2. Generate Waveforms
% Continuous "Analog" Waves
wave_noise_analog = cos(2 * pi * f_noise * t_fine);
wave_alias_analog = cos(2 * pi * f_alias * t_fine);

% Sampled "Digital" Points (What the ADC actually sees)
points_sampled = cos(2 * pi * f_noise * t_sample);

%% 3. Plotting
figure('Position', [100, 100, 800, 600]);

% --- TOP PANEL: TIME DOMAIN (Connecting the Dots) ---
subplot(2, 1, 1);
plot(t_fine * 1000, wave_noise_analog, 'k--', 'LineWidth', 1.2); hold on;
plot(t_fine * 1000, wave_alias_analog, 'r-', 'LineWidth', 2);
stem(t_sample * 1000, points_sampled, 'b', 'Filled', 'LineWidth', 1.5, 'MarkerSize', 7);
grid on;

xlabel('Time (milliseconds)');
ylabel('Amplitude');
title('Time Domain: How the Sampler Gets Tricked');
legend('True Analog Wave (800 Hz Noise)', 'What the Computer Thinks It Sees (200 Hz Alias)', 'Actual Sampled Points', 'Location', 'southoutside', 'Orientation', 'horizontal');
ylim([-1.3, 1.3]);

% --- BOTTOM PANEL: FREQUENCY DOMAIN (The Folding Mirror) ---
subplot(2, 1, 2);
stem(f_noise, 1.0, '--k', 'LineWidth', 1.5, 'MarkerSize', 6); hold on;
stem(f_alias, 1.0, 'r', 'Filled', 'LineWidth', 2, 'MarkerSize', 8);
xline(f_nyquist, '--r', 'LineWidth', 2.5);
grid on;

% Visual text annotations to make it idiot-proof
text(f_nyquist + 20, 0.8, '\leftarrow Forbidden Zone (Aliases)', 'Color', 'r', 'FontSize', 10, 'FontWeight', 'bold');
text(f_nyquist - 180, 0.8, 'Safe Zone \rightarrow', 'Color', [0 0.5 0], 'FontSize', 10, 'FontWeight', 'bold');

xlabel('Frequency (Hz)');
ylabel('Spectral Magnitude');
title('Frequency Domain: The Nyquist Folding Wall');
legend('Original Unfiltered Ingredient (800 Hz)', 'Resulting Ghost Ingredient (200 Hz)', 'Nyquist Limit (f_s/2 = 500 Hz)', 'Location', 'southoutside', 'Orientation', 'horizontal');
xlim([0, 1200]);
ylim([0, 1.3]);
