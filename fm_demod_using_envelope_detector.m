%% FM demodulation by a frequency discriminator (differentiator + envelope detector)
%  x_FM(t) = Ac cos(2*pi*fc*t + theta(t)),   theta(t) = 2*pi*kf * integral of s
%  Example: s(t) = 1 cos(2*pi*100t) V,  fc = 2 kHz,  kf = 500 Hz/V,  Ac = 2 V
%
%  Figure 1: message, phase, instantaneous frequency
%  Figure 2: the FM waveform (constant amplitude, varying cycle spacing)
%  Figure 3: envelope detector applied directly to FM (fails)
%  Figure 4: differentiator: FM -> AM conversion
%  Figure 5: envelope detector stages on the differentiator output, recovered message
%  Figure 6: spectra (FM, after differentiator, after envelope detector)
clc; clear; close all;

%% Parameters
Ac = 2;            % carrier amplitude (V), constant in FM
fc = 2000;         % carrier frequency (Hz)
fm = 100;          % message frequency (Hz)
Am = 1;            % message amplitude (V)
kf = 500;          % frequency sensitivity (Hz per volt)
fs = 400e3;        % sampling frequency (Hz)
T  = 0.02;         % 20 ms = 2 message cycles (whole cycles of fm and fc)
N  = round(fs*T);  % 8000 samples -> bin spacing = 1/T = 50 Hz
t  = (0:N-1)/fs;
fcut = 700;        % low-pass cutoff of the envelope detector (Hz)

df   = kf*Am;      % peak frequency deviation (Hz)      = 500 Hz
beta = df/fm;      % modulation index                   = 5
BW   = 2*(df+fm);  % Carson bandwidth (Hz)              = 1200 Hz

%% Colors (no black)
cRed    = [0.85 0.15 0.15];
cBlue   = [0.10 0.35 0.85];
cPurple = [0.55 0.20 0.70];
cGreen  = [0.00 0.60 0.25];
cOrange = [0.95 0.55 0.05];
cTeal   = [0.00 0.65 0.75];
cAxis   = [0.30 0.30 0.45];
boxBG   = [0.97 0.97 1.00];

%% Message, phase and instantaneous frequency
s         = Am*cos(2*pi*fm*t);                 % message
theta     = beta*sin(2*pi*fm*t);               % analytic integral: 2*pi*kf*int(s)
theta_num = 2*pi*kf*cumtrapz(t, s);            % numerical integral (check)
fi        = fc + kf*s;                         % instantaneous frequency (Hz)

%% Ideal differentiator H(f) = j*2*pi*f, applied in the frequency domain
fAxis = (0:N-1)*fs/N;
fAxis(fAxis > fs/2) = fAxis(fAxis > fs/2) - fs;
Hd = 1j*2*pi*fAxis;
Hd(N/2+1) = 0;                                 % Nyquist bin

fi_num = fc + real(ifft(fft(theta).*Hd))/(2*pi);   % fc + (1/2pi) d(theta)/dt

%% FM signal and the discriminator chain
x_fm      = Ac*cos(2*pi*fc*t + theta);                    % FM wave
dx        = real(ifft(fft(x_fm).*Hd));                    % differentiator output
A_env     = 2*pi*Ac*(fc + kf*s);                          % predicted amplitude of dx/dt
dx_theory = -A_env .* sin(2*pi*fc*t + theta);             % predicted dx/dt

rect   = abs(dx);                                         % rectifier
y      = lpf(rect, fcut, fs)*pi/2;                        % low-pass, x pi/2 -> envelope
fi_rec = y/(2*pi*Ac);                                     % recovered instantaneous frequency (Hz)
s_rec  = (fi_rec - fc)/kf;                                % recovered message (V)

% envelope detector applied directly to the FM wave (for comparison)
y_direct = lpf(abs(x_fm), fcut, fs)*pi/2;

rmse = @(x) sqrt(mean(x.^2));

