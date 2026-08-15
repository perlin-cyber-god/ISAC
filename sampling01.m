clc;
clear;
close all;

% Signal parameters
A  = 1;
f0 = 10;        % signal frequency in Hz
Fs = 1500;      % sampling frequency in Hz

% Simulation duration
Tsim = 0.5;     % seconds

% Time vector
t = 0:1/Fs:Tsim;

% Generate sampled signal
x = A*cos(2*pi*f0*t);

% Plot
figure;
plot(t, x);
grid on;

xlabel('Time (s)');
ylabel('Amplitude');
title('Sampled 10 Hz Sinusoid');

x_complex = A*exp(1j*2*pi*f0*t);

figure;
plot(t, real(x_complex));
hold on;
plot(t, imag(x_complex));
grid on;

xlabel('Time (s)');
ylabel('Amplitude');
title('Complex Baseband Signal');

legend('I = Real Part', 'Q = Imaginary Part');