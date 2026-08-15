clc;
clear;
close all;

%% Parameters
Fs = 1000;
N = 1000;

f1 = 100;       % Strong signal
f2 = 105;       % Weak signal

A1 = 1;
A2 = 0.05;

%% Time samples
n = 0:N-1;

%% Generate two signals
x1 = A1*cos(2*pi*f1/Fs*n);
x2 = A2*cos(2*pi*f2/Fs*n);

%% Combined received signal
x = x1 + x2;

%% FFT parameters
Nfft = 8192;

%% Windows
w_rect = ones(1,N);
w_hann = hann(N)';
w_hamming = hamming(N)';
w_blackman = blackman(N)';

%% Apply windows
x_rect = x .* w_rect;
x_hann = x .* w_hann;
x_hamming = x .* w_hamming;
x_blackman = x .* w_blackman;

%% FFT
X_rect = fftshift(fft(x_rect,Nfft));
X_hann = fftshift(fft(x_hann,Nfft));
X_hamming = fftshift(fft(x_hamming,Nfft));
X_blackman = fftshift(fft(x_blackman,Nfft));

%% Frequency axis
f = (-Nfft/2:Nfft/2-1)*Fs/Nfft;

%% Normalize each spectrum
X_rect = abs(X_rect);
X_hann = abs(X_hann);
X_hamming = abs(X_hamming);
X_blackman = abs(X_blackman);

X_rect = X_rect/max(X_rect);
X_hann = X_hann/max(X_hann);
X_hamming = X_hamming/max(X_hamming);
X_blackman = X_blackman/max(X_blackman);

%% Plot
figure;

plot(f,X_rect,'LineWidth',1.2);
hold on;
plot(f,X_hann,'LineWidth',1.2);
plot(f,X_hamming,'LineWidth',1.2);
plot(f,X_blackman,'LineWidth',1.2);

grid on;

xlabel('Frequency (Hz)');
ylabel('Normalized Magnitude');

title('Strong 100 Hz Signal + Weak 105 Hz Signal');

legend('Rectangular','Hann','Hamming','Blackman');

xlim([70 130]);
ylim([0 1.1]);