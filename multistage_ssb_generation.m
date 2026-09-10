% MATLAB Simulation: Two-Stage SSB Generation (Time & Frequency Domains)
clear; clc; close all;

%% 1. System Parameters
Fs = 500000;            % Sampling frequency (500 kHz)
t = 0:1/Fs:0.05;        % Time vector (50 ms)
N = length(t);          
f_axis = linspace(-Fs/2, Fs/2, N); % Frequency axis for FFT

%% 2. Baseband Message Signal
% Two distinct audio tones (1 kHz and 2 kHz)
fm1 = 1000; fm2 = 2000;
m_t = cos(2*pi*fm1*t) + 0.5*cos(2*pi*fm2*t);

%% 3. STAGE 1: Intermediate Frequency (IF) Generation
fc1 = 20000;            % IF Carrier = 20 kHz
c1_t = cos(2*pi*fc1*t);

% First Mixer
dsb_if = m_t .* c1_t;   

% IF Filter (Brick-wall to pass ONLY the USB > 20.5 kHz)
[b1, a1] = butter(6, [20500 25000]/(Fs/2), 'bandpass');
ssb_if = filtfilt(b1, a1, dsb_if);

%% 4. STAGE 2: Radio Frequency (RF) Up-Conversion
fc2 = 100000;           % RF Carrier = 100 kHz
c2_t = cos(2*pi*fc2*t);

% Second Mixer
dsb_rf = ssb_if .* c2_t; 

% RF Filter (Pass the upper cluster, reject the lower cluster)
[b2, a2] = butter(4, [110000 130000]/(Fs/2), 'bandpass');
ssb_rf_final = filtfilt(b2, a2, dsb_rf);

%% 5. Helper Functions & Plot Setup
get_fft = @(x) fftshift(abs(fft(x)))/N;
t_zoom = [0.01 0.015]; % Zoom window: view only 5ms so waves are visible

%% 6. Plotting the 5x2 Grid (Time vs Frequency)
figure('Name', 'SSB Generation: Time & Frequency', 'Position', [50, 50, 1400, 900]);

% --- ROW 1: Baseband ---
subplot(5,2,1);
plot(t, m_t, 'b', 'LineWidth', 1.5); xlim(t_zoom);
title('1. Time: Baseband Message'); xlabel('Time (s)'); ylabel('Amplitude');

subplot(5,2,2);
plot(f_axis/1000, get_fft(m_t), 'b', 'LineWidth', 1.5); xlim([0 150]);
title('1. Freq: Baseband (1 kHz & 2 kHz)'); xlabel('Frequency (kHz)'); ylabel('Magnitude');

% --- ROW 2: DSB at IF ---
subplot(5,2,3);
plot(t, dsb_if, 'r', 'LineWidth', 1.2); xlim(t_zoom);
title('2. Time: DSB-SC at IF (Phase reversals visible)'); xlabel('Time (s)'); ylabel('Amplitude');

subplot(5,2,4);
plot(f_axis/1000, get_fft(dsb_if), 'r', 'LineWidth', 1.5); xlim([0 150]);
title('2. Freq: DSB-SC IF (USB and LSB)'); xlabel('Frequency (kHz)'); ylabel('Magnitude');

% --- ROW 3: SSB at IF ---
subplot(5,2,5);
plot(t, ssb_if, 'g', 'LineWidth', 1.2); xlim(t_zoom);
title('3. Time: SSB at IF (Constant envelope lost)'); xlabel('Time (s)'); ylabel('Amplitude');

subplot(5,2,6);
plot(f_axis/1000, get_fft(ssb_if), 'g', 'LineWidth', 1.5); xlim([0 150]);
title('3. Freq: SSB IF (LSB removed by sharp filter)'); xlabel('Frequency (kHz)'); ylabel('Magnitude');

% --- ROW 4: DSB at RF ---
subplot(5,2,7);
plot(t, dsb_rf, 'm', 'LineWidth', 1.2); xlim(t_zoom);
title('4. Time: Mixed up to RF'); xlabel('Time (s)'); ylabel('Amplitude');

subplot(5,2,8);
plot(f_axis/1000, get_fft(dsb_rf), 'm', 'LineWidth', 1.5); xlim([0 150]);
title('4. Freq: RF Mix (80 kHz and 120 kHz clusters)'); xlabel('Frequency (kHz)'); ylabel('Magnitude');

% --- ROW 5: Final SSB at RF ---
subplot(5,2,9);
plot(t, ssb_rf_final, 'k', 'LineWidth', 1.2); xlim(t_zoom);
title('5. Time: Final Transmitted SSB Signal'); xlabel('Time (s)'); ylabel('Amplitude');

subplot(5,2,10);
plot(f_axis/1000, get_fft(ssb_rf_final), 'k', 'LineWidth', 1.5); xlim([0 150]);
title('5. Freq: Final SSB Transmitted (120 kHz cluster only)'); xlabel('Frequency (kHz)'); ylabel('Magnitude');

sgtitle('Two-Stage SSB Generation: Time vs Frequency Domain Evolution');