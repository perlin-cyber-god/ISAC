%% =====================================================================
%  G2_5_GPRS_EDGE_Simulation.m
%  ---------------------------------------------------------------------
%  2.5G Cellular Infrastructure Simulation: GPRS + EDGE
%  (Bridging circuit-switched GSM voice to packet-switched mobile data)
%
%  Contents:
%   1) GPRS Dynamic Timeslot Sharing (packet vs GSM's fixed voice slot)
%   2) GPRS Network Architecture (SGSN, GGSN added onto GSM core)
%   3) GPRS Throughput Calculation (coding schemes CS-1..CS-4, multislot)
%   4) EDGE: 8PSK vs GMSK Modulation (constellation + bits/symbol)
%   5) EDGE Throughput Gain (MCS-1..MCS-9 coding schemes)
%   6) GPRS vs EDGE vs GSM-CS Throughput Comparison
%   7) WORKED EXAMPLE: A data packet (e.g., a small web request) traced
%      through the FULL GPRS/EDGE chain: IP packet -> LLC framing ->
%      RLC/MAC segmentation -> channel coding -> timeslot burst
%      allocation -> GMSK (GPRS) or 8PSK (EDGE) modulation -> AWGN
%      channel -> demod -> reassembly, with throughput/time compared
%      directly between GPRS and EDGE for the identical packet.
%
%  Author: Generated for educational purposes
% =====================================================================

clear; clc; close all;

%% =====================================================================
%% SECTION 0: 2.5G OVERVIEW
%% =====================================================================
disp('=========================================================');
disp(' 2.5G - BRIDGING VOICE AND DATA (GPRS + EDGE)');
disp('=========================================================');
disp('Core shift        : Circuit-switched (1 slot/1 call) -> Packet-switched');
disp('                     (slots dynamically shared by bursty data users)');
disp('GPRS new nodes     : SGSN (mobility+routing), GGSN (internet gateway)');
disp('GPRS modulation    : GMSK (same as GSM voice)');
disp('GPRS throughput    : ~40-170 kbps depending on timeslots allocated');
disp('EDGE modulation    : 8PSK (3 bits/symbol vs GMSK''s 1 bit/symbol)');
disp('EDGE throughput    : ~3x GPRS on same spectrum/timeslot structure');
disp('=========================================================');

%% =====================================================================
%% SECTION 1: GPRS DYNAMIC TIMESLOT SHARING
%% =====================================================================
frame_duration_ms = 4.615;
num_slots = 8;
slot_ms   = frame_duration_ms/num_slots;

% GSM circuit-switched: each slot permanently owned by ONE voice call
% GPRS packet-switched: slots dynamically time-shared by MULTIPLE users
% in short bursts, based on who has data to send RIGHT NOW.

figure('Name','GSM Circuit-Switched vs GPRS Packet-Switched Timeslots','Color','w');

subplot(2,1,1);
hold on;
cmap = lines(num_slots);
users_gsm = {'VoiceA','VoiceB','VoiceC','VoiceD','VoiceE','VoiceF','VoiceG','VoiceH'};
for k = 1:num_slots
    x0 = (k-1)*slot_ms;
    rectangle('Position',[x0 0 slot_ms 1],'FaceColor',cmap(k,:),'EdgeColor','k');
    text(x0+slot_ms/2, 0.5, users_gsm{k}, 'HorizontalAlignment','center','FontSize',7,'FontWeight','bold');
end
xlim([0 frame_duration_ms]); ylim([0 1]); set(gca,'YTick',[]);
xlabel('Time (ms)');
title('GSM (Circuit-Switched): Each Slot PERMANENTLY Owned by ONE Voice Call (all 8 frames)');

subplot(2,1,2);
hold on;
% Simulate 3 frames worth, showing slots being reassigned to different
% data users frame-by-frame based on who is bursting data "now"
frame_assignments = {
    {'DataX','DataX','idle','DataY','DataX','idle','DataZ','DataY'};
    {'DataY','idle','DataZ','DataZ','idle','DataX','DataZ','idle'};
    {'idle','DataX','DataX','idle','DataY','DataY','idle','DataZ'};
};
user_colors = containers.Map({'DataX','DataY','DataZ','idle'}, ...
    {[0.2 0.6 0.9],[0.9 0.5 0.2],[0.3 0.8 0.4],[0.85 0.85 0.85]});
