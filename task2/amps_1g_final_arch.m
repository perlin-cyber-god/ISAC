%% ========================================================================
%  AMPS Multi-User FDMA Simulation — FINAL COMPLETE VERSION
%  Incorporates ALL fixes discovered during debugging:
%   1. Proper (realizable) pre/de-emphasis shelving filters
%   2. IF carrier (fIF) so instantaneous frequency never crosses zero
%      (required for Hilbert/complex-analytic demod to be valid)
%   3. SSB (analytic) upconversion per user -> clean FDMA spectrum
%   4. Complex-domain channel selection (never take real() before filtering)
%   5. Elliptic channel-select filter, passband wide enough to cover the
%      full Carson bandwidth, sharp transition to reject adjacent users
%   6. Delay-and-conjugate FM discriminator (no unwrap() instability)
%   7. Amplitude limiter before discrimination (matches real FM receivers)
%   8. Every stage plotted separately + fully logged to command window
%  ========================================================================
clear; close all; clc;

fprintf('======================================================\n');
fprintf(' AMPS FDMA SIMULATION — FINAL INSTRUMENTED VERSION\n');
fprintf('======================================================\n\n');

%% ---------------------------------------------------------------------
%  STEP 0: System Parameters
%  ---------------------------------------------------------------------
Fs         = 960e3;      % Sampling rate
Tsim       = 0.3;         % 300 ms — long enough for filters to settle
t          = 0:1/Fs:Tsim-1/Fs;
N          = length(t);

fdev       = 12e3;        % Peak FM deviation (Hz) - AMPS spec
channel_bw = 30e3;        % AMPS channel spacing
fIF        = 40e3;        % IF carrier - MUST exceed fdev so inst. freq
                           % never goes negative (required for valid
                           % Hilbert/complex-analytic demodulation)
kf         = fdev;
NFFT       = 2^nextpow2(N);
faxis      = (-NFFT/2:NFFT/2-1)*(Fs/NFFT);

fprintf('--- STEP 0: System Parameters ---\n');
fprintf('Fs            = %.0f Hz\n', Fs);
fprintf('Tsim          = %.3f s (%d samples)\n', Tsim, N);
fprintf('Peak deviation (fdev) = %.0f Hz\n', fdev);
fprintf('IF carrier (fIF)      = %.0f Hz (must be > fdev)\n', fIF);
fprintf('Channel bandwidth     = %.0f Hz\n', channel_bw);
fprintf('NFFT for spectra      = %d\n\n', NFFT);

%% ---------------------------------------------------------------------
%  STEP 0b: Filter design
%  ---------------------------------------------------------------------
tau  = 75e-6;   tau2 = tau/20;
[b_pre, a_pre]       = bilinear([tau 1], [tau2 1], Fs);
[b_deemph, a_deemph] = bilinear([tau2 1], [tau 1], Fs);
[b_lpf, a_lpf]       = butter(6, 3.5e3/(Fs/2));

% Elliptic channel-select filter: passband wide enough to cover the full
% Carson bandwidth (fdev+3kHz audio ~ 15kHz) around the IF, sharp enough
% to reject the neighbor 30kHz away
Rp = 0.5; Rs = 50;
Wp = 15.5e3/(Fs/2);
Ws = 27e3/(Fs/2);
[n_ellip, Wn_ellip] = ellipord(Wp, Ws, Rp, Rs);
[b_chan, a_chan] = ellip(n_ellip, Rp, Rs, Wn_ellip, 'low');

[gd_pre,~]    = grpdelay(b_pre, a_pre, 1, Fs);
[gd_deemph,~] = grpdelay(b_deemph, a_deemph, 1, Fs);
[gd_lpf,~]    = grpdelay(b_lpf, a_lpf, 1, Fs);
[gd_chan,~]   = grpdelay(b_chan, a_chan, 1, Fs);

