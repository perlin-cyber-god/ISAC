% Frequency Division Multiplexing (FDM) Simulation
clear; clc; close all;

%% 1. Simulation Parameters
Fs = 5e6;               % Sampling rate (5 MHz to satisfy Nyquist for 910 kHz carrier)
dt = 1/Fs;              % Time step
t = 0:dt:0.005;         % Simulation time vector (5 milliseconds)

%% 2. Generate Baseband Voice Signals (Max 4 kHz)
% Simulating voice using different combinations of low frequencies
voice_A = sin(2*pi*1500*t) + 0.5*cos(2*pi*3000*t); 
voice_B = cos(2*pi*1000*t) + 0.7*sin(2*pi*2500*t);

%% 3. Modulation (Shifting Frequencies to Carriers)
fc_A = 900e3;           % Carrier for Person A (900 kHz)
fc_B = 910e3;           % Carrier for Person B (910 kHz)

modulated_A = voice_A .* cos(2*pi*fc_A*t);
modulated_B = voice_B .* cos(2*pi*fc_B*t);

%% 4. Transmission Over the Air (FDM Signal)
tx_signal = modulated_A + modulated_B;

%% 5. Receiver - Bandpass Filter for Person A
% FIXED: Clean windowed FIR bandpass filter specification.
% Orders are appropriately scaled relative to the 5 MHz sampling rate.
bp_filter = designfilt('bandpassfir', ...
    'FilterOrder', 1000, ...
    'CutoffFrequency1', fc_A - 4000, ...
    'CutoffFrequency2', fc_A + 4000, ...
    'SampleRate', Fs);

% Extract Person A's modulated frequency signal using zero-phase filtering
rx_filtered_A = filtfilt(bp_filter, tx_signal);

%% 6. Demodulation (Shift back to Baseband)
% Multiply by the carrier wave again to shift frequency down to 0 Hz
demod_mixed = rx_filtered_A .* cos(2*pi*fc_A*t);

% FIXED: Robust low-pass FIR filter design with appropriate filter length
lp_filter = designfilt('lowpassfir', ...
    'FilterOrder', 500, ...
    'CutoffFrequency', 4000, ...
    'SampleRate', Fs);

% Recovered baseband voice of Person A (scaled by 2 due to mixing math)
% zero-phase filtering eliminates all time-delay distortions
recovered_voice_A = 2 * filtfilt(lp_filter, demod_mixed);

%% 7. Plotting the Results
figure('Name', 'FDM Spectrum and Demodulation Visualisation', 'NumberTitle', 'off');

% Plot Spectrum of Transmitted Signal
subplot(2,1,1);
[pxx, f] = pspectrum(tx_signal, Fs);
plot(f/1e3, 10*log10(pxx), 'LineWidth', 1.5);
grid on;
title('Transmitted Spectrum (FDM Multiplexed)');
xlabel('Frequency (kHz)');
ylabel('Power Spectrum (dB)');
xlim([880 930]); % Zoom in on the two carrier channels

% Plot Time-Domain Comparison
subplot(2,1,2);
plot(t*1e3, voice_A, 'b', 'LineWidth', 1.5); hold on;
plot(t*1e3, recovered_voice_A, 'r--', 'LineWidth', 1.5);
grid on;
title('Time Domain: Original vs. Recovered Voice A');
xlabel('Time (ms)');
ylabel('Amplitude');
legend('Original Voice A', 'Recovered Voice A');
