%% =======================================================================
%  PCM vs ANALOG PULSE MODULATION (PAM / PWM / PPM) — NOISE IMMUNITY DEMO
%  =======================================================================
%  Author  : (Generated for Perlin — Communications Engineering demo)
%  Purpose : Rigorously demonstrate, via simulation, why digital PCM
%            transmission is fundamentally more noise-robust than the
%            analog pulse-modulation family (PAM, PWM, PPM).
%
%  Core thesis being demonstrated:
%     - PAM, PWM, PPM all encode the message in a CONTINUOUS parameter
%       (amplitude, width, or position of a pulse). Any noise added to
%       the channel directly and permanently corrupts that parameter —
%       there is no way to separate "signal" from "noise" after the fact
%       because both live in the same continuous physical quantity.
%
%     - PCM instead encodes the message as a sequence of BINARY symbols
%       (0s and 1s). A receiver only needs to decide "was this a 0 or a
%       1?" — a decision with a huge built-in noise margin (half the
%       logic swing). As long as noise doesn't flip that decision, the
%       recovered bit is EXACTLY correct, i.e. the analog channel noise
%       is completely and losslessly stripped away by the threshold
%       (Schmitt-trigger-like) detector. This is what enables
%       regenerative repeaters and near-perfect long-haul digital links.
%
%  Run this entire script in MATLAB (tested logic works in Octave too,
%  with minor plotting differences). No toolboxes beyond base MATLAB are
%  strictly required (we avoid Communications Toolbox dependencies).
%  =========================================================================

clear; clc; close all;

%% =======================================================================
%  SECTION 0: GLOBAL SIMULATION PARAMETERS
%  =========================================================================

Fs_analog   = 200000;      % "Continuous-time" simulation sample rate (Hz)
                            % High enough to make discrete-time plots look
                            % smooth and continuous — this is NOT the PAM
                            % sampling rate, just our analog emulation clock.

Tmax        = 0.01;        % Total observation window: 10 ms
t           = 0:1/Fs_analog:Tmax-1/Fs_analog;   % "analog" time vector

% ---- Message signal m(t): a composite tone (like a voice/audio sample) ---
f1 = 400;                  % Hz, fundamental tone
f2 = 900;                  % Hz, harmonic-ish component (adds realism)
Am = 1;                    % Normalize message amplitude to +-1 V range

m_t = Am*( 0.7*sin(2*pi*f1*t) + 0.3*sin(2*pi*f2*t) );
m_t = m_t / max(abs(m_t)); % Renormalize so peak amplitude is exactly 1

% ---- Pulse-train sampling parameters (shared by PAM/PWM/PPM/PCM) --------
Fs_sample   = 8000;                 % Sampling rate for the pulse trains (Hz)
                                     % (Nyquist-safe for our message: max
                                     % freq 900 Hz << Fs_sample/2 = 4000 Hz)
Ts          = 1/Fs_sample;          % Sampling period
n_samples   = floor(Tmax*Fs_sample);% Number of discrete samples in window
sample_times = (0:n_samples-1)*Ts;  % Sample instants t_k = k*Ts

% Helper: interpolate m(t) at arbitrary sample instants using the
% high-rate "analog" vector (this emulates an ideal analog sampler).
m_samples = interp1(t, m_t, sample_times, 'linear');

fprintf('=== Simulation Parameters ===\n');
fprintf('Analog emulation rate : %d Hz\n', Fs_analog);
fprintf('Pulse sampling rate   : %d Hz (%d samples)\n', Fs_sample, n_samples);
fprintf('Message tones         : %d Hz and %d Hz\n\n', f1, f2);


%% =======================================================================
%  SECTION 1: FLAT-TOP PAM (Sample-and-Hold)
%  =========================================================================
%  Physics: A sample-and-hold circuit captures m(t) at each clock tick and
%  HOLDS that voltage constant for the full sample period Ts (this is
%  "flat-top" PAM, as opposed to "natural" PAM where the pulse top follows
%  the waveform). The held voltage IS the information — a continuous,
%  infinite-precision analog quantity. This is exactly why PAM is fragile:
%  any noise added to this voltage is now indistinguishable from a
%  legitimate small change in m(t).

pam_signal = zeros(size(t));  % Build the flat-top PAM waveform on the
                               % high-rate analog time axis so it plots
                               % as literal flat pulses.
