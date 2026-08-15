clc;
clear;
close all;

%% Parameters
Fs = 1000;
f0 = 33;
N = 100;

%% Sample index
n = 0:N-1;

%% Signal
x = cos(2*pi*f0/Fs*n);

%% FFT
X = fftshift(fft(x, 4096));

%% Frequency axis
f = (-4096/2:4096/2-1)*(Fs/4096);

%% Plot
figure;

plot(f, abs(X)/max(abs(X)), 'LineWidth', 1.5);

grid on;

xlabel('Frequency (Hz)');
ylabel('Normalized magnitude');

title('Rectangular Window — 33 Hz Signal');

xlim([-100 100]);
ylim([0 1.1]);

w_hann = hann(N)';

figure;
plot(0:N-1, w_hann, 'LineWidth', 1.5);
grid on;

xlabel('Sample n');
ylabel('Amplitude');
title('Hann Window');
x_hann = x .* w_hann;

X_hann = fftshift(fft(x_hann, 4096));

figure;

plot(f, abs(X)/max(abs(X)), 'LineWidth', 1.2);
hold on;

plot(f, abs(X_hann)/max(abs(X_hann)), 'LineWidth', 1.2);

grid on;

xlabel('Frequency (Hz)');
ylabel('Normalized magnitude');

title('Rectangular vs Hann Window');

legend('Rectangular','Hann');

xlim([-100 100]);
ylim([0 1.1]);