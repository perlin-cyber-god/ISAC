clc;
clear;
close all;

%% ============================================================
% OFDM CHANNEL ESTIMATION
% =============================================================

%% 1. Parameters

N = 8;
Ncp = 2;

%% ============================================================
% 2. Known transmitted OFDM symbol
% =============================================================

% Every subcarrier contains a known pilot.
% X[k] = 1 for all k.

X = ones(N,1);

disp("==============================================");
disp("TRANSMITTED FREQUENCY-DOMAIN PILOTS X[k]");
disp("==============================================");
disp(X.');

%% ============================================================
% 3. OFDM MODULATION
% =============================================================

x = ifft(X);

disp(" ");
disp("==============================================");
disp("TRANSMITTED TIME-DOMAIN OFDM SYMBOL x[n]");
disp("==============================================");
disp(x.');

%% ============================================================
% 4. CHANNEL
% =============================================================

% Direct path:
% gain = 1, delay = 0
%
% Reflected path:
% gain = 0.5, delay = 2 samples

h = [1 0 0.5].';

disp(" ");
disp("==============================================");
disp("ACTUAL CHANNEL h[n]");
disp("==============================================");
disp(h.');

%% ============================================================
% 5. ADD CYCLIC PREFIX
% =============================================================

cp = x(end-Ncp+1:end);

x_cp = [cp; x];

disp(" ");
disp("==============================================");
disp("CYCLIC PREFIX");
disp("==============================================");
disp(cp.');

%% ============================================================
% 6. PASS THROUGH CHANNEL
% =============================================================

y_cp = conv(x_cp,h);
%% ============================================================
% ADD AWGN
% =============================================================

SNR_dB = 20;

signal_power = mean(abs(y_cp).^2);

noise_power = signal_power / 10^(SNR_dB/10);

noise = sqrt(noise_power/2) * ...
    (randn(size(y_cp)) + 1j*randn(size(y_cp)));

r_cp = y_cp + noise;

%% ============================================================
% 7. REMOVE CYCLIC PREFIX
% =============================================================

y_useful = r_cp(Ncp+1:Ncp+N);
% Force column vector
y_useful = y_useful(:);

disp(" ");
disp("==============================================");
disp("RECEIVED USEFUL OFDM SAMPLES");
disp("==============================================");
disp(y_useful.');

%% ============================================================
% 8. FFT DEMODULATION
% =============================================================

Y = fft(y_useful);

Y = Y(:);

disp(" ");
disp("==============================================");
disp("RECEIVED FREQUENCY-DOMAIN Y[k]");
disp("==============================================");
disp(Y.');

%% ============================================================
% 9. CHANNEL ESTIMATION
% =============================================================

% OFDM channel equation:
%
% Y[k] = X[k] H[k]
%
% Therefore:
%
% H_est[k] = Y[k] / X[k]

H_est = Y ./ X;

disp(" ");
disp("==============================================");
disp("ESTIMATED CHANNEL FREQUENCY RESPONSE H_est[k]");
disp("==============================================");
disp(H_est.');

%% ============================================================
% 10. ACTUAL CHANNEL FREQUENCY RESPONSE
% =============================================================

H_actual = fft(h,N);
channel_error = H_est - H_actual;

MSE = mean(abs(channel_error).^2);

fprintf("SNR = %.1f dB\n", SNR_dB);
fprintf("Channel estimation MSE = %.6e\n", MSE);
H_actual = H_actual(:);

disp(" ");
disp("==============================================");
disp("ACTUAL CHANNEL FREQUENCY RESPONSE H[k]");
disp("==============================================");
disp(H_actual.');

%% ============================================================
% 11. CHANNEL ESTIMATION ERROR
% =============================================================

difference = H_est - H_actual;

channel_error = max(abs(difference));

disp(" ");
disp("==============================================");
disp("CHANNEL ESTIMATION ERROR");
disp("==============================================");

disp(difference.');

fprintf("\nMaximum channel estimation error = %.3e\n", ...
        channel_error);

%% ============================================================
% 12. RECOVER CHANNEL IMPULSE RESPONSE
% =============================================================

h_est = ifft(H_est);

h_est = h_est(:);

disp(" ");
disp("==============================================");
disp("ESTIMATED CHANNEL IMPULSE RESPONSE h_est[n]");
disp("==============================================");
disp(h_est.');

%% ============================================================
% 13. ZERO-PAD ACTUAL CHANNEL FOR COMPARISON
% =============================================================

h_padded = [h; zeros(N-length(h),1)];

%% ============================================================
% 14. PLOT CHANNEL IMPULSE RESPONSE
% =============================================================

figure;

stem(0:N-1, abs(h_padded), 'filled');
hold on;

stem(0:N-1, abs(h_est), 'x');

grid on;

xlabel('Delay / Sample n');
ylabel('|h[n]|');

legend('Actual h[n]', ...
       'Estimated h[n]');

title('Channel Impulse Response Recovery');

%% ============================================================
% 15. PLOT CHANNEL FREQUENCY RESPONSE
% =============================================================

figure;

subplot(2,1,1);

stem(0:N-1, abs(H_actual), 'filled');
hold on;

stem(0:N-1, abs(H_est), 'x');

grid on;

xlabel('Subcarrier k');
ylabel('|H[k]|');

legend('Actual H[k]', ...
       'Estimated H[k]');

title('Channel Magnitude Response');

subplot(2,1,2);

stem(0:N-1, angle(H_actual), 'filled');
hold on;

stem(0:N-1, angle(H_est), 'x');

grid on;

xlabel('Subcarrier k');
ylabel('Phase (rad)');

legend('Actual H[k]', ...
       'Estimated H[k]');

title('Channel Phase Response');

figure;

stem(0:N-1,abs(H_actual),'filled');
hold on;

stem(0:N-1,abs(H_est),'x');

grid on;

xlabel('Subcarrier k');
ylabel('|H[k]|');

legend('Actual H[k]','Estimated H[k]');

title(['Channel Estimation at SNR = ', ...
    num2str(SNR_dB), ' dB']);