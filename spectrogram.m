clc;
clear;
close all;

%% ============================================================
%        SHORT-TIME FOURIER TRANSFORM (STFT) / SPECTROGRAM
% =============================================================

Fs = 1000;                 % Sampling frequency
T = 5;                     % Signal duration
t = 0:1/Fs:T-1/Fs;

%% Signal whose frequency changes with time
% 0-2 s   -> 50 Hz
% 2-4 s   -> 150 Hz
% 4-5 s   -> 300 Hz

x = zeros(size(t));

x(t < 2) = sin(2*pi*50*t(t < 2));
x(t >= 2 & t < 4) = sin(2*pi*150*t(t >= 2 & t < 4));
x(t >= 4) = sin(2*pi*300*t(t >= 4));

%% Plot original signal

figure;

plot(t,x);
xlabel('Time (s)');
ylabel('Amplitude');
title('Original Signal');
grid on;
xlim([0 5]);


%% ============================================================
%                  STFT PARAMETERS
% =============================================================

window_length = 500;      % Number of samples in window
hop = 100;                % Number of samples window moves
NFFT = 1024;

window = hann(window_length);

%% Number of windows

num_windows = floor((length(x)-window_length)/hop) + 1;

%% Storage for STFT

STFT = zeros(NFFT/2+1,num_windows);

time_axis = zeros(1,num_windows);

%% ============================================================
%                     STFT CALCULATION
% =============================================================

for k = 1:num_windows

    % Starting and ending sample
    start_index = (k-1)*hop + 1;
    end_index = start_index + window_length - 1;

    % Extract short-time segment
    x_segment = x(start_index:end_index);

    % Apply window
    x_windowed = x_segment .* window';

    % FFT
    X = fft(x_windowed,NFFT);

    % Keep positive frequencies
    X = X(1:NFFT/2+1);

    % Store magnitude
    STFT(:,k) = abs(X);

    % Time corresponding to center of window
    time_axis(k) = (start_index + end_index)/(2*Fs);

end

%% Frequency axis

f = (0:NFFT/2)*Fs/NFFT;


%% ============================================================
%                     SPECTROGRAM
% =============================================================

figure;

imagesc(time_axis,f,20*log10(STFT + eps));

axis xy;

xlabel('Time (s)');
ylabel('Frequency (Hz)');
title('STFT / Spectrogram');

colorbar;
colormap jet;

ylim([0 400]);