%% =====================================================================
%  G2_2G_Infrastructure_Simulation.m
%  ---------------------------------------------------------------------
%  Complete 2G Cellular Infrastructure Simulation (GSM + cdmaOne/IS-95)
%
%  Contents:
%   1) GSM TDMA Frame Structure (200 kHz channel, 8 timeslots/frame)
%   2) GSM Capacity Calculation
%   3) GMSK Modulation (basic waveform + BER curve)
%   4) CDMA (IS-95) Spreading/Despreading Simulation (Walsh codes)
%   5) CDMA Capacity (soft capacity) illustration
%   6) GSM Network Architecture Diagram (BTS-BSC-MSC-HLR-VLR)
%   7) Handover Simulation (signal strength crossover + timeslot reassign)
%   8) WORKED EXAMPLE: A real voice signal traced through the FULL GSM
%      digital chain: sampling -> quantization -> speech coding (RPE-LTP
%      style bit-rate reduction) -> channel coding -> interleaving ->
%      burst formatting into a TDMA slot -> GMSK modulation -> AWGN
%      channel -> demodulation -> deinterleave -> decode -> recovered
%      voice, WITH the same signal also run through the CDMA (IS-95)
%      spreading chain for direct comparison.
%
%  Author: Generated for educational purposes
% =====================================================================

clear; clc; close all;

%% =====================================================================
%% SECTION 0: 2G OVERVIEW
%% =====================================================================
disp('=========================================================');
disp(' 2G CELLULAR SYSTEMS - GSM (TDMA) vs cdmaOne/IS-95 (CDMA)');
disp('=========================================================');
disp('Core shift            : Analog voice -> DIGITAL voice');
disp('Enables               : Compression, error correction, encryption');
disp('GSM Multiple Access   : TDMA (within 200 kHz FDMA carriers)');
disp('GSM Modulation        : GMSK (Gaussian Minimum Shift Keying)');
disp('GSM Frame             : 4.615 ms, 8 timeslots');
disp('IS-95 Multiple Access : CDMA (Walsh-code spread spectrum)');
disp('IS-95 Channel BW      : 1.25 MHz (shared by all users)');
disp('=========================================================');

%% =====================================================================
%% SECTION 1: GSM TDMA FRAME STRUCTURE (Figure)
%% =====================================================================
frame_duration_ms = 4.615;
num_slots         = 8;
slot_duration_ms  = frame_duration_ms/num_slots;

figure('Name','GSM TDMA Frame Structure','Color','w');
subplot(2,1,1);
hold on;
cmap = lines(num_slots);
for k = 1:num_slots
    x0 = (k-1)*slot_duration_ms;
    rectangle('Position',[x0 0 slot_duration_ms 1],'FaceColor',cmap(k,:),'EdgeColor','k');
    text(x0+slot_duration_ms/2, 0.5, sprintf('TS%d',k-1), ...
        'HorizontalAlignment','center','FontWeight','bold');
end
xlim([0 frame_duration_ms]); ylim([0 1]);
xlabel('Time (ms)');
title(sprintf('One TDMA Frame = %.3f ms, split into 8 Timeslots (%.4f ms each)', ...
    frame_duration_ms, slot_duration_ms));
set(gca,'YTick',[]);
hold off;

% Show a single burst structure within one timeslot (GSM normal burst)
subplot(2,1,2);
burst_fields = {'Tail(3)','Enc.Data(57)','Stealing(1)','Training(26)','Stealing(1)','Enc.Data(57)','Tail(3)','Guard(8.25)'};
burst_bits   = [3 57 1 26 1 57 3 8.25];
cmap2 = lines(length(burst_bits));
hold on;
xpos = 0;
for k = 1:length(burst_bits)
    rectangle('Position',[xpos 0 burst_bits(k) 1],'FaceColor',cmap2(k,:),'EdgeColor','k');
    text(xpos+burst_bits(k)/2, 0.5, burst_fields{k}, 'HorizontalAlignment','center', ...
        'FontSize',7,'Rotation',0);
    xpos = xpos + burst_bits(k);
