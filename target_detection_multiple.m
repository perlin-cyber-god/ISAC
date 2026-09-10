clear;
clc;
close all;

%% ============================================================
% OFDM RADAR RANGE ESTIMATION
% =============================================================

%% Constants
c = 3e8;

%% OFDM parameters
N = 64;
delta_f = 1e6;

B = N * delta_f;

Rmax = c/(2*delta_f);
delta_R = c/(2*B);

fprintf('==============================================\n');
fprintf('OFDM RADAR PARAMETERS\n');
fprintf('==============================================\n');

fprintf('Number of subcarriers     = %d\n', N);
fprintf('Subcarrier spacing        = %.2f MHz\n', delta_f/1e6);
fprintf('Bandwidth                 = %.2f MHz\n', B/1e6);
fprintf('Range resolution          = %.4f m\n', delta_R);
fprintf('Maximum unambiguous range = %.2f m\n', Rmax);

%% ============================================================
% TARGET RANGE
% =============================================================

R_target = 75;

%% Round-trip delay

tau = 2*R_target/c;

fprintf('\n');
fprintf('==============================================\n');
fprintf('TARGET\n');
fprintf('==============================================\n');

fprintf('Target range             = %.2f m\n', R_target);
fprintf('Round-trip delay         = %.4e s\n', tau);

%% ============================================================
% SUBCARRIERS
% =============================================================

k = (0:N-1).';

%% ============================================================
% CHANNEL FREQUENCY RESPONSE
% =============================================================

H = exp(-1j*2*pi*k*delta_f*tau);

%% Display channel

disp(' ');
disp('==============================================');
disp('CHANNEL FREQUENCY RESPONSE H[k]');
disp('==============================================');

disp(H.');

%% ============================================================
% PHASE RESPONSE
% =============================================================

figure;

plot(k, unwrap(angle(H)), 'o-');

grid on;

xlabel('Subcarrier k');
ylabel('Unwrapped Phase (rad)');

title('OFDM Channel Phase Response');

%% ============================================================
% IFFT TO DELAY DOMAIN
% =============================================================

h_delay = ifft(H);

%% ============================================================
% RANGE AXIS
% =============================================================

n = (0:N-1).';

range_axis = n * delta_R;

%% ============================================================
% DELAY RESPONSE
% =============================================================

figure;

stem(range_axis, abs(h_delay), 'filled');

grid on;

xlabel('Range (m)');
ylabel('|h[n]|');

title('OFDM Delay-Domain Range Response');

%% ============================================================
% DETECT TARGET
% =============================================================

[peak_value, peak_index] = max(abs(h_delay));

detected_range = range_axis(peak_index);

fprintf('\n');
fprintf('==============================================\n');
fprintf('RANGE ESTIMATION\n');
fprintf('==============================================\n');

fprintf('Detected delay bin = %d\n', peak_index-1);
fprintf('Detected range     = %.4f m\n', detected_range);
fprintf('Peak magnitude     = %.4f\n', peak_value);

%% ============================================================
% RANGE ERROR
% =============================================================

range_error = detected_range - R_target;

fprintf('Range error        = %.4f m\n', range_error);

%% ============================================================
% MULTIPLE TARGET RANGE TEST
% =============================================================

target_ranges = [10 25 50 75 100 125 149];

fprintf('\n');
fprintf('==============================================\n');
fprintf('MULTIPLE TARGET RANGE TEST\n');
fprintf('==============================================\n');

fprintf('Actual(m)    Detected(m)    Error(m)    Bin\n');
fprintf('----------------------------------------------\n');

for r = target_ranges

    tau = 2*r/c;

    H_temp = exp(-1j*2*pi*k*delta_f*tau);

    h_temp = ifft(H_temp);

    [~, idx] = max(abs(h_temp));

    detected = range_axis(idx);

    fprintf('%8.2f     %10.4f     %8.4f    %3d\n', ...
        r, ...
        detected, ...
        detected-r, ...
        idx-1);

end

