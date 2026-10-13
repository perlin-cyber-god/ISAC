%% FM demodulation with a Phase-Locked Loop (PLL)
%  Input :  x(t) = Ac cos(2*pi*fc*t + theta(t)),   theta(t) = 2*pi*kf * integral of s
%  Loop  :  multiplier (phase detector) -> low-pass -> PI loop filter -> VCO (fed back)
%  When locked, the VCO phase phi(t) follows theta(t), so the VCO control voltage
%  is proportional to the message:   v_c(t) = (kf/kv) s(t)
%
%  Example: s(t) = cos(2*pi*100t) V, fc = 10 kHz, kf = 500 Hz/V, Ac = 2 V
%
%  Figure 1: input FM and VCO output (acquisition, then quadrature lock)
%  Figure 2: phase detector (multiplier output, low-passed error, S-curve)
%  Figure 3: loop tracking (phase, phase error, frequency)
%  Figure 4: demodulated output (control voltage, recovered message, error)
%  Figure 5: spectra (input, VCO output, recovered message)
%  Figure 6: effect of the loop bandwidth
clc; clear; close all;

%% Parameters
Ac = 2;            % input carrier amplitude (V)
fc = 10e3;         % carrier frequency (Hz)  (high enough that 2fc is easy to filter)
fm = 100;          % message frequency (Hz)
Am = 1;            % message amplitude (V)
kf = 500;          % FM transmitter sensitivity (Hz per volt)
kv = 500;          % VCO sensitivity (Hz per volt)
Av = 1;            % VCO output amplitude (V)
fn = 800;          % loop natural frequency (Hz)
zeta = 1/sqrt(2);  % loop damping factor
fpd  = 8e3;        % phase-detector low-pass corner (Hz), two cascaded one-pole sections
fs = 400e3;        % sampling frequency (Hz)
T  = 0.04;         % 40 ms = 4 message cycles
N  = round(fs*T);
t  = (0:N-1)/fs;

df   = kf*Am;      % peak frequency deviation (Hz)
beta = df/fm;      % modulation index
Kd   = Ac*Av/2;    % phase-detector gain (V/rad)
wm   = 2*pi*fm;  wn = 2*pi*fn;

%% Colors (no black)
cRed    = [0.85 0.15 0.15];
cBlue   = [0.10 0.35 0.85];
cPurple = [0.55 0.20 0.70];
cGreen  = [0.00 0.60 0.25];
cOrange = [0.95 0.55 0.05];
cTeal   = [0.00 0.65 0.75];
cAxis   = [0.30 0.30 0.45];
boxBG   = [0.97 0.97 1.00];
rmse    = @(x) sqrt(mean(x.^2));

%% Input FM signal
s     = Am*cos(2*pi*fm*t);                 % message
theta = beta*sin(2*pi*fm*t);               % 2*pi*kf * integral of s
fi    = fc + kf*s;                         % instantaneous frequency (Hz)
x     = Ac*cos(2*pi*fc*t + theta);         % FM input

%% Run the PLL
out   = run_pll(x, t, fs, fc, kv, Kd, fn, zeta, fpd, Av);
err   = theta - out.phi;                            % true phase error (rad)
vc_f  = zp_lp(out.vc, 1000, fs);                    % control voltage, 1 kHz zero-phase low-pass
s_rec = zp_lp(out.vc*(kv/kf), 1000, fs);            % recovered message  s = vc * kv/kf
fvco  = fc + kv*vc_f;                               % VCO frequency (Hz)

% predictions from the linear loop model
He_pred  = wm^2 / abs(wn^2 - wm^2 + 1j*2*zeta*wn*wm);   % error transfer at f_m
err_pred = beta*He_pred;                                 % predicted peak phase error (rad)
Hpll     = (wn^2 + 1j*2*zeta*wn*wm) / (wn^2 - wm^2 + 1j*2*zeta*wn*wm);   % closed-loop H(j*wm)

% acquisition (lock) time: last instant the phase error exceeds 0.2 rad
ib = find(abs(err) > 0.2, 1, 'last');
if isempty(ib), t_lock = 0; else, t_lock = t(ib)*1e3; end      % ms

