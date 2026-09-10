%% =====================================================================
%  G1_FDMA_Architecture.m
%  ---------------------------------------------------------------------
%  Educational MATLAB script explaining the 1G (First Generation)
%  Cellular System architecture, based on FDMA (Frequency Division
%  Multiple Access) — e.g., AMPS (Advanced Mobile Phone System).
%
%  Contents:
%   1) FDMA Channel Allocation (frequency-domain architecture)
%   2) Spectrum Occupancy / Guard Bands
%   3) Capacity & Data Rate calculation (voice channels available)
%   4) BER vs SNR performance (Analog FM voice + digital control ch.)
%   5) Data Packet / Signaling scheme (AMPS control channel framing)
%   6) Carrier / Modulation scheme (Analog FM for voice, FSK for
%      signalling) — waveform illustration
%   7) CONTROL SIGNAL vs DATA(VOICE) SIGNAL — real behavior comparison
%   8) WORKED EXAMPLE — a synthetic voice tone traced step-by-step
%      through the entire 1G FDMA transmit chain
%
%  Author: Generated for educational purposes
% =====================================================================

clear; clc; close all;

%% =====================================================================
%% SECTION 0: 1G SYSTEM OVERVIEW (printed to console)
%% =====================================================================
disp('=========================================================');
disp(' 1G CELLULAR SYSTEM (e.g., AMPS) - FDMA ARCHITECTURE');
disp('=========================================================');
disp('Multiple Access      : FDMA (Frequency Division Multiple Access)');
disp('Modulation (voice)   : Analog FM (Frequency Modulation)');
disp('Modulation (signal.) : FSK (Frequency Shift Keying) - digital control');
disp('Duplexing            : FDD (Frequency Division Duplex)');
disp('Channel BW           : 30 kHz (AMPS, US standard)');
disp('Total spectrum       : 2 x 25 MHz (824-849 & 869-894 MHz, US)');
disp('Voice channels       : ~832 per operator band');
disp('Control ch. data rate: 10 kbps (Manchester-encoded FSK)');
disp('Nature               : Fully ANALOG voice, circuit switched');
disp('=========================================================');

%% =====================================================================
%% SECTION 1: FDMA CHANNEL ALLOCATION (Architecture)
%% =====================================================================
f_start   = 824e6;      % Start frequency (Hz) - AMPS uplink band
ch_BW     = 30e3;       % Channel bandwidth = 30 kHz
guard_BW  = 10e3;       % Guard band between channels (illustrative)
num_ch    = 12;         % Show only 12 channels for clarity

figure('Name','FDMA Channel Allocation','Color','w');
hold on;
colors = lines(num_ch);
for k = 1:num_ch
    f_lo = f_start + (k-1)*(ch_BW+guard_BW);
    f_hi = f_lo + ch_BW;
    x = [f_lo f_lo f_hi f_hi]/1e6;
    y = [0 1 1 0];
    fill(x, y, colors(k,:), 'EdgeColor','k');
    text(mean(x), 1.05, sprintf('Ch%d', k), 'HorizontalAlignment','center','FontSize',8);
end
xlabel('Frequency (MHz)');
ylabel('Channel Occupied (normalized)');
title('FDMA Architecture: Each User Gets a Dedicated 30 kHz Carrier');
ylim([0 1.3]);
grid on;
hold off;

%% =====================================================================
%% SECTION 2: FULL SPECTRUM OCCUPANCY (Uplink & Downlink bands)
%% =====================================================================
figure('Name','1G Spectrum Allocation (AMPS)','Color','w');
subplot(2,1,1);
rectangle('Position',[824 0 25 1],'FaceColor',[0.3 0.6 0.9]);
xlabel('Frequency (MHz)'); ylabel('Band');
title('AMPS Uplink (Mobile -> Base Station): 824 - 849 MHz');
xlim([820 900]); ylim([0 1]); grid on;

subplot(2,1,2);
rectangle('Position',[869 0 25 1],'FaceColor',[0.9 0.4 0.3]);
xlabel('Frequency (MHz)'); ylabel('Band');
title('AMPS Downlink (Base Station -> Mobile): 869 - 894 MHz');
xlim([820 900]); ylim([0 1]); grid on;

