%% DSB-FC (standard AM) spectrum
%  vc = 10cos(2*pi*1000t), vm = 4cos(2*pi*100t)
clc; clear; close all;

%% Parameters
Vc = 10;  fc = 1000;
Vm = 4;   fm = 100;
m  = Vm/Vc;

fs = 100e3;                    % sampling frequency
T  = 0.02;                     % 20 ms = whole number of cycles of fm and fc
N  = round(fs*T);              % 2000 samples -> bin spacing = 1/T = 50 Hz
t  = (0:N-1)/fs;

%% Signals
vm    = Vm*cos(2*pi*fm*t);
vc    = Vc*cos(2*pi*fc*t);
A     = Vc + vm;                       % amplitude
s_fc  = A .* cos(2*pi*fc*t);           % DSB-FC (AM): carrier present
s_sc  = vm .* vc;                      % DSB-SC: no carrier (for comparison)

%% Single-sided spectra (exact bins, so no leakage)
f     = (0:N/2-1)*fs/N;
S_fc  = 2*abs(fft(s_fc))/N;  S_fc = S_fc(1:N/2);
S_sc  = 2*abs(fft(s_sc))/N;  S_sc = S_sc(1:N/2);

%% Colors (no black)
cPurple = [0.55 0.20 0.70];
cGreen  = [0.00 0.60 0.25];
cOrange = [0.95 0.55 0.05];
cBlue   = [0.10 0.35 0.85];
cAxis   = [0.30 0.30 0.45];

%% Plot
figure('Name','DSB-FC spectrum','Color','w','Position',[100 100 900 650]);

% --- DSB-FC ---
ax1 = subplot(2,1,1);
hold on;
stem(f, S_fc, 'Color', cPurple, 'LineWidth', 2, 'Marker', 'o', ...
     'MarkerFaceColor', cPurple, 'MarkerSize', 6);
grid on;
xlim([0 2000]); ylim([0 13]);
title('DSB-FC (AM) spectrum:  s(t) = [10 + 4cos(2\pi \cdot 100t)] cos(2\pi \cdot 1000t)');
ylabel('Amplitude (V)');
text(fc,    Vc     + 0.9, sprintf('Carrier\n%d Hz, %.0f V', fc, Vc), ...
     'HorizontalAlignment','center','Color',cAxis);
text(fc-fm, m*Vc/2 + 0.9, sprintf('LSB\n%d Hz, %.0f V', fc-fm, m*Vc/2), ...
     'HorizontalAlignment','center','Color',cAxis);
text(fc+fm, m*Vc/2 + 0.9, sprintf('USB\n%d Hz, %.0f V', fc+fm, m*Vc/2), ...
     'HorizontalAlignment','center','Color',cAxis);

% bandwidth marker
plot([fc-fm fc+fm], [-0.0 -0.0], '-', 'Color', cOrange, 'LineWidth', 3);
text(fc, 5.5, sprintf('BW = 2f_m = %d Hz', 2*fm), ...
     'HorizontalAlignment','center','Color',cOrange);

% --- DSB-SC comparison ---
ax2 = subplot(2,1,2);
stem(f, S_sc, 'Color', cBlue, 'LineWidth', 2, 'Marker', 'o', ...
     'MarkerFaceColor', cBlue, 'MarkerSize', 6);
grid on;
xlim([0 2000]); ylim([0 26]);
title('For comparison, DSB-SC spectrum (no carrier):  s(t) = 40cos(2\pi \cdot 100t) cos(2\pi \cdot 1000t)');
xlabel('Frequency (Hz)'); ylabel('Amplitude (V)');

%% Style axes so nothing is black
for ax = [ax1 ax2]
    set(ax, 'XColor', cAxis, 'YColor', cAxis, 'GridColor', cAxis, 'FontSize', 10);
    ax.Title.Color  = cAxis;
    ax.XLabel.Color = cAxis;
    ax.YLabel.Color = cAxis;
end

%% Print check values
fprintf('DSB-FC:  carrier %.2f V, sidebands %.2f V each\n', ...
        S_fc(f==fc), S_fc(f==fc-fm));
fprintf('DSB-SC:  carrier %.2f V, sidebands %.2f V each\n', ...
        S_sc(f==fc), S_sc(f==fc-fm));