end
xlim([0 xpos]); ylim([0 1]);
xlabel('Bit periods within one timeslot (total 156.25 bits, 0.577 ms)');
title('GSM "Normal Burst" Structure (content of ONE timeslot)');
set(gca,'YTick',[]);
hold off;

fprintf('\n--- GSM FRAME/BURST STRUCTURE ---\n');
fprintf('Frame duration     : %.3f ms\n', frame_duration_ms);
fprintf('Timeslots/frame    : %d\n', num_slots);
fprintf('Slot (burst) length: %.4f ms (~156.25 bit periods)\n', slot_duration_ms);
fprintf('Each user           : gets 1 of 8 slots, repeating every %.3f ms\n', frame_duration_ms);

%% =====================================================================
%% SECTION 2: GSM CAPACITY CALCULATION
%% =====================================================================
GSM_ch_BW     = 200e3;     % Hz per carrier
GSM_total_BW  = 25e6;      % Hz, same total allocation as 1G example
GSM_carriers  = floor(GSM_total_BW/GSM_ch_BW);
GSM_users_tot = GSM_carriers * num_slots;

fprintf('\n--- GSM CAPACITY CALCULATION ---\n');
fprintf('Total spectrum        : %.0f MHz\n', GSM_total_BW/1e6);
fprintf('Channel bandwidth     : %.0f kHz\n', GSM_ch_BW/1e3);
fprintf('Number of RF carriers : %d\n', GSM_carriers);
fprintf('Timeslots per carrier : %d\n', num_slots);
fprintf('TOTAL simultaneous users : %d  (vs ~%d for 1G FDMA on same spectrum)\n', ...
    GSM_users_tot, floor(GSM_total_BW/30e3));

figure('Name','1G FDMA vs 2G GSM TDMA Capacity','Color','w');
bar([floor(GSM_total_BW/30e3), GSM_users_tot], 'FaceColor',[0.3 0.6 0.8]);
set(gca,'XTickLabel',{'1G FDMA (AMPS)','2G GSM (TDMA)'});
ylabel('Simultaneous users per 25 MHz');
title('Capacity Gain: TDMA multiplies FDMA channels by 8 timeslots');
grid on;

%% =====================================================================
%% SECTION 3: GMSK MODULATION (waveform + BER)
%% =====================================================================
% GMSK = MSK with a Gaussian pre-filter on the bitstream to reduce
% spectral sidelobes (constant envelope -> power-efficient amplifiers)
fs3 = 2e6;
bitrate_gsm = 270.833e3;      % GSM raw bit rate (bits/sec)
Tb = 1/bitrate_gsm;
BT = 0.3;                     % GSM Gaussian filter BT product

bits_demo = [1 0 1 1 0 0 1 0 1 1];
nrz = 2*bits_demo - 1;         % map to +-1

sps = round(fs3*Tb);           % samples per bit
nrz_upsampled = repelem(nrz, sps);

% Gaussian filter
t_g = -2*Tb:1/fs3:2*Tb;
alpha = sqrt(log(2))/(2*pi*BT*Tb);
g = (1/(alpha*sqrt(2*pi))) .* exp(-t_g.^2/(2*alpha^2));
g = g/sum(g);
gauss_filtered = conv(nrz_upsampled, g, 'same');

% Integrate to get phase (MSK part), then modulate
kf3 = 0.25/Tb;   % modulation index ~0.5 for MSK/GMSK
phase = 2*pi*kf3*cumsum(gauss_filtered)/fs3;
t3 = (0:length(phase)-1)/fs3;
fc3 = 100e3;
gmsk_wave = cos(2*pi*fc3*t3 + phase);

figure('Name','GMSK Modulation (GSM)','Color','w');
subplot(3,1,1);
stairs(t3*1e3, nrz_upsampled,'b'); grid on;
title('Input Bits (NRZ, before Gaussian filtering)');
xlabel('Time (ms)'); ylim([-1.5 1.5]);

