clc;
clear;
close all;

%% =========================
% DIGITAL DATA
% ==========================

bits = [1 0 1 1 0 0 1 0];

% Group into pairs
symbols = reshape(bits, 2, []).';

% QPSK mapping
% 00 -> +pi/4
% 01 -> +3pi/4
% 11 -> +5pi/4
% 10 -> +7pi/4

phase = zeros(1,4);

for k = 1:4

    if isequal(symbols(k,:), [0 0])
        phase(k) = 7*pi/4;

    elseif isequal(symbols(k,:), [0 1])
        phase(k) = 3*pi/4;

    elseif isequal(symbols(k,:), [1 1])
        phase(k) = 5*pi/4;

    elseif isequal(symbols(k,:), [1 0])
        phase(k) = pi/4;
    end

end

%% =========================
% PARAMETERS
% ==========================

% Use phase angle directly
theta_symbol = 2*pi;

% Samples per symbol
N = 1000;

%% =========================
% TIME / PHASE AXIS
% ==========================

theta = linspace(0, 4*2*pi, 4*N);

%% =========================
% DIGITAL BIT SIGNAL
% ==========================

digital = zeros(size(theta));

for k = 1:length(bits)

    start_idx = round((k-1)*length(theta)/8) + 1;
    end_idx   = round(k*length(theta)/8);

    digital(start_idx:end_idx) = bits(k);

end

%% =========================
% UNMODULATED CARRIER
% ==========================

carrier = cos(theta);

%% =========================
% QPSK MODULATED SIGNAL
% ==========================

qpsk = zeros(size(theta));

for k = 1:4

    start_idx = (k-1)*N + 1;
    end_idx   = k*N;

    % Phase of carrier within this symbol
    local_theta = linspace(0, 2*pi, N);

    % QPSK signal
    qpsk(start_idx:end_idx) = ...
        cos(local_theta + phase(k));

end

%% =========================
% PLOT
% ==========================

figure;

subplot(3,1,1);

stairs(linspace(0,8,length(digital)), digital, ...
    'LineWidth', 2);

ylim([-0.2 1.2]);
grid on;

xlabel('Bit');
ylabel('Bit');

title('Digital Input: 10110010');


%% =========================
% CARRIER
% ==========================

subplot(3,1,2);

plot(theta, carrier, 'LineWidth', 1.5);

grid on;

xlabel('Phase angle (rad)');
ylabel('Amplitude');

title('Unmodulated Carrier: cos(\theta)');

xticks(0:pi/4:8*pi);

%% =========================
% QPSK
% ==========================

subplot(3,1,3);

plot(theta, qpsk, 'LineWidth', 1.5);

grid on;

xlabel('Phase angle (rad)');
ylabel('Amplitude');

title('QPSK: Phase Shifts');

%% Symbol boundaries

hold on;

for k = 1:3
    xline(k*2*pi, '--');
end

hold off;

%% Display mapping

disp('QPSK Mapping:');

for k = 1:4
    fprintf('%d%d  -->  +%g*pi/4\n', ...
        symbols(k,1), ...
        symbols(k,2), ...
        phase(k)/(pi/4));
end