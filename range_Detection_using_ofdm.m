clear;
clc;
close all;

%% ============================================================
% OFDM RANGE ESTIMATION USING SUBCARRIER PHASE
% =============================================================

%% Constants
c = 3e8;

%% OFDM parameters
N = 64;
delta_f = 1e6;

B = N * delta_f;

%% Target
R_target = 75;

%% Propagation delay
tau = 2 * R_target / c;

%% System limits
R_max = c / (2 * delta_f);
delta_R = c / (2 * B);
delta_tau = 1 / B;

fprintf("==============================================\n");
fprintf("OFDM RANGE SENSING PARAMETERS\n");
fprintf("==============================================\n");

fprintf("Number of subcarriers       = %d\n", N);
fprintf("Subcarrier spacing          = %.2f MHz\n", delta_f/1e6);
fprintf("Bandwidth                   = %.2f MHz\n", B/1e6);

fprintf("Target range                = %.2f m\n", R_target);
fprintf("Round-trip delay            = %.3f ns\n", tau*1e9);

fprintf("Range resolution            = %.4f m\n", delta_R);
fprintf("Delay resolution             = %.3f ns\n", delta_tau*1e9);

fprintf("Maximum unambiguous range   = %.2f m\n", R_max);

%% ============================================================
% SUBCARRIER INDICES
% =============================================================

k = (0:N-1).';

%% ============================================================
% CHANNEL RESPONSE
% =============================================================

H = exp(-1j * 2*pi * k * delta_f * tau);

disp(" ");
disp("==============================================");
disp("CHANNEL FREQUENCY RESPONSE H[k]");
disp("==============================================");
disp(H.');

%% ============================================================
% PHASE RESPONSE
% =============================================================

phase_H = unwrap(angle(H));

figure;

plot(k, phase_H, 'o-');

grid on;

xlabel('Subcarrier Index k');
ylabel('Unwrapped Phase (rad)');

title('OFDM Channel Phase vs Subcarrier');

%% ============================================================
% DELAY-DOMAIN RESPONSE
% =============================================================

h_delay = ifft(H);

%% Delay bins

n = (0:N-1).';

delay_axis = n * delta_tau;

range_axis = delay_axis * c / 2;

%% ============================================================
% RANGE PROFILE
% =============================================================

figure;

stem(range_axis, abs(h_delay), 'filled');

grid on;

xlabel('Range (m)');
ylabel('|h[n]|');

title('OFDM Range Profile');

xlim([0 R_max]);

%% ============================================================
% ESTIMATED RANGE
% =============================================================

[peak_value, peak_index] = max(abs(h_delay));

estimated_range = range_axis(peak_index);

fprintf("\n==============================================\n");
fprintf("RANGE ESTIMATION RESULT\n");
fprintf("==============================================\n");

fprintf("Peak delay bin             = %d\n", peak_index-1);
fprintf("Peak magnitude             = %.4f\n", peak_value);
fprintf("Estimated range            = %.4f m\n", ...
        estimated_range);

fprintf("Actual range               = %.4f m\n", ...
        R_target);

fprintf("Range estimation error     = %.4f m\n", ...
        abs(estimated_range-R_target));

%% ============================================================
% EXPERIMENT A:
% EFFECT OF SUBCARRIER SPACING ON MAXIMUM UNAMBIGUOUS RANGE
% =============================================================

c = 3e8;

N = 64;

delta_f_values = [0.5 1 2 4 8] * 1e6;

Rmax_values = zeros(size(delta_f_values));

for i = 1:length(delta_f_values)

    delta_f_temp = delta_f_values(i);

    Rmax_values(i) = c / (2 * delta_f_temp);

end

fprintf('\n');
fprintf('==============================================\n');
fprintf('EFFECT OF SUBCARRIER SPACING\n');
fprintf('==============================================\n');

for i = 1:length(delta_f_values)

    fprintf('Delta_f = %5.2f MHz   Rmax = %8.2f m\n', ...
        delta_f_values(i)/1e6, ...
        Rmax_values(i));

end

figure;

plot(delta_f_values/1e6, Rmax_values, 'o-', ...
    'LineWidth', 1.5);

grid on;

xlabel('Subcarrier spacing \Delta f (MHz)');
ylabel('Maximum unambiguous range (m)');
title('Maximum Unambiguous Range vs Subcarrier Spacing');
%% ============================================================
% EXPERIMENT B:
% EFFECT OF BANDWIDTH ON RANGE RESOLUTION
% =============================================================

c = 3e8;

B_values = [8 16 32 64 128 256] * 1e6;

range_resolution = c ./ (2 * B_values);

fprintf('\n');
fprintf('==============================================\n');
fprintf('EFFECT OF BANDWIDTH ON RANGE RESOLUTION\n');
fprintf('==============================================\n');

for i = 1:length(B_values)

    fprintf('Bandwidth = %6.0f MHz   Range resolution = %8.4f m\n', ...
        B_values(i)/1e6, ...
        range_resolution(i));

end

figure;

plot(B_values/1e6, range_resolution, 'o-', ...
    'LineWidth', 1.5);

grid on;

xlabel('Bandwidth B (MHz)');
ylabel('Range resolution \DeltaR (m)');
title('Range Resolution vs OFDM Bandwidth');
%% ============================================================
% EXPERIMENT C:
% OFDM RANGE TRADEOFF
% =============================================================

c = 3e8;

N = 64;

delta_f_values = [0.5 1 2 4] * 1e6;

fprintf('\n');
fprintf('====================================================\n');
fprintf('OFDM RANGE TRADEOFF\n');
fprintf('====================================================\n');

fprintf(' Delta_f(MHz)   Bandwidth(MHz)   Rmax(m)   dR(m)\n');
fprintf('----------------------------------------------------\n');

for i = 1:length(delta_f_values)

    df = delta_f_values(i);

    B = N * df;

    Rmax = c / (2 * df);

    dR = c / (2 * B);

    fprintf('    %6.2f        %8.2f      %7.2f   %7.4f\n', ...
        df/1e6, B/1e6, Rmax, dR);

end

%% ============================================================
% EXPERIMENT D:
% INCREASE NUMBER OF SUBCARRIERS
% KEEP SUBCARRIER SPACING CONSTANT
% =============================================================

c = 3e8;

delta_f = 1e6;

N_values = [16 32 64 128 256];

Rmax_values = zeros(size(N_values));
B_values = zeros(size(N_values));
dR_values = zeros(size(N_values));

for i = 1:length(N_values)

    N_temp = N_values(i);

    B_values(i) = N_temp * delta_f;

    Rmax_values(i) = c / (2 * delta_f);

    dR_values(i) = c / (2 * B_values(i));

end

fprintf('\n');
fprintf('====================================================\n');
fprintf('EFFECT OF NUMBER OF SUBCARRIERS\n');
fprintf('Delta_f = %.2f MHz (constant)\n', delta_f/1e6);
fprintf('====================================================\n');

fprintf(' N      B(MHz)       Rmax(m)       Resolution(m)\n');
fprintf('----------------------------------------------------\n');

for i = 1:length(N_values)

    fprintf('%3d     %7.2f       %7.2f         %8.4f\n', ...
        N_values(i), ...
        B_values(i)/1e6, ...
        Rmax_values(i), ...
        dR_values(i));

end

figure;

plot(N_values, dR_values, 'o-', ...
    'LineWidth', 1.5);

grid on;

xlabel('Number of subcarriers N');
ylabel('Range resolution \DeltaR (m)');
title('Range Resolution vs Number of Subcarriers');