for fr = 1:3
    y0 = fr-1;
    for k = 1:num_slots
        x0 = (k-1)*slot_ms;
        u = frame_assignments{fr}{k};
        rectangle('Position',[x0 y0 slot_ms 0.9],'FaceColor',user_colors(u),'EdgeColor','k');
        text(x0+slot_ms/2, y0+0.45, u, 'HorizontalAlignment','center','FontSize',6);
    end
end
xlim([0 frame_duration_ms]); ylim([0 3]);
set(gca,'YTick',[0.45 1.45 2.45],'YTickLabel',{'Frame 1','Frame 2','Frame 3'});
xlabel('Time (ms) within each frame');
title('GPRS (Packet-Switched): Slots DYNAMICALLY Reassigned Frame-by-Frame to Bursty Data Users');
hold off;

sgtitle('Key 2.5G Shift: Fixed Slot Ownership (GSM) -> Statistical Multiplexing (GPRS)');

fprintf('\n--- GPRS DYNAMIC SLOT SHARING ---\n');
fprintf('GSM     : slot permanently reserved per call, wasted if user silent\n');
fprintf('GPRS    : slots allocated only when a user actually has packets to send\n');
fprintf('          -> matches bursty nature of data traffic (web, email, etc.)\n');
fprintf('          -> multiple users statistically multiplexed onto same 8 slots\n');

%% =====================================================================
%% SECTION 2: GPRS NETWORK ARCHITECTURE (SGSN, GGSN added)
%% =====================================================================
figure('Name','GPRS Network Architecture','Color','w');
axis([0 12 0 6]); axis off; hold on;

boxes = struct( ...
    'name', {'Phone','BTS','BSC','MSC','HLR','SGSN','GGSN','Internet','PSTN'}, ...
    'x',    {0.3,   2,    4,    6,    8.3,  6,    8.3,   10.3,   8.3}, ...
    'y',    {3,     3,    3,    4.2,  5.0,  1.8,  1.0,   1.0,    4.2}, ...
    'w',    {1.2,   1.2,  1.4,  1.4,  1.3,  1.4,  1.4,   1.4,    1.3} ...
);
h_box = 0.8;

colorsA = lines(numel(boxes));
for i = 1:numel(boxes)
    fc = colorsA(i,:);
    if any(strcmp(boxes(i).name, {'SGSN','GGSN','Internet'}))
        fc = [0.95 0.75 0.3]; % highlight the NEW 2.5G packet-data elements
    end
    rectangle('Position',[boxes(i).x boxes(i).y boxes(i).w h_box], ...
        'FaceColor', fc, 'Curvature',0.15);
    text(boxes(i).x+boxes(i).w/2, boxes(i).y+h_box/2, boxes(i).name, ...
        'HorizontalAlignment','center','FontWeight','bold','FontSize',8);
end

arrow = @(x1,y1,x2,y2) annotation('arrow',...
    [ (x1)/12*0.775+0.13, (x2)/12*0.775+0.13 ], ...
    [ (y1)/6*0.815+0.11, (y2)/6*0.815+0.11 ]);

% Circuit-switched voice path (existing GSM)
arrow(1.5, 3.4, 2, 3.4);            % Phone -> BTS
arrow(3.2, 3.4, 4, 3.4);            % BTS -> BSC
arrow(5.4, 3.6, 6, 4.6);            % BSC -> MSC (voice)
arrow(7.4, 4.6, 8.3, 4.6);          % MSC -> HLR/PSTN area
arrow(7.4, 4.4, 8.3, 4.4);          % MSC -> PSTN

% NEW packet-switched data path (GPRS)
arrow(5.4, 3.2, 6, 2.2);            % BSC -> SGSN (data)
arrow(7.4, 2.2, 8.3, 1.6);          % SGSN -> GGSN
arrow(9.7, 1.4, 10.3, 1.4);         % GGSN -> Internet

