%% VSB modulation (filter method): DSB-SC followed by a vestigial-sideband filter
%  vm = 4cos(2*pi*100t), vc = 10cos(2*pi*1000t)
%  H(f) ramps linearly from 0 to 1 over fc-fv ... fc+fv, so that
%  H(fc+x) + H(fc-x) = 1  (complementary symmetry -> undistorted recovery)
clc; clear; close all;

%% Parameters
Vc = 10;  fc = 1000;
Vm = 4;   fm = 100;
fv = 200;                        % vestige half-width: ramp from 800 Hz to 1200 Hz
W  = 500;                        % message band limit -> filter upper edge at fc+W

fs = 100e3;                      % sampling frequency
T  = 0.02;                       % 20 ms = whole cycles of fm and fc
N  = round(fs*T);                % 2000 samples -> bin spacing = 1/T = 50 Hz
t  = (0:N-1)/fs;

%% Signals
vm    = Vm*cos(2*pi*fm*t);       % message
vc    = Vc*cos(2*pi*fc*t);       % carrier
s_dsb = vm .* vc;                % DSB-SC = 20cos(2*pi*1100t) + 20cos(2*pi*900t)

%% VSB filter (zero-phase, applied in the frequency domain)
Hf = @(fx) min(max((abs(fx) - (fc - fv)) / (2*fv), 0), 1) .* (abs(fx) <= fc + W);
fAxis = (0:N-1)*fs/N;
fAxis(fAxis > fs/2) = fAxis(fAxis > fs/2) - fs;      % two-sided frequency axis
H     = Hf(fAxis);
s_vsb = real(ifft(fft(s_dsb) .* H));                 % VSB output

% Sideband amplitudes after filtering and the resulting envelope
A_usb = (Vm*Vc/2) * Hf(fc + fm);                     % 20 * 0.75 = 15 V
A_lsb = (Vm*Vc/2) * Hf(fc - fm);                     % 20 * 0.25 =  5 V
env   = sqrt(A_usb^2 + A_lsb^2 + 2*A_usb*A_lsb*cos(2*2*pi*fm*t));

%% Coherent recovery: multiply by a local carrier, then low-pass
y      = s_vsb .* cos(2*pi*fc*t);
lp     = abs(fAxis) <= W;
y_lp   = real(ifft(fft(y) .* lp));
vm_rec = y_lp * 4/Vc;            % baseband = Vm*Vc/4, so scale by 4/Vc

%% Colors (no black)
cRed    = [0.85 0.15 0.15];
cBlue   = [0.10 0.35 0.85];
cPurple = [0.55 0.20 0.70];
cGreen  = [0.00 0.60 0.25];
cOrange = [0.95 0.55 0.05];
cAxis   = [0.30 0.30 0.45];

%% Figure 1: time domain
figure('Name','VSB time domain','Color','w','Position',[100 50 900 900]);

ax1 = subplot(4,1,1);
plot(t*1e3, vc, 'Color', cRed,  'LineWidth', 0.8); hold on;
plot(t*1e3, vm, 'Color', cBlue, 'LineWidth', 2.0);
grid on; ylim([-13 13]);
title('Message 4cos(2\pi \cdot 100t) and carrier 10cos(2\pi \cdot 1000t)');
ylabel('Volts'); legend('carrier','message','Location','eastoutside');

ax2 = subplot(4,1,2);
plot(t*1e3, s_dsb, 'Color', cPurple, 'LineWidth', 0.8); hold on;
plot(t*1e3,  Vm*Vc*cos(2*pi*fm*t), '--', 'Color', cOrange, 'LineWidth', 1.4);
plot(t*1e3, -Vm*Vc*cos(2*pi*fm*t), '--', 'Color', cOrange, 'LineWidth', 1.4);
grid on; ylim([-45 45]);
title('DSB-SC (before the VSB filter)');
ylabel('Volts'); legend('s_{DSB}','\pm 40cos(2\pi \cdot 100t)','Location','eastoutside');

ax3 = subplot(4,1,3);
plot(t*1e3, s_vsb, 'Color', cPurple, 'LineWidth', 0.8); hold on;
plot(t*1e3,  env, '--', 'Color', cOrange, 'LineWidth', 1.4);
plot(t*1e3, -env, '--', 'Color', cOrange, 'LineWidth', 1.4);
grid on; ylim([-25 25]);
title('VSB output = 15cos(2\pi \cdot 1100t) + 5cos(2\pi \cdot 900t)   (envelope is not the message)');
ylabel('Volts'); legend('s_{VSB}','\pm envelope','Location','eastoutside');

ax4 = subplot(4,1,4);
plot(t*1e3, vm,     'Color', cBlue,  'LineWidth', 2.2); hold on;
plot(t*1e3, vm_rec, '--', 'Color', cGreen, 'LineWidth', 1.8);
grid on; ylim([-6 6]);
title('Coherent detection: recovered message matches the original');
xlabel('Time (ms)'); ylabel('Volts');
legend('original v_m','recovered','Location','eastoutside');

