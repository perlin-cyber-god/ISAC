%% DSB-SC (double sideband suppressed carrier)
%  vc = 10cos(2*pi*1000t), vm = 4cos(2*pi*100t),  s(t) = vm(t) * vc(t)
clc; clear; close all;

%% Parameters
Vc = 10;  fc = 1000;
Vm = 4;   fm = 100;

fs = 100e3;                      % sampling frequency
T  = 0.02;                       % 20 ms = 2 message cycles, whole cycles of fc too
N  = round(fs*T);                % 2000 samples -> bin spacing = 1/T = 50 Hz
t  = (0:N-1)/fs;

%% Signals
vc  = Vc*cos(2*pi*fc*t);                 % carrier
vm  = Vm*cos(2*pi*fm*t);                 % message
s   = vm .* vc;                          % DSB-SC = 40cos(2*pi*100t)cos(2*pi*1000t)
env = Vm*Vc*cos(2*pi*fm*t);              % signed envelope (crosses zero)

%% Colors (no black)
cRed    = [0.85 0.15 0.15];
cBlue   = [0.10 0.35 0.85];
cPurple = [0.55 0.20 0.70];
cOrange = [0.95 0.55 0.05];
cGreen  = [0.00 0.60 0.25];
cAxis   = [0.30 0.30 0.45];

%% Figure 1: time domain
figure('Name','DSB-SC time domain','Color','w','Position',[100 50 900 800]);

ax1 = subplot(3,1,1);
plot(t*1e3, vc, 'Color', cRed, 'LineWidth', 1.2); grid on;
title('Carrier  v_c(t) = 10 cos(2\pi \cdot 1000 t)');
ylabel('Volts'); ylim([-45 45]);

ax2 = subplot(3,1,2);
plot(t*1e3, vm, 'Color', cBlue, 'LineWidth', 1.8); grid on;
title('Message  v_m(t) = 4 cos(2\pi \cdot 100 t)');
ylabel('Volts'); ylim([-45 45]);

ax3 = subplot(3,1,3);
plot(t*1e3, s, 'Color', cPurple, 'LineWidth', 1.0); hold on;
plot(t*1e3,  env, '--', 'Color', cOrange, 'LineWidth', 1.6);
plot(t*1e3, -env, '--', 'Color', cOrange, 'LineWidth', 1.6);
% mark the zero crossings where the carrier phase flips by 180 degrees
tz = (0.25:0.5:1.75)/fm;                       % 2.5, 7.5, 12.5, 17.5 ms
for k = 1:length(tz)
    xline(tz(k)*1e3, ':', 'Color', cGreen, 'LineWidth', 1.4);
end
grid on;
title('DSB-SC wave  s(t) = v_m(t) \cdot v_c(t)   (dotted lines: 180\circ phase reversal)');
xlabel('Time (ms)'); ylabel('Volts'); ylim([-45 45]);
legend('s(t)', '\pm 40cos(2\pi \cdot 100t)', 'Location', 'eastoutside');

for ax = [ax1 ax2 ax3]
    set(ax, 'XColor', cAxis, 'YColor', cAxis, 'GridColor', cAxis, 'FontSize', 10);
    ax.Title.Color = cAxis;  ax.XLabel.Color = cAxis;  ax.YLabel.Color = cAxis;
end

%% Figure 2: spectrum (single-sided, exact bins -> no leakage)
f = (0:N/2-1)*fs/N;
S = 2*abs(fft(s))/N;  S = S(1:N/2);

figure('Name','DSB-SC spectrum','Color','w','Position',[150 100 900 400]);
ax4 = axes; hold on;
stem(f, S, 'Color', cBlue, 'LineWidth', 2, 'Marker', 'o', ...
    'MarkerFaceColor', cBlue, 'MarkerSize', 6);
grid on;
xlim([0 2000]); ylim([0 26]);
title('DSB-SC spectrum:  s(t) = 40cos(2\pi \cdot 100t) cos(2\pi \cdot 1000t)');
xlabel('Frequency (Hz)'); ylabel('Amplitude (V)');

text(fc-fm, 20 + 1.8, sprintf('LSB\n%d Hz, 20 V', fc-fm), ...
    'HorizontalAlignment','center','Color',cAxis);
text(fc+fm, 20 + 1.8, sprintf('USB\n%d Hz, 20 V', fc+fm), ...
    'HorizontalAlignment','center','Color',cAxis);
text(fc, 3, 'No carrier at 1000 Hz', ...
    'HorizontalAlignment','center','Color',cOrange);
plot([fc-fm fc+fm], [0 0], '-', 'Color', cOrange, 'LineWidth', 3);
text(fc, 10, sprintf('BW = 2f_m = %d Hz', 2*fm), ...
    'HorizontalAlignment','center','Color',cGreen);

set(ax4, 'XColor', cAxis, 'YColor', cAxis, 'GridColor', cAxis, 'FontSize', 10);
ax4.Title.Color = cAxis;  ax4.XLabel.Color = cAxis;  ax4.YLabel.Color = cAxis;

%% Print check values
fprintf('Peak of s(t)      = %.1f V\n', max(abs(s)));
fprintf('Carrier line      = %.2f V (should be 0)\n', S(f==fc));
fprintf('LSB / USB lines   = %.2f V / %.2f V\n', S(f==fc-fm), S(f==fc+fm));
fprintf('Power (1 ohm)     = %.1f W (all in sidebands)\n', mean(s.^2));