text(3, 5.6,'Blue/default = existing GSM circuit-switched voice path','FontSize',8);
text(3, 5.3,'Gold = NEW GPRS packet-switched data path (SGSN/GGSN)','FontSize',8,'Color',[0.6 0.4 0]);
title('GPRS Architecture: SGSN + GGSN Bolted onto Existing GSM Core Network');
hold off;

fprintf('\n--- NEW GPRS NETWORK ELEMENTS ---\n');
fprintf('SGSN : Serving GPRS Support Node - tracks mobile location, routes\n');
fprintf('       packets (packet-switched analogue of the MSC)\n');
fprintf('GGSN : Gateway GPRS Support Node - gateway to the internet, assigns\n');
fprintf('       the device an IP address\n');

%% =====================================================================
%% SECTION 3: GPRS THROUGHPUT CALCULATION (Coding Schemes CS-1..CS-4)
%% =====================================================================
% GPRS defines 4 coding schemes trading error protection vs raw rate
CS_names = {'CS-1','CS-2','CS-3','CS-4'};
CS_rate_per_slot_kbps = [9.05, 13.4, 15.6, 21.4]; % kbps per timeslot
max_slots = 8;

figure('Name','GPRS Throughput vs Coding Scheme & Timeslots Allocated','Color','w');
hold on;
markers = {'-o','-s','-^','-d'};
for i = 1:length(CS_names)
    plot(1:max_slots, CS_rate_per_slot_kbps(i)*(1:max_slots), markers{i}, 'LineWidth',1.5);
end
xlabel('Number of Timeslots Allocated to User');
ylabel('Throughput (kbps)');
title('GPRS Throughput = Per-Slot Rate x Number of Slots Allocated');
legend(CS_names,'Location','northwest');
grid on;
yline(170,'--k','Typical practical max (~170 kbps, CS-4 x 8 slots)');

fprintf('\n--- GPRS CODING SCHEMES ---\n');
for i = 1:length(CS_names)
    fprintf('%-6s: %.2f kbps/slot  (1 slot=%.1f kbps, 4 slots=%.1f kbps, 8 slots=%.1f kbps)\n', ...
        CS_names{i}, CS_rate_per_slot_kbps(i), CS_rate_per_slot_kbps(i)*1, ...
        CS_rate_per_slot_kbps(i)*4, CS_rate_per_slot_kbps(i)*8);
end
fprintf('Note: CS-1 = most error protection (robust, low rate)\n');
fprintf('      CS-4 = least protection (fragile, high rate) - needs good SNR\n');
fprintf('Real-world typical: 40-170 kbps depending on slots + radio conditions\n');

%% =====================================================================
%% SECTION 4: EDGE - 8PSK vs GMSK MODULATION
%% =====================================================================
% GMSK: 1 bit per symbol (binary, constant envelope)
% 8PSK: 3 bits per symbol (8 phase states) -> 3x spectral efficiency
%       but needs higher SNR & linear (non-constant-envelope) amplifiers

figure('Name','EDGE: 8PSK vs GMSK Constellation Comparison','Color','w');

subplot(1,2,1);
gmsk_points = [1 -1]; % binary +-1 (approx constellation for comparison)
plot(gmsk_points, [0 0], 'bo','MarkerFaceColor','b','MarkerSize',10); hold on;
for k = 1:2
    text(gmsk_points(k), 0.15, sprintf('bit=%d',k-1),'HorizontalAlignment','center');
end
xlim([-1.5 1.5]); ylim([-1.5 1.5]); axis square; grid on;
xlabel('In-phase'); ylabel('Quadrature');
title(sprintf('GMSK (GPRS): 2 states -> %d bit/symbol', 1));

subplot(1,2,2);
M = 8;
psk_angles = (0:M-1)*2*pi/M + pi/8; % 8PSK constellation (with rotation, EDGE-style)
psk_points = exp(1j*psk_angles);
plot(real(psk_points), imag(psk_points), 'ro','MarkerFaceColor','r','MarkerSize',10); hold on;
theta = linspace(0,2*pi,100);
plot(cos(theta), sin(theta), 'k--');
for k = 1:M
    text(1.2*real(psk_points(k)), 1.2*imag(psk_points(k)), sprintf('%03s',dec2bin(k-1,3)), ...
        'HorizontalAlignment','center','FontSize',8);
