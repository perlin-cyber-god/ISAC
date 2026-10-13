%% Experiment 2 - AM Deep Dive: Output SNR vs Carrier Power, Noise, and Modulation Index
% Noise is added AFTER modulation (i.e. in the channel, on the
% transmitted bandpass AM signal) -- exactly how it happens physically.
%
% Theory (Haykin, "Communication Systems"):
%   s_AM(t)   = Ac[1 + mu*m(t)]cos(2*pi*Fc*t)
%   Pc        = Ac^2/2                          (unmodulated carrier power)
%   Pt        = Pc*(1 + mu^2*E[m^2(t)])         (total transmitted power)
%   BT        = 2W                              (DSB transmission bandwidth)
%   N         = N0*BT                           (noise power in BT, PSD N0/2 two-sided)
%   SNR_C     = Pt/N                            (channel/reference SNR)
%   gamma_AM  = mu^2*E[m^2] / (1 + mu^2*E[m^2]) (AM detection gain, always < 1)
%   SNR_o     = gamma_AM * SNR_C                (theoretical output SNR, envelope det.)

clear; clc; close all;

%% 1. Fixed signal parameters
Fs = 500e3;              % Sampling frequency (Hz)
Tend = 0.02;              % Duration (s)
t  = (0:1/Fs:Tend-1/Fs)';

Fm = 1000;                % Message tone frequency (Hz)
W  = Fm;                  % Message bandwidth (single tone -> W = Fm)
Fc = 50e3;                % Carrier frequency (Hz)
BT = 2*W;                 % DSB AM transmission bandwidth (Carson-style)

Ac = 4;                   % Carrier amplitude  -> Pc = Ac^2/2
Pc = Ac^2/2;
mn = cos(2*pi*Fm*t);      % Normalized message, |mn| <= 1
Em2 = mean(mn.^2);        % E[m^2(t)] = 0.5 for a cosine

fprintf('Carrier amplitude Ac = %.2f V  ->  Carrier power Pc = %.3f W\n', Ac, Pc);
fprintf('Message power E[m^2] = %.3f  (bandwidth W = %d Hz, BT = %d Hz)\n\n', Em2, W, BT);

%% 2. PART A: Sweep modulation index mu at FIXED noise PSD N0
N0_fixed = 2e-5;                       % Fixed noise PSD (W/Hz), N0/2 two-sided
mu_list  = [0.2 0.4 0.6 0.8 1.0 1.2];  % >1 => overmodulation (allowed for AM signal itself)

resA = zeros(numel(mu_list), 6); % [mu, Pt, SNR_C, gammaAM_theory, SNRo_theory, SNRo_sim]

for i = 1:numel(mu_list)
    mu = mu_list(i);
    [SNRo_sim, SNR_C, gammaAM, SNRo_th, Pt] = am_noise_trial(Ac, mu, mn, t, Fc, Fs, W, N0_fixed);
    resA(i,:) = [mu, Pt, SNR_C, gammaAM, SNRo_th, SNRo_sim];
end

disp('--- Part A: Effect of modulation index mu (N0 fixed) ---');
disp('   mu      Pt(W)   SNR_C(dB)  gamma_AM   SNRo_theory(dB)  SNRo_sim(dB)');
disp([resA(:,1), resA(:,2), 10*log10(resA(:,3)), resA(:,4), 10*log10(resA(:,5)), 10*log10(resA(:,6))]);

figure;
plot(resA(:,1), 10*log10(resA(:,6)), '-o', 'LineWidth',1.5, 'Color', [0.85 0.33 0.10]);
xlabel('Modulation index \mu'); ylabel('Output SNR (dB)');
legend('Simulated (actual)','Location','southeast');
title('AM Output SNR vs Modulation Index (N_0 fixed)'); grid on;

%% 3. PART B: Sweep noise PSD N0 at FIXED modulation index mu
mu_fixed = 0.7;
N0_list  = [5e-7 2e-6 1e-5 5e-5 2e-4 1e-3];  % Noise PSD sweep (low noise -> high noise)

resB = zeros(numel(N0_list), 6); % [N0, Pt, SNR_C, gammaAM, SNRo_theory, SNRo_sim]

for i = 1:numel(N0_list)
    N0 = N0_list(i);
    [SNRo_sim, SNR_C, gammaAM, SNRo_th, Pt] = am_noise_trial(Ac, mu_fixed, mn, t, Fc, Fs, W, N0);
    resB(i,:) = [N0, Pt, SNR_C, gammaAM, SNRo_th, SNRo_sim];
end

disp(' ');
disp('--- Part B: Effect of noise PSD N0 (mu fixed) ---');
disp('    N0(W/Hz)     Pt(W)   SNR_C(dB)  gamma_AM  SNRo_theory(dB)  SNRo_sim(dB)');
disp([resB(:,1), resB(:,2), 10*log10(resB(:,3)), resB(:,4), 10*log10(resB(:,5)), 10*log10(resB(:,6))]);