%% ===== Figure 1: input FM and VCO output =====
figure('Name','PLL: input and VCO waveforms','Color','w','Position',[80 20 950 900]);
axs1 = gobjects(1,3);

axs1(1) = subplot(3,1,1); hold on;
hX = plot(t*1e3, x, 'Color', cPurple, 'LineWidth', 0.5);
hA = plot([0 T*1e3], [ Ac  Ac], '--', 'Color', cOrange, 'LineWidth', 1.4);
plot([0 T*1e3], [-Ac -Ac], '--', 'Color', cOrange, 'LineWidth', 1.4);
hM = plot(t*1e3, Ac*s, 'Color', cBlue, 'LineWidth', 2.0);
grid on; ylim([-3.2 3.2]); ylabel('Volts');
title('FM input  x(t) = A_c cos(2\pi f_c t + \theta(t)):  constant amplitude (shown filled: 10 kHz carrier)');
legend([hX hA hM], {'x(t)','\pm A_c','A_c s(t)  (message, scaled)'}, 'Location','eastoutside');

wins = {[0 1], [30 31]};
ttl  = {'Zoom 0-1 ms  (acquisition):  the VCO starts at f_c while the input is at f_c + 500 Hz, so the loop must pull in', ...
        'Zoom 30-31 ms  (locked):  same frequency as the input and a constant 90^\circ phase offset (quadrature)'};
note = {'VCO starts at f_c = 10000 Hz,  input is at 10500 Hz  (s(0) = +1)', ...
        'v(t) = -A_v sin(2\pi f_c t + \phi)  \approx  input shifted by 90^\circ when \phi \approx \theta'};
for k = 1:2
    axs1(k+1) = subplot(3,1,k+1); hold on;
    idx = (t*1e3 >= wins{k}(1)) & (t*1e3 <= wins{k}(2));
    h1 = plot(t(idx)*1e3, x(idx)/Ac,      'Color', cPurple, 'LineWidth', 1.6);
    h2 = plot(t(idx)*1e3, out.v(idx)/Av,  'Color', cTeal,   'LineWidth', 1.6);
    grid on; xlim(wins{k}); ylim([-1.7 1.7]); ylabel('Normalised');
    title(ttl{k});
    text(mean(wins{k}), 1.4, note{k}, 'HorizontalAlignment','center', 'Color', cAxis, ...
         'BackgroundColor', boxBG, 'EdgeColor', cAxis, 'Margin', 3, 'FontSize', 9);
    legend([h1 h2], {'input x(t)/A_c','VCO output v(t)/A_v'}, 'Location','eastoutside');
end
xlabel('Time (ms)');
style_axes(axs1, cAxis);

%% ===== Figure 2: phase detector =====
figure('Name','PLL: phase detector','Color','w','Position',[100 20 950 900]);
axs2 = gobjects(1,3);

axs2(1) = subplot(3,1,1); hold on;
idx = (t*1e3 >= 30) & (t*1e3 <= 31);
h1 = plot(t(idx)*1e3, out.pd(idx), 'Color', cPurple, 'LineWidth', 1.2);
h2 = plot(t(idx)*1e3, out.e(idx),  'Color', cGreen,  'LineWidth', 2.2);
h3 = plot(t(idx)*1e3, Kd*sin(err(idx)), '--', 'Color', cOrange, 'LineWidth', 1.6);
grid on; xlim([30 31]); ylim([-1.5 1.5]); ylabel('Volts');
title('Multiplier output  x(t)v(t) = -K_d sin(4\pi f_c t + \theta + \phi) + K_d sin(\theta - \phi),    K_d = A_c A_v / 2 = 1 V');
legend([h1 h2 h3], {'x(t) v(t)  (raw)','after low-pass  e(t)','K_d sin(\theta - \phi)'}, 'Location','eastoutside');

axs2(2) = subplot(3,1,2); hold on;
h1 = plot(t*1e3, out.e, 'Color', cGreen, 'LineWidth', 1.6);
h2 = plot(t*1e3, Kd*sin(err), '--', 'Color', cOrange, 'LineWidth', 1.4);
grid on; ylim([-1.3 1.3]); ylabel('Volts');
title('After the low-pass:  e(t) \approx K_d sin(\theta - \phi)   (2f_c term removed; large only during acquisition)');
legend([h1 h2], {'e(t)  (simulated)','K_d sin(\theta - \phi)'}, 'Location','eastoutside');
xlabel('Time (ms)');