%% ===== Figure 1: message, phase, instantaneous frequency =====
figure('Name','FM: message, phase, instantaneous frequency','Color','w','Position',[80 20 950 900]);
axs1 = gobjects(1,3);

axs1(1) = subplot(3,1,1);
h1 = plot(t*1e3, s, 'Color', cBlue, 'LineWidth', 2);
grid on; ylim([-1.6 1.6]); ylabel('Volts');
title(sprintf('Message  s(t) = A_m cos(2\\pi f_m t) = %g cos(2\\pi \\cdot %g t)', Am, fm));
legend(h1, {'s(t)'}, 'Location','eastoutside');

axs1(2) = subplot(3,1,2); hold on;
h1 = plot(t*1e3, theta, 'Color', cTeal, 'LineWidth', 2);
h2 = plot(t*1e3, theta_num, '--', 'Color', cOrange, 'LineWidth', 1.6);
grid on; ylim([-6.5 6.5]); ylabel('Radians');
title(sprintf('Phase  \\theta(t) = 2\\pi k_f \\int s(\\lambda) d\\lambda = \\beta sin(2\\pi f_m t),   \\beta = k_f A_m / f_m = %g', beta));
legend([h1 h2], {'analytic  \beta sin(2\pi f_m t)','numerical integral'}, 'Location','eastoutside');

axs1(3) = subplot(3,1,3); hold on;
h1 = plot(t*1e3, fi, 'Color', cGreen, 'LineWidth', 2);
h2 = plot(t*1e3, fi_num, '--', 'Color', cOrange, 'LineWidth', 1.6);
plot([0 T*1e3], [fc fc], ':', 'Color', cAxis, 'LineWidth', 1.2);
grid on; ylim([fc-df-350 fc+df+350]); xlabel('Time (ms)'); ylabel('Hz');
title(sprintf('Instantaneous frequency  f_i(t) = f_c + k_f s(t) = %g + %g cos(2\\pi \\cdot %g t)  Hz', fc, kf, fm));
text(10, fc+df+150, sprintf('f_c + \\Deltaf = %g Hz', fc+df), 'HorizontalAlignment','center','Color',cAxis);
text(5,  fc-df-150, sprintf('f_c - \\Deltaf = %g Hz', fc-df), 'HorizontalAlignment','center','Color',cAxis);
text(15, fc+70, sprintf('f_c = %g Hz', fc), 'HorizontalAlignment','center','Color',cAxis);
legend([h1 h2], {'f_c + k_f s(t)','f_c + (1/2\pi) d\theta/dt'}, 'Location','eastoutside');
style_axes(axs1, cAxis);

%% ===== Figure 2: the FM waveform =====
figure('Name','FM waveform','Color','w','Position',[100 20 950 900]);
axs2 = gobjects(1,3);
wins = {[0 20], [0 3], [4 7]};
ttl  = {'FM signal  x_{FM}(t) = A_c cos(2\pi f_c t + \theta(t)):  amplitude constant, cycle spacing varies', ...
        'Zoom 0-3 ms:  message at its positive peak \rightarrow highest frequency, cycles packed together', ...
        'Zoom 4-7 ms:  message at its negative peak \rightarrow lowest frequency, cycles spread out'};
