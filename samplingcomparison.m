clc;
clear;
close all;

%% ============================================================
%  FFT BINS + SPECTRAL LEAKAGE + WINDOWING
%
%  Concepts demonstrated:
%  1. Sampling
%  2. FFT bin spacing
%  3. Bin-centered frequency
%  4. Non-bin-centered frequency
%  5. Spectral leakage
%  6. Observation time
%  7. Effect of increasing N
%  8. Hann window
%
% =============================================================

%% ============================================================
% PART 1: BASIC PARAMETERS
% =============================================================

Fs = 8000;              % Sampling frequency = 8 kHz
N  = 64;                % Number of samples

Ts = 1/Fs;              % Sampling period
T  = N/Fs;              % Observation time
df = Fs/N;              % FFT bin spacing

fprintf('\n============================================\n');
fprintf('           FFT BIN INFORMATION\n');
fprintf('============================================\n');

fprintf('Sampling frequency Fs : %.2f Hz\n', Fs);
fprintf('Number of samples N   : %d\n', N);
fprintf('Sampling period Ts    : %.6f s\n', Ts);
fprintf('Observation time T    : %.6f s\n', T);
fprintf('FFT bin spacing df    : %.2f Hz\n', df);
fprintf('1/T                   : %.2f Hz\n', 1/T);

%% ============================================================
% PART 2: SHOW FFT BINS
% =============================================================

k = 0:N-1;

f_bins = k*Fs/N;

fprintf('\n============================================\n');
fprintf('              FFT BINS\n');
fprintf('============================================\n');

fprintf('Bin number\tFrequency\n');
fprintf('-------------------------\n');

for i = 1:N
    fprintf('%d\t\t%.2f Hz\n', k(i), f_bins(i));
end

%% ============================================================
% PART 3: GENERATE TWO SINUSOIDS
%
% Tone 1:
%   1250 Hz -> exactly on FFT bin
%
% Tone 2:
%   1300 Hz -> between FFT bins
% =============================================================

n = 0:N-1;

f_bin_centered = 1250;
f_non_bin       = 1300;

x1 = cos(2*pi*f_bin_centered*n/Fs);

x2 = cos(2*pi*f_non_bin*n/Fs);

%% ============================================================
% PART 4: HOW MANY CYCLES ARE OBSERVED?
% =============================================================

cycles1 = f_bin_centered*T;
cycles2 = f_non_bin*T;

fprintf('\n============================================\n');
fprintf('          OBSERVED NUMBER OF CYCLES\n');
fprintf('============================================\n');

fprintf('1250 Hz tone: %.2f cycles\n', cycles1);
fprintf('1300 Hz tone: %.2f cycles\n', cycles2);

%% ============================================================
% PART 5: TIME-DOMAIN SIGNALS
% =============================================================

figure;

subplot(2,1,1);

plot(n, x1, 'o-', 'LineWidth', 1.2);

xlabel('Sample index n');
ylabel('Amplitude');

title('1250 Hz Tone - Bin Centered');

grid on;

subplot(2,1,2);

plot(n, x2, 'o-', 'LineWidth', 1.2);

xlabel('Sample index n');
ylabel('Amplitude');

title('1300 Hz Tone - Non-Bin Centered');

grid on;

%% ============================================================
% PART 6: FFT OF BOTH SIGNALS
% =============================================================

X1 = fftshift(fft(x1));

X2 = fftshift(fft(x2));

f = (-N/2:N/2-1)*Fs/N;

%% ============================================================
% PART 7: PLOT FFT
% =============================================================

figure;

subplot(2,1,1);

stem(f, abs(X1), 'filled');

xlabel('Frequency (Hz)');
ylabel('|X[k]|');

title('FFT of 1250 Hz Tone - Bin Centered');

grid on;

xlim([500 2000]);

subplot(2,1,2);

stem(f, abs(X2), 'filled');

xlabel('Frequency (Hz)');
ylabel('|X[k]|');

title('FFT of 1300 Hz Tone - Spectral Leakage');

grid on;

xlim([500 2000]);

%% ============================================================
% PART 8: COMPARE BOTH SPECTRA
% =============================================================

figure;

plot(f, abs(X1), 'LineWidth', 1.5);
hold on;

plot(f, abs(X2), 'LineWidth', 1.5);

xlabel('Frequency (Hz)');
ylabel('|X[k]|');

title('Bin-Centered vs Non-Bin-Centered Tone');

legend('1250 Hz - Bin Centered', ...
       '1300 Hz - Leakage');

grid on;

xlim([500 2000]);

