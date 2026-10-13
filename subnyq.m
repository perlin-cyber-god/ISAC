%% Sub-Nyquist Justification: Perfect Packing vs. Destructive Collision
clear; clc; close all;

%% 1. Signal Parameters
Fc = 1000e6;        % 1 GHz Carrier Frequency
B  = 10e6;          % 10 MHz Bandwidth
T_duration = 50e-6; % Observation time window for high resolution

% High-Resolution "Analog" Setup
Fs_sim = 4400e6; 
t_analog = 0:(1/Fs_sim):T_duration;

% We assign distinct heights (amplitudes) to each frequency component:
% Tone 1 (996 MHz)  -> Amplitude = 0.2 (Smallest)
% Tone 2 (1000 MHz) -> Amplitude = 0.5 (Medium)
% Tone 3 (1004 MHz) -> Amplitude = 1.0 (Largest)
x_analog = 0.2*cos(2*pi*996e6*t_analog) + ...
           0.5*cos(2*pi*1000e6*t_analog) + ...
           1.0*cos(2*pi*1004e6*t_analog);

%% 2. Case 1: Valid Sub-Nyquist Sampling (Fs = 20.1 MHz)
Fs_valid = 20.1e6; 
t_valid = 0:(1/Fs_valid):T_duration;
x_valid = 0.2*cos(2*pi*996e6*t_valid) + ...
          0.5*cos(2*pi*1000e6*t_valid) + ...
          1.0*cos(2*pi*1004e6*t_valid);

% Compute FFT for Valid Case
N_v = length(x_valid);
f_v = (-N_v/2:N_v/2-1)*(Fs_valid/N_v);
X_v = fftshift(fft(x_valid));

%% 3. Case 2: Invalid Sub-Nyquist Sampling (Fs = 25.0 MHz)
Fs_invalid = 25.0e6; 
t_invalid = 0:(1/Fs_invalid):T_duration;
x_invalid = 0.2*cos(2*pi*996e6*t_invalid) + ...
            0.5*cos(2*pi*1000e6*t_invalid) + ...
            1.0*cos(2*pi*1004e6*t_invalid);

% Compute FFT for Invalid Case
N_inv = length(x_invalid);
f_inv = (-N_inv/2:N_inv/2-1)*(Fs_invalid/N_inv);
X_inv = fftshift(fft(x_invalid));

%% 4. Plotting and Visual Justification
figure('Color', [1 1 1]);

% Top Subplot: Success (Valid Fs)
subplot(2,1,1);
plot(f_v/1e6, abs(X_v)/N_v, 'LineWidth', 2, 'Color', [0 0.5 0]);
title('SUCCESS: Valid Sub-Nyquist (Fs = 20.1 MHz) - Perfect Separation');
xlabel('Baseband Frequency (MHz)');
ylabel('Magnitude');
xlim([-Fs_valid/2e6 Fs_valid/2e6]);
grid on;

% Bottom Subplot: Failure (Invalid Fs)
subplot(2,1,2);
plot(f_inv/1e6, abs(X_inv)/N_inv, 'LineWidth', 2, 'Color', [0.8 0 0]);
title('CORRUPTION: Invalid Sub-Nyquist (Fs = 25.0 MHz) - Collision / Aliasing');
xlabel('Baseband Frequency (MHz)');
ylabel('Magnitude');
xlim([-Fs_invalid/2e6 Fs_invalid/2e6]);
grid on;

sgtitle('Why Sub-Nyquist depends on strict Mathematical Spacing');