end
xlim([-1.6 1.6]); ylim([-1.6 1.6]); axis square; grid on;
xlabel('In-phase'); ylabel('Quadrature');
title(sprintf('8PSK (EDGE): 8 states -> %d bits/symbol', 3));

sgtitle('EDGE Gains 3x Bit-Rate by Packing 3 bits per Symbol Instead of 1 (same symbol rate)');

fprintf('\n--- MODULATION COMPARISON ---\n');
fprintf('GMSK (GPRS) : 1 bit/symbol, constant envelope, robust to noise\n');
fprintf('8PSK (EDGE) : 3 bits/symbol, non-constant envelope, needs higher SNR\n');
fprintf('Same symbol rate (270.833 ksymbols/sec, GSM structure unchanged)\n');
fprintf('-> Raw bit rate roughly triples: %.1f kbps (GMSK) vs %.1f kbps (8PSK)\n', ...
    270.833, 270.833*3);

%% =====================================================================
%% SECTION 5: EDGE THROUGHPUT GAIN (Coding Schemes MCS-1..MCS-9)
%% =====================================================================
MCS_names = {'MCS-1','MCS-2','MCS-3','MCS-4','MCS-5','MCS-6','MCS-7','MCS-8','MCS-9'};
MCS_rate_per_slot_kbps = [8.8, 11.2, 14.8, 17.6, 22.4, 29.6, 44.8, 54.4, 59.2];
MCS_modulation = {'GMSK','GMSK','GMSK','GMSK','8PSK','8PSK','8PSK','8PSK','8PSK'};

figure('Name','EDGE MCS Throughput Table','Color','w');
bar_colors = zeros(length(MCS_names),3);
for i = 1:length(MCS_names)
    if strcmp(MCS_modulation{i},'GMSK')
        bar_colors(i,:) = [0.3 0.6 0.9];
    else
        bar_colors(i,:) = [0.9 0.4 0.3];
    end
end
b = bar(MCS_rate_per_slot_kbps);
b.FaceColor = 'flat';
b.CData = bar_colors;
set(gca,'XTickLabel',MCS_names);
ylabel('kbps per timeslot');
title('EDGE Coding Schemes: MCS-1..4 use GMSK (blue), MCS-5..9 use 8PSK (red)');
grid on;

fprintf('\n--- EDGE MODULATION AND CODING SCHEMES (MCS) ---\n');
for i = 1:length(MCS_names)
    fprintf('%-6s (%s): %.1f kbps/slot\n', MCS_names{i}, MCS_modulation{i}, MCS_rate_per_slot_kbps(i));
end
fprintf('Max EDGE (MCS-9, 8 slots) : %.1f kbps theoretical peak\n', MCS_rate_per_slot_kbps(end)*8);

%% =====================================================================
%% SECTION 6: GSM-CS vs GPRS vs EDGE THROUGHPUT COMPARISON
%% =====================================================================
figure('Name','2G/2.5G Throughput Evolution','Color','w');
labels = {'GSM Voice (CS)','GPRS (CS-1,1slot)','GPRS (CS-4,4slot)','GPRS (CS-4,8slot)', ...
    'EDGE (MCS-9,4slot)','EDGE (MCS-9,8slot)'};
values = [9.6, CS_rate_per_slot_kbps(1)*1, CS_rate_per_slot_kbps(4)*4, CS_rate_per_slot_kbps(4)*8, ...
    MCS_rate_per_slot_kbps(end)*4, MCS_rate_per_slot_kbps(end)*8];
bar(values,'FaceColor',[0.4 0.7 0.5]);
set(gca,'XTickLabel',labels,'XTickLabelRotation',30);
ylabel('Throughput (kbps)');
title('Throughput Evolution: GSM Voice -> GPRS -> EDGE (same 200 kHz carrier)');
grid on;
for k = 1:length(values)
    text(k, values(k)+3, sprintf('%.1f',values(k)), 'HorizontalAlignment','center');
end

%% =====================================================================
%% SECTION 7: WORKED EXAMPLE - A DATA PACKET THROUGH GPRS vs EDGE
%% =====================================================================
% Simulate a small "web request" packet traced through the full chain,
% comparing GPRS (GMSK) and EDGE (8PSK) for the SAME packet, SAME
% number of allocated timeslots, to show the direct throughput/time gain.