for ax = [ax1 ax2 ax3 ax4]
    set(ax, 'XColor', cAxis, 'YColor', cAxis, 'GridColor', cAxis, 'FontSize', 10);
    ax.Title.Color = cAxis;  ax.XLabel.Color = cAxis;  ax.YLabel.Color = cAxis;
end

%% Figure 2: filter response and spectra
f  = (0:N/2-1)*fs/N;
sp = @(x) 2*abs(fft(x))/N;
S_dsb = sp(s_dsb);  S_dsb = S_dsb(1:N/2);
S_vsb = sp(s_vsb);  S_vsb = S_vsb(1:N/2);
idx = @(fx) find(abs(f - fx) < 1e-6);

figure('Name','VSB filter and spectra','Color','w','Position',[150 60 900 850]);

% --- filter and its complementary symmetry ---
ax5 = subplot(3,1,1);
fx = linspace(fc-W, fc+W, 1001);
plot(fx, Hf(fx),        'Color', cPurple, 'LineWidth', 2.2); hold on;
plot(fx, Hf(2*fc - fx), 'Color', cOrange, 'LineWidth', 1.6);
plot(fx, Hf(fx) + Hf(2*fc - fx), '--', 'Color', cGreen, 'LineWidth', 1.8);
plot([fc fc], [0 1.3], ':', 'Color', cAxis, 'LineWidth', 1.2);
plot(fc+fm, Hf(fc+fm), 'o', 'Color', cPurple, 'MarkerFaceColor', cPurple, 'MarkerSize', 7);
plot(fc-fm, Hf(fc-fm), 'o', 'Color', cPurple, 'MarkerFaceColor', cPurple, 'MarkerSize', 7);
text(fc+fm+15, Hf(fc+fm)-0.09, sprintf('H(1100) = %.2f', Hf(fc+fm)), 'Color', cAxis);
text(fc-fm-15, Hf(fc-fm)+0.09, sprintf('H(900) = %.2f',  Hf(fc-fm)), 'Color', cAxis, ...
     'HorizontalAlignment','right');
grid on; xlim([fc-W fc+W]); ylim([0 1.3]);
title('VSB filter H(f):  H(f) + H(2f_c - f) = 1  across the message band');
ylabel('Gain');
legend('H(f)','H(2f_c - f)  (mirror about f_c)','sum','Location','southeast');

% --- DSB-SC spectrum ---
ax6 = subplot(3,1,2);
stem(f, S_dsb, 'Color', cBlue, 'LineWidth', 2, 'Marker', 'o', ...
     'MarkerFaceColor', cBlue, 'MarkerSize', 6);
grid on; xlim([0 2000]); ylim([0 28]);
title('DSB-SC spectrum (before the filter)');
ylabel('Amplitude (V)');
text(fc-fm, 20+2.2, sprintf('900 Hz\n20 V'),  'HorizontalAlignment','center','Color',cAxis);
text(fc+fm, 20+2.2, sprintf('1100 Hz\n20 V'), 'HorizontalAlignment','center','Color',cAxis);

% --- VSB spectrum ---
ax7 = subplot(3,1,3);
stem(f, S_vsb, 'Color', cPurple, 'LineWidth', 2, 'Marker', 'o', ...
     'MarkerFaceColor', cPurple, 'MarkerSize', 6);
grid on; xlim([0 2000]); ylim([0 28]);
title('VSB spectrum: one full sideband plus a vestige of the other');
xlabel('Frequency (Hz)'); ylabel('Amplitude (V)');
text(fc-fm, A_lsb+2.2, sprintf('vestige\n900 Hz, %.0f V', A_lsb), ...
     'HorizontalAlignment','center','Color',cAxis);
text(fc+fm, A_usb+2.2, sprintf('USB\n1100 Hz, %.0f V', A_usb), ...
     'HorizontalAlignment','center','Color',cAxis);

for ax = [ax5 ax6 ax7]
    set(ax, 'XColor', cAxis, 'YColor', cAxis, 'GridColor', cAxis, 'FontSize', 10);
    ax.Title.Color = cAxis;  ax.XLabel.Color = cAxis;  ax.YLabel.Color = cAxis;
end

%% Check values
fprintf('H(fc+fm) = %.2f,  H(fc-fm) = %.2f,  sum = %.2f\n', Hf(fc+fm), Hf(fc-fm), Hf(fc+fm)+Hf(fc-fm));
fprintf('VSB lines: 900 Hz = %.2f V,  1100 Hz = %.2f V\n', S_vsb(idx(900)), S_vsb(idx(1100)));
fprintf('Envelope: max = %.1f V, min = %.1f V\n', max(env), min(env));
fprintf('Power (1 ohm):  DSB-SC = %.1f W,  VSB = %.1f W\n', mean(s_dsb.^2), mean(s_vsb.^2));
fprintf('Recovered message max error = %.2e V\n', max(abs(vm_rec - vm)));