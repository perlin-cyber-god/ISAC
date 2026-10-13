% AM Modulation and Demodulation Simulation
clc; clear; close all;

% --- Parameters ---
Fs = 10000;          % Sampling frequency (Hz)
t = 0:1/Fs:0.5;      % Time vector (0.5 seconds)
fm = 10;             % Message signal frequency (Hz)
fc = 100;            % Carrier signal frequency (Hz)

% --- Signals ---
m = cos(2*pi*fm*t);  % Message signal
c = cos(2*pi*fc*t);  % Carrier signal

% --- Three Cases for Modulation Index (mu) ---
% Case 1: Under-modulation (mu = 0.5) -> Ac > Am
% Case 2: Critical modulation (mu = 1.0) -> Ac = Am
% Case 3: Over-modulation (mu = 1.5) -> Ac < Am
mu_arr = [0.5, 1.0, 1.5]; 
Ac = 1;              % Keep Carrier Amplitude constant at 1

figure('Position', [100, 100, 1000, 800]);

for i = 1:length(mu_arr)
    mu = mu_arr(i);
    Am = mu * Ac;    % Calculate Message Amplitude based on mu

    % Regenerate message with correct amplitude for this case
    m_scaled = Am * cos(2*pi*fm*t); 

    % 1. AM Modulation Equations
    s = (Ac + m_scaled) .* cos(2*pi*fc*t);

    % 2. Demodulation (Envelope Detector Simulation)
    % Rectification (Absolute value)
    s_rect = abs(s);

    % Low-pass filtering to extract the envelope
    % [Cutoff frequency chosen slightly above fm, e.g., 30 Hz]
    [b, a] = butter(2, 30/(Fs/2), 'low'); 
    m_rec = filter(b, a, s_rect);

    % Remove DC offset and scale for comparison
    m_rec_normalized = m_rec - mean(m_rec);
    m_rec_normalized = m_rec_normalized * (Am / max(m_rec_normalized));

    % --- Plotting ---
    % Modulated Signal Plot
    subplot(3, 2, 2*i-1);
    plot(t, s, 'b'); hold on;
    plot(t, Ac + m_scaled, 'r--', 'LineWidth', 1.5); % Positive envelope
    plot(t, -(Ac + m_scaled), 'r--', 'LineWidth', 1.5); % Negative envelope
    title(['AM Signal (\mu = ', num2str(mu), ')']);
    xlabel('Time (s)'); ylabel('Amplitude');
    grid on; xlim([0 0.2]);

    % Demodulated Signal Plot
    subplot(3, 2, 2*i);
    plot(t, m_scaled, 'g', 'LineWidth', 2); hold on;
    plot(t, m_rec_normalized, 'r--', 'LineWidth', 1.5);
    title(['Demodulated Signal vs Original (\mu = ', num2str(mu), ')']);
    xlabel('Time (s)'); ylabel('Amplitude');
    legend('Original', 'Recovered');
    grid on; xlim([0 0.2]);
end