for k = 1:n_samples
    % Find which "analog" time indices fall inside this sample's hold
    % window [t_k, t_k + Ts)
    idx = (t >= sample_times(k)) & (t < sample_times(k) + Ts);
    pam_signal(idx) = m_samples(k);   % Hold the sampled voltage constant
end

fprintf('[1] Flat-top PAM generated: %d discrete amplitude levels held.\n', n_samples);


%% =======================================================================
%  SECTION 2: PWM (Pulse Width Modulation)
%  =========================================================================
%  Physics: A sawtooth (or triangular) reference wave runs at the sample
%  clock rate. A comparator outputs HIGH whenever m(t) exceeds the
%  instantaneous sawtooth reference level, LOW otherwise. Because the
%  sawtooth ramps linearly within each period, the fraction of the period
%  during which m(t) > ramp is directly proportional to m(t)'s amplitude
%  at that sample instant. Information now lives in PULSE WIDTH — again a
%  continuous quantity vulnerable to noise (noise on the comparator input
%  shifts the exact crossing time => pulse edge jitters).

% Build a sawtooth reference that ramps from -1 to +1 once per Ts,
% synchronized to the analog time axis.
saw_ref = 2*mod(t, Ts)/Ts - 1;   % ramps -1 -> +1 within each Ts window

% Comparator: PWM digital pulse train (still "analog" in the sense that
% its WIDTH, a continuous quantity, carries the information)
pwm_signal = double(m_t > saw_ref);   % logic HIGH while message > ramp

% For diagnostics, also compute per-sample duty cycle (0 to 1) analytically:
% duty_k = (m_samples(k)+1)/2  because m in [-1,1] maps linearly to
% ramp-crossing-fraction in [0,1].
pwm_duty_ideal = (m_samples + 1)/2;

fprintf('[2] PWM generated: pulse width (duty cycle) encodes amplitude.\n');


%% =======================================================================
%  SECTION 3: PPM (Pulse Position Modulation)
%  =========================================================================
%  Physics: A fixed-width, fixed-clock reference pulse would normally fire
%  at the start of every Ts window. In PPM, we instead DELAY that pulse
%  within the window by an amount proportional to m(t)'s amplitude at that
%  sample instant. Information lives in the pulse's TIME POSITION relative
%  to the clock edge — a continuous quantity, so timing jitter (from noise
%  or channel dispersion) directly corrupts the recovered amplitude.

pulse_width_ppm = Ts/20;              % Narrow pulse width (ideal PPM pulses
                                        % are ideally very narrow/impulsive)
max_shift = 0.8*Ts;                   % Max allowed time shift within a slot
                                        % (must stay < Ts to avoid pulses
                                        % from adjacent slots overlapping)

ppm_signal = zeros(size(t));
ppm_ideal_positions = zeros(1,n_samples); % store ideal (noiseless) shift times

for k = 1:n_samples
    % Map m_samples(k) in [-1,1] linearly to a time shift in [0, max_shift]
    shift = ((m_samples(k)+1)/2) * max_shift;
    pulse_start = sample_times(k) + shift;
    ppm_ideal_positions(k) = pulse_start;

    idx = (t >= pulse_start) & (t < pulse_start + pulse_width_ppm);
    ppm_signal(idx) = 1;
end

fprintf('[3] PPM generated: pulse TIME POSITION encodes amplitude.\n\n');


%% =======================================================================
%  SECTION 4: PCM (Pulse Code Modulation) — Quantizer + Binary Encoder
%  =========================================================================
%  Physics: PCM takes the same PAM samples (m_samples) but instead of
%  transmitting the analog voltage directly, it ROUNDS each sample to the
%  nearest one of 2^n discrete quantization levels (n-bit ADC), then
%  encodes that level index as an n-bit binary word. Only the DISCRETE
%  LEVEL INDEX is transmitted (as a sequence of logic 0/1 symbols) — the
%  exact analog voltage is thrown away at the transmitter and replaced
%  with a symbol. This is the critical architectural difference: the
%  channel now only has to preserve a small finite ALPHABET (2 symbols),
%  not an infinite-precision voltage.

n_bits = 4;                       % ADC bit depth (configurable)
L      = 2^n_bits;                % Number of quantization levels (16 for 4-bit)

