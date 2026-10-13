%% Overmodulation, zero crossings, envelope detection vs coherent (synchronous) detection
%  Carrier 10cos(2*pi*1000t), message frequency 100 Hz
%  Figure 1: AM waves for m = 0.5, 1.0, 1.5 (zero crossings marked)
%  Figure 2: envelope detector on AM (3 m values) and on DSB-SC
%  Figure 3: coherent detection of DSB-SC (perfect sync)
%  Figure 4: synchronisation errors (phase error, frequency error)
%  Figure 5: overmodulated AM (m = 1.5): envelope detector fails, coherent detector works
clc; clear; close all;

%% Parameters
Vc = 10;  fc = 1000;  fm = 100;
ms    = [0.5 1.0 1.5];           % modulation indices (1.5 = overmodulated)
Vm_sc = 4;                       % message amplitude for the DSB-SC case
fs    = 100e3;                   % sampling frequency
T     = 0.02;                    % 20 ms = 2 message cycles
N     = round(fs*T);
t     = (0:N-1)/fs;
fcut  = 700;                     % low-pass cutoff used in both detectors (Hz)

theta = 2*pi*fm*t;
carr  = cos(2*pi*fc*t);

%% Colors (no black)
cRed    = [0.85 0.15 0.15];
cBlue   = [0.10 0.35 0.85];
cPurple = [0.55 0.20 0.70];
cGreen  = [0.00 0.60 0.25];
cOrange = [0.95 0.55 0.05];
cTeal   = [0.00 0.65 0.75];
cAxis   = [0.30 0.30 0.45];

rmse = @(x) sqrt(mean(x.^2));

%% Standard AM (DSB-FC) for several modulation indices
Vm = ms*Vc;
msg = cell(1,3);  A = cell(1,3);  s = cell(1,3);
env_out = cell(1,3);  coh_out = cell(1,3);
for k = 1:3
    msg{k} = Vm(k)*cos(theta);                 % message
    A{k}   = Vc + msg{k};                      % amplitude Vc(1 + m cos)  (can go negative!)
    s{k}   = A{k}.*carr;                       % AM wave
    % Envelope detector = full-wave rectifier + low-pass (x pi/2), then remove DC (Vc)
    env_out{k} = lpf(abs(s{k}), fcut, fs)*pi/2 - Vc;
    % Coherent detector = multiply by local carrier + low-pass (x2), then remove DC (Vc)
    coh_out{k} = lpf(s{k}.*carr, fcut, fs)*2 - Vc;
end

%% DSB-SC (no DC shift)
msg_sc = Vm_sc*cos(theta);
s_sc   = msg_sc .* (Vc*carr);                          % 40cos(theta)cos(wc t)
env_sc = lpf(abs(s_sc), fcut, fs)*pi/2 / Vc;           % envelope detector -> Vm|cos(theta)|
mix_sc = s_sc .* carr;                                 % mixer with local carrier
rec_sc = lpf(mix_sc, fcut, fs)*2 / Vc;                 % coherent detector -> message

%% ===== Figure 1: AM waves, overmodulation and zero crossings =====
figure('Name','Overmodulation','Color','w','Position',[60 20 950 950]);
axs1 = gobjects(1,3);
status = {'envelope always positive', ...
          'envelope just touches zero', ...
          'OVERMODULATED: envelope crosses zero, carrier phase flips'};
