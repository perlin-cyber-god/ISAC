% 1. Setup Time and Carrier
fs = 1000;           % Sample rate
t = 0:1/fs:10;       % 10 seconds for better frequency resolution
fc = 5;              % 5 Hz Carrier
unmodulated_phase = 2*pi*fc*t;

% 2. Create the "Messages" (m(t))
% Orange: Sudden jump at t=5s
m_sudden = zeros(size(t)); 
m_sudden(t >= 5) = pi; 

% Green: Continuous ramp starting at t=5s
m_continuous = zeros(size(t));
m_continuous(t >= 5) = 2*pi * 2 * (t(t >= 5) - 5); % Forces a +2 Hz shift

% 3. Generate the Waves
wave_sudden = cos(unmodulated_phase + m_sudden);
wave_continuous = cos(unmodulated_phase + m_continuous);

% 4. Frequency Domain Setup (FFT)
N = length(t);
f_axis = (-N/2:N/2-1)*(fs/N); % Create Frequency X-axis

% Calculate FFTs and shift them to center around 0 Hz
fft_sudden = abs(fftshift(fft(wave_sudden)))/N;
fft_continuous = abs(fftshift(fft(wave_continuous)))/N;

% 5. Plotting (Dark Mode Oscilloscope Theme)
figure('Color', 'k', 'Position', [100, 100, 1200, 800]); 
bright_orange = [1, 0.6, 0];
neon_green = [0, 1, 0];

% --- ROW 1: THE SUDDEN SHIFT (ORANGE) ---
% Time Domain
subplot(2,2,1); set(gca, 'Color', 'k', 'XColor', 'w', 'YColor', 'w', 'GridColor', [0.3 0.3 0.3]);
plot(t, wave_sudden, 'Color', bright_orange, 'LineWidth', 2);
title('Time: Sudden Phase Shift', 'Color', 'w'); xlabel('Time (s)', 'Color', 'w');
grid on; xlim([4 6]); ylim([-1.5 1.5]);

% Frequency Spectrum
subplot(2,2,2); set(gca, 'Color', 'k', 'XColor', 'w', 'YColor', 'w', 'GridColor', [0.3 0.3 0.3]);
plot(f_axis, fft_sudden, 'Color', bright_orange, 'LineWidth', 1.5);
title('Freq Spectrum: Spectral Splatter', 'Color', 'w'); xlabel('Frequency (Hz)', 'Color', 'w');
grid on; xlim([0 15]); ylim([0 0.6]);

% --- ROW 2: THE CONTINUOUS SHIFT (GREEN) ---
% Time Domain
subplot(2,2,3); set(gca, 'Color', 'k', 'XColor', 'w', 'YColor', 'w', 'GridColor', [0.3 0.3 0.3]);
plot(t, wave_continuous, 'Color', neon_green, 'LineWidth', 2);
title('Time: Continuous Phase Shift', 'Color', 'w'); xlabel('Time (s)', 'Color', 'w');
grid on; xlim([4 6]); ylim([-1.5 1.5]);

% Frequency Spectrum
subplot(2,2,4); set(gca, 'Color', 'k', 'XColor', 'w', 'YColor', 'w', 'GridColor', [0.3 0.3 0.3]);
plot(f_axis, fft_continuous, 'Color', neon_green, 'LineWidth', 1.5);
title('Freq Spectrum: Clean Frequency Shift', 'Color', 'w'); xlabel('Frequency (Hz)', 'Color', 'w');
grid on; xlim([0 15]); ylim([0 0.6]);