fprintf('--- STEP 0b: Filter Design ---\n');
fprintf('Pre-emphasis   : tau=%.2fus, tau2=%.2fus | group delay ~ %.1f samples\n', tau*1e6, tau2*1e6, gd_pre(1));
fprintf('De-emphasis    : inverse of pre-emphasis  | group delay ~ %.1f samples\n', gd_deemph(1));
fprintf('Demod LPF      : 6th-order Butterworth, 3.5kHz cutoff | group delay ~ %.1f samples\n', gd_lpf(1));
fprintf('Channel filter : elliptic order=%d, Wp=%.1fkHz, Ws=%.1fkHz, Rp=%gdB, Rs=%ddB | group delay ~ %.1f samples\n\n', ...
    n_ellip, Wp*(Fs/2)/1e3, Ws*(Fs/2)/1e3, Rp, Rs, gd_chan(1));

%% ---------------------------------------------------------------------
%  STEP 1: Define 3 FDMA users
%  ---------------------------------------------------------------------
users(1).tones = [500 1200 2200];  users(1).fc = -channel_bw;
users(2).tones = [700 1500 2600];  users(2).fc = 0;
users(3).tones = [400 1000 1900];  users(3).fc = +channel_bw;

target_user = 2;                       % which user the receiver tunes to
target_fc   = users(target_user).fc;

fprintf('--- STEP 1: FDMA Channel Plan ---\n');
for k = 1:3
    fprintf('User %d: tones = [%d %d %d] Hz | carrier offset = %+.0f kHz\n', ...
        k, users(k).tones(1), users(k).tones(2), users(k).tones(3), users(k).fc/1e3);
end
fprintf('Target user for reception = %d (offset %+.0f kHz)\n\n', target_user, target_fc/1e3);

figure('Name','Step1_VoiceSignals');
for k = 1:3
    f = users(k).tones;
    msg = 0.5*sin(2*pi*f(1)*t) + 0.3*sin(2*pi*f(2)*t) + 0.2*sin(2*pi*f(3)*t);
    msg = msg / max(abs(msg));
    users(k).audio_msg = msg;

    subplot(3,2,2*k-1);
    plot(t(1:2000)*1e3, msg(1:2000));
    title(sprintf('User %d Voice (Time)', k)); xlabel('ms');

    subplot(3,2,2*k);
    Y = abs(fft(msg, NFFT)/NFFT);
    plot((0:NFFT/2-1)*Fs/NFFT, 2*Y(1:NFFT/2)); xlim([0 4000]);
    title(sprintf('User %d Voice (Spectrum)', k)); xlabel('Hz');

    fprintf('User %d voice: peak amplitude = %.3f (normalized), RMS = %.4f\n', ...
        k, max(abs(msg)), rms(msg));
end
fprintf('\n');

%% ---------------------------------------------------------------------
%  STEP 2: Pre-emphasis
%  ---------------------------------------------------------------------
figure('Name','Step2_PreEmphasis');
for k = 1:3
    preemph = filter(b_pre, a_pre, users(k).audio_msg);
    preemph = preemph / max(abs(preemph));
    users(k).preemph = preemph;

    subplot(3,1,k);
    plot(t(1:2000)*1e3, users(k).audio_msg(1:2000), 'b'); hold on;
    plot(t(1:2000)*1e3, preemph(1:2000), 'r--');
    legend('Original','Pre-emphasized');
    title(sprintf('User %d: Pre-emphasis Effect', k)); xlabel('ms');

    fprintf('User %d pre-emphasis: output peak = %.3f (renormalized)\n', k, max(abs(preemph)));
end
fprintf('\n');

