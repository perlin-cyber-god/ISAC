% MATLAB script to plot AM waves for different modulation indices (m)
clear; clc; close all;

% --- Parameter Setup ---
Fs = 5000;              % Sampling frequency (Hz)
t = 0:1/Fs:0.04;        % Time vector (40 milliseconds)
fm = 100;               % Message signal frequency (100 Hz)
fc = 1000;              % Carrier signal frequency (1000 Hz)
Ac = 1;                 % Carrier amplitude

% Define the base message and carrier signals
message = cos(2*pi*fm*t);
carrier = cos(2*pi*fc*t);

% --- Define the Three Modulation Indices ---
m_values = [0.5, 1.0, 1.5]; 
titles = {'Under-Modulation (m = 0.5)', '100% Modulation (m = 1.0)', 'Over-Modulation (m = 1.5)'};

figure('Name', 'Amplitude Modulation States', 'Position', [100, 100, 800, 600]);

% --- Plotting Loop ---
for i = 1:3
    m = m_values(i);
    Am = m * Ac; % Calculate message amplitude based on m

    % Standard AM Formula: s(t) = [Ac + Am*cos(2*pi*fm*t)] * cos(2*pi*fc*t)
    am_wave = (Ac + Am * message) .* carrier;

    % Positive Upper Envelope for reference: Ac + Am*cos(2*pi*fm*t)
    envelope = Ac + Am * message;

    % Generate Subplot
    subplot(3, 1, i);
    plot(t, am_wave, 'b', 'LineWidth', 1); hold on;
    plot(t, envelope, 'r--', 'LineWidth', 1.5); % Upper Envelope
    plot(t, -envelope, 'r--', 'LineWidth', 1.5); % Lower Envelope

    % Formatting
    title(titles{i}, 'FontSize', 11);
    xlabel('Time (seconds)');
    ylabel('Amplitude');
    grid on;
    ylim([-(Ac + 1.5) (Ac + 1.5)]); % Ensure consistent Y-axis scaling

    if i == 1
        legend('AM Signal', 'Envelope', 'Location', 'northeast');
    end
end
