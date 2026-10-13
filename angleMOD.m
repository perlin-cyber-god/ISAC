% 1. Setup Time and Carrier
fs = 1000;           % Sample rate
t = 0:1/fs:2;        % 2 seconds of time
fc = 3;              % Very slow 3 Hz carrier so we can see the waves
unmodulated_phase = 2*pi*fc*t;

% 2. Create the "Messages" (m(t))
% Sudden Shift (DC): Jumps to +180 degrees at t=0.7s
m_sudden = zeros(size(t)); 
m_sudden(t >= 0.7) = pi; 

% Continuous Shift (Ramp): Steadily rising voltage starting at t=0.7s
m_continuous = zeros(size(t));
m_continuous(t >= 0.7) = 2*pi * 3 * (t(t >= 0.7) - 0.7); 

% 3. Generate the Waves
wave_normal = cos(unmodulated_phase);
wave_sudden = cos(unmodulated_phase + m_sudden);
wave_continuous = cos(unmodulated_phase + m_continuous);

% 4. Plotting (Dark Mode Oscilloscope Theme)
figure('Color', 'k'); % Black figure background

% Custom Bright Colors
neon_green = [0, 1, 0];
bright_orange = [1, 0.6, 0];
siren_red = [1, 0.2, 0.2];

% Subplot A: Normal vs Sudden (The Single Skip)
subplot(2,1,1);
set(gca, 'Color', 'k', 'XColor', 'w', 'YColor', 'w', 'GridColor', [0.3 0.3 0.3]);
plot(t, wave_normal, '--', 'Color', [0.5 0.5 0.5], 'LineWidth', 1.5); hold on;
plot(t, wave_sudden, 'Color', bright_orange, 'LineWidth', 2.5);
title('The Single Skip: Sudden +180^\circ Phase Shift at 0.7s', 'Color', 'w');
legend({'Normal Carrier', 'Sudden Shift (Orange)'}, 'TextColor', 'w', 'Color', 'k');
grid on; axis([0 1.5 -1.5 1.5]);

% Subplot B: Normal vs Continuous (The Frequency Shift)
subplot(2,1,2);
set(gca, 'Color', 'k', 'XColor', 'w', 'YColor', 'w', 'GridColor', [0.3 0.3 0.3]);
plot(t, wave_normal, '--', 'Color', [0.5 0.5 0.5], 'LineWidth', 1.5); hold on;
plot(t, wave_continuous, 'Color', neon_green, 'LineWidth', 2.5);
title('The Continuous Skip: Ramping Phase creates Higher Frequency', 'Color', 'w');
legend({'Normal Carrier', 'Continuous Shift (Green)'}, 'TextColor', 'w', 'Color', 'k');
grid on; axis([0 1.5 -1.5 1.5]);