%% ---------------------------------------------------------------------
%  STEP 3: FM Modulation WITH IF carrier (inst. freq always positive)
%  ---------------------------------------------------------------------
figure('Name','Step3_FMModulation');
for k = 1:3
    phase = 2*pi*kf*cumsum(users(k).preemph)/Fs;
    inst_freq_baseband = [0, diff(phase)/(2*pi)*Fs];   % deviation only, centered at 0
    inst_freq_true      = fIF + inst_freq_baseband;     % actual inst. freq with IF carrier

    fm_baseband = cos(2*pi*fIF*t + phase);               % carrier now present

    users(k).phase = phase;
    users(k).fm_baseband = fm_baseband;

    subplot(3,3,3*k-2);
    plot(t(1:1000)*1e3, fm_baseband(1:1000));
    title(sprintf('User %d FM Signal (with IF carrier)', k)); xlabel('ms');

    subplot(3,3,3*k-1);
    plot(t(1:1000)*1e3, inst_freq_true(1:1000));
    yline(0,'r--');
    title(sprintf('User %d Instantaneous Freq (true)', k)); xlabel('ms'); ylabel('Hz');

    subplot(3,3,3*k);
    Yfm = abs(fftshift(fft(fm_baseband, NFFT)));
    plot(faxis/1e3, 20*log10(Yfm/max(Yfm))); xlim([0 100]); ylim([-80 0]);
    title(sprintf('User %d FM Spectrum (around fIF)', k)); xlabel('kHz');

    fprintf('User %d FM: inst. freq range = [%.0f, %.0f] Hz (should be ALL POSITIVE)\n', ...
        k, min(inst_freq_true), max(inst_freq_true));
    if min(inst_freq_true) <= 0
        fprintf('*** WARNING: instantaneous frequency still crosses zero — increase fIF.\n');
    end
end
fprintf('\n');

%% ---------------------------------------------------------------------
%  STEP 4: FDMA Multiplex — SSB (analytic) upconversion to each channel slot
%  ---------------------------------------------------------------------
composite_tx = zeros(size(t));
figure('Name','Step4_FDMAUpconversion');
for k = 1:3
    fm_analytic = hilbert(users(k).fm_baseband);
    fm_upconverted = real(fm_analytic .* exp(1j*2*pi*users(k).fc*t));
    users(k).fm_upconverted = fm_upconverted;
    composite_tx = composite_tx + fm_upconverted;

    subplot(3,1,k);
    Yk = abs(fftshift(fft(fm_upconverted, NFFT)));
    plot(faxis/1e3, 20*log10(Yk/max(Yk))); xlim([-60+40 60+40]); ylim([-80 0]);
    title(sprintf('User %d Upconverted (channel offset %+.0f kHz, centered near fIF)', k, users(k).fc/1e3));
    xlabel('kHz');

    fprintf('User %d upconverted: carrier offset = %+.0f kHz, signal power = %.4f\n', ...
        k, users(k).fc/1e3, mean(fm_upconverted.^2));
end
fprintf('\n');

figure('Name','Step4b_CompositeSpectrum');
Ycomp = abs(fftshift(fft(composite_tx, NFFT)));
plot(faxis/1e3, 20*log10(Ycomp/max(Ycomp)));
xlim([-60+40 60+40]); ylim([-80 0]); grid on;
xlabel('Frequency (kHz)'); ylabel('dB');
title('Composite FDMA Spectrum — All 3 Users (around IF, SSB upconversion)');

fprintf('Composite TX signal: peak = %.3f, RMS = %.4f, total power = %.4f\n\n', ...
    max(abs(composite_tx)), rms(composite_tx), mean(composite_tx.^2));

%% ---------------------------------------------------------------------
%  STEP 5: Channel — shared AWGN
%  ---------------------------------------------------------------------
SNR_dB = 20;
rx_air = awgn(composite_tx, SNR_dB, 'measured');

figure('Name','Step5_ChannelEffect');
Yrx = abs(fftshift(fft(rx_air, NFFT)));
plot(faxis/1e3, 20*log10(Yrx/max(Yrx)));
xlim([-60+40 60+40]); ylim([-80 0]); grid on;
xlabel('kHz'); title(sprintf('Received Composite Spectrum after AWGN (SNR=%d dB)', SNR_dB));