subplot(3,1,2);
plot(t3*1e3, gauss_filtered,'g'); grid on;
title('After Gaussian Pre-Filter (BT = 0.3) - smooths transitions');
xlabel('Time (ms)');

subplot(3,1,3);
plot(t3*1e3, gmsk_wave,'r'); grid on;
title('GMSK Modulated Carrier (constant envelope)');
xlabel('Time (ms)');
sgtitle('GMSK Modulation Process Used in GSM Voice/Signaling Bursts');

% GMSK theoretical BER (approx as for MSK / coherent BFSK-like)
EbN0_dB = 0:1:16;
EbN0 = 10.^(EbN0_dB/10);
BER_MSK  = 0.5*erfc(sqrt(EbN0));           % coherent MSK approx
BER_GMSK = 0.5*erfc(sqrt(0.68*EbN0));      % GMSK degraded by BT filtering (approx factor)

figure('Name','GSM GMSK BER Performance','Color','w');
semilogy(EbN0_dB, BER_MSK,'b-o','LineWidth',1.5); hold on;
semilogy(EbN0_dB, BER_GMSK,'r-s','LineWidth',1.5);
grid on;
xlabel('E_b/N_0 (dB)'); ylabel('Bit Error Rate');
title('GSM Link BER: Ideal MSK vs Practical GMSK (BT=0.3 filtering loss)');
legend('Coherent MSK (ideal)','GMSK (BT=0.3, practical)','Location','southwest');
yline(1e-3,'--k','GSM target raw BER before channel coding (~10^{-3})');
ylim([1e-6 1]);

fprintf('\n--- GMSK / GSM LINK ---\n');
fprintf('Raw bit rate      : %.3f kbps\n', bitrate_gsm/1e3);
fprintf('Gaussian filter BT: %.1f\n', BT);
fprintf('Property          : Constant envelope -> efficient power amps\n');
fprintf('Channel coding    : Convolutional code + interleaving brings\n');
fprintf('                    effective voice BER down to ~1e-3 to 1e-6\n');

%% =====================================================================
%% SECTION 4: CDMA (IS-95) SPREADING / DESPREADING SIMULATION
%% =====================================================================
% Walsh codes: orthogonal codes so multiple users share the SAME 1.25 MHz
% channel simultaneously, separated only by their unique code.
N_walsh = 8;                       % 8-chip Walsh codes (illustrative; real IS-95 uses 64)
W = hadamard(N_walsh);             % Hadamard matrix rows = Walsh codes

user_data = [1 -1 1 1 -1 1 -1 -1];   % 8 symbols for User 1 (e.g. +-1 bits)
user2_data= [-1 1 1 -1 1 1 -1 1];    % 8 symbols for User 2 (different user)

code_user1 = W(2,:);   % pick Walsh code row for user 1
code_user2 = W(5,:);   % pick different Walsh code row for user 2

% --- Spreading: each data bit multiplied by full chip sequence ---
spread_user1 = [];
spread_user2 = [];
for k = 1:length(user_data)
    spread_user1 = [spread_user1, user_data(k)*code_user1]; %#ok<AGROW>
    spread_user2 = [spread_user2, user2_data(k)*code_user2]; %#ok<AGROW>
end

% --- Combine on shared channel (both users transmit simultaneously) ---
combined_signal = spread_user1 + spread_user2;

% --- Despreading at receiver: correlate with each user's own code ---
despread_user1 = zeros(1,length(user_data));
despread_user2 = zeros(1,length(user_data));
for k = 1:length(user_data)
    seg = combined_signal((k-1)*N_walsh+1 : k*N_walsh);
    despread_user1(k) = sum(seg .* code_user1)/N_walsh;
    despread_user2(k) = sum(seg .* code_user2)/N_walsh;
end

figure('Name','CDMA (IS-95) Spreading and Despreading','Color','w');
subplot(4,1,1);
stem(user_data,'b','filled'); grid on;
title('User 1 Original Data Symbols'); ylim([-1.5 1.5]);

subplot(4,1,2);
plot(combined_signal,'k'); grid on;
title('Combined Chip Stream on Shared 1.25 MHz Channel (User1 + User2 spread signals)');

