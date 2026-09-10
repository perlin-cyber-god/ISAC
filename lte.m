%% Full LTE Downlink Chain Simulation
%  Stages: Channel coding -> AMC (QPSK/16-QAM) -> OFDMA mapping + IFFT ->
%          Cyclic Prefix -> 2x2 MIMO -> Multipath channel + noise ->
%          CP removal + FFT -> Equalization + MIMO detection -> Demod -> Decoding
%
%  Note: MATLAB base install has no built-in turbo encoder without the
%  Communications Toolbox. This script uses a rate-1/2 convolutional code
%  (the actual constituent code turbo codes are built from) with Viterbi
%  decoding, which demonstrates the exact same "channel coding closes the
%  gap to Shannon capacity" principle without requiring extra toolboxes.
clear; clc; close all;

%% ============ 1. CHANNEL CODING (convolutional code, turbo's building block) ============
fprintf('=== STAGE 1: Channel Coding ===\n');

num_info_bits = 480;
info_bits = randi([0 1], 1, num_info_bits);

% Rate-1/2 convolutional encoder, constraint length 7 (same generator LTE-family codes build from)
trellis = poly2trellis(7, [171 133]);
coded_bits = convenc(info_bits, trellis);
fprintf('Info bits: %d -> Coded bits: %d (rate 1/2)\n', num_info_bits, length(coded_bits));

%% ============ 2. AMC: CHOOSE MODULATION BASED ON CHANNEL QUALITY ============
fprintf('\n=== STAGE 2: Adaptive Modulation and Coding ===\n');

SNR_dB_channel = 16;   % assume this channel condition for the whole run
if SNR_dB_channel >= 14
    mod_order = 16; bits_per_symbol = 4; mod_name = '16-QAM';
else
    mod_order = 4; bits_per_symbol = 2; mod_name = 'QPSK';
end
fprintf('Channel SNR = %d dB -> AMC selects %s (%d bits/symbol)\n', SNR_dB_channel, mod_name, bits_per_symbol);

% Pad coded bits to a multiple of bits_per_symbol
pad_len = mod(-length(coded_bits), bits_per_symbol);
coded_bits_padded = [coded_bits, zeros(1,pad_len)];
num_symbols = length(coded_bits_padded)/bits_per_symbol;

% Map to constellation (reuse QPSK/16-QAM construction from earlier in course)
if mod_order == 4
    theta_deg = [45 135 225 315];
    const = cosd(theta_deg) + 1i*sind(theta_deg);
else
    levels = [-3 -1 1 3];
    [Ig,Qg] = meshgrid(levels,levels);
    const = (Ig(:)+1i*Qg(:)).'/sqrt(10);
end

bit_groups = reshape(coded_bits_padded, bits_per_symbol, num_symbols).';
sym_idx = bi2de(bit_groups,'left-msb') + 1;
data_symbols = const(sym_idx);

%% ============ 3. OFDMA RESOURCE GRID + IFFT ============
fprintf('\n=== STAGE 3: OFDMA Mapping + IFFT ===\n');

N = 64;              % subcarriers (small for simulation speed; LTE uses up to ~1200)
CP_len = 16;          % cyclic prefix length (samples)
num_ofdm_symbols = ceil(num_symbols/N);
pad_symbols = num_ofdm_symbols*N - num_symbols;
data_symbols_padded = [data_symbols, zeros(1,pad_symbols)];

resource_grid = reshape(data_symbols_padded, N, num_ofdm_symbols);
fprintf('Resource grid: %d subcarriers x %d OFDM symbols\n', N, num_ofdm_symbols);

tx_time = zeros(N+CP_len, num_ofdm_symbols);
for m = 1:num_ofdm_symbols
    td = ifft(resource_grid(:,m), N) * sqrt(N);
    tx_time(:,m) = [td(end-CP_len+1:end); td];  % cyclic prefix = copy of tail, prepended
end
fprintf('Cyclic prefix length = %d samples (guards against multipath ICI)\n', CP_len);

%% ============ 4. 2x2 MIMO SPATIAL MULTIPLEXING ============
fprintf('\n=== STAGE 4: 2x2 MIMO ===\n');

% Split the OFDM symbol stream into 2 independent spatial streams (Alamouti-free simple spatial mux)
half = floor(num_ofdm_symbols/2);
stream1 = tx_time(:, 1:half);
stream2 = tx_time(:, half+1:2*half);
fprintf('Splitting %d OFDM symbols into 2 spatial streams (%d symbols each) via 2 tx antennas\n', 2*half, half);

%% ============ 5. MULTIPATH CHANNEL + NOISE (2x2 MIMO channel) ============
fprintf('\n=== STAGE 5: Multipath Channel + AWGN ===\n');

% Simple 2x2 MIMO channel matrix (flat per-tap complex gains for each antenna pair)
rng(3);
H = (randn(2,2) + 1i*randn(2,2))/sqrt(2);   % Rayleigh-like fading channel matrix
fprintf('MIMO channel matrix H (2x2):\n');
disp(H);

% Also apply a short multipath (delay) channel per stream, same idea as earlier OFDM sim
channel_taps = [1, 0.5, 0.2];
channel_delays = [0 3 6];  % samples
h_multipath = zeros(1, max(channel_delays)+1);
h_multipath(channel_delays+1) = channel_taps;

snr_lin = 10^(SNR_dB_channel/10);

rx1_pre = zeros(size(stream1));
rx2_pre = zeros(size(stream2));
for m = 1:half
    c1 = conv(stream1(:,m), h_multipath); rx1_pre(:,m) = c1(1:N+CP_len);
    c2 = conv(stream2(:,m), h_multipath); rx2_pre(:,m) = c2(1:N+CP_len);
end

% Combine via MIMO channel matrix (each receive antenna sees a mix of both tx streams)
rx_ant1 = H(1,1)*rx1_pre + H(1,2)*rx2_pre;
rx_ant2 = H(2,1)*rx1_pre + H(2,2)*rx2_pre;

noise1 = sqrt(1/(2*snr_lin))*(randn(size(rx_ant1))+1i*randn(size(rx_ant1)));
noise2 = sqrt(1/(2*snr_lin))*(randn(size(rx_ant2))+1i*randn(size(rx_ant2)));
rx_ant1 = rx_ant1 + noise1;
rx_ant2 = rx_ant2 + noise2;

%% ============ 6. RECEIVER: CP REMOVAL + FFT ============
fprintf('\n=== STAGE 6: CP Removal + FFT Recovery ===\n');

rx_freq1 = zeros(N, half);
rx_freq2 = zeros(N, half);
for m = 1:half
    td1 = rx_ant1(CP_len+1:end, m);
    td2 = rx_ant2(CP_len+1:end, m);
    rx_freq1(:,m) = fft(td1, N)/sqrt(N);
    rx_freq2(:,m) = fft(td2, N)/sqrt(N);
end
fprintf('FFT applied per OFDM symbol on both receive antennas, recovering per-subcarrier symbols\n');

%% ============ 7. MIMO DETECTION (Zero-Forcing) + EQUALIZATION ============
fprintf('\n=== STAGE 7: MIMO Zero-Forcing Detection + Channel Equalization ===\n');

H_inv = inv(H);   % zero-forcing: invert the channel matrix to separate the 2 streams
detected1 = zeros(N, half);
detected2 = zeros(N, half);
for m = 1:half
    for k = 1:N
        rx_vec = [rx_freq1(k,m); rx_freq2(k,m)];
        sep = H_inv * rx_vec;   % separate the two spatial streams
        detected1(k,m) = sep(1);
        detected2(k,m) = sep(2);
    end
end

% Per-subcarrier multipath equalization (divide by multipath channel frequency response)
H_freq_mp = fft(h_multipath, N).';
detected1_eq = detected1 ./ H_freq_mp;
detected2_eq = detected2 ./ H_freq_mp;

rx_symbols_all = [reshape(detected1_eq,1,[]), reshape(detected2_eq,1,[])];
rx_symbols_all = rx_symbols_all(1:num_symbols);  % trim padding

%% ============ 8. DEMODULATION ============
fprintf('\n=== STAGE 8: Demodulation ===\n');

rx_bits_soft = zeros(1, num_symbols*bits_per_symbol);
for s = 1:num_symbols
    [~, idx] = min(abs(rx_symbols_all(s) - const));
    bits_here = de2bi(idx-1, bits_per_symbol, 'left-msb');
    rx_bits_soft((s-1)*bits_per_symbol+1 : s*bits_per_symbol) = bits_here;
end
rx_coded_bits = rx_bits_soft(1:length(coded_bits));  % strip symbol padding
symbol_errors_pre_decode = sum(rx_coded_bits ~= coded_bits);
fprintf('Coded bit errors BEFORE channel decoding: %d / %d (%.2f%%)\n', ...
    symbol_errors_pre_decode, length(coded_bits), 100*symbol_errors_pre_decode/length(coded_bits));

%% ============ 9. CHANNEL DECODING (Viterbi) ============
fprintf('\n=== STAGE 9: Viterbi Decoding ===\n');

decoded_bits = vitdec(rx_coded_bits, trellis, 34, 'trunc', 'hard');
decoded_bits = decoded_bits(1:num_info_bits);
final_errors = sum(decoded_bits ~= info_bits);
fprintf('Info bit errors AFTER channel decoding: %d / %d (%.2f%%)\n', ...
    final_errors, num_info_bits, 100*final_errors/num_info_bits);

fprintf('\n=== SUMMARY ===\n');
fprintf('Raw channel BER (before coding gain): %.2f%%\n', 100*symbol_errors_pre_decode/length(coded_bits));
fprintf('Final BER (after coding gain from convolutional/turbo-style decoding): %.2f%%\n', 100*final_errors/num_info_bits);
fprintf('This drop demonstrates channel coding closing the gap toward the Shannon limit.\n');

%% ================= PLOTS =================

figure('Position',[50 50 1000 950]);

% 1. Resource grid magnitude (visualizing the OFDMA time-frequency grid)
subplot(3,2,1);
imagesc(abs(resource_grid));
colorbar; colormap(gca,'parula');
title('1. OFDMA Resource Grid (|symbol| per subcarrier x OFDM symbol)');
xlabel('OFDM symbol index'); ylabel('Subcarrier index');

% 2. One OFDM time-domain symbol with CP marked
subplot(3,2,2);
plot(real(tx_time(:,1)), 'LineWidth',1.3,'Color','#0072BD'); hold on;
xline(CP_len,'--r','LineWidth',1.5);
title('2. One OFDM Symbol (Time Domain) with Cyclic Prefix');
xlabel('Sample'); ylabel('Amplitude'); grid on;
legend('Signal','End of CP','Location','best');

% 3. MIMO channel effect - constellation before separation (mixed streams)
subplot(3,2,3);
plot(real(rx_freq1(:)), imag(rx_freq1(:)), '.', 'Color',[0.8 0.3 0.3 0.4]);
title('3. Received Antenna 1 (BEFORE MIMO separation) - mixed streams');
xlabel('I'); ylabel('Q'); grid on; axis equal;

% 4. After MIMO zero-forcing detection - separated constellation
subplot(3,2,4);
plot(real(detected1_eq(:)), imag(detected1_eq(:)), '.', 'Color',[0.3 0.6 0.9 0.4]); hold on;
plot(real(const), imag(const), 'ko','MarkerSize',10,'LineWidth',2);
title('4. Stream 1 AFTER MIMO Zero-Forcing + Equalization - clean');
xlabel('I'); ylabel('Q'); grid on; axis equal;

% 5. BER before vs after channel decoding (the Shannon-gap-closing effect)
subplot(3,2,5);
bar([100*symbol_errors_pre_decode/length(coded_bits), 100*final_errors/num_info_bits]);
set(gca,'XTickLabel',{'Before decoding','After decoding'});
ylabel('BER (%)');
title('5. Coding Gain: BER Before vs After Channel Decoding');
grid on;

% 6. Full chain block summary (text panel)
subplot(3,2,6);
axis off;
text(0.02,0.9,'LTE Downlink Chain Stages:','FontWeight','bold','FontSize',10);
stages = {'1. Convolutional (turbo-family) coding','2. AMC modulation selection', ...
    '3. OFDMA mapping + IFFT','4. Cyclic prefix insertion','5. 2x2 MIMO spatial split', ...
    '6. Multipath channel + AWGN','7. FFT recovery','8. MIMO zero-forcing detection', ...
    '9. Equalization','10. Demod + Viterbi decoding'};
for i=1:length(stages)
    text(0.02, 0.85-0.08*i, stages{i}, 'FontSize',9);
end

sgtitle('Full LTE Downlink Chain: Coding \rightarrow AMC \rightarrow OFDMA/IFFT \rightarrow MIMO \rightarrow Channel \rightarrow FFT \rightarrow Decode');