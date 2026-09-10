%% ========================================================================
%  1G AMPS Transceiver Simulation — End-to-End (Corrected & Verified)
%  Analog FM voice chain: pre-emphasis -> FM mod -> channel -> FM demod -> de-emphasis
%  ========================================================================
clear; close all; clc;

%% Step 1: System Parameters
Fs        = 480e3;    % Sampling freq (16x oversample of 30kHz channel)
Fs_audio  = 8e3;       % Voice sampling rate (reference)
Tsim      = 0.2;       % 200 ms simulation window (long enough for filters to settle)
t         = 0:1/Fs:Tsim-1/Fs;

fdev       = 12e3;     % Peak frequency deviation (Hz) - AMPS spec
channel_bw = 30e3;     % AMPS channel spacing

%% Step 2: Simulate voice signal (multi-tone proxy for speech)
f1 = 500; f2 = 1200; f3 = 2200;   % voice-band tones
audio_msg = 0.5*sin(2*pi*f1*t) + 0.3*sin(2*pi*f2*t) + 0.2*sin(2*pi*f3*t);
audio_msg = audio_msg / max(abs(audio_msg));  % normalize to [-1,1]

figure;
subplot(2,1,1); plot(t(1:2000)*1e3, audio_msg(1:2000));
xlabel('Time (ms)'); ylabel('Amplitude'); title('Baseband Voice Signal');

subplot(2,1,2);
NFFT = 2^nextpow2(length(audio_msg));
f_axis = Fs*(0:NFFT/2-1)/NFFT;
Y = abs(fft(audio_msg, NFFT)/NFFT);
plot(f_axis(1:2000), 2*Y(1:2000));
xlabel('Frequency (Hz)'); ylabel('|Y(f)|'); title('Voice Spectrum'); xlim([0 5000]);

%% Step 3: Pre-emphasis filter (shelving filter, physically realizable)
tau  = 75e-6;       % standard corner time constant (~2122 Hz corner)
tau2 = tau/20;       % fast pole so H(s) flattens at high freq (makes it proper)

[b_pre, a_pre] = bilinear([tau 1], [tau2 1], Fs);  % H(s) = (tau*s+1)/(tau2*s+1)

audio_preemph = filter(b_pre, a_pre, audio_msg);
audio_preemph = audio_preemph / max(abs(audio_preemph));

%% Step 4: FM Modulation
kf = fdev;  % Hz/unit amplitude
phase = 2*pi*kf*cumsum(audio_preemph)/Fs;
fm_signal = cos(phase);   % baseband-equivalent FM (carrier omitted; conceptually at fc)

inst_freq = [0, diff(phase)/(2*pi)*Fs];

figure;
subplot(3,1,1); plot(t(1:2000)*1e3, fm_signal(1:2000));
title('FM Modulated Signal (baseband equiv.)'); xlabel('Time (ms)');
subplot(3,1,2); plot(t(1:2000)*1e3, inst_freq(1:2000));
title('Instantaneous Frequency Deviation'); xlabel('Time (ms)'); ylabel('Hz');
subplot(3,1,3);
Yfm = abs(fftshift(fft(fm_signal, NFFT)));
faxis2 = (-NFFT/2:NFFT/2-1)*(Fs/NFFT);
plot(faxis2/1e3, 20*log10(Yfm/max(Yfm)));
xlim([-30 30]); ylim([-80 0]); grid on;
xlabel('Frequency (kHz)'); title('FM Signal Spectrum (~30 kHz — matches AMPS channel)');

%% Step 5: Channel effects (AWGN + adjacent channel interferer)
SNR_dB = 15;  % typical cellular RF link SNR
rx_signal = awgn(fm_signal, SNR_dB, 'measured');

interferer = 0.1*cos(2*pi*35e3*t);   % 30 kHz-offset adjacent channel tone
rx_signal = rx_signal + interferer;

%% Step 6: FM Demodulation (Hilbert / quadrature method)
analytic_rx = hilbert(rx_signal);
phase_rx = unwrap(angle(analytic_rx));
demod_freq = [0, diff(phase_rx)]*Fs/(2*pi);

audio_demod = demod_freq / kf;  % undo Hz/unit scaling

[b_lpf, a_lpf] = butter(6, 3.5e3/(Fs/2));
audio_demod_lpf = filter(b_lpf, a_lpf, audio_demod);

%% Step 7: De-emphasis filter (exact inverse of pre-emphasis shelf)
[b_deemph, a_deemph] = bilinear([tau2 1], [tau 1], Fs);   % inverse: (tau2*s+1)/(tau*s+1)

audio_out = filter(b_deemph, a_deemph, audio_demod_lpf);
audio_out = audio_out / max(abs(audio_out));

figure;
plot(t(500:2000)*1e3, audio_msg(500:2000), 'b', 'LineWidth', 1.2); hold on;
plot(t(500:2000)*1e3, audio_out(500:2000), 'r--', 'LineWidth', 1);
legend('Original Voice', 'Recovered Voice');
xlabel('Time (ms)'); title('End-to-End AMPS Transceiver: TX vs RX Audio');

%% Step 8: Performance check (proper settle time + delay alignment)
[gd_lpf, ~]     = grpdelay(b_lpf, a_lpf, 1, Fs);
[gd_pre, ~]     = grpdelay(b_pre, a_pre, 1, Fs);
[gd_deemph, ~]  = grpdelay(b_deemph, a_deemph, 1, Fs);

total_delay_samples = ceil(gd_lpf(1) + gd_pre(1) + gd_deemph(1));
settle = max(2000, total_delay_samples*3);  % generous margin
fprintf('Using settle = %d samples (%.2f ms)\n', settle, settle/Fs*1e3);

msg_seg = audio_msg(settle:end-settle);
out_seg = audio_out(settle:end-settle);

delay = finddelay(msg_seg, out_seg);
fprintf('Detected chain delay: %d samples\n', delay);

if delay >= 0
    msg_cmp = msg_seg(1:end-delay);
    out_cmp = out_seg(delay+1:end);
else
    msg_cmp = msg_seg(-delay+1:end);
    out_cmp = out_seg(1:end+delay);
end

err = msg_cmp - out_cmp;
SNR_out = 10*log10(sum(msg_cmp.^2)/sum(err.^2));
fprintf('Recovered audio SNR (delay-corrected): %.2f dB\n', SNR_out);

figure;
plot((1:500), msg_cmp(1:500), 'b', (1:500), out_cmp(1:500), 'r--');
legend('Original (settled)','Recovered (settled+aligned)');
title('Post-transient, delay-aligned comparison');