yl1 = [-28 28];
for k = 1:3
    axs1(k) = subplot(3,1,k); hold on;
    ylim(yl1);
    neg = A{k} < 0;
    if any(neg)
        ctr = shade_mask(axs1(k), t, neg, yl1, cRed);
        text(ctr(1), 17, 'A(t) < 0: carrier phase reversed', ...
             'HorizontalAlignment','center','Color',cRed);
    end
    hS = plot(t*1e3, s{k}, 'Color', cPurple, 'LineWidth', 0.8);
    hE = plot(t*1e3,  A{k}, '--', 'Color', cOrange, 'LineWidth', 1.6);
    plot(t*1e3, -A{k}, '--', 'Color', cOrange, 'LineWidth', 1.6);
    % zero crossings / zero touches of A(t)
    touch = abs(A{k}) < 1e-9;
    cross = find(A{k}(1:end-1).*A{k}(2:end) < 0);
    tz = [t(touch), t(cross)];
    if ~isempty(tz)
        plot(tz*1e3, zeros(size(tz)), 'o', 'MarkerSize', 8, ...
             'MarkerFaceColor', cGreen, 'MarkerEdgeColor', cGreen);
    end
    grid on;
    title({sprintf('m_a = %.1f  (V_m = %.0f V):  %s', ms(k), Vm(k), status{k}), ...
           sprintf('A(t) = V_c + V_m cos\\theta = %g + %gcos\\theta', Vc, Vm(k))});
    ylabel('Volts');
    % equation box: where does A(t) reach zero?
    if Vm(k) > Vc + 1e-9
        ta = acos(-Vc/Vm(k))/(2*pi*fm)*1e3;          % first time A = 0 (ms)
        tb = 1e3/fm - ta;                            % second time A = 0 (ms)
        eqtxt = {sprintf('A = 0  \\Rightarrow  cos\\theta = -V_c/V_m = %.3f', -Vc/Vm(k)), ...
                 sprintf('t = %.2f, %.2f ms  (period %g ms)', ta, tb, 1e3/fm)};
    elseif abs(Vm(k) - Vc) <= 1e-9
        eqtxt = {'A_{min} = V_c - V_m = 0  at cos\theta = -1', ...
                 sprintf('touches zero at t = %.0f, %.0f ms', 0.5e3/fm, 1.5e3/fm)};
    else
        eqtxt = {sprintf('A_{min} = V_c - V_m = %g V > 0', Vc - Vm(k)), ...
                 'never crosses zero'};
    end
    text(5, -21, eqtxt, 'HorizontalAlignment','center', 'Color', cAxis, ...
         'BackgroundColor', [0.97 0.97 1], 'EdgeColor', cAxis, 'Margin', 3, 'FontSize', 9);
    legend([hS hE], {'AM wave  s(t) = A(t)cos\omega_c t', ...
                     '\pm A(t)  (envelope)'}, 'Location','eastoutside');
end
xlabel('Time (ms)');
style_axes(axs1, cAxis);

%% ===== Figure 2: envelope detector on AM (3 m values) and on DSB-SC =====
figure('Name','Envelope detection','Color','w','Position',[80 10 950 1010]);
axs2 = gobjects(1,4);
orig   = {msg{1}, msg{2}, msg{3}, msg_sc};
outs   = {env_out{1}, env_out{2}, env_out{3}, env_sc};
yl2    = [-7 7; -13 13; -18 18; -6 6];
titles = {{'m_a = 0.5:  envelope detector output matches the message', ...
           sprintf('A = %g + %gcos\\theta \\geq %g > 0  \\Rightarrow  |A| = A,   output = |A| - V_c = v_m', ...
                   Vc, Vm(1), Vc - Vm(1))}, ...
          {'m_a = 1.0:  at the limit, still recovers the message', ...
           sprintf('A = %g + %gcos\\theta \\geq 0  \\Rightarrow  |A| = A,   output = |A| - V_c = v_m', ...
                   Vc, Vm(2))}, ...
          {'m_a = 1.5 (overmodulated):  distorted where A(t) < 0 (shaded)', ...
           'v_m \geq -V_c:  output = v_m          v_m < -V_c:  output = -2V_c - v_m'}, ...
          {'DSB-SC (no DC shift):  detector returns |message|, a rectified 200 Hz wave', ...
           sprintf('output = LPF(|s|)\\cdot\\pi/(2V_c) = V_m|cos\\theta| = %g|cos\\theta|', Vm_sc)}};
legs2  = {{sprintf('original message  v_m = %gcos\\theta', Vm(1)), 'output = |A| - V_c'}, ...
          {sprintf('original message  v_m = %gcos\\theta', Vm(2)), 'output = |A| - V_c'}, ...
          {sprintf('original message  v_m = %gcos\\theta', Vm(3)), 'output = |A| - V_c'}, ...
          {sprintf('message  v_m = %gcos\\theta', Vm_sc), ...
           sprintf('output = %g|cos\\theta|  (rectified)', Vm_sc)}};