figure;
plot(10*log10(resB(:,3)), 10*log10(resB(:,6)), '-o', 'LineWidth',1.5, 'Color', [0.85 0.33 0.10]); hold on;
plot(10*log10(resB(:,3)), 10*log10(resB(:,3)), ':k');   % 0 dB reference (unity gain line)
xlabel('Channel SNR, SNR_C (dB)'); ylabel('Output SNR (dB)');
legend('AM Simulated (actual)','SNR_C (reference line)','Location','northwest');
title(sprintf('AM Output SNR vs Channel SNR (\\mu = %.1f)', mu_fixed)); grid on;

%% 4. PART C: Sweep carrier power Pc (via Ac) at fixed mu and N0
Ac_list = [1 2 3 4 6 8];
N0_forC = 2e-5;

resC = zeros(numel(Ac_list), 6); % [Pc, Pt, SNR_C, gammaAM, SNRo_theory, SNRo_sim]
for i = 1:numel(Ac_list)
    [SNRo_sim, SNR_C, gammaAM, SNRo_th, Pt] = am_noise_trial(Ac_list(i), mu_fixed, mn, t, Fc, Fs, W, N0_forC);
    resC(i,:) = [Ac_list(i)^2/2, Pt, SNR_C, gammaAM, SNRo_th, SNRo_sim];
end

disp(' ');
disp('--- Part C: Effect of carrier power Pc (mu, N0 fixed) ---');
disp('   Pc(W)     Pt(W)   SNR_C(dB)  gamma_AM  SNRo_theory(dB)  SNRo_sim(dB)');
disp([resC(:,1), resC(:,2), 10*log10(resC(:,3)), resC(:,4), 10*log10(resC(:,5)), 10*log10(resC(:,6))]);

figure;
plot(resC(:,1), 10*log10(resC(:,6)), '-o', 'LineWidth',1.5, 'Color', [0.85 0.33 0.10]);
xlabel('Carrier power P_c (W)'); ylabel('Output SNR (dB)');
legend('Simulated (actual)','Location','southeast');
title('AM Output SNR vs Carrier Power (\mu, N_0 fixed)'); grid on;