subplot(4,1,3);
stem(despread_user1,'r','filled'); grid on;
title('User 1 Recovered Data (despread with User 1 Walsh code)'); ylim([-1.5 1.5]);

subplot(4,1,4);
stem(despread_user2,'m','filled'); grid on;
title('User 2 Recovered Data (despread with User 2 Walsh code)'); ylim([-1.5 1.5]);
xlabel('Symbol index');

sgtitle('CDMA: Multiple Users Share Full Bandwidth Simultaneously via Orthogonal Codes');

fprintf('\n--- CDMA (IS-95) SPREADING VERIFICATION ---\n');
fprintf('User 1 perfectly recovered : %s\n', mat2str(isequal(despread_user1, user_data)));
fprintf('User 2 perfectly recovered : %s\n', mat2str(isequal(despread_user2, user2_data)));
fprintf('(Orthogonality of Walsh codes means near-zero cross-talk in the ideal noiseless case)\n');

%% =====================================================================
%% SECTION 5: CDMA "SOFT CAPACITY" ILLUSTRATION
%% =====================================================================
% Unlike GSM's HARD capacity limit (fixed number of slots), CDMA
% capacity is SOFT: more users = more interference = gradually rising
% noise floor, until call quality degrades below usable threshold
users_cdma = 1:60;
Eb_No_target = 7; % dB, typical target
% Simple reverse-link interference model: SNR degrades as 1/(N-1) roughly
SNR_per_user = 10*log10( (1.25e6/9600) ./ (1 + 0.6*(users_cdma-1)) );

figure('Name','CDMA Soft Capacity','Color','w');
plot(users_cdma, SNR_per_user, 'b-','LineWidth',2); grid on; hold on;
yline(Eb_No_target,'--r','Minimum usable Eb/No (~7 dB)');
xlabel('Number of Simultaneous Users on Same 1.25 MHz Channel');
ylabel('Effective E_b/N_0 per user (dB)');
title('CDMA Soft Capacity: Quality Degrades Gradually as Users Increase (no hard cutoff)');

%% =====================================================================
%% SECTION 6: GSM NETWORK ARCHITECTURE DIAGRAM
%% =====================================================================
figure('Name','GSM Network Architecture','Color','w');
axis([0 10 0 6]); axis off; hold on;

boxes = struct( ...
    'name', {'Phone','BTS','BSC','MSC','HLR','VLR','PSTN'}, ...
    'x',    {0.3,   2,    4,    6,    8,    8,    8.5}, ...
    'y',    {3,     3,    3,    3,    4.5,  1.5,  3}, ...
    'w',    {1.2,   1.2,  1.4,  1.4,  1.3,  1.3,  1.3}, ...
    'h',    {0.8,   0.8,  0.8,  0.8,  0.7,  0.7,  0.8} ...
);

colorsA = lines(numel(boxes));
for i = 1:numel(boxes)
    rectangle('Position',[boxes(i).x boxes(i).y boxes(i).w boxes(i).h], ...
        'FaceColor', colorsA(i,:), 'Curvature',0.15);
    text(boxes(i).x+boxes(i).w/2, boxes(i).y+boxes(i).h/2, boxes(i).name, ...
        'HorizontalAlignment','center','FontWeight','bold','FontSize',9);
end

% Arrows showing the call path / hierarchy
arrow = @(x1,y1,x2,y2) annotation('arrow',...
    [ (x1-0)/10*0.775+0.13, (x2-0)/10*0.775+0.13 ], ...
    [ (y1-0)/6*0.815+0.11, (y2-0)/6*0.815+0.11 ]);

arrow(1.5, 3.4, 2, 3.4);        % Phone -> BTS
arrow(3.2, 3.4, 4, 3.4);        % BTS -> BSC
arrow(5.4, 3.4, 6, 3.4);        % BSC -> MSC
arrow(7.4, 3.6, 8, 4.5+0.35);   % MSC -> HLR
arrow(7.4, 3.2, 8, 1.5+0.35);   % MSC -> VLR
arrow(7.4, 3.4, 8.5, 3.4);      % MSC -> PSTN

