clc;
clear;
close all;

%% ============================================================
% WINDOW COMPARISON
%
% Windows:
%   1. Uniform / Rectangular
%   2. Hann
%   3. Hamming
%   4. Flat Top
%   5. Kaiser-Bessel
%   6. Exponential
%   7. Force / Impact-style
%
% Experiments:
%   A. Window shapes in time domain
%   B. Frequency responses
%   C. Single-tone amplitude accuracy
%   D. Closely spaced tones
%   E. Broadband noise
%   F. ENBW comparison
%
% ============================================================


%% ============================================================
% BASIC PARAMETERS
% ============================================================

Fs = 10000;             % Sampling frequency
N  = 1024;              % Number of samples

n = 0:N-1;

t = n/Fs;

%% ============================================================
% CREATE WINDOWS
% ============================================================

% 1. Uniform / Rectangular
w_uniform = ones(N,1);

% 2. Hann
w_hann = hann(N);

% 3. Hamming
w_hamming = hamming(N);

% 4. Flat Top
w_flattop = flattopwin(N);

% 5. Kaiser-Bessel
beta = 8;
w_kaiser = kaiser(N,beta);

% 6. Exponential window
%
% Starts at 1 and gradually decays.
% Used conceptually for response signals.

tau = 0.25;

w_exponential = exp(-n'/(tau*N));

% Normalize
w_exponential = w_exponential/max(w_exponential);

% 7. Force / Impact-style window
%
% A short force pulse followed by zero.
% This is a conceptual representation of an
% impact/hammer excitation rather than a standard
% spectral window like Hann or Hamming.

force_length = round(0.15*N);

w_force = zeros(N,1);

w_force(1:force_length) = ...
    sin(linspace(0,pi/2,force_length))';


%% ============================================================
% STORE WINDOWS
% ============================================================

windows = {
    w_uniform
    w_hann
    w_hamming
    w_flattop
    w_kaiser
    w_exponential
    w_force
};

window_names = {
    'Uniform / Rectangular'
    'Hann'
    'Hamming'
    'Flat Top'
    'Kaiser-Bessel'
    'Exponential'
    'Force / Impact'
};


%% ============================================================
% A. TIME-DOMAIN WINDOW SHAPES
% ============================================================

figure;

for k = 1:length(windows)

    subplot(4,2,k);

    plot(n,windows{k},'LineWidth',1.3);

    xlabel('Sample index');
    ylabel('Amplitude');

    title(window_names{k});

    grid on;

end

sgtitle('Time-Domain Window Shapes');


%% ============================================================
% B. FREQUENCY RESPONSE OF EACH WINDOW
% ============================================================

Nfft = 16384;

figure;

for k = 1:length(windows)

    w = windows{k};

    W = fftshift(fft(w,Nfft));

    W_mag = abs(W);

    W_dB = 20*log10(W_mag/max(W_mag));

    f = (-Nfft/2:Nfft/2-1)*(Fs/Nfft);

    subplot(4,2,k);

    plot(f,W_dB,'LineWidth',1.2);

    xlabel('Frequency (Hz)');
    ylabel('Magnitude (dB)');

    title(window_names{k});

    grid on;

    xlim([-500 500]);
    ylim([-100 5]);

end

sgtitle('Frequency Response of Windows');


%% ============================================================
% C. COMPARE ALL WINDOWS ON ONE GRAPH
% ============================================================

figure;

colors = lines(length(windows));

hold on;

for k = 1:length(windows)

    w = windows{k};

    W = fftshift(fft(w,Nfft));

    W_dB = 20*log10(abs(W)/max(abs(W)));

    f = (-Nfft/2:Nfft/2-1)*(Fs/Nfft);

    plot(f,W_dB, ...
        'LineWidth',1.3, ...
        'DisplayName',window_names{k});

end

xlabel('Frequency (Hz)');
ylabel('Normalized magnitude (dB)');

title('Frequency-Response Comparison');

legend('Location','southwest');

grid on;

xlim([-500 500]);
ylim([-100 5]);


%% ============================================================
% D. SINGLE-TONE TEST
%
% Goal:
% Compare how accurately each window measures
% the amplitude of a sinusoid.
% ============================================================

f0 = 1234;       % Deliberately NOT bin-centered

x = cos(2*pi*f0*t);

figure;

for k = 1:length(windows)

    w = windows{k};

    xw = x .* w;

    X = fftshift(fft(xw,Nfft));

    X_dB = 20*log10(abs(X)/max(abs(X)));

    f = (-Nfft/2:Nfft/2-1)*(Fs/Nfft);

    subplot(4,2,k);

    plot(f,X_dB,'LineWidth',1.2);

    xlabel('Frequency (Hz)');
    ylabel('Magnitude (dB)');

    title(window_names{k});

    grid on;

    xlim([800 1700]);
    ylim([-80 5]);

end

sgtitle('Single Non-Bin-Centered Tone');


%% ============================================================
% E. TWO CLOSELY SPACED TONES
%
% Goal:
% See which windows can separate nearby frequencies.
% ============================================================

f1 = 1200;
f2 = 1280;

x_two = ...
    cos(2*pi*f1*t) + ...
    0.8*cos(2*pi*f2*t);

figure;

for k = 1:length(windows)

    w = windows{k};

    xw = x_two .* w;

    X = fftshift(fft(xw,Nfft));

    X_dB = 20*log10(abs(X)/max(abs(X)));

    f = (-Nfft/2:Nfft/2-1)*(Fs/Nfft);

    subplot(4,2,k);

    plot(f,X_dB,'LineWidth',1.2);

    xlabel('Frequency (Hz)');
    ylabel('Magnitude (dB)');

    title(window_names{k});

    grid on;

    xlim([1000 1500]);
    ylim([-60 5]);

end

sgtitle('Two Closely Spaced Tones');


%% ============================================================
% F. BROADBAND WHITE NOISE
%
% Goal:
% Observe how windows affect the noise spectrum.
% ============================================================

rng(1);

noise = randn(N,1);

figure;

for k = 1:length(windows)

    w = windows{k};

    nw = noise .* w;

    X = fftshift(fft(nw,Nfft));

    P = abs(X).^2;

    P_dB = 10*log10(P/max(P));

    f = (-Nfft/2:Nfft/2-1)*(Fs/Nfft);

    subplot(4,2,k);

    plot(f,P_dB,'LineWidth',1);

    xlabel('Frequency (Hz)');
    ylabel('Power (dB)');

    title(window_names{k});

    grid on;

    xlim([-3000 3000]);

    ylim([-50 5]);

end

sgtitle('Windowed White Noise');


%% ============================================================
% G. ENBW CALCULATION
%
% ENBW = Fs * sum(w^2) / (sum(w))^2
%
% ENBW tells us the effective noise bandwidth
% introduced by the window.
% ============================================================

fprintf('\n');
fprintf('============================================================\n');
fprintf('                    WINDOW INFORMATION\n');
fprintf('============================================================\n');

fprintf('%-25s %12s %12s\n', ...
    'Window','ENBW (Hz)','ENBW (bins)');

fprintf('------------------------------------------------------------\n');

for k = 1:length(windows)

    w = windows{k};

    ENBW = Fs * sum(w.^2)/(sum(w)^2);

    ENBW_bins = ENBW/(Fs/N);

    fprintf('%-25s %12.2f %12.3f\n', ...
        window_names{k}, ...
        ENBW, ...
        ENBW_bins);

end


%% ============================================================
% H. COHERENT GAIN
%
% Coherent Gain = sum(w)/N
%
% Important for accurate amplitude measurements.
% ============================================================

fprintf('\n');
fprintf('============================================================\n');
fprintf('                    COHERENT GAIN\n');
fprintf('============================================================\n');

fprintf('%-25s %15s\n', ...
    'Window','Coherent Gain');

fprintf('------------------------------------------------------------\n');

for k = 1:length(windows)

    w = windows{k};

    CG = sum(w)/N;

    fprintf('%-25s %15.5f\n', ...
        window_names{k},CG);

end


%% ============================================================
% I. SUMMARY
% ============================================================

fprintf('\n');
fprintf('============================================================\n');
fprintf('                     INTERPRETATION\n');
fprintf('============================================================\n');

fprintf('\n');
fprintf('UNIFORM / RECTANGULAR:\n');
fprintf('  Narrow main lobe.\n');
fprintf('  Poor sidelobe suppression.\n');
fprintf('  Useful when closely spaced tones must be resolved.\n');

fprintf('\n');
fprintf('HANN:\n');
fprintf('  Good general-purpose window.\n');
fprintf('  Good sidelobe suppression.\n');
fprintf('  Common choice for general spectral analysis.\n');

fprintf('\n');
fprintf('HAMMING:\n');
fprintf('  Lower first sidelobe than rectangular.\n');
fprintf('  Good for many two-tone measurements.\n');

fprintf('\n');
fprintf('FLAT TOP:\n');
fprintf('  Very accurate amplitude measurement.\n');
fprintf('  Very wide main lobe.\n');
fprintf('  Poor choice when closely spaced frequencies must be resolved.\n');

fprintf('\n');
fprintf('KAISER-BESSEL:\n');
fprintf('  Adjustable tradeoff using beta.\n');
fprintf('  Larger beta -> lower sidelobes but wider main lobe.\n');

fprintf('\n');
fprintf('EXPONENTIAL:\n');
fprintf('  Useful for response signals in transient/impact measurements.\n');

fprintf('\n');
fprintf('FORCE / IMPACT:\n');
fprintf('  Used conceptually for hammer/impact excitation measurements.\n');

fprintf('\n');
fprintf('============================================================\n');