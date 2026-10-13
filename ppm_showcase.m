clc;
clear;
close all;

%% PARAMETERS

Ts = 10e-3;              % Reference frame period = 10 ms
fs = 100000;             % Simulation sampling frequency
T = 0.5;                 % Total simulation time = 0.5 s

t = 0:1/fs:T;

%% FAST-CHANGING MESSAGE

fm = 8;                  % MUCH faster message frequency

% Message varies between 0 and 1
m = 0.5 + 0.5*sin(2*pi*fm*t);

%% PPM PARAMETERS

t_base = 1e-3;           % Minimum pulse position = 1 ms
k = 8e-3;                % Sensitivity = 8 ms

tau = 0.5e-3;            % Fixed pulse width
A = 1;                   % Fixed amplitude

%% SAMPLE THE MESSAGE

sample_times = 0:Ts:T;

m_samples = 0.5 + 0.5*sin(2*pi*fm*sample_times);

%% CALCULATE PULSE POSITION

td = t_base + k*m_samples;

%% GENERATE PPM SIGNAL

ppm = zeros(size(t));

for n = 1:length(sample_times)

    % Position of pulse inside its frame
    pulse_start = sample_times(n) + td(n);

    pulse_end = pulse_start + tau;

    idx = (t >= pulse_start) & (t < pulse_end);

    ppm(idx) = A;

end

%% =========================================================
% FIGURE 1: MESSAGE
% ==========================================================

figure;

plot(t*1000, m, 'LineWidth', 2);
hold on;

stem(sample_times*1000, m_samples, 'filled');

xlabel('Time (ms)');
ylabel('m(t)');
title('Original Message and Samples');

legend('Message','Samples');

grid on;


%% =========================================================
% FIGURE 2: PULSE POSITION
% ==========================================================

figure;

plot(sample_times*1000, td*1000, 'o-', ...
    'LineWidth', 2, ...
    'MarkerSize', 6);

xlabel('Frame Time (ms)');
ylabel('Pulse Position t_d (ms)');

title('PPM Pulse Position');

grid on;


%% =========================================================
% FIGURE 3: PPM SIGNAL — FIRST 100 ms
% ==========================================================

figure;

zoom_end = 100e-3;

idx = t <= zoom_end;

plot(t(idx)*1000, ppm(idx), 'LineWidth', 2);

xlabel('Time (ms)');
ylabel('PPM Amplitude');

title('PPM Signal — 10 ms Frames');

ylim([-0.2 1.2]);

grid on;


%% =========================================================
% FIGURE 4: SHOW FRAME BOUNDARIES
% ==========================================================

figure;

plot(t(idx)*1000, ppm(idx), 'LineWidth', 2);

hold on;

% Draw frame boundaries
for frame = 0:Ts:zoom_end

    xline(frame*1000, '--');

end

xlabel('Time (ms)');
ylabel('PPM Amplitude');

title('PPM: Pulse Moving Inside Each 10 ms Frame');

ylim([-0.2 1.2]);

grid on;


%% =========================================================
% DISPLAY FIRST 10 FRAMES
% ==========================================================

fprintf('\nPPM PULSE POSITIONS\n');
fprintf('-----------------------------\n');
fprintf('Frame    m(t)       t_d (ms)\n');

for n = 1:min(10,length(m_samples))

    fprintf('%3d     %.3f       %.3f\n', ...
        n, m_samples(n), td(n)*1000);

end