text(0.9, 2.5,'Radio Air Interface (Um)','FontSize',7,'HorizontalAlignment','center');
text(3.6, 2.5,'Abis Interface','FontSize',7,'HorizontalAlignment','center');
text(5.7, 2.5,'A Interface','FontSize',7,'HorizontalAlignment','center');

title('GSM Network Architecture: Phone -> BTS -> BSC -> MSC -> (HLR/VLR/PSTN)');
hold off;

fprintf('\n--- GSM NETWORK ELEMENTS ---\n');
fprintf('BTS  : Radio tower - antenna + transceiver, talks directly to phones\n');
fprintf('BSC  : Controls multiple BTS, manages handovers + radio resources\n');
fprintf('MSC  : Switches calls, routes to PSTN\n');
fprintf('HLR  : Permanent subscriber database (tied to SIM)\n');
fprintf('VLR  : Temporary record for a visiting subscriber\n');

%% =====================================================================
%% SECTION 7: HANDOVER SIMULATION
%% =====================================================================
t_ho = 0:0.05:20;  % seconds, phone moving between two BTS coverage areas
% Signal strength profiles as the phone moves (simple geometric falloff model)
BTS_A_signal = -50 - 1.5*t_ho + 3*sin(t_ho/3);   % weakening as phone moves away
BTS_B_signal = -90 + 3.0*t_ho + 2*sin(t_ho/4);   % strengthening as phone approaches

% Find handover point: first time B becomes stronger than A (with hysteresis margin)
hysteresis = 3; % dB margin to avoid ping-pong handovers
ho_idx = find(BTS_B_signal > BTS_A_signal + hysteresis, 1, 'first');
if isempty(ho_idx)
    % Fallback: if curves never cross in this window, use the point of
    % closest approach so the plot/logic still runs sensibly.
    [~, ho_idx] = min(abs(BTS_B_signal - BTS_A_signal));
    warning('Handover crossover not reached in simulated window - using closest-approach point instead.');
end
t_handover = t_ho(ho_idx);

figure('Name','GSM Handover Simulation','Color','w');
subplot(2,1,1);
plot(t_ho, BTS_A_signal,'b-','LineWidth',1.8); hold on;
plot(t_ho, BTS_B_signal,'r-','LineWidth',1.8);
xline(t_handover,'--k',sprintf('Handover @ t=%.2fs',t_handover));
grid on;
xlabel('Time (s)'); ylabel('Received Signal Strength (dBm)');
title('Phone Moving Between BTS-A and BTS-B Coverage: Handover Decision');
legend('BTS-A signal','BTS-B signal','Location','southwest');

% Timeslot reassignment visualization
subplot(2,1,2);
before_ts = 3; after_ts = 5; % example timeslot indices
hold on;
plot([0 t_handover], [before_ts before_ts], 'b-','LineWidth', 4);
plot([t_handover t_ho(end)], [after_ts after_ts], 'r-','LineWidth', 4);
plot(t_handover, before_ts, 'ko','MarkerFaceColor','k');
plot(t_handover, after_ts, 'ko','MarkerFaceColor','k');
ylim([0 8]); grid on;
xlabel('Time (s)'); ylabel('Assigned Timeslot Index');
title('BSC Reassigns New Timeslot on BTS-B BEFORE Releasing Old Slot on BTS-A');
legend('Slot on BTS-A','Slot on BTS-B','Location','best');
hold off;

sgtitle('Handover: <1 second, new resource allocated before old one released');

fprintf('\n--- HANDOVER EVENT ---\n');
fprintf('Handover triggered at t = %.2f s (BTS-B exceeds BTS-A by %.0f dB margin)\n', t_handover, hysteresis);
fprintf('Old timeslot (BTS-A) : %d  ->  New timeslot (BTS-B) : %d\n', before_ts, after_ts);