for k = 1:3
    axs2(k) = subplot(3,1,k); hold on;
    idx = (t*1e3 >= wins{k}(1)) & (t*1e3 <= wins{k}(2));
    hM = plot(t(idx)*1e3, Ac*s(idx), ':', 'Color', cBlue, 'LineWidth', 1.8);
    hX = plot(t(idx)*1e3, x_fm(idx), 'Color', cPurple, 'LineWidth', 1.0);
    hA = plot(wins{k}, [ Ac  Ac], '--', 'Color', cOrange, 'LineWidth', 1.4);
    plot(wins{k}, [-Ac -Ac], '--', 'Color', cOrange, 'LineWidth', 1.4);
    grid on; xlim(wins{k}); ylim([-3.6 3.6]); ylabel('Volts');
    title(ttl{k});
    legend([hX hA hM], {'x_{FM}(t)','\pm A_c  (constant envelope)','A_c s(t)  (message, scaled)'}, ...
           'Location','eastoutside');
    ncyc = sum(diff(double(x_fm(idx) > 0)) == 1);         % positive-going zero crossings
    if k == 1
        text(10, 2.95, 'amplitude never changes: an envelope detector sees nothing', ...
             'HorizontalAlignment','center','Color',cAxis,'BackgroundColor',boxBG, ...
             'EdgeColor',cAxis,'Margin',3,'FontSize',9);
    elseif k == 2
        text(1.5, 2.95, {sprintf('s \\approx +1:  f_i \\approx %g Hz', fc+df), ...
                         sprintf('%d cycles in 3 ms', ncyc)}, ...
             'HorizontalAlignment','center','Color',cAxis,'BackgroundColor',boxBG, ...
             'EdgeColor',cAxis,'Margin',3,'FontSize',9);
    else
        text(5.5, 2.95, {sprintf('s \\approx -1:  f_i \\approx %g Hz', fc-df), ...
                         sprintf('%d cycles in 3 ms', ncyc)}, ...
             'HorizontalAlignment','center','Color',cAxis,'BackgroundColor',boxBG, ...
             'EdgeColor',cAxis,'Margin',3,'FontSize',9);
    end
end
xlabel('Time (ms)');
style_axes(axs2, cAxis);

%% ===== Figure 3: envelope detector applied directly to FM (fails) =====
figure('Name','Envelope detector on FM fails','Color','w','Position',[120 40 950 650]);
axs3 = gobjects(1,2);

axs3(1) = subplot(2,1,1); hold on;
hR = plot(t*1e3, abs(x_fm), 'Color', cPurple, 'LineWidth', 0.8);
hY = plot(t*1e3, y_direct, 'Color', cOrange, 'LineWidth', 2.2);
grid on; ylim([0 3]); ylabel('Volts');
title('Envelope detector applied directly to FM:  rectifier + low-pass (\times\pi/2) returns a constant A_c');
legend([hR hY], {'|x_{FM}(t)|  (rectified)','detector output = A_c'}, 'Location','eastoutside');

axs3(2) = subplot(2,1,2); hold on;
h1 = plot(t*1e3, s, 'Color', cBlue, 'LineWidth', 2.2);
h2 = plot(t*1e3, y_direct - Ac, '--', 'Color', cOrange, 'LineWidth', 2.0);
grid on; ylim([-1.6 1.6]); ylabel('Volts'); xlabel('Time (ms)');
title('Detector output minus DC vs the message we wanted:  a flat line, no message information');
legend([h1 h2], {'message s(t)','detector output - A_c'}, 'Location','eastoutside');
style_axes(axs3, cAxis);

%% ===== Figure 4: differentiator converts FM into AM =====
figure('Name','Differentiator: FM to AM','Color','w','Position',[140 20 950 900]);
axs4 = gobjects(1,3);

axs4(1) = subplot(3,1,1); hold on;
hD = plot(t*1e3, dx, 'Color', cPurple, 'LineWidth', 0.8);
hE = plot(t*1e3,  A_env, '--', 'Color', cOrange, 'LineWidth', 1.6);
plot(t*1e3, -A_env, '--', 'Color', cOrange, 'LineWidth', 1.6);
grid on; ylim([-38000 38000]); ylabel('V/s');
title('Differentiator output  dx/dt = -2\pi A_c [f_c + k_f s(t)] sin(2\pi f_c t + \theta(t)):  amplitude now follows the message');
text(0.2, 33500, sprintf('max = %.0f V/s  (s = +1)', max(A_env)), 'Color', cAxis, 'FontSize', 9);
text(5,   33500, sprintf('min = %.0f V/s  (s = -1)', min(A_env)), 'HorizontalAlignment','center', ...
     'Color', cAxis, 'FontSize', 9);