for k = 1:4
    axs2(k) = subplot(4,1,k); hold on;
    ylim(yl2(k,:));
    if k == 3
        shade_mask(axs2(k), t, A{3} < 0, yl2(k,:), cRed);
        % mirror level: where A = 0, i.e. v_m = -V_c
        plot([0 1e3*T], [-Vc -Vc], ':', 'Color', cTeal, 'LineWidth', 1.6);
        ta3 = acos(-Vc/Vm(3))/(2*pi*fm)*1e3;   tb3 = 1e3/fm - ta3;
        for off = [0 1e3/fm]
            plot([ta3 tb3] + off, [-Vc -Vc], 'o', 'MarkerSize', 7, ...
                 'MarkerFaceColor', cGreen, 'MarkerEdgeColor', cGreen);
            text(ta3 + off - 0.25, -15.6, sprintf('A = 0, t = %.2f ms', ta3), ...
                 'HorizontalAlignment','right', 'Color', cAxis, 'FontSize', 8);
            text(tb3 + off + 0.25, -15.6, sprintf('A = 0, t = %.2f ms', tb3), ...
                 'HorizontalAlignment','left',  'Color', cAxis, 'FontSize', 8);
            text(off + 5, -2.2, 'output = -2V_c - v_m', ...
                 'HorizontalAlignment','center', 'Color', cOrange);
        end
        text(10, -7.5, sprintf('mirror level:  v_m = -V_c = %g V', -Vc), ...
             'HorizontalAlignment','center', 'Color', cTeal);
    end
    h1 = plot(t*1e3, orig{k}, 'Color', cBlue,   'LineWidth', 2.2);
    h2 = plot(t*1e3, outs{k}, '--', 'Color', cOrange, 'LineWidth', 1.8);
    grid on; title(titles{k}); ylabel('Volts');
    legend([h1 h2], legs2{k}, 'Location','eastoutside');
end
xlabel('Time (ms)');
style_axes(axs2, cAxis);

%% ===== Figure 3: coherent detection of DSB-SC (perfect synchronisation) =====
figure('Name','Coherent detection of DSB-SC','Color','w','Position',[120 30 900 900]);
axs3 = gobjects(1,4);

axs3(1) = subplot(4,1,1); hold on;
h1 = plot(t*1e3, s_sc, 'Color', cPurple, 'LineWidth', 0.8);
h2 = plot(t*1e3,  Vm_sc*Vc*cos(theta), '--', 'Color', cOrange, 'LineWidth', 1.4);
plot(t*1e3, -Vm_sc*Vc*cos(theta), '--', 'Color', cOrange, 'LineWidth', 1.4);
grid on; ylim([-45 45]); ylabel('Volts');
title('Received DSB-SC signal  s(t) = 40cos(2\pi \cdot 100t) cos(2\pi \cdot 1000t)');
legend([h1 h2], {'s(t)','\pm 40cos(2\pi \cdot 100t)'}, 'Location','eastoutside');

axs3(2) = subplot(4,1,2); hold on;
h1 = plot(t*1e3, mix_sc, 'Color', cTeal, 'LineWidth', 0.8);
h2 = plot(t*1e3, lpf(mix_sc, fcut, fs), 'Color', cGreen, 'LineWidth', 2.0);
grid on; ylim([-45 45]); ylabel('Volts');
title('After multiplying by the local carrier cos(2\pi \cdot 1000t)  =  20cos(\theta) + 20cos(\theta)cos(2\omega_c t)');
legend([h1 h2], {'mixer output','after low-pass = 20cos(2\pi \cdot 100t)'}, 'Location','eastoutside');

axs3(3) = subplot(4,1,3); hold on;
h1 = plot(t*1e3, msg_sc, 'Color', cBlue,  'LineWidth', 2.2);
h2 = plot(t*1e3, rec_sc, '--', 'Color', cGreen, 'LineWidth', 1.8);
grid on; ylim([-6 6]); ylabel('Volts'); xlabel('Time (ms)');
title('Recovered message (scaled by 2/V_c) vs original: perfect match with perfect sync');
legend([h1 h2], {'original message','recovered'}, 'Location','eastoutside');

axs3(4) = subplot(4,1,4); hold on;
fS = (0:N/2-1)*fs/N;
M  = 2*abs(fft(mix_sc))/N;  M = M(1:N/2);
stem(fS, M, 'Color', cPurple, 'LineWidth', 1.8, 'Marker', 'o', ...
     'MarkerFaceColor', cPurple, 'MarkerSize', 5);