axs2(3) = subplot(3,1,3); hold on;
dd = linspace(-pi, pi, 400);
h1 = plot(dd, Kd*sin(dd), 'Color', cPurple, 'LineWidth', 2.2);
h2 = plot(dd, Kd*dd, '--', 'Color', cOrange, 'LineWidth', 1.4);
errw = angle(exp(1j*err));                     % phase error wrapped to (-pi, pi]
sel_tr = find(t <  0.01);   sel_ss = find(t >= 0.01);
h3 = plot(errw(sel_tr(1:10:end)), out.e(sel_tr(1:10:end)), '.', 'Color', cRed,   'MarkerSize', 8);
h4 = plot(errw(sel_ss(1:10:end)), out.e(sel_ss(1:10:end)), '.', 'Color', cGreen, 'MarkerSize', 8);
grid on; xlim([-pi pi]); ylim([-1.4 1.4]);
xticks(-pi:pi/2:pi); xticklabels({'-\pi','-\pi/2','0','\pi/2','\pi'});
xlabel('Phase error  \theta - \phi  (rad)'); ylabel('e (V)');
title('Phase-detector S-curve:  e = K_d sin(\theta - \phi) \approx K_d (\theta - \phi)  for small errors');
text(0.3, -0.9, sprintf('locked: |error| \\leq %.2f rad', max(abs(err(sel_ss)))), ...
     'Color', cAxis, 'BackgroundColor', boxBG, 'EdgeColor', cAxis, 'Margin', 3, 'FontSize', 9);
legend([h1 h2 h3 h4], {'K_d sin(\Delta\phi)','K_d \Delta\phi  (linear model)', ...
                       'simulated, 0-10 ms (acquisition)','simulated, 10-40 ms (locked)'}, ...
       'Location','eastoutside');
style_axes(axs2, cAxis);

%% ===== Figure 3: loop tracking =====
figure('Name','PLL: loop tracking','Color','w','Position',[120 20 950 900]);
axs3 = gobjects(1,3);

axs3(1) = subplot(3,1,1); hold on;
h1 = plot(t*1e3, theta,   'Color', cBlue,   'LineWidth', 2.4);
h2 = plot(t*1e3, out.phi, '--', 'Color', cOrange, 'LineWidth', 1.8);
grid on; ylim([-6.5 6.5]); ylabel('Radians');
title(sprintf('VCO phase  \\phi(t)  follows the input phase  \\theta(t) = \\beta sin(2\\pi f_m t),   \\beta = %g', beta));
legend([h1 h2], {'input phase \theta(t)','VCO phase \phi(t)'}, 'Location','eastoutside');

axs3(2) = subplot(3,1,2); hold on;
yl = 1.2*[min(err) max(err)];  ylim(yl);
patch('Parent', axs3(2), 'XData', [0 t_lock t_lock 0], 'YData', [yl(1) yl(1) yl(2) yl(2)], ...
      'FaceColor', cRed, 'FaceAlpha', 0.15, 'EdgeColor', 'none');
h1 = plot(t*1e3, err, 'Color', cRed, 'LineWidth', 1.6);
h2 = plot([0 T*1e3], [ err_pred  err_pred], '--', 'Color', cTeal, 'LineWidth', 1.4);
plot([0 T*1e3], [-err_pred -err_pred], '--', 'Color', cTeal, 'LineWidth', 1.4);
grid on; ylabel('Radians');
title(sprintf('Phase error  \\theta - \\phi:  pulls in within %.2f ms, then stays near zero', t_lock));
text(25, 0.6*yl(2), sprintf('predicted steady-state peak  \\approx \\beta (f_m/f_n)^2 = %.3f rad', err_pred), ...
     'HorizontalAlignment','center', 'Color', cAxis, 'BackgroundColor', boxBG, ...
     'EdgeColor', cAxis, 'Margin', 3, 'FontSize', 9);
legend([h1 h2], {'\theta - \phi','\pm predicted peak'}, 'Location','eastoutside');