fprintf('--- STEP 5: Channel ---\n');
fprintf('Applied AWGN at SNR = %d dB\n', SNR_dB);
fprintf('RX air signal: peak = %.3f, RMS = %.4f\n\n', max(abs(rx_air)), rms(rx_air));

%% ---------------------------------------------------------------------
%  STEP 5b: DEBUG — noiseless control test (confirms structural correctness)
%  ---------------------------------------------------------------------
fprintf('--- STEP 5b: Noiseless Control Test ---\n');

rx_air_clean = composite_tx;
lo_test = exp(-1j*2*pi*target_fc*t);
rx_dc_clean = rx_air_clean .* lo_test;
rx_ch_clean = filter(b_chan, a_chan, real(rx_dc_clean)) + 1j*filter(b_chan, a_chan, imag(rx_dc_clean));

env_clean = abs(rx_ch_clean);
fprintf('Noiseless envelope: min = %.6f, mean = %.4f, std/mean = %.4f\n', ...
    min(env_clean), mean(env_clean), std(env_clean)/mean(env_clean));

null_thresh_clean = 0.05*mean(env_clean);
n_nulls_clean = sum(env_clean < null_thresh_clean);
fprintf('Noiseless null count = %d out of %d (%.4f%%)\n', ...
    n_nulls_clean, length(env_clean), 100*n_nulls_clean/length(env_clean));

if n_nulls_clean > 100
    fprintf('*** STRUCTURAL BUG STILL PRESENT: nulls persist with ZERO noise.\n');
else
    fprintf('*** Chain is structurally healthy — envelope stays well away from zero.\n');
end
fprintf('\n');

%% ---------------------------------------------------------------------
%  STEP 6: Receiver — tune to target user (complex downconvert + filter)
%  ---------------------------------------------------------------------
fprintf('--- STEP 6: Receiver Tuning ---\n');
fprintf('Target user = %d | Tuning LO to offset = %+.0f kHz\n', target_user, target_fc/1e3);

lo = exp(-1j*2*pi*target_fc*t);
rx_downconverted_complex = rx_air .* lo;    % KEEP COMPLEX

rx_channel_complex = filter(b_chan, a_chan, real(rx_downconverted_complex)) + ...
                  1j*filter(b_chan, a_chan, imag(rx_downconverted_complex));

figure('Name','Step6_ChannelSelection');
subplot(2,1,1);
Yd = abs(fftshift(fft(rx_downconverted_complex, NFFT)));
plot(faxis/1e3, 20*log10(Yd/max(Yd))); xlim([-60+40 60+40]); ylim([-80 0]);
title('After Complex Downconversion (target user centered near fIF)'); xlabel('kHz');

subplot(2,1,2);
Yc = abs(fftshift(fft(rx_channel_complex, NFFT)));
plot(faxis/1e3, 20*log10(Yc/max(Yc))); xlim([-60+40 60+40]); ylim([-80 0]);
title('After Channel-Select Filter (other users rejected)'); xlabel('kHz');

fprintf('Downconverted signal: peak(|.|) = %.3f, RMS(|.|) = %.4f\n', max(abs(rx_downconverted_complex)), rms(abs(rx_downconverted_complex)));
fprintf('Post-channel-filter : peak(|.|) = %.3f, RMS(|.|) = %.4f\n\n', max(abs(rx_channel_complex)), rms(abs(rx_channel_complex)));

%% ---------------------------------------------------------------------
%  STEP 6b: DEBUG — envelope diagnostics (after channel selection, with noise)
%  ---------------------------------------------------------------------
envelope = abs(rx_channel_complex);

figure('Name','Step6b_EnvelopeDebug');
subplot(2,1,1);
plot(t(1:5000)*1e3, envelope(1:5000));
title('Envelope |rx\_channel\_complex| — look for near-zero dips');
xlabel('ms'); ylabel('|signal|'); grid on;

subplot(2,1,2);
histogram(envelope, 100);
title('Histogram of envelope magnitude');
xlabel('|signal|'); ylabel('count');