%% ============================================================
% PART 9: EFFECT OF INCREASING N
%
% Same 1300 Hz signal
% N = 64, 128, 256
% =============================================================

N_values = [64 128 256];

figure;

for i = 1:length(N_values)

    N_temp = N_values(i);

    n_temp = 0:N_temp-1;

    x_temp = cos(2*pi*f_non_bin*n_temp/Fs);

    X_temp = fftshift(fft(x_temp));

    df_temp = Fs/N_temp;

    f_temp = (-N_temp/2:N_temp/2-1)*df_temp;

    subplot(3,1,i);

    plot(f_temp, abs(X_temp), 'LineWidth', 1.3);

    grid on;

    xlim([800 1800]);

    xlabel('Frequency (Hz)');
    ylabel('|X[k]|');

    title(sprintf('1300 Hz Tone: N = %d, \\Delt f = %.2f Hz', ...
        N_temp, df_temp));

end

%% ============================================================
% PART 10: APPLY HANN WINDOW
% =============================================================

N = 64;

n = 0:N-1;

x = cos(2*pi*f_non_bin*n/Fs);

% Hann window
w = 0.5*(1 - cos(2*pi*n/(N-1)));

% Windowed signal
x_windowed = x .* w;

% FFT
X_rect = fftshift(fft(x));

X_hann = fftshift(fft(x_windowed));

f = (-N/2:N/2-1)*Fs/N;

%% ============================================================
% PART 11: SHOW HANN WINDOW IN TIME DOMAIN
% =============================================================

figure;

plot(n, w, 'LineWidth', 1.5);

xlabel('Sample index n');
ylabel('Window amplitude');

title('Hann Window');

grid on;

%% ============================================================
% PART 12: ORIGINAL VS WINDOWED SIGNAL
% =============================================================

figure;

subplot(2,1,1);

plot(n, x, 'LineWidth', 1.3);

xlabel('Sample index n');
ylabel('Amplitude');

title('Original 1300 Hz Signal');

grid on;

subplot(2,1,2);

plot(n, x_windowed, 'LineWidth', 1.3);

xlabel('Sample index n');
ylabel('Amplitude');

title('1300 Hz Signal After Hann Window');

grid on;

%% ============================================================
% PART 13: RECTANGULAR VS HANN SPECTRUM
% =============================================================

figure;

plot(f, abs(X_rect), 'LineWidth', 1.5);
hold on;

plot(f, abs(X_hann), 'LineWidth', 1.5);

xlabel('Frequency (Hz)');
ylabel('|X[k]|');

title('Effect of Hann Window on Spectral Leakage');

legend('Rectangular Window', ...
       'Hann Window');

grid on;

xlim([500 2000]);

%% ============================================================
% PART 14: NORMALIZED SPECTRA IN dB
% =============================================================

X_rect_dB = 20*log10(abs(X_rect)/max(abs(X_rect)));

X_hann_dB = 20*log10(abs(X_hann)/max(abs(X_hann)));

figure;

plot(f, X_rect_dB, 'LineWidth', 1.5);
hold on;

plot(f, X_hann_dB, 'LineWidth', 1.5);

xlabel('Frequency (Hz)');
ylabel('Magnitude (dB)');

title('Spectral Leakage: Rectangular vs Hann');

legend('Rectangular Window', ...
       'Hann Window');

grid on;

xlim([500 2000]);
ylim([-80 5]);

%% ============================================================
% PART 15: FINAL NUMERICAL SUMMARY
% =============================================================

fprintf('\n============================================\n');
fprintf('               FINAL SUMMARY\n');
fprintf('============================================\n');

fprintf('Fs = %.0f Hz\n', Fs);
fprintf('N  = %d samples\n', N);
fprintf('T  = %.6f seconds\n', T);
fprintf('df = %.2f Hz\n', df);

fprintf('\nBin-centered tone:\n');
fprintf('Frequency = %.2f Hz\n', f_bin_centered);
fprintf('Frequency / df = %.2f\n', f_bin_centered/df);

fprintf('\nNon-bin-centered tone:\n');
fprintf('Frequency = %.2f Hz\n', f_non_bin);
fprintf('Frequency / df = %.2f\n', f_non_bin/df);

fprintf('\nInterpretation:\n');
fprintf('1250 Hz lies exactly on an FFT bin.\n');
fprintf('1300 Hz lies between FFT bins and therefore leaks.\n');
fprintf('Increasing N reduces FFT bin spacing.\n');
fprintf('The Hann window reduces sidelobe leakage but widens the main lobe.\n');

fprintf('\n============================================\n');