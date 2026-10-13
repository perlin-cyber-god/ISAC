% 1. Setup Time and Carrier
fs = 2000;              % Sample rate
t = 0:1/fs:2;           % 2 seconds of time
fc = 20;                % 20 Hz Carrier (kept low so we can see the squishes)
unmodulated_phase = 2*pi*fc*t;

% 2. The Analog Message Signal m(t)
fm = 2;                 % A slow 2 Hz analog wave
Am = 1;                 % 1 Volt amplitude
m_t = Am * sin(2*pi*fm*t);

% 3. Phase Modulation (The Mapping)
% Let's map 1 Volt to a massive 3 radian (~171 degree) shift to make it obvious
kp = 3;                 
phase_PM = unmodulated_phase + kp * m_t;
wave_PM = cos(phase_PM);

% 4. Calculate Instantaneous Frequency (Derivative of Phase)
dt = 1/fs;
inst_freq = diff(phase_PM) / (2*pi*dt);
t_freq = t(1:end-1);    % Align time vector for the derivative

% 5. Frequency Domain Setup (FFT)
N = length(t);
f_axis = linspace(-fs/2, fs/2 - fs/N, N); % Proper Frequency X-axis

% Calculate FFTs (Magnitude, centered, normalized)
fft_m = abs(fftshift(fft(m_t)))/N * 2;
fft_carrier = abs(fftshift(fft(cos(unmodulated_phase))))/N * 2;
fft_PM = abs(fftshift(fft(wave_PM)))/N * 2;

% =========================================================================
% 6. Plotting (Dark Mode Oscilloscope / Spectrum Analyzer Theme)
figure('Color', 'k', 'Position', [50, 50, 1400, 900]);
bright_orange = [1, 0.6, 0];  % For m(t)
neon_green = [0, 1, 0];       % For PM Wave
siren_red = [1, 0.2, 0.2];    % For Frequency
cyan_blue = [0, 0.8, 1];      % For Carrier baseline

% --- ROW 1: THE MESSAGE SIGNAL m(t) ---
% TIME
subplot(3,2,1); set(gca, 'Color', 'k', 'XColor', 'w', 'YColor', 'w', 'GridColor', [0.3 0.3 0.3]);
plot(t, m_t, 'Color', bright_orange, 'LineWidth', 2.5);
title('Time Domain: Analog Message m(t)', 'Color', 'w'); ylabel('Amplitude (V)', 'Color', 'w');
grid on; xlim([0 1.5]); ylim([-1.5 1.5]);

% FREQ
subplot(3,2,2); set(gca, 'Color', 'k', 'XColor', 'w', 'YColor', 'w', 'GridColor', [0.3 0.3 0.3]);
plot(f_axis, fft_m, 'Color', bright_orange, 'LineWidth', 2);
title('Frequency Spectrum: m(t)', 'Color', 'w'); ylabel('Magnitude', 'Color', 'w');
grid on; xlim([0 10]); ylim([0 1.2]);

% --- ROW 2: THE PHASE MODULATED WAVE ---
% TIME
subplot(3,2,3); set(gca, 'Color', 'k', 'XColor', 'w', 'YColor', 'w', 'GridColor', [0.3 0.3 0.3]);
plot(t, cos(unmodulated_phase), '--', 'Color', [0.4 0.4 0.4], 'LineWidth', 1); hold on;
plot(t, wave_PM, 'Color', neon_green, 'LineWidth', 1.5);
title('Time Domain: Phase Modulated Carrier', 'Color', 'w'); ylabel('Amplitude', 'Color', 'w');
legend({'Unmodulated Carrier', 'PM Wave'}, 'TextColor', 'w', 'Color', 'k', 'Location', 'northeast');
grid on; xlim([0 1.5]); ylim([-1.5 1.5]);

% FREQ
subplot(3,2,4); set(gca, 'Color', 'k', 'XColor', 'w', 'YColor', 'w', 'GridColor', [0.3 0.3 0.3]);
plot(f_axis, fft_carrier, '--', 'Color', cyan_blue, 'LineWidth', 1.5); hold on;
plot(f_axis, fft_PM, 'Color', neon_green, 'LineWidth', 2);
title('Freq Spectrum: The Bandwidth Explosion (Bessel Sidebands)', 'Color', 'w'); ylabel('Magnitude', 'Color', 'w');
legend({'Original 20Hz Carrier', 'PM Spectrum'}, 'TextColor', 'w', 'Color', 'k');
grid on; xlim([0 40]); ylim([0 1]);

% --- ROW 3: THE INSTANTANEOUS FREQUENCY ---
% TIME
subplot(3,2,5); set(gca, 'Color', 'k', 'XColor', 'w', 'YColor', 'w', 'GridColor', [0.3 0.3 0.3]);
plot(t_freq, inst_freq, 'Color', siren_red, 'LineWidth', 2.5); hold on;
yline(fc, '--', 'Color', cyan_blue, 'LineWidth', 1.5); % Baseline carrier freq
title('Time Domain: Instantaneous Frequency \Deltaf', 'Color', 'w'); xlabel('Time (s)', 'Color', 'w'); ylabel('Frequency (Hz)', 'Color', 'w');
grid on; xlim([0 1.5]); ylim([10 30]);

% FREQ (Blank for layout symmetry, or just a note)
subplot(3,2,6); set(gca, 'Color', 'k', 'XColor', 'k', 'YColor', 'k');
text(0.5, 0.5, 'Notice how the Frequency changes based on the SLOPE of m(t)?', 'Color', 'w', 'HorizontalAlignment', 'center', 'FontSize', 12);
text(0.5, 0.3, 'When m(t) crosses 0V (steepest slope) -> Max Frequency!', 'Color', bright_orange, 'HorizontalAlignment', 'center', 'FontSize', 12);
axis off;