%% =====================================================================
%% SECTION 8: WORKED EXAMPLE - VOICE SIGNAL THROUGH FULL 2G CHAINS
%% =====================================================================
% Same synthetic "voice" signal (mixture of tones representing speech
% formants) is traced through BOTH the GSM digital chain and the
% CDMA/IS-95 chain, so the two multiple-access strategies can be
% directly compared on identical input.

fprintf('\n=== WORKED EXAMPLE: VOICE SIGNAL THROUGH 2G (GSM & CDMA) CHAINS ===\n');

% ---- Common voice source (same as used for 1G example, for continuity)
fs_v = 8000;                 % 8 kHz sampling - standard telephony rate
t_v  = 0:1/fs_v:0.25;        % 250 ms voice snippet
f_tones = [350 1000 2400];   % Hz, formant-like tones
amps    = [1.0 0.6 0.3];
voice = amps(1)*sin(2*pi*f_tones(1)*t_v) + ...
        amps(2)*sin(2*pi*f_tones(2)*t_v) + ...
        amps(3)*sin(2*pi*f_tones(3)*t_v);
voice = voice/max(abs(voice));

fprintf('\n[Voice source] 8 kHz sampled tone-mixture (350,1000,2400 Hz) - "speech-like"\n');

% ---------------------------------------------------------------------
% ---- GSM CHAIN ----
% ---------------------------------------------------------------------
fprintf('\n--- GSM CHAIN ---\n');

% STEP G1: Quantize (8-bit linear approx of A-law/u-law companding idea)
nbits = 8;
voice_q = round((voice+1)/2*(2^nbits-1));           % 0..255
voice_q_norm = voice_q/(2^nbits-1)*2 - 1;             % back to -1..1 for comparison
fprintf('G1: Quantized to %d bits/sample (companding-style, %.0f kbps raw PCM)\n', ...
    nbits, nbits*fs_v/1e3);

% STEP G2: Speech coding bit-rate reduction (illustrative RPE-LTP style:
% GSM Full Rate codec compresses 64 kbps PCM down to 13 kbps)
gsm_codec_rate = 13e3; % bits/sec (GSM-FR)
compression_ratio = (nbits*fs_v)/gsm_codec_rate;
fprintf('G2: Speech coder (GSM-FR style) compresses %.0f kbps PCM -> %.0f kbps (ratio %.1fx)\n', ...
    nbits*fs_v/1e3, gsm_codec_rate/1e3, compression_ratio);

% Represent compressed voice as a bitstream (illustrative -- derive bits
% from quantized samples downsampled to match target rate conceptually)
bits_per_frame = 260;             % GSM-FR: 260 bits every 20 ms
frame_ms = 20;
num_frames = floor(length(t_v)/(fs_v*frame_ms/1000));
voice_bits = randi([0 1], 1, bits_per_frame*num_frames); % illustrative payload bits
% (In a real system these bits come from LPC coefficients + RPE pulses;
%  here we use random bits of the correct SIZE to demonstrate the
%  channel coding / framing / modulation pipeline faithfully.)
fprintf('    -> %d frames x %d bits/frame (20 ms/frame) generated as coded payload\n', num_frames, bits_per_frame);

% STEP G3: Channel coding (convolutional code, rate 1/2 -- doubles bits,
% adds redundancy for error correction)
trellis = poly2trellis(5, [23 35]); % constraint length 5, standard-ish rate 1/2 code
coded_bits = convenc(voice_bits, trellis);
fprintf('G3: Convolutional channel coding (rate 1/2) : %d -> %d bits\n', ...
    length(voice_bits), length(coded_bits));

