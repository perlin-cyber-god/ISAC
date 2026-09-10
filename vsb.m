% MATLAB Simulation: VSB Demodulation and Complementary Symmetry
clear; clc; close all;

%% 1. Define System Parameters
W = 4000;             % Baseband message bandwidth (4 kHz)
fc = 10000;           % Carrier frequency (10 kHz)
fv = 1500;            % Vestigial sideband width (1.5 kHz)

% Create a high-resolution frequency axis for the baseband region
f_base = linspace(-W, W, 2000); 

%% 2. Define the VSB Filter Transfer Function H(f) around the Carrier
% We mathematically define the piecewise linear slope of the VSB filter
% evaluating it at the shifted frequencies (fc + f) and (fc - f)

H_shift_down = zeros(size(f_base)); % Represents H(fc + f)
H_shift_up   = zeros(size(f_base)); % Represents H(fc - f)

for k = 1:length(f_base)
    f = f_base(k);
    
    % --- Evaluate H(fc + f) ---
    % This is the Upper Sideband rolling off into the vestige
    if f >= -fv && f <= fv
        H_shift_down(k) = 0.5 * (1 + (f / fv)); % The linear transition slope
    elseif f > fv && f <= W
        H_shift_down(k) = 1.0;                  % Flat passband for USB
    else
        H_shift_down(k) = 0.0;                  % Stopband
    end
    
    % --- Evaluate H(fc - f) ---
    % This is the Lower Sideband (Vestige) filling in the gap
    if f >= -fv && f <= fv
        H_shift_up(k) = 0.5 * (1 - (f / fv));   % The inverse linear slope
    elseif f > fv && f <= W
        H_shift_up(k) = 0.0;                    % Stopband (USB already removed this)
    else
        H_shift_up(k) = 1.0;                    
    end
end

%% 3. The Coherent Detection Superposition
% When the signals overlap at baseband, their amplitudes sum together.
H_total_recovered = H_shift_down + H_shift_up;

%% 4. Plotting the Spectral Reconstruction
figure('Name', 'VSB Complementary Symmetry Analysis', 'Position', [150, 100, 1000, 700]);

% Plot 1: The two shifted filter responses overlapping at baseband
subplot(2,1,1);
plot(f_base, H_shift_down, 'b', 'LineWidth', 2); hold on;
plot(f_base, H_shift_up, 'r--', 'LineWidth', 2);
xline(0, 'k:'); xline(fv, 'k:'); xline(-fv, 'k:');
title('1. Spectral Collision at Baseband (The Overlap)');
xlabel('Baseband Frequency (Hz)'); ylabel('Filter Amplitude');
legend('Shifted Upper Sideband: H(f_c + f)', 'Shifted Vestige: H(f_c - f)', 'Location', 'best');
grid on; ylim([-0.1 1.2]);

% Plot 2: The mathematically summed output (The recovered signal)
subplot(2,1,2);
plot(f_base, H_total_recovered, 'k', 'LineWidth', 2.5); hold on;
xline(0, 'k:'); xline(fv, 'k:'); xline(-fv, 'k:');
title('2. The Recovered Baseband Transfer Function');
xlabel('Baseband Frequency (Hz)'); ylabel('Total Amplitude');
legend('Summed Response: H(f_c + f) + H(f_c - f) = 1', 'Location', 'best');
grid on; ylim([0 1.5]);

sgtitle('Mathematical Proof of VSB Demodulation (Nyquist Symmetry)');