plot([fcut fcut], [0 26], '--', 'Color', cOrange, 'LineWidth', 1.6);
text(fcut+50, 23, 'LPF cutoff 700 Hz', 'Color', cOrange);
text(100,  22.5, sprintf('message\n20 V'), 'HorizontalAlignment','center','Color',cAxis);
text(1900, 12.5, sprintf('10 V'), 'HorizontalAlignment','center','Color',cAxis);
text(2100, 12.5, sprintf('10 V'), 'HorizontalAlignment','center','Color',cAxis);
grid on; xlim([0 2500]); ylim([0 26]);
title('Spectrum of the mixer output: baseband message + terms at 2f_c \pm f_m (removed by the LPF)');
xlabel('Frequency (Hz)'); ylabel('Amplitude (V)');
style_axes(axs3, cAxis);

%% ===== Figure 4: synchronisation errors (why the local carrier must match) =====
figure('Name','Synchronisation errors','Color','w','Position',[140 30 900 900]);
axs4 = gobjects(1,3);

% --- phase error ---
phis  = [0 45 90 180];
pcols = {cBlue, cGreen, cOrange, cRed};
axs4(1) = subplot(3,1,1); hold on;
hh = gobjects(1,numel(phis));
lg = cell(1,numel(phis));
for q = 1:numel(phis)
    ph = phis(q)*pi/180;
    rec_ph = lpf(s_sc .* cos(2*pi*fc*t + ph), fcut, fs)*2/Vc;   % = Vm cos(theta) cos(phi)
    hh(q) = plot(t*1e3, rec_ph, 'Color', pcols{q}, 'LineWidth', 1.8);
    lg{q} = sprintf('\\phi = %d\\circ', phis(q));
end
grid on; ylim([-5 5]); ylabel('Volts'); xlabel('Time (ms)');
title('Phase error \phi in the local carrier:  recovered = V_m cos(\theta) cos(\phi)');
legend(hh, lg, 'Location','eastoutside');

% --- amplitude factor vs phase error ---
axs4(2) = subplot(3,1,2); hold on;
pd = 0:1:360;
plot(pd, cosd(pd), 'Color', cPurple, 'LineWidth', 2.0);
plot(phis, cosd(phis), 'o', 'MarkerSize', 8, 'MarkerFaceColor', cGreen, 'MarkerEdgeColor', cGreen);
plot([0 360], [0 0], ':', 'Color', cAxis);
text(90,  0.25, '0 at 90\circ', 'HorizontalAlignment','center','Color',cAxis);
text(180, -0.85, 'inverted at 180\circ', 'HorizontalAlignment','center','Color',cAxis);
grid on; xlim([0 360]); ylim([-1.2 1.2]); xticks(0:45:360);
title('Recovered amplitude factor cos(\phi)');
xlabel('Phase error \phi (degrees)'); ylabel('cos(\phi)');

% --- frequency error (longer time window so the fading is visible) ---
axs4(3) = subplot(3,1,3); hold on;
T2  = 0.1;  N2 = round(fs*T2);  t2 = (0:N2-1)/fs;
df  = 10;                                            % 10 Hz frequency error
s2  = Vm_sc*cos(2*pi*fm*t2) .* (Vc*cos(2*pi*fc*t2));
rec_df = lpf(s2 .* cos(2*pi*(fc+df)*t2), fcut, fs)*2/Vc;
h1 = plot(t2*1e3, rec_df, 'Color', cGreen, 'LineWidth', 1.0);
h2 = plot(t2*1e3,  Vm_sc*abs(cos(2*pi*df*t2)), '--', 'Color', cOrange, 'LineWidth', 1.6);
plot(t2*1e3, -Vm_sc*abs(cos(2*pi*df*t2)), '--', 'Color', cOrange, 'LineWidth', 1.6);
grid on; ylim([-5 5]); ylabel('Volts'); xlabel('Time (ms)');
title('Frequency error \Deltaf = 10 Hz:  message fades in and out (beating)');
legend([h1 h2], {'recovered','\pm V_m|cos(2\pi\Deltaf t)|'}, 'Location','eastoutside');
style_axes(axs4, cAxis);