axs3(3) = subplot(3,1,3); hold on;
h1 = plot(t*1e3, fi,   'Color', cGreen,  'LineWidth', 2.2);
h2 = plot(t*1e3, fvco, '--', 'Color', cOrange, 'LineWidth', 1.8);
plot([0 T*1e3], [fc fc], ':', 'Color', cAxis, 'LineWidth', 1.2);
grid on; ylim([fc-df-300 fc+df+300]); ylabel('Hz'); xlabel('Time (ms)');
title('Frequencies:  input  f_i = f_c + k_f s(t)   vs   VCO  f_c + k_v v_c(t)   (v_c low-passed at 1 kHz)');
legend([h1 h2], {'input f_c + k_f s(t)','VCO f_c + k_v v_c(t)'}, 'Location','eastoutside');
style_axes(axs3, cAxis);

%% ===== Figure 4: demodulated output =====
idx_ss = (t >= 0.01);
figure('Name','PLL: demodulated output','Color','w','Position',[140 20 950 900]);
axs4 = gobjects(1,3);

axs4(1) = subplot(3,1,1); hold on;
h1 = plot(t*1e3, out.vc, 'Color', cTeal,  'LineWidth', 0.8);
h2 = plot(t*1e3, vc_f,   'Color', cGreen, 'LineWidth', 2.0);
h3 = plot(t*1e3, (kf/kv)*s, '--', 'Color', cBlue, 'LineWidth', 1.6);
grid on; ylim([-2 2]); ylabel('Volts');
title('VCO control voltage:  v_c(t) = (k_f / k_v) s(t)   (the VCO tracks the input, so its control voltage is the message)');
legend([h1 h2 h3], {'v_c(t)  (raw, with 2f_c ripple)','v_c low-passed (1 kHz)','(k_f/k_v) s(t)  (ideal)'}, ...
       'Location','eastoutside');

axs4(2) = subplot(3,1,2); hold on;
h1 = plot(t*1e3, s,     'Color', cBlue,  'LineWidth', 2.4);
h2 = plot(t*1e3, s_rec, '--', 'Color', cGreen, 'LineWidth', 1.8);
grid on; ylim([-1.6 1.6]); ylabel('Volts');
title('Recovered message:  s_{rec}(t) = (k_v / k_f) v_c(t)   after a 1 kHz zero-phase low-pass');
legend([h1 h2], {'original message','recovered (PLL)'}, 'Location','eastoutside');

axs4(3) = subplot(3,1,3); hold on;
yl = [-1 1]*max(abs(s_rec - s))*1.1;  ylim(yl*1e3);
patch('Parent', axs4(3), 'XData', [0 t_lock t_lock 0], 'YData', [yl(1) yl(1) yl(2) yl(2)]*1e3, ...
      'FaceColor', cRed, 'FaceAlpha', 0.15, 'EdgeColor', 'none');
h1 = plot(t*1e3, (s_rec - s)*1e3, 'Color', cRed, 'LineWidth', 1.4);
grid on; ylabel('mV'); xlabel('Time (ms)');
title(sprintf('Recovery error  s_{rec} - s   (shaded = acquisition);   locked-state RMS error = %.1f mV', ...
              rmse(s_rec(idx_ss) - s(idx_ss))*1e3));
legend(h1, {'error (mV)'}, 'Location','eastoutside');
style_axes(axs4, cAxis);

%% ===== Figure 5: spectra (locked segment 10-40 ms = 3 whole message cycles) =====
seg  = idx_ss;
Ns   = sum(seg);
fseg = (0:Ns/2-1)*fs/Ns;
spf  = @(y) 2*abs(fft(y))/Ns;
S_in  = spf(x(seg));                     S_in  = S_in(1:Ns/2);
S_vco = spf(out.v(seg))*(Ac/Av);         S_vco = S_vco(1:Ns/2);
S_rec = spf(s_rec(seg));                 S_rec = S_rec(1:Ns/2);
nn = -8:8;   fn_lines = fc + nn*fm;

figure('Name','PLL: spectra','Color','w','Position',[160 20 950 900]);
axs5 = gobjects(1,3);

