clc;
clear;
close all;

%% ============================================================
% PARAMETERS
% =============================================================

fs = 10000;             % Simulation sampling frequency
t = 0:1/fs:1;           % Time axis

fm = 2;                 % Message frequency = 2 Hz
fsamp = 10;             % Sampling frequency = 10 Hz
fc = 20;                % Sawtooth frequency = 20 Hz

Vmin = 0;
Vmax = 5;

%% ============================================================
% 1. ORIGINAL MESSAGE SIGNAL
% =============================================================

Vm = 2.5 + 2*sin(2*pi*fm*t);

figure;

plot(t, Vm, 'LineWidth', 2);

grid on;
xlabel('Time (s)');
ylabel('Voltage (V)');
title('1. Original Message Signal');

ylim([0 5]);
xlim([0 1]);


%% ============================================================
% 2. SAMPLING
% =============================================================

% Sampling instants
ts = 0:1/fsamp:1;

% Message values at sampling instants
Vs = 2.5 + 2*sin(2*pi*fm*ts);

figure;

plot(t, Vm, 'LineWidth', 1.5);
hold on;

stem(ts, Vs, 'filled', 'LineWidth', 1.5);

grid on;
xlabel('Time (s)');
ylabel('Voltage (V)');
title('2. Sampling of the Message Signal');

legend('Continuous Message', 'Samples');

ylim([0 5]);
xlim([0 1]);


%% ============================================================
% 3. PAM SIGNAL
% =============================================================

% PAM consists of pulses whose amplitudes equal the samples

pam = zeros(size(t));

pulse_width = 0.015;    % Width of each PAM pulse

for k = 1:length(ts)

    idx = abs(t - ts(k)) <= pulse_width/2;

    pam(idx) = Vs(k);

end

figure;

plot(t, pam, 'LineWidth', 2);

grid on;
xlabel('Time (s)');
ylabel('Voltage (V)');
title('3. PAM Signal');

ylim([0 5]);
xlim([0 1]);


%% ============================================================
% 4. SAMPLE AND HOLD
% =============================================================

% Hold each sample until the next sampling instant

PAM_hold = zeros(size(t));

for k = 1:length(ts)-1

    idx = t >= ts(k) & t < ts(k+1);

    PAM_hold(idx) = Vs(k);

end

% Last sample
PAM_hold(t >= ts(end)) = Vs(end);

figure;

plot(t, Vm, 'LineWidth', 1.2);
hold on;

stairs(t, PAM_hold, 'LineWidth', 2);

grid on;
xlabel('Time (s)');
ylabel('Voltage (V)');
title('4. Sample-and-Hold Output');

legend('Original Message', 'Held PAM');

ylim([0 5]);
xlim([0 1]);


%% ============================================================
% 5. SAWTOOTH + HELD PAM + TRIGGERS
% =============================================================

% Sawtooth from 0 to 5 V
Vsaw = Vmax * mod(t*fc, 1);

% Comparator
PWM = 5 * (PAM_hold > Vsaw);

figure;

plot(t, PAM_hold, 'LineWidth', 2);
hold on;

plot(t, Vsaw, 'LineWidth', 1.5);

% Find crossing points
difference = PAM_hold - Vsaw;

crossing = difference(1:end-1) .* ...
           difference(2:end) < 0;

trigger_index = find(crossing) + 1;

trigger_time = t(trigger_index);
trigger_voltage = PAM_hold(trigger_index);

plot(trigger_time, trigger_voltage, ...
     'ko', ...
     'MarkerSize', 7, ...
     'MarkerFaceColor', 'k');

grid on;

xlabel('Time (s)');
ylabel('Voltage (V)');

title('5. Held PAM vs Sawtooth — Trigger Points');

legend('Held PAM', ...
       'Sawtooth', ...
       'Trigger Points');

ylim([0 5]);
xlim([0 1]);


%% ============================================================
% 6. FINAL PWM OUTPUT
% =============================================================

figure;

stairs(t, PWM, 'LineWidth', 2);

grid on;

xlabel('Time (s)');
ylabel('Voltage (V)');

title('6. Final PWM Output');

ylim([-0.5 5.5]);
xlim([0 1]);