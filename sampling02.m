clc;
clear;
close all;

f1 = 10;
f2 = 5;
Fs = 15;

% Dense time vector: used only to visualize the continuous signals
t_cont = 0:0.001:1;

% Actual sampling instants
t_sample = 0:1/Fs:1;

% Continuous signals
x1_cont = cos(2*pi*f1*t_cont);
x2_cont = cos(2*pi*f2*t_cont);

% Samples
x1_sample = cos(2*pi*f1*t_sample);
x2_sample = cos(2*pi*f2*t_sample);

figure;

plot(t_cont, x1_cont, 'LineWidth', 1.5);
hold on;

plot(t_cont, x2_cont, '--', 'LineWidth', 1.5);

stem(t_sample, x1_sample, 'filled');

grid on;

xlabel('Time (s)');
ylabel('Amplitude');
title('Aliasing: 10 Hz sampled at 15 Hz');
legend('10 Hz continuous', ...
       '5 Hz continuous', ...
       'Actual samples');

xlim([0 0.6]);