% 1. High-Speed Setup (We need a 100 MHz sample rate to see 1 microsecond!)
fs = 100e6;             
t = 0:1/fs:0.002;       % 2 milliseconds of time
fc = 1000;              % 1000 Hz Carrier (from your notes)
unmodulated_phase = 2*pi*fc*t;

% 2. The 1 Microsecond Phase Shift
% Shift starts at 1.000 ms and finishes at 1.001 ms
t_start = 0.001;
shift_duration = 1e-6;  % 1 microsecond
phase_shift_amount = pi/6; % pi/6 radians (from your notes)

m_t = zeros(size(t));
% Create the steep 1us ramp
shift_idx = (t >= t_start) & (t <= t_start + shift_duration);
m_t(shift_idx) = (phase_shift_amount / shift_duration) * (t(shift_idx) - t_start);
% Hold the shifted value after the jump
m_t(t > t_start + shift_duration) = phase_shift_amount;

total_phase = unmodulated_phase + m_t;

% 3. Calculate Instantaneous Frequency 
% Frequency is the derivative (diff) of phase divided by 2*pi*dt
dt = 1/fs;
inst_freq = diff(total_phase) / (2*pi*dt);
time_freq = t(1:end-1); % Adjust time vector for the derivative

% 4. Plotting (Dark Mode)
figure('Color', 'k'); 
siren_red = [1, 0.2, 0.2];

% Subplot A: The Instantaneous Frequency Spike
set(gca, 'Color', 'k', 'XColor', 'w', 'YColor', 'w', 'GridColor', [0.3 0.3 0.3]);
plot(time_freq * 1000, inst_freq / 1000, 'Color', siren_red, 'LineWidth', 2);
title('Instantaneous Frequency during 1\mu s Phase Shift (From Notes)', 'Color', 'w');
xlabel('Time (milliseconds)', 'Color', 'w');
ylabel('Frequency (kHz)', 'Color', 'w');
grid on;

% Zoom in right exactly where the spike happens
xlim([0.999 1.002]); 
ylim([0 90]);

% Add a text label pointing out the spike
text(1.0001, 84, ' \leftarrow 83.3 kHz Spike + 1 kHz Carrier', 'Color', 'w', 'FontSize', 12);