sgtitle('FDD: Uplink and Downlink separated by 45 MHz duplex spacing');

%% =====================================================================
%% SECTION 3: CAPACITY CALCULATION
%% =====================================================================
Total_BW      = 25e6;      % Total allocated spectrum per link (Hz)
Channel_BW    = 30e3;      % Per-channel bandwidth (Hz)
Num_Channels  = floor(Total_BW / Channel_BW);

fprintf('\n--- CAPACITY CALCULATION ---\n');
fprintf('Total available bandwidth : %.0f MHz\n', Total_BW/1e6);
fprintf('Channel bandwidth (FDMA)  : %.0f kHz\n', Channel_BW/1e3);
fprintf('Max simultaneous channels : %d\n', Num_Channels);
fprintf('Effective voice data rate : Analog (~equivalent 3 kHz baseband, no fixed "bps")\n');
fprintf('Control channel data rate : 10 kbps (Manchester FSK)\n');

guard_options = [0 5 10 15 20]*1e3;
capacity_vals = floor(Total_BW ./ (Channel_BW + guard_options));

figure('Name','FDMA Capacity vs Guard Band','Color','w');
bar(guard_options/1e3, capacity_vals, 'FaceColor',[0.2 0.7 0.5]);
xlabel('Guard Band per Channel (kHz)');
ylabel('Number of Simultaneous Voice Channels');
title('1G FDMA Capacity Degrades as Guard Band Overhead Increases');
grid on;
for k = 1:length(capacity_vals)
    text(guard_options(k)/1e3, capacity_vals(k)+15, num2str(capacity_vals(k)),...
        'HorizontalAlignment','center');
end

%% =====================================================================
%% SECTION 4: BER PERFORMANCE
%% =====================================================================
EbN0_dB = 0:1:20;
EbN0    = 10.^(EbN0_dB/10);

BER_BFSK    = 0.5*erfc(sqrt(EbN0/2));
BER_NC_BFSK = 0.5*exp(-EbN0/2);

figure('Name','1G Control Channel BER Performance','Color','w');
semilogy(EbN0_dB, BER_BFSK, 'b-o','LineWidth',1.5); hold on;
semilogy(EbN0_dB, BER_NC_BFSK, 'r-s','LineWidth',1.5);
grid on;
xlabel('E_b/N_0 (dB)');
ylabel('Bit Error Rate (BER)');
title('BER of 1G Digital Control/Signaling Channel (FSK, 10 kbps)');
legend('Coherent BFSK','Non-coherent BFSK','Location','southwest');
ylim([1e-6 1]);
yline(1e-3, '--k', 'Practical target BER (~10^{-3})');

SNR_dB = 0:2:30;
quality = 1 ./ (1 + exp(-(SNR_dB-17)/2));

figure('Name','1G Analog Voice Quality vs SNR','Color','w');
plot(SNR_dB, quality, 'm-','LineWidth',2);
xlabel('Carrier-to-Noise Ratio, C/N (dB)');
ylabel('Perceived Voice Quality (normalized 0-1)');
title('Analog FM Voice: Quality vs SNR (No fixed BER - Uses SINAD)');
grid on;
yline(0.5,'--k','Usable voice threshold (~17 dB typical for AMPS)');

%% =====================================================================
%% SECTION 5: DATA PACKET / SIGNALING SCHEME (Control Channel Framing)
%% =====================================================================
frame_fields   = {'Dotting (Sync bits)','Sync Word (Barker)','Word A (11 bits x5 rep.)','Word B (11 bits x5 rep.)'};
frame_bits     = [30 11 55 55];

figure('Name','1G Control Channel Frame Structure','Color','w');
cmap = lines(length(frame_bits));
hold on;
xpos = 0;
for k = 1:length(frame_bits)
    rectangle('Position',[xpos 0 frame_bits(k) 1], 'FaceColor', cmap(k,:));
    text(xpos+frame_bits(k)/2, 0.5, frame_fields{k}, ...
        'HorizontalAlignment','center','FontSize',8,'FontWeight','bold');
    xpos = xpos + frame_bits(k);
end
xlim([0 xpos]);
ylim([0 1]);
xlabel('Bit Position within Frame');
title('AMPS Forward Control Channel (FOCC) - Simplified Frame Format');
set(gca,'YTick',[]);
hold off;

