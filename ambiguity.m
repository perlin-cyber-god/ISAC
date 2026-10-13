% MATLAB Simulation: Radar Angular Resolution vs. Ambiguity (FIXED)
clear; clc; close all;

% --- 1. Real-World Parameters ---
fc = 77e9;                  % 77 GHz Automotive Radar
c = 3e8;                    % Speed of light (m/s)
lambda = c / fc;            % Wavelength (~3.9 mm)

% Two motorcycles sitting closely at -5 and +5 degrees
target_angles = [-5, 5];    
theta_scan = -90:0.1:90;    % Radar field of view scan

% --- 2. Run Three Array Configurations ---

% Config 1: Small Array, Standard Spacing (Low Resolution, Safe FoV)
spec1 = run_radar(4, 0.5, target_angles, theta_scan);

% Config 2: Large Array, Standard Spacing (High Resolution, Safe FoV)
spec2 = run_radar(16, 0.5, target_angles, theta_scan);

% Config 3: Small Array, Wide Spacing (Sharp but creates Ghost Targets)
spec3 = run_radar(4, 1.5, target_angles, theta_scan);

% --- 3. Plotting the Corrected Output ---
figure('Name', 'Automotive Radar Angle Trade-offs', 'Position', [100, 100, 900, 700]);

% Plot 1
subplot(3,1,1); plot(theta_scan, spec1, 'b-', 'LineWidth', 2); hold on;
xline(target_angles, '--r', 'LineWidth', 1.5);
title('1. N = 4 (Low Res), d = 0.5\lambda (No Ghost Targets)');
ylabel('Radar Response'); grid on; xlim([-90 90]); ylim([0 1.05]);
legend('Radar Scan', 'True Targets', 'Location', 'northeast');

% Plot 2
subplot(3,1,2); plot(theta_scan, spec2, 'g-', 'LineWidth', 2); hold on;
xline(target_angles, '--r', 'LineWidth', 1.5);
title('2. N = 16 (High Res), d = 0.5\lambda -> IDEAL SEPARATION');
ylabel('Radar Response'); grid on; xlim([-90 90]); ylim([0 1.05]);

% Plot 3
subplot(3,1,3); plot(theta_scan, spec3, 'r-', 'LineWidth', 2); hold on;
xline(target_angles, '--r', 'LineWidth', 1.5);
title('3. N = 4 (High Res), d = 1.5\lambda -> DANGEROUS GHOST TARGETS!');
xlabel('Angle (Degrees)'); ylabel('Radar Response'); grid on; xlim([-90 90]); ylim([0 1.05]);

% --- 4. Fixed Radar Processing Helper Function ---
function spectrum = run_radar(N, d_factor, targets, scan)
    % The physical wave phase equation simplifies to: 2 * pi * (d/lambda) * sin(theta)
    % Since d = d_factor * lambda, the (d/lambda) term is exactly equal to d_factor.
    
    % Generate steering vectors for the true target positions
    steering_matrix = exp(1i * 2 * pi * d_factor * (0:N-1)' * sin(deg2rad(targets)));
    
    % Combine target reflections and add slight noise
    rx_signal = sum(steering_matrix, 2) + 0.01 * (randn(N,1) + 1i*randn(N,1));
    
    % Spatial Scan (Digital Beamforming)
    spectrum = zeros(size(scan));
    for i = 1:length(scan)
        scan_vector = exp(1i * 2 * pi * d_factor * (0:N-1)' * sin(deg2rad(scan(i))));
        spectrum(i) = abs(scan_vector' * rx_signal)^2;
    end
    spectrum = spectrum / max(spectrum); % Normalize peak to 1
end