fprintf('\n=== WORKED EXAMPLE: DATA PACKET THROUGH GPRS vs EDGE ===\n');

% STEP 1: Application data (e.g., small HTTP GET request)
packet_bytes = 200;                 % typical small HTTP GET size
packet_bits_payload = packet_bytes*8;
fprintf('P1: Application packet = %d bytes = %d bits (e.g., HTTP GET request)\n', ...
    packet_bytes, packet_bits_payload);

% STEP 2: LLC framing (adds header/CRC - illustrative overhead)
LLC_overhead_bits = 24*8; % ~24 bytes LLC header+CRC illustrative
llc_frame_bits = packet_bits_payload + LLC_overhead_bits;
fprintf('P2: LLC framing adds ~%d bits overhead -> %d bits total LLC frame\n', ...
    LLC_overhead_bits, llc_frame_bits);

% STEP 3: RLC/MAC segmentation into radio blocks matched to timeslot burst
radio_block_bits_gprs = CS_rate_per_slot_kbps(4)*1e3 * (20e-3); % CS-4, per 20ms block period approx
radio_block_bits_edge = MCS_rate_per_slot_kbps(end)*1e3 * (20e-3); % MCS-9

n_blocks_gprs = ceil(llc_frame_bits/radio_block_bits_gprs);
n_blocks_edge = ceil(llc_frame_bits/radio_block_bits_edge);
fprintf('P3: RLC/MAC segments into radio blocks (~20ms each):\n');
fprintf('    GPRS(CS-4): %.0f bits/block -> needs %d blocks\n', radio_block_bits_gprs, n_blocks_gprs);
fprintf('    EDGE(MCS-9): %.0f bits/block -> needs %d blocks\n', radio_block_bits_edge, n_blocks_edge);

% STEP 4: Allocate N timeslots -> compute transfer time for GPRS vs EDGE
alloc_slots = 4; % same allocation for fair comparison
time_gprs_ms = n_blocks_gprs * 20 / alloc_slots; % blocks spread across allocated slots
time_edge_ms = n_blocks_edge * 20 / alloc_slots;
fprintf('P4: With %d timeslots allocated to this user:\n', alloc_slots);
fprintf('    GPRS transfer time  : ~%.1f ms\n', time_gprs_ms);
fprintf('    EDGE transfer time  : ~%.1f ms  (%.1fx faster)\n', ...
    time_edge_ms, time_gprs_ms/time_edge_ms);

% STEP 5: Modulate one representative radio block for each (GMSK vs 8PSK)
% Reuse simple modeling: generate random bits for one block, modulate both ways
block_bits = randi([0 1], 1, 114); % one burst's worth, illustrative

% GMSK modulation (reuse simple model)
fs5 = 2e6; sps5 = 8; fc5 = 100e3; kf5 = 0.25/(1/270.833e3);
nrz5 = 2*block_bits-1;
nrz5_up = repelem(nrz5, sps5);
t5g = -2/270.833e3:1/fs5:2/270.833e3;
BT5 = 0.3; Tb5 = 1/270.833e3;
alpha5 = sqrt(log(2))/(2*pi*BT5*Tb5);
g5 = (1/(alpha5*sqrt(2*pi))).*exp(-t5g.^2/(2*alpha5^2)); g5 = g5/sum(g5);
gfilt5 = conv(nrz5_up, g5, 'same');
phase5 = 2*pi*kf5*cumsum(gfilt5)/fs5;
t5 = (0:length(phase5)-1)/fs5;
gmsk_block = cos(2*pi*fc5*t5 + phase5);