fprintf('\n--- SIGNALING / PACKET SCHEME ---\n');
fprintf('Encoding      : Manchester encoding (self-clocking)\n');
fprintf('Bit rate      : 10 kbps (control channel only; voice is analog FM)\n');
fprintf('Error control : Majority voting / repetition coding (words repeated 5x)\n');
fprintf('Frame use     : Paging, call setup, channel assignment (NOT voice data)\n');

%% =====================================================================
%% SECTION 6: CARRIER / MODULATION SCHEME (Waveform Illustration)
%% =====================================================================
fs   = 2e6;
t    = 0:1/fs:2e-3;
fc   = 50e3;
fm_sig_freq = 1e3;
kf   = 5e3;

msg = sin(2*pi*fm_sig_freq*t);
fm_wave = cos(2*pi*fc*t + 2*pi*kf*cumsum(msg)/fs);

bits = [1 0 1 1 0 0 1 0];
bit_duration = 2e-4;
fsk_wave = [];
f1 = 40e3; f0 = 60e3;
for b = bits
    tt = 0:1/fs:bit_duration-1/fs;
    if b == 1
        fsk_wave = [fsk_wave, cos(2*pi*f1*tt)]; %#ok<AGROW>
    else
        fsk_wave = [fsk_wave, cos(2*pi*f0*tt)]; %#ok<AGROW>
    end
end
t_fsk = (0:length(fsk_wave)-1)/fs;

figure('Name','1G Carrier / Modulation Schemes','Color','w');
subplot(2,1,1);
plot(t*1e3, fm_wave, 'b');
xlabel('Time (ms)'); ylabel('Amplitude');
title('Voice Carrier: Analog FM (Frequency Modulation) - illustrative scale');
grid on; xlim([0 0.5]);

subplot(2,1,2);
plot(t_fsk*1e3, fsk_wave, 'r');
xlabel('Time (ms)'); ylabel('Amplitude');
title('Control Channel Carrier: Binary FSK (Manchester-coded bits)');
grid on;

sgtitle('1G Carrier Schemes: Analog FM (voice) vs Digital FSK (signaling)');

%% =====================================================================
%% SECTION 7: CONTROL SIGNAL vs DATA(VOICE) SIGNAL — REAL BEHAVIOR
%% =====================================================================
% In a real 1G/AMPS system there are TWO completely different "planes"
% running side by side, on DIFFERENT dedicated channels:
%
%   (A) CONTROL PLANE (signaling)
%       - Carries: paging, call setup/teardown, channel assignment,
%         handoff commands, mobile registration
%       - Nature : fully DIGITAL (binary data -> Manchester encoding
%         -> Binary FSK modulation)
%       - Channels: dedicated Control Channels (e.g., FOCC/RECC in AMPS),
%         a SMALL, FIXED number of channels (e.g., 21 control channels
%         out of the ~832 total) shared by ALL idle mobiles via
%         random access (ALOHA-like contention for reverse control ch.)
%       - Bit rate: fixed at 10 kbps regardless of "user data" — it's
%         pure protocol overhead, not user content
%       - Duty cycle: bursty. Only active during call setup/teardown/
%         handoff/registration — NOT continuously transmitting
%       - Error tolerance: LOW. A missed page or corrupted setup
%         message means a dropped/missed call, so heavy repetition
%         coding (5x word repeats) + majority voting is used
%
%   (B) DATA/VOICE PLANE (traffic / bearer channel)
%       - Carries: the actual analog voice waveform of the call
%       - Nature : fully ANALOG (continuous FM of the actual speech
%         waveform — there are NO "bits" once a call is connected)
%       - Channels: the ~832 dedicated 30 kHz voice channels, ONE
%         assigned exclusively per active call for its full duration
%       - "Data rate": not defined in bits/sec — it's a continuous FM
%         signal; quality is measured by SINAD / C/N ratio, not BER
%       - Duty cycle: continuous for the entire call duration
%       - Error tolerance: HIGH relative resilience to noise -- FM
%         capture effect means quality degrades gracefully (increasing
%         hiss/static) rather than catastrophic bit errors
%       - Voice channel ALSO briefly carries digital "blank-and-burst"
%         signaling (e.g., handoff order) by muting audio for ~100 ms
%         and inserting an FSK burst -- this is the one place where the
%         "voice" channel briefly turns digital mid-call
%
% Key real-world contrast:
%   Control channel = ALWAYS digital, bursty, shared/contention-based,
%                      fixed low bit rate, protocol-only
%   Voice channel    = ALWAYS analog during speech, dedicated, continuous,
%                      no bit rate, occasionally interrupted for a
%                      digital "blank-and-burst" control message

