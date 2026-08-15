% % clc;
% % clear;
% % close all;
% % 
% % %% Frequencies
% % f1 = 10;       % Original signal
% % f2 = 5;        % Alias frequency
% % Fs = 15;       % Sampling frequency
% % 
% % %% Dense time axis
% % t_cont = 0:0.001:1;
% % 
% % %% Actual sampling instants
% % t_sample = 0:1/Fs:1;
% % 
% % %% Continuous signals
% % x1_cont = cos(2*pi*f1*t_cont);
% % x2_cont = cos(2*pi*f2*t_cont);
% % 
% % %% Samples
% % x1_sample = cos(2*pi*f1*t_sample);
% % x2_sample = cos(2*pi*f2*t_sample);
% % 
% % %% Plot
% % figure;
% % 
% % plot(t_cont, x1_cont, 'LineWidth', 1.5);
% % hold on;
% % 
% % plot(t_cont, x2_cont, '--', 'LineWidth', 1.5);
% % 
% % stem(t_sample, x1_sample, 'filled');
% % 
% % grid on;
% % 
% % xlabel('Time (s)');
% % ylabel('Amplitude');
% % 
% % title('Aliasing: 10 Hz sampled at 15 Hz');
% % 
% % legend('10 Hz continuous', ...
% %     '5 Hz continuous', ...
% %     'Samples');
% % 
% % xlim([0 0.6]);
% 
% 
% clc;
% clear;
% close all;
% 
% %% Parameters
% f0 = 10;
% Fs = 15;
% 
% N = 1024;
% 
% %% Generate sampled signal
% n = 0:N-1;
% 
% x = cos(2*pi*f0/Fs*n);
% 
% %% FFT
% X = fftshift(fft(x));
% 
% %% Frequency axis
% f = (-N/2:N/2-1)*(Fs/N);
% 
% %% Plot
% figure;
% 
% plot(f, abs(X)/N, 'LineWidth', 1.5);
% 
% grid on;
% 
% xlabel('Frequency (Hz)');
% ylabel('|X(f)|');
% 
% title('Aliasing: 10 Hz sampled at 15 Hz');
% 
% xlim([-Fs/2 Fs/2]);

clc;
clear;
close all;

Fs = 1000;
N = 100;
f0 = 33;

n = 0:N-1;

x = cos(2*pi*f0/Fs*n);

X = fftshift(fft(x));

f = (-N/2:N/2-1)*(Fs/N);

figure;

plot(f, abs(X)/N, 'LineWidth', 1.5);

grid on;

xlabel('Frequency (Hz)');
ylabel('Magnitude');

title('30 Hz: Frequency Exactly on an FFT Bin');

xlim([-100 100]);