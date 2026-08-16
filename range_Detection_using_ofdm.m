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