% 8PSK modulation of same total bits (grouped in 3s)
pad3 = mod(-length(block_bits),3);
bits_p = [block_bits, zeros(1,pad3)];
sym_idx = bin2dec(reshape(char(bits_p+'0'),3,[])')' ; % groups of 3 bits -> 0..7
psk_symbols = exp(1j*(sym_idx*2*pi/8 + pi/8));
sps_psk = 8;
psk_up = repelem(psk_symbols, sps_psk);
t5p = (0:length(psk_up)-1)/fs5;
psk_wave = real(psk_up .* exp(1j*2*pi*fc5*t5p));

figure('Name','Worked Example: GPRS(GMSK) vs EDGE(8PSK) Same Data Block','Color','w');
subplot(2,1,1);
plot(t5*1e6, gmsk_block, 'b'); grid on; xlim([0 20]);
xlabel('Time (\mus)');
title(sprintf('GPRS: GMSK-modulated block (%d bits, 1 bit/symbol)', length(block_bits)));

subplot(2,1,2);
plot(t5p*1e6, psk_wave, 'r'); grid on; xlim([0 20]);
xlabel('Time (\mus)');
title(sprintf('EDGE: 8PSK-modulated SAME block (%d bits, 3 bits/symbol -> %d symbols, %.1fx fewer symbol periods)', ...
    length(block_bits), length(psk_symbols), length(nrz5_up)/length(psk_up)));

sgtitle('Same Data Block: EDGE Transmits it Using Far Fewer Symbol Periods than GPRS');

% STEP 6: Channel + demod + compare errors (illustrative, same SNR)
SNR_test = 15;
gmsk_rx = awgn(gmsk_block, SNR_test, 'measured');
psk_rx  = awgn(psk_wave, SNR_test, 'measured');

% crude GMSK bit recovery
an_g = hilbert(gmsk_rx); ph_g = unwrap(angle(an_g));
f_g = [0, diff(ph_g)]*fs5/(2*pi) - fc5;
bits_rx_gmsk = zeros(1,length(block_bits));
for k=1:length(block_bits)
    seg = f_g((k-1)*sps5+1:k*sps5);
    bits_rx_gmsk(k) = mean(seg)>0;
end
err_gmsk = sum(bits_rx_gmsk ~= block_bits);

% crude 8PSK symbol recovery (nearest constellation point, no full coherent demod but illustrative)
an_p = hilbert(psk_rx);
rx_baseband = an_p .* exp(-1j*2*pi*fc5*t5p);
rx_syms = zeros(1,length(psk_symbols));
for k=1:length(psk_symbols)
    seg = rx_baseband((k-1)*sps_psk+1:k*sps_psk);
    rx_syms(k) = mean(seg);
end
[~, rx_idx] = min(abs(rx_syms.' - exp(1j*((0:7)*2*pi/8+pi/8))), [], 2);
sym_errors_psk = sum((rx_idx-1).' ~= sym_idx);

fprintf('\nP6: At identical channel SNR = %d dB:\n', SNR_test);
fprintf('    GPRS(GMSK)  bit errors  : %d / %d bits\n', err_gmsk, length(block_bits));
fprintf('    EDGE(8PSK)  symbol errors: %d / %d symbols (%d bits/symbol -> more sensitive to noise)\n', ...
    sym_errors_psk, length(psk_symbols), 3);
fprintf('    (This is WHY EDGE needs better radio conditions to unlock its full 3x speed -\n');
fprintf('     it falls back to GMSK-based MCS-1..4 automatically when SNR is poor)\n');

%% =====================================================================
%% SECTION 8: FINAL SUMMARY
%% =====================================================================
fprintf('\n===================== SUMMARY: 2.5G (GPRS + EDGE) =====================\n');
fprintf('%-26s | %-22s | %-22s\n','Property','GPRS','EDGE');
fprintf('%-26s-+-%-22s-+-%-22s\n', repmat('-',1,26), repmat('-',1,22), repmat('-',1,22));
fprintf('%-26s | %-22s | %-22s\n','Modulation','GMSK (1 bit/symbol)','8PSK (3 bits/symbol)');
fprintf('%-26s | %-22s | %-22s\n','Frame/slot structure','Same as GSM','Same as GSM (unchanged)');
fprintf('%-26s | %-22s | %-22s\n','Peak throughput','~170 kbps (8 slots)','~473 kbps (8 slots, MCS-9)');
fprintf('%-26s | %-22s | %-22s\n','New network nodes','SGSN, GGSN','SGSN, GGSN (same core)');
fprintf('%-26s | %-22s | %-22s\n','Switching type','Packet-switched','Packet-switched');
fprintf('%-26s | %-22s | %-22s\n','Robustness','Higher (constant envelope)','Lower (needs higher SNR)');
fprintf('=========================================================================\n');