fprintf('--- STEP 6b: Envelope Diagnostics ---\n');
fprintf('Envelope min = %.6f, mean = %.4f, max = %.4f\n', min(envelope), mean(envelope), max(envelope));

null_thresh = 0.05 * mean(envelope);
n_nulls = sum(envelope < null_thresh);
fprintf('Samples below %.4f (5%% of mean) = %d out of %d (%.4f%%)\n', ...
    null_thresh, n_nulls, length(envelope), 100*n_nulls/length(envelope));
fprintf('Envelope std/mean ratio = %.4f (should be small, e.g. <0.3, for healthy constant-envelope FM)\n', ...
    std(envelope)/mean(envelope));
fprintf('\n');

%% ---------------------------------------------------------------------
%  STEP 6c: DEBUG — channel filter rejection quantified
%  ---------------------------------------------------------------------
[H_chan, f_chan] = freqz(b_chan, a_chan, 8192, Fs);
H_chan_dB = 20*log10(abs(H_chan));

figure('Name','Step6c_FilterRejection');
plot(f_chan/1e3, H_chan_dB); hold on;
xline(15, 'g--', 'Channel edge (15kHz)');
xline(30, 'r--', 'Adjacent channel center (30kHz)');
xlim([0 60]); ylim([-100 5]); grid on;
xlabel('Frequency (kHz)'); ylabel('Magnitude (dB)');
title('Channel-Select Filter Response vs Adjacent User Location');

[~, idx30] = min(abs(f_chan - channel_bw));
atten_at_30k = H_chan_dB(idx30);
gain_at_edge = H_chan_dB(find(f_chan>=15e3,1));

fprintf('--- STEP 6c: Filter Rejection Diagnostics ---\n');
fprintf('Filter gain at 0 kHz (passband)   = %.2f dB\n', H_chan_dB(1));
fprintf('Filter gain at 15 kHz (edge)      = %.2f dB\n', gain_at_edge);
fprintf('Filter gain at 30 kHz (adjacent)  = %.2f dB\n', atten_at_30k);
fprintf('\n');

%% ---------------------------------------------------------------------
%  STEP 7: FM Demodulation — delay-and-conjugate discriminator + limiter,
%           then remove the IF carrier to recover baseband deviation
%  ---------------------------------------------------------------------
env = abs(rx_channel_complex);
env_floor = 0.05 * mean(env);
env_safe = max(env, env_floor);
rx_limited = rx_channel_complex ./ env_safe;    % limiter

fprintf('--- STEP 7: FM Demodulation ---\n');
fprintf('Envelope floor applied at %.6f (%d samples clamped)\n', env_floor, sum(env < env_floor));

demod_freq_raw = [0, (Fs/(2*pi)) * angle( rx_limited(2:end) .* conj(rx_limited(1:end-1)) )];
demod_freq = demod_freq_raw - fIF;              % remove IF carrier -> recover deviation
audio_demod = demod_freq / kf;
audio_demod_lpf = filter(b_lpf, a_lpf, audio_demod);

figure('Name','Step7_Demodulation');
subplot(2,1,1);
plot(t(1:1000)*1e3, demod_freq(1:1000));
title('Demodulated Instantaneous Frequency (raw, IF removed)'); xlabel('ms'); ylabel('Hz');
subplot(2,1,2);
plot(t(1:1000)*1e3, audio_demod_lpf(1:1000));
title('Demodulated Audio (after LPF)'); xlabel('ms');

fprintf('Raw demod freq (dev.): max = %.0f Hz, min = %.0f Hz (spec: +/-%.0f Hz)\n', ...
    max(demod_freq), min(demod_freq), fdev);
if max(abs(demod_freq)) > 3*fdev
    fprintf('*** WARNING: demod frequency exceeds spec — check upstream stages.\n');
else
    fprintf('Demod frequency within expected AMPS deviation range.\n');
end
fprintf('Post-LPF audio: peak = %.3f, RMS = %.4f\n\n', max(abs(audio_demod_lpf)), rms(audio_demod_lpf));