axs5(1) = subplot(3,1,1); hold on;
h1 = stem(fseg, S_in, 'Color', cPurple, 'LineWidth', 1.8, 'Marker', 'o', ...
          'MarkerFaceColor', cPurple, 'MarkerSize', 4);
h2 = plot(fn_lines, Ac*abs(besselj(nn, beta)), 'x', 'Color', cOrange, 'MarkerSize', 9, 'LineWidth', 1.6);
grid on; xlim([fc-1500 fc+1500]); ylabel('Amplitude (V)');
title(sprintf('Input FM spectrum (\\beta = %g):  lines at f_c \\pm n f_m with height A_c|J_n(\\beta)|', beta));
legend([h1 h2], {'FFT of x(t)','A_c|J_n(\beta)|  (theory)'}, 'Location','eastoutside');

axs5(2) = subplot(3,1,2); hold on;
h1 = stem(fseg, S_vco, 'Color', cTeal, 'LineWidth', 1.8, 'Marker', 'o', ...
          'MarkerFaceColor', cTeal, 'MarkerSize', 4);
h2 = plot(fn_lines, Ac*abs(besselj(nn, beta)), 'x', 'Color', cOrange, 'MarkerSize', 9, 'LineWidth', 1.6);
grid on; xlim([fc-1500 fc+1500]); ylabel('Amplitude (V)');
title('VCO output spectrum (scaled by A_c/A_v):  the locked VCO regenerates a clean copy of the FM wave');
legend([h1 h2], {'FFT of v(t)','A_c|J_n(\beta)|  (theory)'}, 'Location','eastoutside');

axs5(3) = subplot(3,1,3); hold on;
h1 = stem(fseg, S_rec, 'Color', cBlue, 'LineWidth', 2.2, 'Marker', 'o', ...
          'MarkerFaceColor', cBlue, 'MarkerSize', 6);
grid on; xlim([0 1000]); ylim([0 1.3]); xlabel('Frequency (Hz)'); ylabel('Amplitude (V)');
i100 = find(abs(fseg - fm) < 1e-6);
title('Recovered message spectrum:  a single tone at f_m (message amplitude A_m = 1 V)');
text(fm + 20, S_rec(i100) + 0.1, sprintf('%.3f V at %g Hz', S_rec(i100), fm), 'Color', cAxis, 'FontSize', 9);
legend(h1, {'FFT of s_{rec}'}, 'Location','eastoutside');
style_axes(axs5, cAxis);

%% ===== Figure 6: effect of the loop bandwidth =====
fn_list = [250 800 1200];
cols    = {cRed, cGreen, cPurple};
idx20   = (t >= 0.02);
res = cell(1,3);
for q = 1:3
    o  = run_pll(x, t, fs, fc, kv, Kd, fn_list(q), zeta, fpd, Av);
    wq = 2*pi*fn_list(q);
    res{q}.err  = theta - o.phi;
    res{q}.s    = zp_lp(o.vc*(kv/kf), 1000, fs);
    res{q}.pred = beta*wm^2 / abs(wq^2 - wm^2 + 1j*2*zeta*wq*wm);
    res{q}.rms  = rmse(res{q}.s(idx20) - s(idx20));
end

figure('Name','PLL: loop bandwidth','Color','w','Position',[180 10 950 1000]);
axs6 = gobjects(1,4);

axs6(1) = subplot(4,1,1); hold on;
hh = gobjects(1,3);  lg = cell(1,3);
for q = 1:3
    hh(q) = plot(t*1e3, res{q}.err, 'Color', cols{q}, 'LineWidth', 1.5);
    lg{q} = sprintf('f_n = %d Hz  (predicted peak %.2f rad)', fn_list(q), res{q}.pred);
end
grid on; ylabel('Radians');
title('Phase error \theta - \phi for three loop bandwidths:  a wider loop tracks the phase more tightly');
legend(hh, lg, 'Location','eastoutside');