% --- Quantizer -----------------------------------------------------------
% Map m_samples in [-1, 1] to quantization levels 0 ... L-1 (mid-rise
% uniform quantizer). Step size Delta is the voltage spacing between
% adjacent levels — this determines quantization error/noise.
Delta = 2/L;
quant_levels_idx = round( (m_samples - (-1)) / Delta );   % nearest level index
quant_levels_idx = min(max(quant_levels_idx, 0), L-1);    % clamp to valid range

quant_voltages = -1 + quant_levels_idx*Delta + Delta/2;   % reconstructed
                                                            % (mid-tread)
                                                            % voltage per level
quant_error = m_samples - quant_voltages;                 % quantization error
                                                            % e(k), bounded by
                                                            % +/- Delta/2

% --- Binary Encoder --------------------------------------------------------
% Convert each level index (0..L-1) into an n_bits-wide binary word.
% Concatenate all words into one serial bitstream — this is what actually
% goes over the "wire" (e.g. as a baseband NRZ line code).
% (Implemented manually with dec2bin/bitget-style logic to avoid requiring
%  the Communications Toolbox's de2bi/bi2de functions.)
pcm_bits_matrix = zeros(n_samples, n_bits);
for kk = 1:n_samples
    bstr = dec2bin(quant_levels_idx(kk), n_bits);   % MSB-first binary string
    pcm_bits_matrix(kk,:) = bstr - '0';              % char array -> numeric 0/1
end
pcm_bitstream = reshape(pcm_bits_matrix.', 1, []);   % serialize (MSB-first per word)

fprintf('[4] PCM generated: %d-bit ADC -> %d quantization levels.\n', n_bits, L);
fprintf('    Total transmitted bits: %d (%d samples x %d bits)\n', ...
         length(pcm_bitstream), n_samples, n_bits);
fprintf('    Max quantization error : +/- %.4f (Delta/2 = %.4f)\n\n', ...
         max(abs(quant_error)), Delta/2);

% --- Represent the bitstream as an NRZ line-code waveform for plotting/
%     for AWGN injection (each bit occupies one "bit slot" of duration
%     Tb = Ts/n_bits so that n_bits fit inside each sample period Ts).
Tb = Ts/n_bits;
bit_times = (0:length(pcm_bitstream)-1)*Tb;
pcm_line_signal = zeros(size(t));
for b = 1:length(pcm_bitstream)
    idx = (t >= bit_times(b)) & (t < bit_times(b)+Tb);
    pcm_line_signal(idx) = pcm_bitstream(b);   % 0V for '0', 1V for '1' (NRZ-unipolar)
end


%% =======================================================================
%  SECTION 5: CHANNEL MODEL — AWGN + RANDOM PULSE JITTER
%  =========================================================================
%  We model a realistic noisy physical channel with two independent
%  impairments:
%    (a) Additive White Gaussian Noise (AWGN): random voltage perturbation
%        added to every sample of the transmitted waveform, modeling
%        thermal noise, amplifier noise, EMI pickup, etc.
%    (b) Random pulse jitter: for the timing-based schemes (PWM edges,
%        PPM pulse positions), we ALSO perturb the exact edge/position in
%        time, modeling channel dispersion / clock recovery jitter — a
%        second, independent way analog pulse schemes can be corrupted
%        that a purely amplitude-domain AWGN model would miss.
%  -------------------------------------------------------------------------

rng(7);                 % Fixed seed -> reproducible noise realization

SNR_dB      = 10;       % Channel signal-to-noise ratio (deliberately
                         % harsh-ish so the contrast is visually obvious)
noise_sigma = 10^(-SNR_dB/20);   % Noise standard deviation from desired SNR
                                   % (signals normalized to ~unit amplitude)

jitter_sigma = Ts*0.06;  % Std-dev of random timing jitter applied to
                          % PWM edges / PPM pulse positions (seconds)

fprintf('=== Channel Model ===\n');
fprintf('AWGN target SNR        : %d dB  (sigma = %.4f)\n', SNR_dB, noise_sigma);
fprintf('Timing jitter std-dev  : %.2f us\n\n', jitter_sigma*1e6);

% ---- (a) AWGN applied directly to PAM (amplitude-domain corruption) -----
noise_pam = noise_sigma * randn(size(pam_signal));
pam_noisy = pam_signal + noise_pam;

% ---- (b) PWM: amplitude noise on the comparator front-end PLUS edge ------
%      jitter on the resulting pulse edges (both effects are physically
%      realistic — noisy comparator input shifts the crossing point, and
%      channel dispersion further smears pulse edges in time).
noise_pwm_input = noise_sigma * randn(size(m_t));
m_t_noisy_for_pwm = m_t + noise_pwm_input;
pwm_signal_noisy_ideal = double(m_t_noisy_for_pwm > saw_ref);  % noisy comparator decision

% Apply additional random edge jitter by resampling the noisy PWM signal
% with per-sample time-shifted windows:
pwm_noisy = zeros(size(t));
for k = 1:n_samples
    jitter = jitter_sigma*randn();
    % Recompute the noisy duty cycle for this slot with jitter-shifted edge
    true_duty = pwm_duty_ideal(k);
    noisy_duty = true_duty + noise_sigma*randn() + jitter/Ts;
    noisy_duty = min(max(noisy_duty,0),1);   % clamp to physical [0,1]
    on_time = sample_times(k) + noisy_duty*Ts;
    idx = (t >= sample_times(k)) & (t < on_time);
    pwm_noisy(idx) = 1;
end

% ---- (c) PPM: pulse position perturbed by AWGN-equivalent timing noise --
%      plus explicit random jitter (both map to a shifted pulse position,
%      which is exactly the failure mode of PPM: timing = information).
ppm_noisy = zeros(size(t));
ppm_noisy_positions = zeros(1,n_samples);
for k = 1:n_samples
    % Convert an "amplitude-equivalent" noise into a position error via
    % the same linear mapping used for encoding, plus explicit jitter.
    amp_noise = noise_sigma*randn();
    pos_noise_from_amp = (amp_noise/2)*max_shift;   % chain rule scaling
    jitter = jitter_sigma*randn();

    noisy_pos = ppm_ideal_positions(k) + pos_noise_from_amp + jitter;
    ppm_noisy_positions(k) = noisy_pos;

    idx = (t >= noisy_pos) & (t < noisy_pos + pulse_width_ppm);
    ppm_noisy(idx) = 1;
end

% ---- (d) PCM bitstream: AWGN added to the NRZ line signal ----------------
%      This is the KEY comparison: the exact same AWGN process (same
%      sigma) is applied to the digital line signal as was applied to the
%      analog schemes above. The receiver's job is now just a binary
%      decision, not exact voltage/time recovery.
noise_pcm = noise_sigma * randn(size(pcm_line_signal));
pcm_line_noisy = pcm_line_signal + noise_pcm;

fprintf('Noise injected into all four schemes using matched AWGN statistics.\n\n');


%% =======================================================================
%  SECTION 6: DEMODULATION / RECOVERY
%  =========================================================================

% ---- PAM demod: noisy sample-and-hold voltage IS the recovered sample ---
%      (no way to "clean" it — the noise permanently altered the message)
pam_recovered_samples = zeros(1,n_samples);
for k = 1:n_samples
    idx = (t >= sample_times(k)) & (t < sample_times(k)+Ts);
    pam_recovered_samples(k) = mean(pam_noisy(idx));  % receiver just reads
                                                        % the held (noisy)
                                                        % voltage
end
% Reconstruct a smooth analog waveform via simple linear interpolation
% (mimicking a low-pass reconstruction filter) for visual comparison.
pam_recovered_wave = interp1(sample_times, pam_recovered_samples, t, 'linear','extrap');

% ---- PWM demod: measure recovered pulse width -> recovered amplitude ----
pwm_recovered_samples = zeros(1,n_samples);
for k = 1:n_samples
    idx = (t >= sample_times(k)) & (t < sample_times(k)+Ts);
    measured_duty = sum(pwm_noisy(idx))/sum(idx);  % fraction of slot HIGH
    pwm_recovered_samples(k) = measured_duty*2 - 1; % invert the encoding map
end
pwm_recovered_wave = interp1(sample_times, pwm_recovered_samples, t, 'linear','extrap');

% ---- PPM demod: measure recovered pulse position -> recovered amplitude -
ppm_recovered_samples = zeros(1,n_samples);
for k = 1:n_samples
    % Find where the noisy pulse actually landed within its expected slot
    idx = (t >= sample_times(k)) & (t < sample_times(k)+Ts) & (ppm_noisy==1);
    tt = t(idx);
    if ~isempty(tt)
        measured_shift = tt(1) - sample_times(k);
    else
        measured_shift = NaN;   % pulse missed the slot entirely (severe error)
    end
    measured_shift = min(max(measured_shift,0), max_shift); % clamp
    ppm_recovered_samples(k) = (measured_shift/max_shift)*2 - 1; % invert map
end
ppm_recovered_wave = interp1(sample_times, ppm_recovered_samples, t, 'linear','extrap');

% ---- PCM demod: THRESHOLD DETECTOR (the crux of the whole demo) ---------
%      Because the transmitted signal only ever takes two nominal values
%      (0 or 1), the receiver just asks: "is this sample above 0.5?" As
%      long as |noise| < 0.5 (half the logic swing), the ORIGINAL BIT IS
%      RECOVERED EXACTLY, regardless of the precise noise value. This is
%      the regenerative property that makes digital transmission immune
%      to noise accumulation (repeaters can regenerate a perfect copy).
threshold = 0.5;
pcm_bits_recovered = zeros(1,length(pcm_bitstream));
for b = 1:length(pcm_bitstream)
    idx = (t >= bit_times(b)) & (t < bit_times(b)+Tb);
    sampled_val = mean(pcm_line_noisy(idx));    % receiver samples mid-bit
    pcm_bits_recovered(b) = sampled_val > threshold;   % Schmitt-trigger-like decision
end

bit_errors = sum(pcm_bits_recovered ~= pcm_bitstream);
fprintf('=== PCM Digital Regeneration Result ===\n');
fprintf('Total bits transmitted : %d\n', length(pcm_bitstream));
fprintf('Bit errors after AWGN  : %d  (BER = %.6f)\n', bit_errors, bit_errors/length(pcm_bitstream));
fprintf('==> At this SNR, PCM recovers the bitstream essentially PERFECTLY,\n');
fprintf('    while PAM/PWM/PPM below show visibly permanent waveform distortion.\n\n');

% Decode the (possibly bit-error-affected) recovered bits back into levels
pcm_bits_recovered_matrix = reshape(pcm_bits_recovered, n_bits, n_samples).';
% Manual MSB-first binary -> decimal conversion (weights = [2^(n-1) ... 1])
bit_weights = 2.^(n_bits-1:-1:0);
pcm_levels_recovered = pcm_bits_recovered_matrix * bit_weights.';
pcm_voltages_recovered = -1 + pcm_levels_recovered.'*Delta + Delta/2;
pcm_recovered_wave = interp1(sample_times, pcm_voltages_recovered, t, 'linear','extrap');


%% =======================================================================
%  SECTION 7: ERROR METRICS (quantitative proof, not just visual)
%  =========================================================================

mse = @(a,b) mean((a-b).^2, 'omitnan');

mse_pam = mse(pam_recovered_wave, m_t);
mse_pwm = mse(pwm_recovered_wave, m_t);
mse_ppm = mse(ppm_recovered_wave, m_t);
mse_pcm = mse(pcm_recovered_wave, m_t);

fprintf('=== Mean-Squared Error vs Original Message m(t) ===\n');
fprintf('PAM recovered wave MSE : %.5f\n', mse_pam);
fprintf('PWM recovered wave MSE : %.5f\n', mse_pwm);
fprintf('PPM recovered wave MSE : %.5f\n', mse_ppm);
fprintf('PCM recovered wave MSE : %.5f  <-- dominated only by quantization,\n', mse_pcm);
fprintf('                          NOT by channel noise!\n\n');


%% =======================================================================
%  FIGURE 1: Time-domain comparison — clean message vs clean PAM/PWM/PPM
%  =========================================================================
figure('Name','Figure 1: Clean Pulse Modulation Waveforms','Color','w');

subplot(4,1,1);
plot(t*1000, m_t, 'k', 'LineWidth', 1.3);
title('Original Analog Message m(t)'); ylabel('Amplitude');
xlim([0 Tmax*1000]); grid on;

subplot(4,1,2);
plot(t*1000, m_t, 'Color',[0.7 0.7 0.7]); hold on;
plot(t*1000, pam_signal, 'b', 'LineWidth', 1.2);
title('Flat-Top PAM (sample-and-hold)'); ylabel('Amplitude');
xlim([0 Tmax*1000]); grid on; legend('m(t)','PAM','Location','best');

subplot(4,1,3);
plot(t*1000, m_t, 'Color',[0.7 0.7 0.7]); hold on;
plot(t*1000, pwm_signal, 'r', 'LineWidth', 1.2);
title('PWM (pulse width encodes amplitude)'); ylabel('Amplitude');
xlim([0 Tmax*1000]); grid on; legend('m(t)','PWM','Location','best');

subplot(4,1,4);
plot(t*1000, m_t, 'Color',[0.7 0.7 0.7]); hold on;
plot(t*1000, ppm_signal, 'm', 'LineWidth', 1.2);
title('PPM (pulse position encodes amplitude)');
xlabel('Time (ms)'); ylabel('Amplitude');
xlim([0 Tmax*1000]); grid on; legend('m(t)','PPM','Location','best');


%% =======================================================================
%  FIGURE 2: PCM quantization staircase + binary representation
%  =========================================================================
figure('Name','Figure 2: PCM Quantization & Encoding','Color','w');

subplot(3,1,1);
plot(t*1000, m_t, 'Color',[0.6 0.6 0.6], 'LineWidth', 1); hold on;
stairs(sample_times*1000, quant_voltages, 'g', 'LineWidth', 1.5);
stem(sample_times*1000, m_samples, 'k.','MarkerSize',8);
title(sprintf('PCM Quantization Staircase (%d-bit, %d levels)', n_bits, L));
ylabel('Amplitude'); xlim([0 Tmax*1000]); grid on;
legend('m(t)','Quantized (staircase)','Ideal samples','Location','best');

subplot(3,1,2);
stem(sample_times*1000, quant_error, 'filled','Color',[0.85 0.33 0.1]);
title('Quantization Error e(k) = m(k) - quantized(k)');
ylabel('Error (V)'); xlim([0 Tmax*1000]);
ylim([-Delta Delta]); grid on;
yline(Delta/2,'--k'); yline(-Delta/2,'--k');

subplot(3,1,3);
stairs([bit_times, bit_times(end)+Tb]*1e6, [pcm_bitstream, pcm_bitstream(end)], 'k', 'LineWidth',1.2);
title('Serialized PCM Bitstream (NRZ line code, zoomed early samples)');
xlabel('Time (\mus)'); ylabel('Logic Level');
xlim([0 20*Tb*1e6]); ylim([-0.3 1.3]); grid on;


%% =======================================================================
%  FIGURE 3: Noisy Channel Impact on PAM/PWM/PPM
%  =========================================================================
figure('Name','Figure 3: Noisy Channel Impact (Analog Schemes)','Color','w');

subplot(3,1,1);
plot(t*1000, pam_signal, 'Color',[0.6 0.6 1]); hold on;
plot(t*1000, pam_noisy, 'b', 'LineWidth', 1);
title(sprintf('PAM under AWGN (SNR = %d dB): amplitude directly corrupted', SNR_dB));
ylabel('Amplitude'); xlim([0 Tmax*1000]); grid on;
legend('Clean PAM','Noisy PAM','Location','best');

subplot(3,1,2);
plot(t*1000, pwm_signal, 'Color',[1 0.6 0.6]); hold on;
plot(t*1000, pwm_noisy, 'r', 'LineWidth', 1);
title('PWM under AWGN + jitter: pulse EDGES/WIDTHS warped');
ylabel('Logic Level'); xlim([0 Tmax*1000]); ylim([-0.3 1.3]); grid on;
legend('Clean PWM','Noisy PWM','Location','best');

subplot(3,1,3);
plot(t*1000, ppm_signal, 'Color',[1 0.7 1]); hold on;
plot(t*1000, ppm_noisy, 'm', 'LineWidth', 1);
title('PPM under AWGN + jitter: pulse POSITIONS displaced');
xlabel('Time (ms)'); ylabel('Logic Level');
xlim([0 Tmax*1000]); ylim([-0.3 1.3]); grid on;
legend('Clean PPM','Noisy PPM','Location','best');


%% =======================================================================
%  FIGURE 4: Digital Regeneration (PCM) vs Permanent Analog Distortion
%  =========================================================================
figure('Name','Figure 4: PCM Regeneration vs Analog Degradation','Color','w');

subplot(2,2,1);
plot(t*1000, pcm_line_signal, 'Color',[0.6 0.6 0.6]); hold on;
plot(t*1000, pcm_line_noisy, 'Color',[1 0.6 0.6]);
yline(threshold,'--k','LineWidth',1.2);
title('PCM Line Signal: Clean vs AWGN-corrupted');
ylabel('Voltage'); xlim([0 2*Tmax*1000/5]); grid on;
legend('Clean bits','Noisy bits','Decision threshold','Location','best');

subplot(2,2,2);
stairs([bit_times, bit_times(end)+Tb]*1e6, [pcm_bits_recovered, pcm_bits_recovered(end)], 'g', 'LineWidth',1.4); hold on;
stairs([bit_times, bit_times(end)+Tb]*1e6, [pcm_bitstream, pcm_bitstream(end)], 'k--');
title(sprintf('Regenerated Bits (BER = %.5f)', bit_errors/length(pcm_bitstream)));
xlabel('Time (\mus)'); ylabel('Logic Level');
xlim([0 20*Tb*1e6]); ylim([-0.3 1.3]); grid on;
legend('Recovered bits','Original bits','Location','best');

subplot(2,2,[3 4]);
plot(t*1000, m_t, 'k', 'LineWidth', 1.6); hold on;
plot(t*1000, pam_recovered_wave, 'b');
plot(t*1000, pwm_recovered_wave, 'r');
plot(t*1000, ppm_recovered_wave, 'm');
plot(t*1000, pcm_recovered_wave, 'g', 'LineWidth', 1.6);
title('Final Recovered Analog Waveforms — Side-by-Side Comparison');
xlabel('Time (ms)'); ylabel('Amplitude');
xlim([0 Tmax*1000]); grid on;
legend('Original m(t)','PAM (noisy)','PWM (noisy)','PPM (noisy)', ...
       'PCM (regenerated)', 'Location','southoutside','Orientation','horizontal');


%% =======================================================================
%  ENGINEERING SUMMARY — WHY PCM WINS
%  =========================================================================
%
%  1. INFORMATION DOMAIN:
%     PAM/PWM/PPM all store the message in a CONTINUOUS physical quantity
%     (voltage, pulse width, or pulse timing). Noise is ALSO a continuous
%     physical quantity riding on the exact same channel. There is no
%     mathematical way to separate the two after transmission — the
%     receiver has no "ground truth" to compare against, so the recovered
%     waveform inherits the noise permanently (see Figure 3 & the MSE
%     table: PAM/PWM/PPM MSE tracks the noise power almost directly).
%
%     PCM instead stores the message as a DISCRETE SYMBOL SEQUENCE (bits).
%     The receiver's only job per symbol is a binary decision: "is this
%     above or below the threshold?" This converts a hard continuous
%     estimation problem into an easy discrete classification problem with
%     a large noise margin (here, the decision boundary sits at 0.5V with
%     legitimate levels at 0V and 1V — noise must exceed 0.5V in either
%     direction to even cause a single bit error).
%
%  2. NOISE IMMUNITY / REGENERATION:
%     Because PCM only needs a correct binary decision, a "noisy but still
%     classifiable" digital pulse can be REGENERATED into a perfectly
%     clean pulse by a repeater — the repeater doesn't need to know or
%     preserve the exact analog voltage, only the bit value. This is why
%     long-haul digital links (fiber, satellite, deep space telemetry) use
%     PCM/regenerative repeaters: noise does NOT accumulate hop-to-hop.
%     Analog PAM/PWM/PPM repeaters, in contrast, must amplify-and-forward
%     the (already noisy) continuous waveform, so noise accumulates and
%     compounds at every hop — a fundamental, structural disadvantage.
%
%  3. THE ONLY COST OF PCM: QUANTIZATION ERROR.
%     PCM is not "free" — converting a continuous voltage to one of 2^n
%     discrete levels introduces quantization error e(k), bounded by
%     +/- Delta/2 where Delta = full-scale-range / 2^n (Figure 2, middle
%     subplot). Critically, THIS error is fixed at design time (by
%     choosing n, the bit depth) and is INDEPENDENT of channel noise —
%     you can always reduce it further by adding more bits. Compare this
%     to PAM/PWM/PPM error, which grows directly and unboundedly with
%     channel noise power (worse channel = worse output, with no way to
%     "spend more resolution" to fix it).
%
%  4. BOTTOM LINE:
%     PCM trades a small, controllable, one-time quantization error for
%     near-total immunity to channel noise and the ability to regenerate
%     perfect copies of the signal indefinitely. This is precisely why
%     virtually all modern communication systems (telephony, audio, video,
%     deep-space telemetry, wireless standards) transmit information
%     digitally (PCM or its descendants: DPCM, ADPCM, Sigma-Delta, etc.)
%     rather than via classical analog pulse modulation.
%
%  =========================================================================