legend([hD hE], {'dx/dt','\pm 2\pi A_c [f_c + k_f s(t)]'}, 'Location','eastoutside');

axs4(2) = subplot(3,1,2); hold on;
idx = (t*1e3 <= 6);
hX = plot(t(idx)*1e3, x_fm(idx), 'Color', cBlue, 'LineWidth', 1.2);
hN = plot(t(idx)*1e3, dx(idx)/(2*pi*fc), 'Color', cRed, 'LineWidth', 1.2);
hB = plot(t(idx)*1e3,  Ac*(1 + (kf/fc)*s(idx)), '--', 'Color', cOrange, 'LineWidth', 1.6);
plot(t(idx)*1e3, -Ac*(1 + (kf/fc)*s(idx)), '--', 'Color', cOrange, 'LineWidth', 1.6);
grid on; xlim([0 6]); ylim([-3.6 3.6]); ylabel('Volts');
title('Zoom 0-6 ms, dx/dt scaled by 1/(2\pi f_c):  90^\circ phase lead and envelope A_c[1 + (k_f/f_c) s(t)]');
legend([hX hN hB], {'x_{FM}(t)','dx/dt / (2\pi f_c)','\pm A_c[1 + (k_f/f_c) s(t)]'}, ...
       'Location','eastoutside');

axs4(3) = subplot(3,1,3); hold on;
yl = [0 27000]; ylim(yl); xlim([0 4000]);
patch('Parent', axs4(3), 'XData', [fc-df fc+df fc+df fc-df], ...
      'YData', [yl(1) yl(1) yl(2) yl(2)], 'FaceColor', cGreen, 'FaceAlpha', 0.15, 'EdgeColor', 'none');
ff = 0:10:4000;
hG = plot(ff, 2*pi*ff, 'Color', cPurple, 'LineWidth', 2.2);
pts = [fc-df fc fc+df];
plot(pts, 2*pi*pts, 'o', 'MarkerSize', 8, 'MarkerFaceColor', cOrange, 'MarkerEdgeColor', cOrange);
for p = pts
    text(p, 2*pi*p + 2000, sprintf('%.0f', 2*pi*p), 'HorizontalAlignment','center', 'Color', cAxis);
end
text(fc, 2500, sprintf('FM band  f_c \\pm \\Deltaf\n(%g - %g Hz)', fc-df, fc+df), ...
     'HorizontalAlignment','center', 'Color', cGreen);
text(3000, 8000, sprintf('gain ratio  %g / %g = %.2f', fc+df, fc-df, (fc+df)/(fc-df)), ...
     'HorizontalAlignment','center', 'Color', cAxis, 'BackgroundColor', boxBG, ...
     'EdgeColor', cAxis, 'Margin', 3, 'FontSize', 9);
grid on; xlabel('Frequency (Hz)'); ylabel('|H(f)| (rad/s)');
title('Differentiator gain  |H(f)| = 2\pi f:  a higher instantaneous frequency gets a larger output amplitude');
legend(hG, {'|H(f)| = 2\pi f'}, 'Location','eastoutside');
style_axes(axs4, cAxis);

%% ===== Figure 5: envelope detector stages and recovery =====
figure('Name','Envelope detector and recovered message','Color','w','Position',[160 10 950 1000]);
axs5 = gobjects(1,4);

axs5(1) = subplot(4,1,1); hold on;
h1 = plot(t*1e3, rect, 'Color', cPurple, 'LineWidth', 0.8);
h2 = plot(t*1e3, A_env, '--', 'Color', cOrange, 'LineWidth', 1.6);
grid on; ylim([0 38000]); ylabel('V/s');
title('Step 1 - rectifier:  |dx/dt|  (negative half-cycles folded up)');
legend([h1 h2], {'|dx/dt|','2\pi A_c [f_c + k_f s(t)]'}, 'Location','eastoutside');