for q = 1:3
    axs6(q+1) = subplot(4,1,q+1); hold on;
    h1 = plot(t*1e3, s, 'Color', cBlue, 'LineWidth', 2.2);
    h2 = plot(t*1e3, res{q}.s, '--', 'Color', cols{q}, 'LineWidth', 1.8);
    grid on; ylim([-1.6 1.6]); ylabel('Volts');
    title(sprintf('f_n = %d Hz:  recovered vs original,  locked RMS error = %.1f mV', ...
                  fn_list(q), res{q}.rms*1e3));
    legend([h1 h2], {'original message', sprintf('recovered (f_n = %d Hz)', fn_list(q))}, ...
           'Location','eastoutside');
end
xlabel('Time (ms)');
style_axes(axs6, cAxis);

%% Print check values
fprintf('Loop: K_d = %.2f V/rad, Kp = %.3f, Ki = %.0f, f_n = %g Hz, zeta = %.3f\n', ...
        Kd, out.Kp, out.Ki, fn, zeta);
fprintf('Lock (|phase error| < 0.2 rad for good): %.2f ms\n', t_lock);
fprintf('Locked peak phase error: simulated %.3f rad,  linear-model prediction %.3f rad\n', ...
        max(abs(err(idx_ss))), err_pred);
a1 = 2*mean(s_rec(idx_ss).*cos(wm*t(idx_ss)));
b1 = 2*mean(s_rec(idx_ss).*sin(wm*t(idx_ss)));
fprintf('Recovered message: gain = %.4f (ideal loop |H| = %.4f),  lag = %.2f deg (ideal %.2f deg)\n', ...
        hypot(a1, b1)/Am, abs(Hpll), atan2d(b1, a1), -angle(Hpll)*180/pi);
fprintf('Locked RMS recovery error = %.2f mV\n', rmse(s_rec(idx_ss) - s(idx_ss))*1e3);
for q = 1:3
    fprintf('f_n = %4d Hz: predicted peak phase error %.3f rad, locked RMS message error %.1f mV\n', ...
            fn_list(q), res{q}.pred, res{q}.rms*1e3);
end

%% ---------------- local functions ----------------
function out = run_pll(x, t, fs, fc, kv, Kd, fn, zeta, fpd, Av)
% Discrete-time second-order PLL:
%   multiplier -> two one-pole low-passes -> PI loop filter -> VCO phase integrator
    N  = length(x);   Ts = 1/fs;
    K0 = Kd*2*pi*kv;                 % open-loop gain constant (1/s)
    wn = 2*pi*fn;
    Kp = 2*zeta*wn/K0;               % proportional gain
    Ki = wn^2/K0;                    % integral gain
    a  = 1 - exp(-2*pi*fpd*Ts);      % one-pole low-pass coefficient
    phi = zeros(1,N);  vc = zeros(1,N);  e = zeros(1,N);  pd = zeros(1,N);  v = zeros(1,N);
    lp1 = 0;  lp2 = 0;  integ = 0;  ph = 0;
    for n = 1:N
        v(n)  = -Av*sin(2*pi*fc*t(n) + ph);      % VCO output (quadrature reference)
        pd(n) = x(n)*v(n);                       % phase detector (multiplier)
        lp1   = lp1 + a*(pd(n) - lp1);           % low-pass, section 1
        lp2   = lp2 + a*(lp1 - lp2);             % low-pass, section 2
        e(n)  = lp2;                             % error voltage  ~ Kd sin(theta - phi)
        integ = integ + Ki*e(n)*Ts;              % integral path
        vc(n) = Kp*e(n) + integ;                 % control voltage
        phi(n) = ph;
        ph    = ph + 2*pi*kv*vc(n)*Ts;           % VCO: d(phi)/dt = 2*pi*kv*vc
    end
    out = struct('phi',phi, 'vc',vc, 'e',e, 'pd',pd, 'v',v, 'Kp',Kp, 'Ki',Ki);
end

function y = zp_lp(x, fcut, fs)
% Zero-phase 2nd-order Butterworth low-pass (forward-backward filtering).
    wc = tan(pi*fcut/fs);
    k1 = sqrt(2)*wc;   k2 = wc^2;   a0 = 1 + k1 + k2;
    b  = [k2 2*k2 k2]/a0;
    a  = [1, 2*(k2 - 1)/a0, (1 - k1 + k2)/a0];
    y  = filter(b, a, x);
    y  = fliplr(filter(b, a, fliplr(y)));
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