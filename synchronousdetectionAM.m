% MATLAB Simulation: Overmodulation and Synchronous Detection (Extended Duration)
clear; clc; close all;

% --- 1. System Parameters ---
fs = 100000;             % Sampling frequency (100 kHz)
t = 0:1/fs:0.12;         % INCREASED DURATION: 120 milliseconds (6 full cycles)
fc = 2000;               % Carrier frequency (2 kHz)
fm = 50;                 % Audio message frequency (50 Hz)

% --- 2. Generate the Signals ---
Ac = 1;                  % Carrier Pedestal (1 Volt)
Am = 1.5;                % Message Amplitude (1.5 Volts) -> OVERMODULATION

% Original Audio Signal (Dips to -1.5V, overpowering the 1V pedestal)
m_t = Am * cos(2*pi*fm*t); 

% Local Carrier Wave
c_t = cos(2*pi*fc*t);    

% Overmodulated DSB-C Signal Generation
s_t = (Ac + m_t) .* c_t; 

% --- 3. METHOD A: The "Dumb" Envelope Detector ---
rectified_signal = max(0, s_t);

% Low-Pass Filter to smooth the sawtooth ripple
[b, a] = butter(4, (fm*3)/(fs/2)); 
env_raw = filtfilt(b, a, rectified_signal);

% Center the audio around 0 Volts
env_recovered = env_raw - mean(env_raw); 


% --- 4. METHOD B: The "Smart" Synchronous Detector ---
v_t = s_t .* c_t; 

% Low-Pass Filter (Strip away the 2*fc high-frequency garbage)
sync_raw = filtfilt(b, a, v_t);

% Center around 0V and fix the 1/2 magnitude loss
sync_recovered = sync_raw - mean(sync_raw);
sync_recovered = sync_recovered * 2; 


% --- 5. PLOTTING THE STEP-BY-STEP RESULTS ---
figure('Name', 'Overmodulation: Extended Duration View', 'Position', [100, 100, 900, 800]);

% Plot 1: Original Message
subplot(4,1,1);
plot(t, m_t, 'b', 'LineWidth', 1.5); hold on;
yline(0, 'k--'); 
title('1. Original Audio Signal m(t) (6 Cycles)');
xlabel('Time (s)'); ylabel('Voltage');
ylim([-2 2]);

% Plot 2: Overmodulated AM Signal
subplot(4,1,2);
plot(t, s_t, 'Color', [0.6 0.6 0.6]); hold on;
plot(t, Ac + m_t, 'r--', 'LineWidth', 1.2); 
yline(0, 'k--');
title('2. Overmodulated DSB-C Signal (Notice the phase reversals)');
xlabel('Time (s)'); ylabel('Voltage');

% Plot 3: Envelope Detector Output (Distortion)
subplot(4,1,3);
plot(t, env_recovered, 'r', 'LineWidth', 1.5); hold on;
yline(0, 'k--');
title('3. Envelope Detector Output (FAILED: Consistent folding distortion)');
xlabel('Time (s)'); ylabel('Voltage');

% Plot 4: Synchronous Detector Output (Perfect)
subplot(4,1,4);
plot(t, sync_recovered, 'g', 'LineWidth', 2); hold on;
plot(t, m_t, 'k--', 'LineWidth', 1.5); 
yline(0, 'k--');
title('4. Synchronous Detector Output (SUCCESS: Perfect recovery matches original)');
xlabel('Time (s)'); ylabel('Voltage');

sgtitle('Demodulating an Overmodulated Signal (Extended Time)');