%% ---------------------------------------------------------------------
%  STEP 8: De-emphasis
%  ---------------------------------------------------------------------
audio_out = filter(b_deemph, a_deemph, audio_demod_lpf);
audio_out = audio_out / max(abs(audio_out));

figure('Name','Step8_DeEmphasis');
plot(t(1:2000)*1e3, audio_demod_lpf(1:2000)/max(abs(audio_demod_lpf)), 'b'); hold on;
plot(t(1:2000)*1e3, audio_out(1:2000), 'r--');
legend('Before de-emphasis','After de-emphasis');
title('De-emphasis Effect on Recovered Audio'); xlabel('ms');

fprintf('--- STEP 8: De-emphasis ---\n');
fprintf('Final audio_out: peak = %.3f (normalized)\n\n', max(abs(audio_out)));

%% ---------------------------------------------------------------------
%  STEP 9: Verification — delay alignment + SNR
%  ---------------------------------------------------------------------
total_delay_samples = ceil(gd_lpf(1) + gd_pre(1) + gd_deemph(1) + gd_chan(1));
settle = max(2000, ceil(3*total_delay_samples));
settle = min(settle, floor(N/4));

fprintf('--- STEP 9: Verification ---\n');
fprintf('Sum of filter group delays = %.1f samples\n', total_delay_samples);
fprintf('Using settle = %d samples (%.2f ms) at both ends\n', settle, settle/Fs*1e3);

msg_seg = users(target_user).audio_msg(settle:end-settle);
out_seg = audio_out(settle:end-settle);

delay = finddelay(msg_seg, out_seg);
fprintf('Detected chain delay = %d samples (%.3f ms)\n', delay, delay/Fs*1e3);

if abs(delay) >= length(msg_seg)/2
    fprintf('*** WARNING: delay estimate implausibly large — check for ambiguous correlation.\n');
end

if delay >= 0
    msg_cmp = msg_seg(1:end-delay);  out_cmp = out_seg(delay+1:end);
else
    msg_cmp = msg_seg(-delay+1:end); out_cmp = out_seg(1:end+delay);
end

err = msg_cmp - out_cmp;
SNR_out = 10*log10(sum(msg_cmp.^2)/sum(err.^2));
fprintf('Recovered audio SNR (delay-corrected) = %.2f dB\n\n', SNR_out);

figure('Name','Step9_FinalVerification');
plot((1:800), msg_cmp(1:800), 'b', 'LineWidth', 1.2); hold on;
plot((1:800), out_cmp(1:800), 'r--', 'LineWidth', 1);
legend(sprintf('User %d Original Voice', target_user), 'Recovered Voice (FDMA RX)');
title(sprintf('Final Result: User %d — SNR = %.2f dB', target_user, SNR_out));
xlabel('Samples'); grid on;

%% ---------------------------------------------------------------------
%  SUMMARY
%  ---------------------------------------------------------------------
fprintf('======================================================\n');
fprintf(' SUMMARY\n');
fprintf('======================================================\n');
fprintf('Users simulated       : 3 (FDMA, %.0f kHz spacing)\n', channel_bw/1e3);
fprintf('IF carrier            : %.0f kHz (keeps inst. freq positive)\n', fIF/1e3);
fprintf('Target user received  : %d (offset %+.0f kHz)\n', target_user, target_fc/1e3);
fprintf('Channel SNR (AWGN)    : %d dB\n', SNR_dB);
fprintf('Noiseless null count  : %d / %d samples\n', n_nulls_clean, N);
fprintf('Noisy null count      : %d / %d samples\n', n_nulls, N);
fprintf('Filter rejection @30kHz: %.2f dB\n', atten_at_30k);
fprintf('Recovered audio SNR   : %.2f dB\n', SNR_out);
fprintf('Chain delay           : %d samples (%.3f ms)\n', delay, delay/Fs*1e3);
fprintf('======================================================\n');