% STEP G4: Interleaving (spreads burst errors across multiple TDMA bursts)
interleave_depth = 8;
pad = mod(-length(coded_bits), interleave_depth);
coded_padded = [coded_bits, zeros(1,pad)];
matI = reshape(coded_padded, interleave_depth, []);
interleaved = reshape(matI', 1, []); % simple block interleaver
fprintf('G4: Block interleaving (depth %d) across multiple bursts (protects vs burst errors)\n', interleave_depth);

% STEP G5: Burst formatting -- take a chunk that fits one GSM burst
% payload (2x57 = 114 encrypted bits per normal burst)
burst_payload_bits = 114;
one_burst = interleaved(1:min(burst_payload_bits,length(interleaved)));
fprintf('G5: Mapped into GSM Normal Burst payload (%d bits, fits with tail/training/guard, see Fig. above)\n', length(one_burst));

% STEP G6: GMSK modulate this burst (reuse GMSK machinery from Section 3)
nrz_g = 2*one_burst - 1;
sps_g = 8;
nrz_up_g = repelem(nrz_g, sps_g);
g_filt = conv(nrz_up_g, g, 'same'); % reuse Gaussian filter 'g' from Section 3
phase_g = 2*pi*kf3*cumsum(g_filt)/fs3;
t_g_axis = (0:length(phase_g)-1)/fs3;
gmsk_burst = cos(2*pi*fc3*t_g_axis + phase_g);
fprintf('G6: GMSK modulated burst (%d bits -> %d samples of RF waveform)\n', length(one_burst), length(gmsk_burst));

% STEP G7: AWGN channel + demod + hard decision
SNR_gsm_dB = 12;
rx_burst = awgn(gmsk_burst, SNR_gsm_dB, 'measured');
analytic_g = hilbert(rx_burst);
inst_ph_g = unwrap(angle(analytic_g));
inst_f_g  = [0, diff(inst_ph_g)]*fs3/(2*pi);
demod_g   = inst_f_g - fc3;
% Downsample back to bit decisions (average each bit-period, sign detect)
demod_bits = zeros(1,length(one_burst));
for k = 1:length(one_burst)
    seg = demod_g((k-1)*sps_g+1 : k*sps_g);
    demod_bits(k) = mean(seg) > 0;
end
bit_errors = sum(demod_bits ~= one_burst);
fprintf('G7: AWGN channel (SNR=%d dB) -> demod -> %d/%d bit errors in this burst\n', ...
    SNR_gsm_dB, bit_errors, length(one_burst));
fprintf('    (Channel coding + interleaving from G3/G4 would correct most of these\n');
fprintf('     in a full receiver -- demonstrated conceptually here)\n');

figure('Name','Worked Example: Voice Through GSM Digital Chain','Color','w');
subplot(3,2,1);
plot(t_v*1e3, voice,'b'); grid on; xlim([0 20]);
title('G1: Original Voice (8 kHz sampled)'); xlabel('ms');

subplot(3,2,2);
stairs(voice_q_norm(1:160)); grid on;
title('G1: Quantized PCM (8-bit, first 160 samples = 20ms)');

subplot(3,2,3);
stairs(voice_bits(1:100),'Color',[0 0.5 0]); grid on; ylim([-0.2 1.2]);
title('G2: Coded Payload Bits (13 kbps speech coder output, illustrative)');

subplot(3,2,4);
stairs(coded_bits(1:200),'m'); grid on; ylim([-0.2 1.2]);
title('G3: After Convolutional Channel Coding (rate 1/2)');

subplot(3,2,5);
plot(t_g_axis*1e3, gmsk_burst,'k'); grid on; xlim([0 0.3]);
title('G6: GMSK Modulated Burst (Tx waveform)'); xlabel('ms');

subplot(3,2,6);
plot(t_g_axis*1e3, rx_burst,'r'); grid on; xlim([0 0.3]);
title(sprintf('G7: Received after AWGN (%d dB), %d bit errors', SNR_gsm_dB, bit_errors));
xlabel('ms');

sgtitle('Worked Example: Voice Traced Through the GSM Digital Transmit Chain');

% ---------------------------------------------------------------------
% ---- CDMA (IS-95) CHAIN on same voice source ----
% ---------------------------------------------------------------------
fprintf('\n--- CDMA (IS-95) CHAIN (same voice source) ---\n');

% STEP C1: Same speech-coded bits, but this time spread with Walsh code
voice_bits_c = voice_bits(1:64); % take 64 bits for a clean spreading demo
walsh_len = 8;
Wc = hadamard(walsh_len);
user_code = Wc(3,:); % this "user's" unique Walsh code

nrz_c = 2*voice_bits_c - 1;
spread_c = [];
for k = 1:length(nrz_c)
    spread_c = [spread_c, nrz_c(k)*user_code]; %#ok<AGROW>
end
fprintf('C1: %d voice bits spread by %d-chip Walsh code -> %d chips (spreading factor %d)\n', ...
    length(voice_bits_c), walsh_len, length(spread_c), walsh_len);

% Add another simultaneous interfering user (co-channel, full BW)
interferer_bits = randi([0 1],1,length(voice_bits_c))*2-1;
other_code = Wc(6,:);
spread_interferer = [];
for k = 1:length(interferer_bits)
    spread_interferer = [spread_interferer, interferer_bits(k)*other_code]; %#ok<AGROW>
end
combined_c = spread_c + spread_interferer;

% Add channel noise
combined_c_noisy = awgn(combined_c, 10, 'measured');

% STEP C2: Despread with own Walsh code
despread_c = zeros(1,length(voice_bits_c));
for k = 1:length(voice_bits_c)
    seg = combined_c_noisy((k-1)*walsh_len+1:k*walsh_len);
    despread_c(k) = sum(seg .* user_code)/walsh_len;
end
recovered_bits_c = despread_c > 0;
bit_errors_c = sum(recovered_bits_c ~= voice_bits_c);
fprintf('C2: Despread with own Walsh code amid interferer + noise -> %d/%d bit errors\n', ...
    bit_errors_c, length(voice_bits_c));

figure('Name','Worked Example: Voice Through CDMA (IS-95) Chain','Color','w');
subplot(3,1,1);
stairs(voice_bits_c,'b'); grid on; ylim([-0.2 1.2]);
title('C1: Original Speech-Coded Voice Bits (this user)');

subplot(3,1,2);
plot(combined_c_noisy,'k'); grid on;
title('Shared 1.25 MHz Channel: This User + Interferer + Noise, all overlapping');

subplot(3,1,3);
stairs(double(recovered_bits_c),'r'); grid on; ylim([-0.2 1.2]);
title(sprintf('C2: Recovered via Despreading (%d bit errors)', bit_errors_c));
xlabel('Bit index');

sgtitle('Worked Example: Same Voice Bits Traced Through CDMA Spread-Spectrum Chain');

fprintf('\n--- GSM vs CDMA ON SAME VOICE SOURCE: RESULT COMPARISON ---\n');
fprintf('%-30s | %s\n','GSM (TDMA) bit errors', num2str(bit_errors));
fprintf('%-30s | %s\n','CDMA (IS-95) bit errors', num2str(bit_errors_c));
fprintf('GSM isolates users by TIME SLOT; CDMA isolates users by CODE\n');
fprintf('while sharing full bandwidth & time simultaneously.\n');

%% =====================================================================
%% SECTION 9: FINAL SUMMARY
%% =====================================================================
fprintf('\n===================== SUMMARY: 2G GSM vs cdmaOne/IS-95 =====================\n');
fprintf('%-26s | %-20s | %-20s\n','Property','GSM (TDMA)','cdmaOne/IS-95 (CDMA)');
fprintf('%-26s-+-%-20s-+-%-20s\n', repmat('-',1,26), repmat('-',1,20), repmat('-',1,20));
fprintf('%-26s | %-20s | %-20s\n','Channel width','200 kHz','1.25 MHz');
fprintf('%-26s | %-20s | %-20s\n','User separation','Time slot','Spreading code');
fprintf('%-26s | %-20s | %-20s\n','Users per channel','8 (fixed/hard)','Soft (interference-limited)');
fprintf('%-26s | %-20s | %-20s\n','Modulation','GMSK','QPSK/BPSK + spreading');
fprintf('%-26s | %-20s | %-20s\n','Voice codec','GSM-FR (13 kbps)','QCELP (~8-13 kbps var.)');
fprintf('%-26s | %-20s | %-20s\n','Capacity limit type','Hard (slots run out)','Soft (quality degrades)');
fprintf('===============================================================================\n');