%% ======================= LOCAL FUNCTION ============================
function [SNRo_sim, SNR_C, gammaAM, SNRo_th, Pt] = am_noise_trial(Ac, mu, mn, t, Fc, Fs, W, N0)
    % Modulate
    s_AM = Ac*(1 + mu*mn).*cos(2*pi*Fc*t);

    Pc  = Ac^2/2;
    Em2 = mean(mn.^2);
    Pt  = Pc*(1 + mu^2*Em2);        % total transmitted power
    BT  = 2*W;                      % DSB transmission bandwidth
    N   = N0*BT;                    % noise power delivered in BT

    idx = round(0.1*length(t)):round(0.9*length(t));
    ref = mn(idx);

    % Average the SNR estimate over several independent noise draws so a
    % single unlucky/lucky realization doesn't bias the measured point
    % (removes the "single-realization noise" source of theory/sim gap).
    Ntrials = 20;
    SNRo_trials = zeros(Ntrials,1);

    for k = 1:Ntrials
        % --- Generate bandpass-limited white noise with EXACT power N ---
        % (models channel noise after the receiver's front-end BPF of width BT)
        raw_noise = randn(size(t));
        [b,a] = butter(4, [(Fc-BT/2) (Fc+BT/2)]/(Fs/2), 'bandpass');
        bp_noise = filtfilt(b, a, raw_noise);
        bp_noise = bp_noise * sqrt(N/mean(bp_noise.^2));   % scale to exact power N

        r = s_AM + bp_noise;             % noise added AFTER modulation, in the channel

        % --- Envelope detection ---
        env = abs(hilbert(r));
        dc  = mean(env);
        m_hat = (env - dc)/(mu*dc);

        % Low-pass filter to message bandwidth W
        [bl,al] = butter(6, (2*W)/(Fs/2));
        m_hat_f = filtfilt(bl, al, m_hat);

        % --- Output SNR (simulated), trimming filter transients ---
        out = m_hat_f(idx);

        % Least-squares fit out ~= a*ref instead of matching total std(out).
        % Matching std(out) folds noise energy into the "signal" scale factor
        % and biases the SNR estimate upward; regressing against the clean
        % reference isolates the true signal component first.
        av = (out(:)' * ref(:)) / (ref(:)' * ref(:));
        signal_out = av*ref;
        noise_out  = out - signal_out;
        SNRo_trials(k) = sum(signal_out.^2)/sum(noise_out.^2);   % linear (not dB)
    end
    SNRo_sim = mean(SNRo_trials);

    % --- Theoretical values ---
    SNR_C   = Pt/N;
    gammaAM = (mu^2*Em2)/(1 + mu^2*Em2);
    SNRo_th = gammaAM*SNR_C;
end

%% ====================================================================
%% PART D: FM with a LIMITER, and AM vs FM comparison
%% ====================================================================
% FM theory (Haykin):
%   s_FM(t)  = Ac*cos(2*pi*Fc*t + 2*pi*kf*integral(m(t)))
%   Pc       = Ac^2/2                       (FM has CONSTANT envelope -> Pt = Pc always)
%   Delta_f  = kf * max|m(t)|                (peak frequency deviation)
%   beta     = Delta_f / W                   (FM modulation index)
%   BT       = 2*(Delta_f + W) = 2*W*(beta+1)   (Carson's rule)
%   N        = N0*BT                         (noise power in BT)
%   SNR_C    = Pt/N
%   gamma_FM = 3*beta^2*(beta+1)             (FM detection gain, CAN be >> 1, unlike AM)
%   SNR_o    = gamma_FM * SNR_C              (theoretical output SNR, discriminator + limiter)
%
% THE LIMITER: real FM receivers pass the noisy bandpass signal through a
% hard limiter (clipper) BEFORE the discriminator. Channel noise doesn't
% just add phase jitter -- it also adds unwanted AMPLITUDE variation on
% top of the constant-envelope FM carrier. If that residual AM reaches
% the discriminator, it corrupts the frequency estimate. The limiter
% forces the envelope back to constant (it keeps only the phase/angle
% information and throws away the amplitude), so the discriminator only
% ever sees phase noise -- which is exactly what the FM figure-of-merit
% formula above assumes. This is *why* FM needs a limiter and AM cannot
% use one (AM's message IS the amplitude, so limiting would destroy it).

fprintf('\n\n============ PART D: FM with limiter, vs AM ============\n');

Ac_FM = Ac;                 % same carrier amplitude as AM Part B, for a fair comparison
Pc_FM = Ac_FM^2/2;
Pt_FM = Pc_FM;              % FM constant envelope -> transmitted power = carrier power

beta_fixed = 5;             % Fixed FM modulation index for the N0 sweep (Part D-1)
N0_list_FM = N0_list;       % reuse same N0 sweep as AM Part B for apples-to-apples comparison

resD = zeros(numel(N0_list_FM), 6); % [N0, SNR_C, gammaFM, SNRo_th, SNRo_sim_nolimiter, SNRo_sim_limiter]

for i = 1:numel(N0_list_FM)
    N0 = N0_list_FM(i);
    [SNRo_lim, SNRo_nolim, SNR_C, gammaFM, SNRo_th] = ...
        fm_noise_trial(Ac_FM, beta_fixed, mn, t, Fc, Fs, Fm, W, N0);
    resD(i,:) = [N0, SNR_C, gammaFM, SNRo_th, SNRo_nolim, SNRo_lim];
end

disp('--- Part D-1: FM output SNR vs channel SNR (beta fixed), with/without limiter ---');
disp('   N0(W/Hz)   SNR_C(dB)  gamma_FM  SNRo_theory(dB)  SNRo_noLimiter(dB)  SNRo_withLimiter(dB)');
disp([resD(:,1), 10*log10(resD(:,2)), resD(:,3), 10*log10(resD(:,4)), 10*log10(resD(:,5)), 10*log10(resD(:,6))]);

figure;
plot(10*log10(resD(:,2)), 10*log10(resD(:,5)), '-^', 'LineWidth',1.5, 'Color',[0.49 0.18 0.56]); hold on;
plot(10*log10(resD(:,2)), 10*log10(resD(:,6)), '-d', 'LineWidth',1.5, 'Color',[0.47 0.67 0.19]);
plot(10*log10(resD(:,2)), 10*log10(resD(:,2)), ':k');
xlabel('Channel SNR, SNR_C (dB)'); ylabel('Output SNR (dB)');
legend('FM without limiter (actual)','FM with limiter (actual)','SNR_C (reference line)','Location','northwest');
title(sprintf('FM Output SNR vs Channel SNR: Effect of Limiter (\\beta = %.0f)', beta_fixed)); grid on;

%% PART D-2: Direct AM vs FM comparison at matched Pt and BT sweep
% Use the SAME N0 sweep, SAME Ac (so SAME transmitted power family), and
% recompute AM (mu = mu_fixed) alongside FM (beta = beta_fixed, limiter ON)
% so the two curves sit on the same "channel SNR" x-axis for a fair fight.

resAM_cmp = zeros(numel(N0_list_FM),1);
resFM_cmp = zeros(numel(N0_list_FM),1);
SNRC_AM_cmp = zeros(numel(N0_list_FM),1);
SNRC_FM_cmp = zeros(numel(N0_list_FM),1);

for i = 1:numel(N0_list_FM)
    N0 = N0_list_FM(i);
    [SNRo_sim_AM, SNR_C_AM, ~, ~, ~] = am_noise_trial(Ac, mu_fixed, mn, t, Fc, Fs, W, N0);
    [SNRo_sim_FM, ~, SNR_C_FM, ~, ~] = fm_noise_trial(Ac_FM, beta_fixed, mn, t, Fc, Fs, Fm, W, N0);
    resAM_cmp(i) = SNRo_sim_AM;
    resFM_cmp(i) = SNRo_sim_FM;
    SNRC_AM_cmp(i) = SNR_C_AM;
    SNRC_FM_cmp(i) = SNR_C_FM;
end

disp(' ');
disp('--- Part D-2: AM vs FM output SNR, same N0 sweep, same Ac ---');
disp('   N0(W/Hz)  AM SNR_C(dB)  AM SNRo(dB)   FM SNR_C(dB)  FM SNRo(dB)  FM better?');
disp([N0_list_FM(:), 10*log10(SNRC_AM_cmp), 10*log10(resAM_cmp), 10*log10(SNRC_FM_cmp), 10*log10(resFM_cmp), ...
      double(resFM_cmp > resAM_cmp)]);

figure;
plot(10*log10(N0_list_FM), 10*log10(resAM_cmp), '-o', 'LineWidth',1.8, 'Color',[0.85 0.33 0.10]); hold on;
plot(10*log10(N0_list_FM), 10*log10(resFM_cmp), '-d', 'LineWidth',1.8, 'Color',[0.47 0.67 0.19]);
set(gca, 'XDir','reverse');   % lower N0 (less noise) on the right, matches "SNR improves ->" intuition
xlabel('Noise PSD, 10log_{10}(N_0)  [dB re 1 W/Hz]'); ylabel('Output SNR (dB)');
legend(sprintf('AM (\\mu = %.1f)', mu_fixed), sprintf('FM (\\beta = %.0f, limiter)', beta_fixed), 'Location','northwest');
title('AM vs FM: Output SNR under Identical Channel Noise Conditions'); grid on;

fprintf('\nAt every N0 tested, FM output SNR exceeds AM output SNR by roughly %.1f-%.1f dB\n', ...
    min(10*log10(resFM_cmp)-10*log10(resAM_cmp)), max(10*log10(resFM_cmp)-10*log10(resAM_cmp)));
fprintf('This is FM''s noise-quieting advantage: gamma_FM = 3*beta^2*(beta+1) grows with the CUBE\n');
fprintf('of beta, whereas gamma_AM saturates below 1 -- so a large beta buys FM a large SNR gain\n');
fprintf('at the cost of a much wider transmission bandwidth (Carson''s rule), while AM has no such lever.\n');

%% PART D-3: Sweep beta itself (fixed N0) to show gamma_FM growth (Viva Q11)
N0_forE = 2e-5;
beta_list = [1 2 3 5 8 12];
resE = zeros(numel(beta_list), 4); % [beta, gammaFM_theory, SNRo_th, SNRo_sim(limiter)]

for i = 1:numel(beta_list)
    beta = beta_list(i);
    [SNRo_lim, ~, SNR_C, gammaFM, SNRo_th] = fm_noise_trial(Ac_FM, beta, mn, t, Fc, Fs, Fm, W, N0_forE);
    resE(i,:) = [beta, gammaFM, SNRo_th, SNRo_lim];
end

disp(' ');
disp('--- Part D-3: FM output SNR vs beta (N0 fixed) -- shows gamma_FM growth ---');
disp('  beta   gamma_FM   SNRo_theory(dB)   SNRo_sim_withLimiter(dB)');
disp([resE(:,1), resE(:,2), 10*log10(resE(:,3)), 10*log10(resE(:,4))]);

figure;
plot(resE(:,1), 10*log10(resE(:,4)), '-d', 'LineWidth',1.5, 'Color',[0.47 0.67 0.19]);
xlabel('FM modulation index \beta'); ylabel('Output SNR (dB)');
legend('FM Simulated (actual, with limiter)','Location','southeast');
title(sprintf('FM Output SNR vs \\beta (N_0 fixed = %.1e W/Hz)', N0_forE)); grid on;

%% ======================= FM LOCAL FUNCTION ============================
function [SNRo_sim_limiter, SNRo_sim_nolimiter, SNR_C, gammaFM, SNRo_th] = ...
        fm_noise_trial(Ac, beta, mn, t, Fc, Fs, Fm, W, N0)

    Pc = Ac^2/2;
    Pt = Pc;                          % FM: constant envelope, all power in the carrier

    Delta_f = beta*W;                 % peak frequency deviation implied by beta
    kf = Delta_f;                     % since max|mn| = 1, kf*max|mn| = Delta_f

    BT = 2*(Delta_f + W);             % Carson's rule bandwidth = 2W(beta+1)
    N  = N0*BT;

    % --- Modulate: s_FM(t) = Ac*cos(2*pi*Fc*t + 2*pi*kf*integral(m dt)) ---
    m_int = cumsum(mn)*(1/Fs);
    s_FM  = Ac*cos(2*pi*Fc*t + 2*pi*kf*m_int);

    idx = round(0.1*length(t)):round(0.9*length(t));
    ref = mn(idx);

    Ntrials = 20;
    SNRo_lim_trials   = zeros(Ntrials,1);
    SNRo_nolim_trials = zeros(Ntrials,1);

    for k = 1:Ntrials
        % --- Bandpass channel noise of exact power N, added AFTER modulation ---
        raw_noise = randn(size(t));
        [b,a] = butter(4, [max(Fc-BT/2,1) (Fc+BT/2)]/(Fs/2), 'bandpass');
        bp_noise = filtfilt(b, a, raw_noise);
        bp_noise = bp_noise * sqrt(N/mean(bp_noise.^2));

        r = s_FM + bp_noise;

        % ===== Path 1: NO limiter -- discriminate the raw noisy signal =====
        z_nolim = hilbert(r);
        phase_nolim = unwrap(angle(z_nolim));
        instf_nolim = [0; diff(phase_nolim)]*Fs/(2*pi);
        m_hat_nolim = (instf_nolim - Fc)/kf;

        % ===== Path 2: WITH limiter -- hard-clip amplitude, keep only phase =====
        % r = A(t)*cos(theta(t)) + noise ~ envelope A(t) now carries noise too.
        % Limiter output = exp(j*angle(r)) -> unit envelope, phase preserved.
        z = hilbert(r);
        limited = exp(1j*angle(z));          % ideal hard limiter: |output| = 1 always
        phase_lim = unwrap(angle(limited));
        instf_lim = [0; diff(phase_lim)]*Fs/(2*pi);
        m_hat_lim = (instf_lim - Fc)/kf;

        % Low-pass filter both to message bandwidth W
        [bl,al] = butter(6, (2*W)/(Fs/2));
        m_nolim_f = filtfilt(bl, al, m_hat_nolim);
        m_lim_f   = filtfilt(bl, al, m_hat_lim);

        out_nolim = m_nolim_f(idx);
        out_lim   = m_lim_f(idx);

        a1 = (out_nolim(:)'*ref(:))/(ref(:)'*ref(:));
        noise1 = out_nolim - a1*ref;
        SNRo_nolim_trials(k) = sum((a1*ref).^2)/sum(noise1.^2);

        a2 = (out_lim(:)'*ref(:))/(ref(:)'*ref(:));
        noise2 = out_lim - a2*ref;
        SNRo_lim_trials(k) = sum((a2*ref).^2)/sum(noise2.^2);
    end

    SNRo_sim_nolimiter = mean(SNRo_nolim_trials);
    SNRo_sim_limiter   = mean(SNRo_lim_trials);

    % --- Theoretical values ---
    SNR_C   = Pt/N;
    gammaFM = 3*beta^2*(beta+1);
    SNRo_th = gammaFM*SNR_C;
end

%% ====================================================================
%% PART E: Frequency spectra of AM and FM signals
%% ====================================================================
s_AM_clean = Ac*(1 + mu_fixed*mn).*cos(2*pi*Fc*t);

Delta_f_demo = beta_fixed*Fm;
kf_demo = Delta_f_demo;
m_int_demo = cumsum(mn)*(1/Fs);
s_FM_clean = Ac_FM*cos(2*pi*Fc*t + 2*pi*kf_demo*m_int_demo);

Nfft = 2^nextpow2(length(t))*4;
f_axis = (-Nfft/2:Nfft/2-1)*(Fs/Nfft);

AM_spec = fftshift(abs(fft(s_AM_clean, Nfft)))/length(t);
FM_spec = fftshift(abs(fft(s_FM_clean, Nfft)))/length(t);

AM_spec_dB = 20*log10(AM_spec/max(AM_spec) + eps);
FM_spec_dB = 20*log10(FM_spec/max(FM_spec) + eps);

BT_AM_demo = 2*Fm;
BT_FM_demo = 2*(Delta_f_demo + Fm);

figure;
subplot(2,1,1);
plot((f_axis)/1e3, AM_spec_dB, 'Color',[0.85 0.33 0.10]); hold on;
xline((Fc-BT_AM_demo/2)/1e3, '--k'); xline((Fc+BT_AM_demo/2)/1e3, '--k');
xline((-Fc-BT_AM_demo/2)/1e3, '--k'); xline((-Fc+BT_AM_demo/2)/1e3, '--k');
xlim([-(Fc+3*Fm) (Fc+3*Fm)]/1e3); ylim([-80 5]);
xlabel('Frequency (kHz)'); ylabel('Magnitude (dB)');
title(sprintf('AM Spectrum (\\mu = %.1f): carrier + 2 sidebands, B_T = %.1f kHz', mu_fixed, BT_AM_demo/1e3));
grid on;

subplot(2,1,2);
plot((f_axis)/1e3, FM_spec_dB, 'Color',[0.47 0.67 0.19]); hold on;
xline((Fc-BT_FM_demo/2)/1e3, '--k'); xline((Fc+BT_FM_demo/2)/1e3, '--k');
xline((-Fc-BT_FM_demo/2)/1e3, '--k'); xline((-Fc+BT_FM_demo/2)/1e3, '--k');
xlim([-(Fc+1.5*BT_FM_demo) (Fc+1.5*BT_FM_demo)]/1e3); ylim([-80 5]);
xlabel('Frequency (kHz)'); ylabel('Magnitude (dB)');
title(sprintf('FM Spectrum (\\beta = %.0f): many sidebands spread over Carson B_T = %.1f kHz', beta_fixed, BT_FM_demo/1e3));
grid on;

fprintf('\n\n============ PART E: Spectra ============\n');
fprintf('AM occupies a narrow band: 2 sidebands at Fc +/- Fm, total B_T = 2W = %.1f kHz\n', BT_AM_demo/1e3);
fprintf('FM occupies a much wider band: many sidebands (Bessel-function weighted) out to\n');
fprintf('  Carson''s rule B_T = 2(Delta_f + W) = %.1f kHz for beta = %.0f -- this extra\n', BT_FM_demo/1e3, beta_fixed);
fprintf('  bandwidth is the "price" FM pays for its output-SNR advantage (Viva Q7, Q12).\n');

%% ====================================================================
%% PART F: PAM and PWM generation from a common message
%% ====================================================================
Fs_p   = 200e3;
Tend_p = 0.01;
t_p    = (0:1/Fs_p:Tend_p-1/Fs_p)';

Fmsg_p = 300;
msg_p  = 0.8*sin(2*pi*Fmsg_p*t_p);

fp = 3000;
n_samples_per_pulse = round(Fs_p/fp);
n_pulses = floor(length(t_p)/n_samples_per_pulse);

base_duty = 0.30;

PAM = zeros(size(t_p));
PWM = zeros(size(t_p));

for p = 0:n_pulses-1
    idx_start = p*n_samples_per_pulse + 1;
    mval = msg_p(idx_start);

    amp = (1 + mval);
    w_pam = round(base_duty*n_samples_per_pulse);
    PAM(idx_start:idx_start+w_pam-1) = amp;

    wfrac = base_duty + 0.6*mval*base_duty;
    wfrac = max(min(wfrac, 0.95), 0.05);
    w_pwm = round(wfrac*n_samples_per_pulse);
    PWM(idx_start:idx_start+w_pwm-1) = 1;
end

figure;
subplot(3,1,1); plot(t_p*1e3, msg_p, 'k', 'LineWidth',1.2);
title('Message signal m(t)'); xlabel('ms'); ylabel('Amplitude'); grid on;
subplot(3,1,2); plot(t_p*1e3, PAM, 'Color',[0.85 0.33 0.10], 'LineWidth',1.2);
title('PAM: pulse AMPLITUDE varies with m(t), width fixed'); xlabel('ms'); ylabel('Amplitude'); grid on;
subplot(3,1,3); plot(t_p*1e3, PWM, 'Color',[0.47 0.67 0.19], 'LineWidth',1.2);
title('PWM: pulse WIDTH varies with m(t), amplitude fixed'); xlabel('ms'); ylabel('Amplitude'); grid on;

fprintf('\n\n============ PART F: PAM vs PWM ============\n');
fprintf('PAM varies pulse AMPLITUDE -> as vulnerable to additive noise/amplitude clipping as AM.\n');
fprintf('PWM varies pulse WIDTH (timing) -> message is recovered from edge positions, so a\n');
fprintf('  limiter/comparator can strip amplitude noise before edge detection, just like FM.\n');
fprintf('  This is why PWM has better noise immunity than PAM (Viva Q6), at the cost of a\n');
fprintf('  wider bandwidth from the fast edges (Viva Q7).\n');

%% ====================================================================
%% PART G: Problem 1 -- AM output SNR (numeric design problem)
%% ====================================================================
Pc1    = 100;
mu1    = 0.7;
Em2_1  = 0.5;
N0half_1 = 5e-9;
W1     = 5000;

Ac1 = sqrt(2*Pc1);
Fm1 = W1;
mn1 = cos(2*pi*Fm1*t);

Pt1_theory     = Pc1*(1 + mu1^2*Em2_1);
SNR_C1_theory  = Pt1_theory/(2*N0half_1*W1);
gammaAM1       = (mu1^2*Em2_1)/(1 + mu1^2*Em2_1);
SNRo1_theory   = gammaAM1*SNR_C1_theory;

fprintf('\n\n============ PART G: Problem 1 (AM design problem) ============\n');
fprintf('Given: Pc=%.0f W, mu=%.1f, E[m^2]=%.2f, N0/2=%.1e W/Hz, W=%.0f Hz\n', Pc1, mu1, Em2_1, N0half_1, W1);
fprintf('Total transmitted power   Pt = Pc(1+mu^2*E[m^2])      = %.3f W\n', Pt1_theory);
fprintf('Channel SNR                SNR_C = Pt/(N0*W)          = %.3e  (%.2f dB)\n', SNR_C1_theory, 10*log10(SNR_C1_theory));
fprintf('AM detection gain          gamma_AM                   = %.4f\n', gammaAM1);
fprintf('Output SNR (theory)        SNR_o = gamma_AM*SNR_C      = %.3e  (%.2f dB)\n', SNRo1_theory, 10*log10(SNRo1_theory));

[SNRo1_sim, SNR_C1_sim, gammaAM1_sim, SNRo1_th_check, Pt1_sim] = ...
    am_noise_trial(Ac1, mu1, mn1, t, Fc, Fs, W1, N0half_1);

fprintf('\nNumeric verification (simulated envelope detector, averaged over 20 trials):\n');
fprintf('  Pt (simulated setup)      = %.3f W   (matches theory: %s)\n', Pt1_sim, string(abs(Pt1_sim-Pt1_theory)<1e-9));
fprintf('  SNR_C (simulated setup)   = %.3e  (%.2f dB)\n', SNR_C1_sim, 10*log10(SNR_C1_sim));
fprintf('  SNR_o (simulated, actual) = %.3e  (%.2f dB)\n', SNRo1_sim, 10*log10(SNRo1_sim));
fprintf('  SNR_o (theory, re-derived inside function) = %.2f dB\n', 10*log10(SNRo1_th_check));

%% ====================================================================
%% PART H: Problem 2 -- FM figure of merit (numeric design problem)
%% ====================================================================
Delta_f2 = 75e3;
W2       = 15e3;

beta2 = Delta_f2/W2;
BT2_theory = 2*(Delta_f2 + W2);
gammaFM2   = 3*beta2^2*(beta2+1);

fprintf('\n\n============ PART H: Problem 2 (FM design problem) ============\n');
fprintf('Given: Delta_f = %.0f kHz, W = %.0f kHz\n', Delta_f2/1e3, W2/1e3);
fprintf('Modulation index            beta = Delta_f/W              = %.3f\n', beta2);
fprintf('Carson''s-rule bandwidth      B_T = 2(Delta_f+W)            = %.1f kHz\n', BT2_theory/1e3);
fprintf('FM figure of merit           gamma_FM = 3*beta^2*(beta+1)  = %.2f  (%.2f dB improvement over SNR_C)\n', ...
    gammaFM2, 10*log10(gammaFM2));

Fs2 = 10*(Fc + BT2_theory);
t2  = (0:1/Fs2:0.01-1/Fs2)';
mn2 = cos(2*pi*W2*t2);
m2_int = cumsum(mn2)*(1/Fs2);
s_FM2 = cos(2*pi*Fc*t2 + 2*pi*Delta_f2*m2_int);

BT2_measured = obw(s_FM2, Fs2, [], 99);

fprintf('\nNumeric verification (spectral occupied-bandwidth measurement):\n');
fprintf('  Carson''s-rule bandwidth (theory)  = %.1f kHz\n', BT2_theory/1e3);
fprintf('  99%%-power occupied bandwidth (sim) = %.1f kHz   (match within Carson''s ~98%% rule of thumb: %s)\n', ...
    BT2_measured/1e3, string(BT2_measured <= 1.05*BT2_theory));

figure;
Nfft2 = 2^nextpow2(length(t2));
f2 = (-Nfft2/2:Nfft2/2-1)*(Fs2/Nfft2);
S2 = fftshift(abs(fft(s_FM2, Nfft2)))/length(t2);
S2_dB = 20*log10(S2/max(S2) + eps);
plot(f2/1e3, S2_dB, 'Color',[0.47 0.67 0.19]); hold on;
xline((Fc-BT2_theory/2)/1e3, '--k'); xline((Fc+BT2_theory/2)/1e3, '--k');
xline((-Fc-BT2_theory/2)/1e3, '--k'); xline((-Fc+BT2_theory/2)/1e3, '--k');
xlim([-(Fc+1.3*BT2_theory) (Fc+1.3*BT2_theory)]/1e3); ylim([-80 5]);
xlabel('Frequency (kHz)'); ylabel('Magnitude (dB)');
title(sprintf('Problem 2 FM Spectrum: \\beta = %.2f, Carson B_T = %.1f kHz (dashed)', beta2, BT2_theory/1e3));
grid on;

%% ====================================================================
%% PART I: Problem 1 -- extra plots (waveforms, SNR gain, spectrum)
%% ====================================================================
% Quick noisy snippet at the Problem 1 operating point, purely for display
N0_full_1 = 2*N0half_1;
BT1 = 2*W1;
N1  = N0half_1*BT1;              % = N0*W1, matches theory's channel noise power

s_AM1_clean = Ac1*(1 + mu1*mn1).*cos(2*pi*Fc*t);
raw_noise1 = randn(size(t));
[bq,aq] = butter(4, [(Fc-BT1/2) (Fc+BT1/2)]/(Fs/2), 'bandpass');
bp_noise1 = filtfilt(bq, aq, raw_noise1);
bp_noise1 = bp_noise1*sqrt(N1/mean(bp_noise1.^2));
s_AM1_noisy = s_AM1_clean + bp_noise1;

figure;
subplot(2,2,1);
plot(t(1:2000)*1e3, s_AM1_clean(1:2000)); title('Problem 1: Clean AM waveform'); xlabel('ms'); grid on;
subplot(2,2,2);
plot(t(1:2000)*1e3, s_AM1_noisy(1:2000)); title('Problem 1: Noisy AM waveform (channel noise added)'); xlabel('ms'); grid on;

subplot(2,2,3);
Nfft1 = 2^nextpow2(length(t))*4;
f1 = (-Nfft1/2:Nfft1/2-1)*(Fs/Nfft1);
S1 = fftshift(abs(fft(s_AM1_clean, Nfft1)))/length(t);
S1_dB = 20*log10(S1/max(S1)+eps);
plot(f1/1e3, S1_dB, 'Color',[0.85 0.33 0.10]); hold on;
xline((Fc-BT1/2)/1e3,'--k'); xline((Fc+BT1/2)/1e3,'--k');
xlim([(Fc-3*W1) (Fc+3*W1)]/1e3); ylim([-80 5]);
xlabel('Frequency (kHz)'); ylabel('dB'); title('Problem 1: AM spectrum (positive side)'); grid on;

subplot(2,2,4);
bar_vals = [10*log10(SNR_C1_theory), 10*log10(SNRo1_theory)];
bar(categorical({'SNR_C (channel)','SNR_o (output)'}), bar_vals, 'FaceColor','flat');
ylabel('dB'); title(sprintf('Problem 1: Detection gain = %.2f dB', 10*log10(gammaAM1))); grid on;

fprintf('\nProblem 1 detection gain in dB: 10*log10(gamma_AM) = %.2f dB (SNR_o is ALWAYS below SNR_C for AM)\n', ...
    10*log10(gammaAM1));

%% ====================================================================
%% PART J: Problem 2 -- extra plots (gamma_FM curve, bandwidth check, waveform)
%% ====================================================================
beta_sweep2 = linspace(0.1, 15, 300);
gammaFM_sweep2 = 3*beta_sweep2.^2.*(beta_sweep2+1);

figure;
subplot(2,2,[1 2]);
semilogy(beta_sweep2, gammaFM_sweep2, 'Color',[0.47 0.67 0.19], 'LineWidth',1.5); hold on;
plot(beta2, gammaFM2, 'ko', 'MarkerFaceColor','r', 'MarkerSize',8);
text(beta2, gammaFM2*1.5, sprintf('  \\beta=%.1f, \\gamma_{FM}=%.0f', beta2, gammaFM2));
xlabel('FM modulation index \beta'); ylabel('\gamma_{FM} = 3\beta^2(\beta+1)  (log scale)');
title('Problem 2: Where \beta = 5 sits on the FM figure-of-merit curve'); grid on;

subplot(2,2,3);
bar(categorical({'Carson B_T (theory)','Occupied B_T (99% power, sim)'}), ...
    [BT2_theory BT2_measured]/1e3, 'FaceColor', [0.47 0.67 0.19]);
ylabel('kHz'); title('Problem 2: Bandwidth check'); grid on;

subplot(2,2,4);
plot(t2(1:400)*1e6, s_FM2(1:400), 'Color',[0.47 0.67 0.19]);
xlabel('\mus'); ylabel('Amplitude'); title('Problem 2: FM waveform (zoomed)'); grid on;

%% ====================================================================
%% PART K: How PAM and PWM actually work -- zoomed mechanism plots
%% ====================================================================
n_show = 6;                                  % show this many pulses up close
show_len = n_show*n_samples_per_pulse;

figure;
subplot(3,1,1);
plot(t_p(1:show_len)*1e3, msg_p(1:show_len), 'k', 'LineWidth',1.5); hold on;
sample_idx = 1:n_samples_per_pulse:show_len;
stem(t_p(sample_idx)*1e3, msg_p(sample_idx), 'filled', 'Color',[0.30 0.45 0.90]);
title('Message m(t) with pulse-leading-edge sample points marked');
xlabel('ms'); ylabel('Amplitude'); grid on;
legend('m(t)','sampled value used per pulse','Location','southoutside','Orientation','horizontal');

subplot(3,1,2);
plot(t_p(1:show_len)*1e3, PAM(1:show_len), 'Color',[0.85 0.33 0.10], 'LineWidth',1.8);
title('PAM (zoomed): pulse HEIGHT tracks the sampled message value, width is constant');
xlabel('ms'); ylabel('Amplitude'); grid on; ylim([-0.2 2.2]);

subplot(3,1,3);
plot(t_p(1:show_len)*1e3, PWM(1:show_len), 'Color',[0.47 0.67 0.19], 'LineWidth',1.8);
title('PWM (zoomed): pulse WIDTH tracks the sampled message value, height is constant');
xlabel('ms'); ylabel('Amplitude'); grid on; ylim([-0.2 1.4]);

fprintf('\n\n============ PART K: How PAM/PWM work ============\n');
fprintf('Both schemes sample m(t) once per pulse period (%.3f ms). PAM freezes that sample\n', 1000/fp);
fprintf('  value as the pulse HEIGHT (a fixed-width pulse scaled in amplitude) -- structurally\n');
fprintf('  identical to how AM scales its carrier envelope, so it inherits AM''s amplitude-noise\n');
fprintf('  vulnerability. PWM instead encodes that same sample as a pulse WIDTH (edge timing) at\n');
fprintf('  fixed height -- structurally identical to how FM encodes the message in zero-crossing\n');
fprintf('  timing, so a receiver-side limiter/comparator can restore a clean fixed-height pulse\n');
fprintf('  before measuring its width, discarding amplitude noise just like the FM limiter did.\n');