fprintf('\n--- CONTROL SIGNAL vs DATA(VOICE) SIGNAL: REAL BEHAVIOR ---\n');
fprintf('%-22s | %-22s | %-22s\n','Property','Control Channel','Voice Channel');
fprintf('%-22s-+-%-22s-+-%-22s\n', repmat('-',1,22), repmat('-',1,22), repmat('-',1,22));
fprintf('%-22s | %-22s | %-22s\n','Signal type','Digital (bits)','Analog (continuous FM)');
fprintf('%-22s | %-22s | %-22s\n','Modulation','Binary FSK + Manchester','Analog FM');
fprintf('%-22s | %-22s | %-22s\n','Data rate','10 kbps (fixed)','N/A (continuous waveform)');
fprintf('%-22s | %-22s | %-22s\n','Channel count','~21 (shared)','~832 (dedicated per call)');
fprintf('%-22s | %-22s | %-22s\n','Access method','Contention (ALOHA-like)','Dedicated (assigned)');
fprintf('%-22s | %-22s | %-22s\n','Duty cycle','Bursty (setup/handoff)','Continuous (call duration)');
fprintf('%-22s | %-22s | %-22s\n','Error metric','BER (~1e-3 target)','SINAD / C-to-N ratio');
fprintf('%-22s | %-22s | %-22s\n','Failure mode','Dropped/missed call','Graceful noise/hiss increase');

% --- Visual: control (bursty digital) vs voice (continuous analog) over time
t_demo = 0:1/fs:6e-3;                 % 6 ms demo window
voice_env = ones(size(t_demo));       % voice active throughout
control_env = zeros(size(t_demo));    % control bursts only at specific times
burst_windows = [0.5e-3 1e-3; 3e-3 3.5e-3; 5e-3 5.4e-3]; % example burst times
for k = 1:size(burst_windows,1)
    idx = t_demo >= burst_windows(k,1) & t_demo <= burst_windows(k,2);
    control_env(idx) = 1;
end

figure('Name','Control vs Voice Channel Activity Over Time','Color','w');
subplot(2,1,1);
area(t_demo*1e3, voice_env, 'FaceColor',[0.3 0.6 0.9]);
ylim([0 1.3]); grid on;
title('Voice (Data) Channel: CONTINUOUS analog transmission for call duration');
xlabel('Time (ms)'); ylabel('Active');

subplot(2,1,2);
area(t_demo*1e3, control_env, 'FaceColor',[0.9 0.4 0.3]);
ylim([0 1.3]); grid on;
title('Control Channel: BURSTY digital transmission (paging/setup/handoff only)');
xlabel('Time (ms)'); ylabel('Active');

sgtitle('Real Behavior: Voice = continuous analog, Control = bursty digital');

