%% SSB modulation by the phase-shift (Hartley) method
%  vm = 4cos(2*pi*100t), vc = 10cos(2*pi*1000t)
%  USB = 1/2 [ vm*vc - vm_hat*vc_hat ]      LSB = 1/2 [ vm*vc + vm_hat*vc_hat ]
%  vm_hat, vc_hat = signals shifted by -90 degrees
clc; clear; close all;

%% Parameters
Vc = 10;  fc = 1000;
Vm = 4;   fm = 100;

fs = 100e3;                      % sampling frequency
T  = 0.02;                       % 20 ms = whole cycles of fm and fc
N  = round(fs*T);                % 2000 samples -> bin spacing = 1/T = 50 Hz
t  = (0:N-1)/fs;

%% Signals
vm  = Vm*cos(2*pi*fm*t);         % message
vmh = hilbert_fft(vm);           % message shifted by -90 deg  (= Vm*sin(wm t))
vc  = Vc*cos(2*pi*fc*t);         % carrier
vch = Vc*sin(2*pi*fc*t);         % carrier shifted by -90 deg  (cos -> sin)

p1 = vm  .* vc;                  % upper branch
p2 = vmh .* vch;                 % lower branch

s_dsb = p1;                      % DSB-SC reference (for comparison)
s_usb = 0.5*(p1 - p2);           % upper sideband: 20cos(2*pi*1100t)
s_lsb = 0.5*(p1 + p2);           % lower sideband: 20cos(2*pi*900t)

%% Colors (no black)
cRed    = [0.85 0.15 0.15];
cBlue   = [0.10 0.35 0.85];
cTeal   = [0.00 0.65 0.75];
cPurple = [0.55 0.20 0.70];
cGreen  = [0.00 0.60 0.25];
cOrange = [0.95 0.55 0.05];
cAxis   = [0.30 0.30 0.45];

%% Figure 1: time domain
figure('Name','SSB time domain','Color','w','Position',[100 50 900 850]);

ax1 = subplot(4,1,1);
plot(t*1e3, vm,  'Color', cBlue, 'LineWidth', 1.8); hold on;
plot(t*1e3, vmh, 'Color', cTeal, 'LineWidth', 1.8);
grid on; ylim([-6 6]);
title('Message v_m(t) = 4cos(\omega_m t)  and its -90\circ shifted version 4sin(\omega_m t)');
ylabel('Volts'); legend('v_m','v_m shifted','Location','eastoutside');

ax2 = subplot(4,1,2);
plot(t*1e3, vc,  'Color', cRed,    'LineWidth', 1.0); hold on;
plot(t*1e3, vch, 'Color', cOrange, 'LineWidth', 1.0);
grid on; xlim([0 10]); ylim([-14 14]);
title('Carrier 10cos(\omega_c t)  and its -90\circ shifted version 10sin(\omega_c t)   (first 10 ms)');
ylabel('Volts'); legend('v_c','v_c shifted','Location','eastoutside');

ax3 = subplot(4,1,3);
plot(t*1e3, p1, 'Color', cPurple, 'LineWidth', 0.8); hold on;
plot(t*1e3, p2, 'Color', cGreen,  'LineWidth', 0.8);
grid on; xlim([0 10]); ylim([-45 45]);
title('Branch outputs:  upper = v_m v_c,   lower = shifted v_m \cdot shifted v_c   (first 10 ms)');
ylabel('Volts'); legend('upper','lower','Location','eastoutside');

ax4 = subplot(4,1,4);
plot(t*1e3, s_usb, 'Color', cPurple, 'LineWidth', 1.2); hold on;
yline( 20, '--', 'Color', cOrange, 'LineWidth', 1.4);
yline(-20, '--', 'Color', cOrange, 'LineWidth', 1.4);
grid on; ylim([-30 30]);
title('SSB (USB) output = 20cos(2\pi \cdot 1100t):  constant envelope, a single tone');
xlabel('Time (ms)'); ylabel('Volts');

for ax = [ax1 ax2 ax3 ax4]
    set(ax, 'XColor', cAxis, 'YColor', cAxis, 'GridColor', cAxis, 'FontSize', 10);
    ax.Title.Color = cAxis;  ax.XLabel.Color = cAxis;  ax.YLabel.Color = cAxis;
