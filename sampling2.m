% MATLAB Script: Visualizing the Nyquist Rate and Aliasing
clear; clc; close all;

%% 1. Define the Signal Parameters
fm = 5;          % Maximum frequency of our signal (5 Hz)
t = 0:0.001:1;   % Fine time grid for the continuous analog signal
x_analog = cos(2*pi*fm*t); % Original analog signal

%% 2. Define Sampling Frequencies
fs_nyquist = 2 * fm;     % Exact Nyquist Rate (10 Hz)
fs_over = 15;            % Oversampling (15 Hz) -> Safe
fs_under = 7.5;          % Undersampling (7.5 Hz) -> Aliasing/Overlap

%% 3. Plotting the Effects of Sampling
figure('Name', 'Nyquist Rate Visualization');

% --- Case 1: Oversampling (Safe) ---
subplot(2,1,1);
plot(t, x_analog, 'k--', 'LineWidth', 1.5); hold on;
ts_over = 0 : 1/fs_over : 1;
x_over = cos(2*pi*fm*ts_over);
stem(ts_over, x_over, 'b', 'LineWidth', 2, 'MarkerFaceColor', 'b');
title(['Oversampling (f_s = ' num2str(fs_over) ' Hz > 2f_m). Signal can be recovered.']);
xlabel('Time (seconds)'); ylabel('Amplitude');
legend('Analog Signal', 'Samples'); grid on;

% --- Case 2: Undersampling (Aliasing/Crash) ---
subplot(2,1,2);
plot(t, x_analog, 'k--', 'LineWidth', 1.5); hold on;
ts_under = 0 : 1/fs_under : 1;
x_under = cos(2*pi*fm*ts_under);
stem(ts_under, x_under, 'r', 'LineWidth', 2, 'MarkerFaceColor', 'r');

% Plot what the computer thinks the signal looks like because of the overlap
f_alias = abs(fs_under - fm); % The fake lower frequency created by aliasing
x_alias = cos(2*pi*f_alias*t);
plot(t, x_alias, 'r:', 'LineWidth', 2);

title(['Undersampling (f_s = ' num2str(fs_under) ' Hz < 2f_m). Aliasing Occurs!']);
xlabel('Time (seconds)'); ylabel('Amplitude');
legend('True Analog Signal', 'Samples', 'Fake Recovered Signal (Aliased)'); grid on;