%% ===== Figure 5: overmodulated AM: envelope detector vs coherent detector =====
figure('Name','Overmodulated AM: envelope vs coherent','Color','w','Position',[120 40 950 760]);
axs5 = gobjects(1,2);

axs5(1) = subplot(2,1,1); hold on;
ylim([-18 18]);
shade_mask(axs5(1), t, A{3} < 0, [-18 18], cRed);
h1 = plot(t*1e3, msg{3},     'Color', cBlue,   'LineWidth', 2.2);
h2 = plot(t*1e3, env_out{3}, '--', 'Color', cOrange, 'LineWidth', 1.8);
grid on; ylabel('Volts');
plot([0 1e3*T], [-Vc -Vc], ':', 'Color', cTeal, 'LineWidth', 1.6);
text(10, -7.5, sprintf('mirror level:  v_m = -V_c = %g V  (A = 0)', -Vc), ...
     'HorizontalAlignment','center', 'Color', cTeal);
title({sprintf('Envelope detector, m_a = 1.5:  RMS error = %.2f V  (distorted in shaded regions)', ...
               rmse(env_out{3} - msg{3})), ...
       'output = |A| - V_c  =  v_m  if v_m \geq -V_c,     -2V_c - v_m  if v_m < -V_c'});
legend([h1 h2], {sprintf('original message  v_m = %gcos\\theta', Vm(3)), ...
                 'output = |A| - V_c'}, 'Location','eastoutside');

axs5(2) = subplot(2,1,2); hold on;
ylim([-18 18]);
h1 = plot(t*1e3, msg{3},     'Color', cBlue,  'LineWidth', 2.2);
h2 = plot(t*1e3, coh_out{3}, '--', 'Color', cGreen, 'LineWidth', 1.8);
grid on; ylabel('Volts'); xlabel('Time (ms)');
title({sprintf('Coherent detector, same m_a = 1.5 signal:  RMS error = %.1e V  (perfect)', ...
               rmse(coh_out{3} - msg{3})), ...
       'output = 2\cdotLPF[ A cos^2(\omega_c t) ] - V_c  =  A - V_c  =  v_m   (any m_a)'});
legend([h1 h2], {sprintf('original message  v_m = %gcos\\theta', Vm(3)), ...
                 'output = A - V_c'}, 'Location','eastoutside');
style_axes(axs5, cAxis);

%% Print check values
fprintf('\nZero crossings of A(t) for m = 1.5 (first cycle): cos(theta) = -1/m  ->  ');
tc = t(find(A{3}(1:end-1).*A{3}(2:end) < 0));
fprintf('%.2f ms  and  %.2f ms\n\n', tc(1)*1e3, tc(2)*1e3);
for k = 1:3
    fprintf('m = %.1f : envelope-detector RMS error = %7.3f V | coherent RMS error = %.2e V\n', ...
            ms(k), rmse(env_out{k} - msg{k}), rmse(coh_out{k} - msg{k}));
end
fprintf('DSB-SC   : envelope-detector RMS error = %7.3f V | coherent RMS error = %.2e V\n', ...
        rmse(env_sc - msg_sc), rmse(rec_sc - msg_sc));

%% ---------------- local functions ----------------
function y = lpf(x, fcut, fs)
% Ideal low-pass filter applied in the frequency domain.
    N = length(x);
    f = (0:N-1)*fs/N;
    f(f > fs/2) = f(f > fs/2) - fs;
    y = real(ifft(fft(x) .* (abs(f) <= fcut)));
end

function centers = shade_mask(ax, t, mask, yl, col)
% Shade the time regions where mask is true; returns region centres in ms.
    d  = diff([0 double(mask(:)).' 0]);
    i0 = find(d == 1);
    i1 = find(d == -1) - 1;
    centers = zeros(1, numel(i0));
    for q = 1:numel(i0)
        x0 = t(i0(q))*1e3;  x1 = t(i1(q))*1e3;
        patch('Parent', ax, 'XData', [x0 x1 x1 x0], 'YData', [yl(1) yl(1) yl(2) yl(2)], ...
              'FaceColor', col, 'FaceAlpha', 0.18, 'EdgeColor', 'none');
        centers(q) = (x0 + x1)/2;
    end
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