%% =====================================================================
%% SECTION 8: WORKED EXAMPLE — Tracing a Voice Signal Through 1G FDMA
%% =====================================================================
% We take a synthetic "voice" signal = mixture of sinusoids (mimicking
% a few speech harmonics/tones within the 300 Hz - 3 kHz voice band),
% and trace it step-by-step through the ACTUAL 1G transmit chain:
%
%   STEP 1: Baseband voice signal (mixture of tones, 300 Hz - 3 kHz)
%   STEP 2: Pre-emphasis filtering (boosts high frequencies, standard
%           in analog FM voice systems to improve SNR of highs)
%   STEP 3: FM modulation onto the assigned 30 kHz carrier
%           (Carson's Rule bandwidth check)
%   STEP 4: Transmission through a noisy channel (AWGN added)
%   STEP 5: FM demodulation at receiver
%   STEP 6: De-emphasis filtering (restores original tonal balance)
%   STEP 7: Compare recovered signal to original (error/distortion)
%
% This mirrors exactly what happens to a real caller's voice in AMPS.

fprintf('\n--- WORKED EXAMPLE: VOICE SIGNAL THROUGH 1G FDMA CHAIN ---\n');

% ---- STEP 1: Baseband "voice" = mixture of sinusoids in voice band ----
fs2   = 200e3;                 % sampling rate for baseband processing
t2    = 0:1/fs2:20e-3;         % 20 ms snippet
f_tones = [350 1000 2400];     % Hz - mimic 3 "formant-like" tones
amps    = [1.0 0.6 0.3];
voice_signal = amps(1)*sin(2*pi*f_tones(1)*t2) + ...
               amps(2)*sin(2*pi*f_tones(2)*t2) + ...
               amps(3)*sin(2*pi*f_tones(3)*t2);
voice_signal = voice_signal / max(abs(voice_signal)); % normalize

fprintf('STEP 1: Baseband voice = sum of tones at %d Hz, %d Hz, %d Hz\n', f_tones(1),f_tones(2),f_tones(3));

% ---- STEP 2: Pre-emphasis filter (simple 1st-order high-pass shelf) ----
% Standard AMPS pre-emphasis: 6 dB/octave rise, typically from ~300 Hz
[b_pre, a_pre] = butter(1, 2*300/fs2, 'high');
voice_preemph = filter(b_pre, a_pre, voice_signal) + 0.3*voice_signal; % shelf blend
voice_preemph = voice_preemph / max(abs(voice_preemph));
fprintf('STEP 2: Pre-emphasis applied (boosts high-frequency tones before FM)\n');

% ---- STEP 3: FM modulation onto assigned 30 kHz-BW carrier ----
fc2      = 40e3;      % illustrative IF/carrier for simulation (scaled down)
kf2      = 8e3;        % frequency deviation (Hz) - peak deviation ~5 kHz in real AMPS
fm_tx = cos(2*pi*fc2*t2 + 2*pi*kf2*cumsum(voice_preemph)/fs2);

% Carson's Rule bandwidth check
delta_f = kf2;                    % peak frequency deviation
f_max_msg = max(f_tones);         % highest message frequency
BW_carson = 2*(delta_f + f_max_msg);
fprintf('STEP 3: FM modulated onto carrier. Carson Rule BW = 2(Df+fm) = %.1f kHz', BW_carson/1e3);
fprintf('  (must fit within 30 kHz channel -> %s)\n', ...
    ternary(BW_carson<=30e3,'OK, fits','EXCEEDS - would need guard band'));

% ---- STEP 4: Transmit through noisy channel (AWGN) ----
SNR_dB_channel = 20; % dB
fm_rx = awgn(fm_tx, SNR_dB_channel, 'measured');
fprintf('STEP 4: Passed through AWGN channel at SNR = %d dB\n', SNR_dB_channel);

% ---- STEP 5: FM demodulation (differentiate phase / discriminator) ----
analytic_rx = hilbert(fm_rx);
inst_phase  = unwrap(angle(analytic_rx));
inst_freq   = [0, diff(inst_phase)] * fs2/(2*pi);
demod_raw   = (inst_freq - fc2) / kf2;   % recover message (pre-emphasized)
demod_raw   = demod_raw - mean(demod_raw);
fprintf('STEP 5: FM demodulated via instantaneous-frequency discriminator\n');

% ---- STEP 6: De-emphasis filter (inverse of Step 2) ----
[b_de, a_de] = butter(1, 2*300/fs2, 'low');
voice_recovered = filter(b_de, a_de, demod_raw);
voice_recovered = voice_recovered / max(abs(voice_recovered));
fprintf('STEP 6: De-emphasis applied to restore natural tonal balance\n');

% ---- STEP 7: Compare original vs recovered ----
L = min(length(voice_signal), length(voice_recovered));
err_signal = voice_signal(1:L) - voice_recovered(1:L);
mse_val = mean(err_signal.^2);
fprintf('STEP 7: MSE between original and recovered voice = %.4f\n', mse_val);
fprintf('        (Non-zero due to channel AWGN + differentiator edge effects,\n');
fprintf('         exactly why AMPS voice quality is graded by SINAD, not BER)\n');

% ---- Plot the full chain ----
figure('Name','Worked Example: Voice Signal Through 1G FDMA Chain','Color','w');

subplot(4,2,1);
plot(t2*1e3, voice_signal,'b'); grid on;
title('Step 1: Original Baseband Voice (tone mixture)');
xlabel('Time (ms)'); xlim([0 5]);

subplot(4,2,2);
plot(t2*1e3, voice_preemph,'Color',[0 0.5 0]); grid on;
title('Step 2: After Pre-emphasis Filter');
xlabel('Time (ms)'); xlim([0 5]);

subplot(4,2,3);
plot(t2*1e3, fm_tx,'k'); grid on;
title('Step 3: FM-Modulated Carrier (Tx)');
xlabel('Time (ms)'); xlim([0 1]);

subplot(4,2,4);
plot(t2*1e3, fm_rx,'r'); grid on;
title(sprintf('Step 4: Received Signal after AWGN (%d dB)', SNR_dB_channel));
xlabel('Time (ms)'); xlim([0 1]);

subplot(4,2,5);
plot(t2*1e3, demod_raw,'m'); grid on;
title('Step 5: FM Demodulated (raw, pre-emphasized)');
xlabel('Time (ms)'); xlim([0 5]);

subplot(4,2,6);
plot(t2*1e3, voice_recovered,'Color',[0.8 0.4 0]); grid on;
title('Step 6: After De-emphasis (recovered voice)');
xlabel('Time (ms)'); xlim([0 5]);

subplot(4,2,[7 8]);
plot(t2(1:L)*1e3, voice_signal(1:L),'b','LineWidth',1.3); hold on;
plot(t2(1:L)*1e3, voice_recovered(1:L),'r--','LineWidth',1.3);
grid on; xlim([0 5]);
legend('Original','Recovered');
title(sprintf('Step 7: Original vs Recovered (MSE = %.4f)', mse_val));
xlabel('Time (ms)');

sgtitle('Worked Example: One Voice Call Traced Through Entire 1G FDMA Chain');

% Frequency-domain view: shows tones are preserved (just distorted by noise)
figure('Name','Worked Example: Spectrum Before vs After','Color','w');
NFFT = 2^nextpow2(L);
f_axis = fs2*(0:(NFFT/2))/NFFT;
Y_orig = abs(fft(voice_signal(1:L), NFFT)/L);
Y_recv = abs(fft(voice_recovered(1:L), NFFT)/L);
plot(f_axis, Y_orig(1:NFFT/2+1), 'b','LineWidth',1.4); hold on;
plot(f_axis, Y_recv(1:NFFT/2+1), 'r--','LineWidth',1.4);
xlim([0 4000]); grid on;
xlabel('Frequency (Hz)'); ylabel('|Amplitude|');
title('Spectrum: Original vs Recovered Voice Tones (300 Hz - 3 kHz band)');
legend('Original tones','Recovered tones');

%% =====================================================================
%% SECTION 9: SUMMARY TABLE (printed) — bug fixed: numeric args, not strings
%% =====================================================================
fprintf('\n===================== SUMMARY: 1G (AMPS) FDMA =====================\n');
fprintf('%-28s : %s\n','Multiple Access','FDMA');
fprintf('%-28s : %s\n','Duplexing','FDD (45 MHz spacing)');
fprintf('%-28s : %s\n','Voice modulation','Analog FM');
fprintf('%-28s : %s\n','Signaling modulation','FSK, Manchester-encoded');
fprintf('%-28s : %.0f kHz\n','Channel bandwidth', Channel_BW/1e3);
fprintf('%-28s : %d (per 25 MHz band)\n','Max voice channels', Num_Channels);
fprintf('%-28s : %s\n','Voice "data rate"','N/A (analog); SINAD-based quality');
fprintf('%-28s : %s\n','Control channel rate','10 kbps');
fprintf('%-28s : %s\n','Typical control BER target','~1e-3');
fprintf('%-28s : %s\n','Frame scheme','Dotting+Sync+WordA+WordB (5x repeat)');
fprintf('=====================================================================\n');

%% =====================================================================
%% Local helper function
%% =====================================================================
function out = ternary(cond, a, b)
    if cond
        out = a;
    else
        out = b;
    end
end