clc;
clear;
close all;

%% QPSK Parameters
Ac = 1;              % Carrier amplitude
fc = 10;             % Carrier frequency (Hz)
Rs = 1;              % Symbol rate (symbols/sec)
Ts = 1/Rs;           % Symbol duration

Fs = 1000;           % Sampling frequency
numSymbols = 4;

%% QPSK Data
bits = [0 0;
    0 1;
    1 0;
    1 1];

% QPSK phases corresponding to 00, 01, 10, 11
phase_deg = [45 135 225 315];
phase_rad = deg2rad(phase_deg);

%% Time vector
t = 0:1/Fs:numSymbols*Ts-1/Fs;

%% Generate unmodulated carrier
carrier = Ac*cos(2*pi*fc*t);

%% Generate QPSK signal
qpsk = zeros(size(t));

for k = 1:numSymbols

    % Time interval for current symbol
    idx = t >= (k-1)*Ts & t < k*Ts;

    % Same carrier frequency, different phase
    qpsk(idx) = Ac*cos(2*pi*fc*t(idx) + phase_rad(k));

end

%% Plot
figure('Color','w');

% ---------------- Unmodulated Carrier ----------------
subplot(2,1,1);

plot(t, carrier, 'LineWidth', 1.8);
grid on;

title('Unmodulated Carrier Wave');
xlabel('Time (s)');
ylabel('Amplitude');

xlim([0 numSymbols*Ts]);

% ---------------- QPSK Signal ----------------
subplot(2,1,2);

plot(t, qpsk, 'LineWidth', 1.8);
grid on;

title('QPSK Modulated Signal');
xlabel('Time (s)');
ylabel('Amplitude');

xlim([0 numSymbols*Ts]);

%% Mark symbol boundaries
hold on;

for k = 1:numSymbols-1
    xline(k*Ts, '--', 'LineWidth', 1.2);
end

%% Display phase information
disp('QPSK Mapping:');

for k = 1:numSymbols
    fprintf('%d%d  -->  %d degrees\n', ...
        bits(k,1), bits(k,2), phase_deg(k));
end