axs5(2) = subplot(4,1,2); hold on;
h1 = plot(t*1e3, y, 'Color', cOrange, 'LineWidth', 2.4);
h2 = plot(t*1e3, A_env, '--', 'Color', cBlue, 'LineWidth', 1.4);
grid on; ylim([0 38000]); ylabel('V/s');
title('Step 2 - low-pass (700 Hz) and \times\pi/2:   y(t) = 2\pi A_c [f_c + k_f s(t)]');
text(10, 34500, sprintf('%.0f V/s  (s = +1)', max(y)), 'HorizontalAlignment','center', 'Color', cAxis, 'FontSize', 9);
text(5,  23500, sprintf('%.0f V/s  (s = -1)', min(y)), 'HorizontalAlignment','center', 'Color', cAxis, 'FontSize', 9);
legend([h1 h2], {'detector output y(t)','predicted envelope'}, 'Location','eastoutside');

axs5(3) = subplot(4,1,3); hold on;
h1 = plot(t*1e3, s,     'Color', cBlue,  'LineWidth', 2.4);
h2 = plot(t*1e3, s_rec, '--', 'Color', cGreen, 'LineWidth', 1.8);
grid on; ylim([-1.6 1.6]); ylabel('Volts');
title(sprintf('Step 3 - remove DC and scale:  s_{rec} = [ y/(2\\pi A_c) - f_c ] / k_f       RMS error = %.1e V', ...
              rmse(s_rec - s)));
legend([h1 h2], {'original message','recovered message'}, 'Location','eastoutside');

axs5(4) = subplot(4,1,4); hold on;
h1 = plot(t*1e3, (s_rec - s)*1e3, 'Color', cRed, 'LineWidth', 1.4);
grid on; ylabel('mV'); xlabel('Time (ms)');
title('Recovery error  s_{rec}(t) - s(t)  (in millivolts)');
legend(h1, {'error'}, 'Location','eastoutside');
style_axes(axs5, cAxis);

%% ===== Figure 6: spectra =====
f  = (0:N/2-1)*fs/N;
sp = @(x) 2*abs(fft(x))/N;
S_fm = sp(x_fm);  S_fm = S_fm(1:N/2);
S_dx = sp(dx);    S_dx = S_dx(1:N/2);
S_y  = sp(y);     S_y  = S_y(1:N/2);   S_y(1) = S_y(1)/2;      % DC bin is not doubled
n    = -8:8;
fn   = fc + n*fm;

figure('Name','FM spectra','Color','w','Position',[180 10 950 950]);
axs6 = gobjects(1,3);

% --- FM spectrum ---
axs6(1) = subplot(3,1,1); hold on;
yl = [0 0.8]; ylim(yl); xlim([500 3500]);
patch('Parent', axs6(1), 'XData', [fc-BW/2 fc+BW/2 fc+BW/2 fc-BW/2], ...
      'YData', [yl(1) yl(1) yl(2) yl(2)], 'FaceColor', cGreen, 'FaceAlpha', 0.12, 'EdgeColor', 'none');
h1 = stem(f, S_fm, 'Color', cPurple, 'LineWidth', 1.8, 'Marker', 'o', ...
          'MarkerFaceColor', cPurple, 'MarkerSize', 4);
h2 = plot(fn, Ac*abs(besselj(n, beta)), 'x', 'Color', cOrange, 'MarkerSize', 9, 'LineWidth', 1.6);
grid on; ylabel('Amplitude (V)');
title(sprintf('FM spectrum (\\beta = %g):  lines at f_c \\pm n f_m of height A_c|J_n(\\beta)|,   Carson BW = 2(\\Deltaf + f_m) = %g Hz', ...
              beta, BW));
