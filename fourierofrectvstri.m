clc;
clear;
close all;

%% PARAMETERS

fs = 10000;                 % Sampling frequency
t = -0.05:1/fs:0.05;       % Time axis
N = length(t);

T = 0.01;                  % Pulse width


%% 1. RECTANGULAR PULSE IN TIME DOMAIN
% Signal is 1 for |t| <= T/2 and 0 elsewhere

rect = double(abs(t) <= T/2);

figure;

plot(t, rect, 'LineWidth', 1.5);
grid on;

xlabel('Time (s)');
ylabel('Amplitude');
title('Rectangular Pulse - Time Domain');

ylim([-0.2 1.2]);


%% 2. RECTANGULAR PULSE -> FREQUENCY DOMAIN
% Fourier Transform of rectangular pulse

RECT_F = fftshift(fft(rect));

f = (-N/2:N/2-1)*(fs/N);

figure;

plot(f, abs(RECT_F)/N, 'LineWidth', 1.5);
grid on;

xlabel('Frequency (Hz)');
ylabel('Magnitude');
title('Rectangular Pulse - Frequency Domain');

xlim([-1500 1500]);


%% 3. TRIANGULAR PULSE IN TIME DOMAIN

tri = tripuls(t, T);

figure;

plot(t, tri, 'LineWidth', 1.5);
grid on;

xlabel('Time (s)');
ylabel('Amplitude');
title('Triangular Pulse - Time Domain');

ylim([-0.2 1.2]);


%% 4. TRIANGULAR PULSE -> FREQUENCY DOMAIN
% Fourier Transform of triangular pulse

TRI_F = fftshift(fft(tri));

figure;

plot(f, abs(TRI_F)/N, 'LineWidth', 1.5);
grid on;

xlabel('Frequency (Hz)');
ylabel('Magnitude');
title('Triangular Pulse - Frequency Domain');

xlim([-1500 1500]);


%% 5. RECTANGULAR VS TRIANGULAR PULSES IN TIME DOMAIN

figure;

plot(t, rect, 'LineWidth', 1.5);
hold on;

plot(t, tri, 'LineWidth', 1.5);

grid on;

xlabel('Time (s)');
ylabel('Amplitude');
title('Rectangular vs Triangular Pulse - Time Domain');

legend('Rectangular', 'Triangular');

ylim([-0.2 1.2]);


%% 6. RECTANGULAR VS TRIANGULAR SPECTRUM

figure;

plot(f, abs(RECT_F)/N, 'LineWidth', 1.5);
hold on;

plot(f, abs(TRI_F)/N, 'LineWidth', 1.5);

grid on;

xlabel('Frequency (Hz)');
ylabel('Magnitude');
title('Rectangular vs Triangular Pulse - Frequency Domain');

legend('Rectangular Pulse', 'Triangular Pulse');

xlim([-1500 1500]);


%% 7. SINC FUNCTION

x = -10:0.01:10;

figure;

plot(x, sinc(x), 'LineWidth', 1.5);

grid on;

xlabel('x');
ylabel('sinc(x)');
title('Sinc Function');

ylim([-0.3 1.1]);


%% 8. SINC^2 FUNCTION

figure;

plot(x, sinc(x).^2, 'LineWidth', 1.5);

grid on;

xlabel('x');
ylabel('sinc^2(x)');
title('Sinc^2 Function');

ylim([-0.1 1.1]);


%% 9. IDEAL BRICK-WALL LOW-PASS FILTER
% Rectangular shape in FREQUENCY domain

fc = 500;                   % Cutoff frequency

H = double(abs(f) <= fc);

figure;

plot(f, H, 'LineWidth', 1.5);

grid on;

xlabel('Frequency (Hz)');
ylabel('H(f)');
title('Ideal Brick-Wall Low-Pass Filter');

ylim([-0.2 1.2]);
xlim([-1500 1500]);


%% 10. IDEAL LPF -> TIME DOMAIN
% Inverse Fourier Transform gives sinc-like impulse response

h = ifft(ifftshift(H));

h = fftshift(real(h));

figure;

plot(t, h, 'LineWidth', 1.5);

grid on;

xlabel('Time (s)');
ylabel('h(t)');
title('Ideal Low-Pass Filter - Time Domain Impulse Response');

xlim([-0.01 0.01]);


%% 11. TRIANGULAR FREQUENCY RESPONSE
% Triangle directly in the FREQUENCY domain

B = 500;

H_tri = max(1 - abs(f)/B, 0);

figure;

plot(f, H_tri, 'LineWidth', 1.5);

grid on;

xlabel('Frequency (Hz)');
ylabel('Magnitude');
title('Triangular Frequency Response');

xlim([-1000 1000]);
ylim([-0.1 1.1]);


%% 12. TRIANGULAR FREQUENCY RESPONSE -> TIME DOMAIN
% Inverse Fourier Transform

h_tri = ifft(ifftshift(H_tri));

h_tri = fftshift(real(h_tri));

figure;

plot(t, h_tri, 'LineWidth', 1.5);

grid on;

xlabel('Time (s)');
ylabel('Amplitude');
title('Inverse Fourier Transform of Triangular Frequency Response');

xlim([-0.01 0.01]);

% Parameters
fs = 1000;                        % Sampling frequency
f = -10:0.01:10;                  % Continuous frequency axis
tau = 0.5;                        % Pulse width

% Raw analytical Fourier Transform (without absolute value)
X_raw = tau * sinc(f * tau);      

% Plotting
figure;
plot(f, X_raw, 'b', 'LineWidth', 2);
hold on;
plot(f, zeros(size(f)), 'k--', 'LineWidth', 1); % Zero baseline reference
title('Raw Spectrum of a Rectangular Pulse (Without abs)');
xlabel('Frequency (Hz)'); ylabel('Raw Value (Amplitude)');
grid on;
