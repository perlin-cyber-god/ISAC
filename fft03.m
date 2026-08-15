clc;
clear;
close all;

%% Parameters
f0 = 10;
Fs = 100;
N = 16;

%% Generate N samples
n = 0:N-1;

x = cos(2*pi*f0/Fs*n);

%% Manually calculate DFT
X = zeros(1,N);

for k = 0:N-1

    for n_idx = 0:N-1

        X(k+1) = X(k+1) + ...
            x(n_idx+1) * exp(-1j*2*pi*k*n_idx/N);

    end

end

%% Compare with MATLAB FFT
X_fft = fft(x);

disp("Manual DFT:");
disp(X);

disp("MATLAB FFT:");
disp(X_fft);

disp("Maximum difference:");
disp(max(abs(X-X_fft)));