text(fc, 0.72, sprintf('Carson band  %g - %g Hz', fc-BW/2, fc+BW/2), 'HorizontalAlignment','center', 'Color', cGreen);
legend([h1 h2], {'FFT of x_{FM}','A_c|J_n(\beta)|  (theory)'}, 'Location','eastoutside');

% --- spectrum after differentiator ---
axs6(2) = subplot(3,1,2); hold on;
xlim([500 3500]); ylim([0 9000]);
h1 = stem(f, S_dx, 'Color', cRed, 'LineWidth', 1.8, 'Marker', 'o', ...
          'MarkerFaceColor', cRed, 'MarkerSize', 4);
h2 = plot(fn, 2*pi*fn*Ac.*abs(besselj(n, beta)), 'x', 'Color', cOrange, 'MarkerSize', 9, 'LineWidth', 1.6);
grid on; ylabel('Amplitude (V/s)');
title('After the differentiator:  every line is scaled by 2\pi f, so upper sidebands grow and lower ones shrink (= AM)');
legend([h1 h2], {'FFT of dx/dt','2\pi f A_c|J_n(\beta)|  (theory)'}, 'Location','eastoutside');

% --- spectrum after envelope detector ---
axs6(3) = subplot(3,1,3); hold on;
xlim([0 1000]); ylim([0 30000]);
h1 = stem(f, S_y, 'Color', cBlue, 'LineWidth', 2.2, 'Marker', 'o', ...
          'MarkerFaceColor', cBlue, 'MarkerSize', 6);
grid on; xlabel('Frequency (Hz)'); ylabel('Amplitude (V/s)');
title('After the envelope detector:  DC term 2\pi A_c f_c  plus the message tone 2\pi A_c k_f A_m at f_m');
text(0,  S_y(1)   + 2800, sprintf('DC = 2\\pi A_c f_c = %.0f', 2*pi*Ac*fc), ...
     'Color', cAxis, 'FontSize', 9);
text(fm, S_y(1+round(fm*T)) + 2800, sprintf('100 Hz:  2\\pi A_c k_f A_m = %.0f', 2*pi*Ac*kf*Am), ...
     'HorizontalAlignment','left', 'Color', cAxis, 'FontSize', 9);
legend(h1, {'FFT of y(t)'}, 'Location','eastoutside');
style_axes(axs6, cAxis);

%% Print check values
fprintf('Peak deviation = %g Hz,  beta = %g,  Carson bandwidth = %g Hz\n', df, beta, BW);
fprintf('Equivalent AM index seen by the envelope detector: k_f A_m / f_c = %.2f\n', df/fc);
fprintf('Direct envelope detector on FM: mean = %.3f V,  max deviation from A_c = %.2e V\n', ...
        mean(y_direct), max(abs(y_direct - Ac)));
fprintf('Differentiator output amplitude: max = %.0f, min = %.0f V/s  (theory %.0f, %.0f)\n', ...
        max(y), min(y), 2*pi*Ac*(fc+df), 2*pi*Ac*(fc-df));
fprintf('Numerical vs analytic dx/dt: max error = %.2e V/s\n', max(abs(dx - dx_theory)));
fprintf('Recovered message RMS error = %.2e V\n', rmse(s_rec - s));

%% ---------------- local functions ----------------
function y = lpf(x, fcut, fs)
% Ideal low-pass filter applied in the frequency domain.
    N = length(x);
    f = (0:N-1)*fs/N;
    f(f > fs/2) = f(f > fs/2) - fs;
    y = real(ifft(fft(x) .* (abs(f) <= fcut)));
end

function style_axes(axs, cAxis)
% Dark slate axes, grid and text so nothing is black.
    for ax = axs
        set(ax, 'XColor', cAxis, 'YColor', cAxis, 'GridColor', cAxis, 'FontSize', 10);
        ax.Title.Color  = cAxis;
        ax.XLabel.Color = cAxis;
        ax.YLabel.Color = cAxis;
    end
end