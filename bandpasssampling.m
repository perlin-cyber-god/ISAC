%% Sub-Nyquist (Bandpass) Sampling Simulation
clear; clc; close all;

%% 1. System Parameters
F_analog = 5.0e9;       % 5 GHz to simulate the continuous "analog" world
T_analog = 1/F_analog;  % Analog time step
t_analog = 0:T_analog:1e-6; % 1 microsecond window

% Microwave Signal Characteristics
F_carrier = 1.825e9;    % 1.825 GHz Microwave Carrier
F_mod1 = 2e6;           % 2 MHz component of message
F_mod2 = 4e6;           % 4 MHz component of message

% ADC Parameters (The Budget Hardware!)
F_adc = 100e6;          % 100 MHz Sampling Rate (Sub-Nyquist for 1.825 GHz)
T_adc = 1/F_adc;

%% 2. Generate the RF Signal + Out-of-Band Noise
% Baseband message (Bandwidth B = ~10 MHz)
message = cos(2*pi*F_mod1*t_analog) + 0.5*sin(2*pi*F_mod2*t_analog);
% Upconverted RF Signal
rf_signal_pure = message .* cos(2*pi*F_carrier*t_analog);

% Add wideband noise (to demonstrate why the aggressive BPF is mandatory)
noise = 0.5 * randn(size(t_analog));
rf_signal_noisy = rf_signal_pure + noise;

%% 3. Apply Aggressive Bandpass Filter (BPF)
% Design an ideal brick-wall BPF around the 1.825 GHz band to block noise
% that would otherwise alias over our desired baseband signal.
N_fft = length(t_analog);
freq_axis_analog = (-N_fft/2:N_fft/2-1) * (F_analog/N_fft);
rf_spectrum_noisy = fftshift(fft(rf_signal_noisy));

% Filter Passband: 1.810 GHz to 1.840 GHz
bpf_mask = (abs(freq_axis_analog) >= 1.810e9) & (abs(freq_axis_analog) <= 1.840e9);
rf_spectrum_filtered = rf_spectrum_noisy .* bpf_mask;
rf_signal_filtered = real(ifft(fftshift(rf_spectrum_filtered)));

%% 4. Correct Sub-Nyquist Sampling (Fixed Resampling)
% Calculate the exact integer decimation factor
% F_analog (5000 MHz) / F_adc (100 MHz) = 50
decimation_factor = round(F_analog / F_adc);

% Directly extract every 50th sample to avoid rounding jitter
adc_signal = rf_signal_filtered(1:decimation_factor:end);

% Recompute the ADC Spectrum with the true sampled data
N_fft_adc = length(adc_signal);
freq_axis_adc = (-N_fft_adc/2:N_fft_adc/2-1) * (F_adc/N_fft_adc);
adc_spectrum = fftshift(fft(adc_signal));


%% 5. Visualization
figure('Position', [100, 100, 900, 600]);

% Plot 1: Original RF Signal Spectrum (Before Filter)
subplot(3,1,1);
plot(freq_axis_analog/1e6, abs(rf_spectrum_noisy)/N_fft, 'r');
title('1. Noisy Microwave Signal Spectrum (Before Bandpass Filter)');
xlabel('Frequency (MHz)'); ylabel('Magnitude'); grid on; xlim([-2500, 2500]);

% Plot 2: Filtered RF Signal Spectrum (Ready for Sampling)
subplot(3,1,2);
plot(freq_axis_analog/1e6, abs(rf_spectrum_filtered)/N_fft, 'b', 'LineWidth', 1.5);
title('2. Filtered RF Spectrum (Aggressive BPF isolates the 1.825 GHz Band)');
xlabel('Frequency (MHz)'); ylabel('Magnitude'); grid on; xlim([-2500, 2500]);

% Plot 3: Downsampled ADC Spectrum
subplot(3,1,3);
plot(freq_axis_adc/1e6, abs(adc_spectrum)/N_fft_adc, 'g', 'LineWidth', 1.5);
title(sprintf('3. Deliberate Aliasing Spectrum (Sampled at %d MHz, Signal Aliased to 25 MHz)', F_adc/1e6));
xlabel('Frequency (MHz)'); ylabel('Magnitude'); grid on; xlim([-F_adc/(2e6), F_adc/(2e6)]);

sgtitle('Sub-Nyquist Downconversion Demonstration', 'FontSize', 14, 'FontWeight', 'bold');
