% MATLAB Simulation: SSB Generation (Phase-Shift Method)
clear; clc; close all;

%% 1. System Parameters
Fs = 200000;            % Sampling frequency (200 kHz)
t = 0:1/Fs:0.02;        % Time vector (20 ms)
N = length(t);          
f_axis = linspace(-Fs/2, Fs/2, N); % Frequency axis for FFT
t_zoom = [0.005 0.01];  % Zoom window for Time Domain (5 ms)

%% 2. Baseband Signal & Its Hilbert Transform
% The original message m(t)
fm1 = 1000; fm2 = 2000;
m_t = cos(2*pi*fm1*t) + 0.5*cos(2*pi*fm2*t);

% The 90-degree Phase Shift Network (Hilbert Transform)
% MATLAB's hilbert() returns the analytic signal (real + imaginary). 
% The imaginary part is the exact 90-degree shifted version: m_hat(t).
m_hat_t = imag(hilbert(m_t));

%% 3. Carrier Generation (In-Phase and Quadrature)
fc = 20000;             % Carrier frequency (20 kHz)
c_in_phase = cos(2*pi*fc*t);       % Path 1 Carrier
c_quad     = sin(2*pi*fc*t);       % Path 2 Carrier (90 deg shifted)

%% 4. The Balanced Modulators (Multipliers)
% Path 1: Standard DSB-SC
path1_out = m_t .* c_in_phase;

% Path 2: Phase-Shifted DSB-SC
path2_out = m_hat_t .* c_quad;

%% 5. The Adder/Subtractor (Sideband Cancellation)
% Subtracting Path 2 from Path 1 isolates the Upper Sideband (USB)
ssb_usb = path1_out - path2_out;

%% 6. Helper Function for FFT
get_fft = @(x) fftshift(abs(fft(x)))/N;

%% 7. Plotting the 4x2 Grid
figure('Name', 'SSB via Phase-Shift Method', 'Position', [100, 50, 1200, 800]);

% --- ROW 1: Baseband Message ---
subplot(4,2,1);
plot(t, m_t, 'b', 'LineWidth', 1.5); xlim(t_zoom);
title('1. Time: Baseband Message m(t)'); xlabel('Time (s)'); ylabel('Amp');

subplot(4,2,2);
plot(f_axis/1000, get_fft(m_t), 'b', 'LineWidth', 1.5); xlim([0 50]);
title('1. Freq: Baseband Spectrum'); xlabel('Frequency (kHz)'); ylabel('Mag');

% --- ROW 2: Path 1 Output ---
subplot(4,2,3);
plot(t, path1_out, 'r', 'LineWidth', 1.2); xlim(t_zoom);
title('2. Time: Path 1 [m(t) * cos(\omega_c t)]'); xlabel('Time (s)'); ylabel('Amp');

subplot(4,2,4);
plot(f_axis/1000, get_fft(path1_out), 'r', 'LineWidth', 1.5); xlim([0 50]);
title('2. Freq: Path 1 (Generates both LSB and USB)'); xlabel('Frequency (kHz)'); ylabel('Mag');

% --- ROW 3: Path 2 Output ---
subplot(4,2,5);
plot(t, path2_out, 'm', 'LineWidth', 1.2); xlim(t_zoom);
title('3. Time: Path 2 [m\_hat(t) * sin(\omega_c t)]'); xlabel('Time (s)'); ylabel('Amp');

subplot(4,2,6);
plot(f_axis/1000, get_fft(path2_out), 'm', 'LineWidth', 1.5); xlim([0 50]);
title('3. Freq: Path 2 (Magnitudes match, but USB phase is flipped!)'); xlabel('Frequency (kHz)'); ylabel('Mag');

% --- ROW 4: Final SSB Output (Subtraction) ---
subplot(4,2,7);
plot(t, ssb_usb, 'k', 'LineWidth', 1.5); xlim(t_zoom);
title('4. Time: Final SSB Signal (Path 1 - Path 2)'); xlabel('Time (s)'); ylabel('Amp');

subplot(4,2,8);
plot(f_axis/1000, get_fft(ssb_usb), 'k', 'LineWidth', 2); xlim([0 50]);
title('4. Freq: LSB Destroyed, USB Preserved'); xlabel('Frequency (kHz)'); ylabel('Mag');

sgtitle('Single Sideband Generation: The Phase-Shift (Hilbert) Method');