end

%% Figure 2: spectra (single-sided, exact bins -> no leakage)
f  = (0:N/2-1)*fs/N;
sp = @(x) 2*abs(fft(x))/N;
S_dsb = sp(s_dsb);  S_dsb = S_dsb(1:N/2);
S_usb = sp(s_usb);  S_usb = S_usb(1:N/2);
S_lsb = sp(s_lsb);  S_lsb = S_lsb(1:N/2);
idx = @(fx) find(abs(f - fx) < 1e-6);

figure('Name','SSB spectra','Color','w','Position',[150 80 900 800]);

ax5 = subplot(3,1,1);
stem(f, S_dsb, 'Color', cBlue, 'LineWidth', 2, 'Marker', 'o', ...
     'MarkerFaceColor', cBlue, 'MarkerSize', 6);
grid on; xlim([0 2000]); ylim([0 28]);
title('DSB-SC: both sidebands');
ylabel('Amplitude (V)');
text(fc-fm, 20+2.2, sprintf('LSB\n900 Hz, 20 V'),  'HorizontalAlignment','center','Color',cAxis);
text(fc+fm, 20+2.2, sprintf('USB\n1100 Hz, 20 V'), 'HorizontalAlignment','center','Color',cAxis);

ax6 = subplot(3,1,2);
stem(f, S_usb, 'Color', cPurple, 'LineWidth', 2, 'Marker', 'o', ...
     'MarkerFaceColor', cPurple, 'MarkerSize', 6);
grid on; xlim([0 2000]); ylim([0 28]);
title('SSB (USB): lower sideband cancelled by the -90\circ branch');
ylabel('Amplitude (V)');
text(fc+fm, 20+2.2, sprintf('USB\n1100 Hz, 20 V'), 'HorizontalAlignment','center','Color',cAxis);
text(fc-fm, 4, 'cancelled', 'HorizontalAlignment','center','Color',cOrange);

ax7 = subplot(3,1,3);
stem(f, S_lsb, 'Color', cGreen, 'LineWidth', 2, 'Marker', 'o', ...
     'MarkerFaceColor', cGreen, 'MarkerSize', 6);
grid on; xlim([0 2000]); ylim([0 28]);
title('SSB (LSB): sign of the subtraction changed to addition');
xlabel('Frequency (Hz)'); ylabel('Amplitude (V)');
text(fc-fm, 20+2.2, sprintf('LSB\n900 Hz, 20 V'), 'HorizontalAlignment','center','Color',cAxis);
text(fc+fm, 4, 'cancelled', 'HorizontalAlignment','center','Color',cOrange);

for ax = [ax5 ax6 ax7]
    set(ax, 'XColor', cAxis, 'YColor', cAxis, 'GridColor', cAxis, 'FontSize', 10);
    ax.Title.Color = cAxis;  ax.XLabel.Color = cAxis;  ax.YLabel.Color = cAxis;
end

%% Check values
ideal_usb = 20*cos(2*pi*1100*t);
ideal_lsb = 20*cos(2*pi*900*t);
fprintf('USB: max error vs 20cos(2pi*1100t) = %.2e V\n', max(abs(s_usb - ideal_usb)));
fprintf('LSB: max error vs 20cos(2pi*900t)  = %.2e V\n', max(abs(s_lsb - ideal_lsb)));
fprintf('USB: unwanted 900 Hz line          = %.2e V\n', S_usb(idx(900)));
fprintf('Power (1 ohm):  DSB-SC = %.1f W,  SSB = %.1f W\n', mean(s_dsb.^2), mean(s_usb.^2));

%% Local function: Hilbert transform via FFT (gives the -90 deg shifted signal)
%  Same as imag(hilbert(x)) from the Signal Processing Toolbox.
function xh = hilbert_fft(x)
    N = length(x);
    X = fft(x);
    h = zeros(1, N);
    if mod(N, 2) == 0
        h([1, N/2+1]) = 1;
        h(2:N/2)      = 2;
    else
        h(1)          = 1;
        h(2:(N+1)/2)  = 2;
    end
    xh = imag(ifft(X .* h));
end