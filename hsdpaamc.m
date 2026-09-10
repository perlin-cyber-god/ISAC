% HSDPA-style Adaptive Modulation and Coding (AMC) Demo
%  Core idea: network monitors channel quality (SNR) each interval and
%  dynamically switches between QPSK (robust) and 16-QAM (higher rate)
%  to maximize throughput while keeping errors acceptable.
clear; clc; close all;

%% 1. Parameters
num_intervals = 30;          % number of "scheduling intervals" (like TTIs in HSDPA)
symbols_per_interval = 200;  % symbols sent per interval
SNR_threshold_dB = 12;       % if channel SNR >= threshold -> use 16-QAM, else QPSK

% Simulate a time-varying channel SNR (mimics a user moving, fading, etc.)
rng(1); % reproducible
time_axis = 1:num_intervals;
SNR_dB = 10 + 6*sin(2*pi*time_axis/15) + 2*randn(1,num_intervals);  % wanders between good/bad

%% 2. For each interval: pick modulation, generate data, simulate noise, demodulate, count errors
bits_per_symbol_used = zeros(1,num_intervals);
throughput_bps = zeros(1,num_intervals);
ber_measured = zeros(1,num_intervals);
modulation_used = strings(1,num_intervals);

% Storage for example constellations (for plotting one good and one bad interval)
example_qpsk_rx = [];
example_16qam_rx = [];

for k = 1:num_intervals
    snr_lin = 10^(SNR_dB(k)/10);

    if SNR_dB(k) >= SNR_threshold_dB
        %% ---- 16-QAM branch (good channel) ----
        modulation_used(k) = "16-QAM";
        bits_per_symbol = 4;
        bits_per_symbol_used(k) = bits_per_symbol;

        data_bits = randi([0 1], symbols_per_interval, bits_per_symbol);
        % Gray-mapped 16-QAM symbol generation (simple direct mapping)
        sym_int = bi2de(data_bits, 'left-msb');           % 0-15
        [I_levels, Q_levels] = meshgrid([-3 -1 1 3], [-3 -1 1 3]);
        I_map = I_levels(:); Q_map = Q_levels(:);
        tx_symbols = (I_map(sym_int+1) + 1i*Q_map(sym_int+1)) / sqrt(10); % normalize avg power=1

        % AWGN channel
        noise_power = 1/snr_lin;
        noise = sqrt(noise_power/2)*(randn(size(tx_symbols))+1i*randn(size(tx_symbols)));
        rx_symbols = tx_symbols + noise;

        % Simple nearest-neighbor demod (minimum distance to constellation points)
        const_points = (I_map + 1i*Q_map)/sqrt(10);
        rx_bits = zeros(size(data_bits));
        for s = 1:length(rx_symbols)
            [~, idx] = min(abs(rx_symbols(s) - const_points));
            rx_bits(s,:) = de2bi(idx-1, bits_per_symbol, 'left-msb');
        end

        if k == find(SNR_dB==max(SNR_dB),1)
            example_16qam_rx = rx_symbols;
        end

    else
        %% ---- QPSK branch (poor channel) ----
        modulation_used(k) = "QPSK";
        bits_per_symbol = 2;
        bits_per_symbol_used(k) = bits_per_symbol;

        data_bits = randi([0 1], symbols_per_interval, bits_per_symbol);
        sym_int = bi2de(data_bits, 'left-msb'); % 0-3
        qpsk_map = (1/sqrt(2)) * [1+1i, -1+1i, -1-1i, 1-1i]; % Gray-like mapping
        tx_symbols = qpsk_map(sym_int+1).';

        noise_power = 1/snr_lin;
        noise = sqrt(noise_power/2)*(randn(size(tx_symbols))+1i*randn(size(tx_symbols)));
        rx_symbols = tx_symbols + noise;

        rx_bits = zeros(size(data_bits));
        for s = 1:length(rx_symbols)
            [~, idx] = min(abs(rx_symbols(s) - qpsk_map));
            rx_bits(s,:) = de2bi(idx-1, bits_per_symbol, 'left-msb');
        end

        if k == find(SNR_dB==min(SNR_dB),1)
            example_qpsk_rx = rx_symbols;
        end
    end

    % Bit error rate for this interval
    ber_measured(k) = sum(sum(data_bits ~= rx_bits)) / numel(data_bits);
    throughput_bps(k) = bits_per_symbol * symbols_per_interval; % raw bits delivered this interval
end

fprintf('Average throughput: %.1f bits/interval\n', mean(throughput_bps));
fprintf('Average BER: %.5f\n', mean(ber_measured));
fprintf('16-QAM used in %d/%d intervals, QPSK in %d/%d intervals\n', ...
    sum(modulation_used=="16-QAM"), num_intervals, sum(modulation_used=="QPSK"), num_intervals);

%% ================= PLOTS =================

figure('Position',[50 50 1000 900]);

% 1. Channel quality over time with threshold line
subplot(4,1,1);
plot(time_axis, SNR_dB, 'o-', 'LineWidth',1.5, 'Color','#0072BD'); hold on;
yline(SNR_threshold_dB, '--r', 'LineWidth',1.5);
title('1. Time-Varying Channel SNR (simulates user moving / fading)');
xlabel('Scheduling interval'); ylabel('SNR (dB)'); grid on;
legend('Measured SNR','Switch threshold','Location','best');

% 2. Modulation scheme chosen each interval
subplot(4,1,2);
mod_numeric = double(modulation_used=="16-QAM"); % 0=QPSK, 1=16QAM
stairs(time_axis, mod_numeric, 'LineWidth',1.8,'Color','#77AC30');
title('2. Modulation Scheme Selected per Interval (0=QPSK, 1=16-QAM)');
xlabel('Scheduling interval'); ylabel('Modulation'); grid on;
ylim([-0.3 1.3]); yticks([0 1]); yticklabels({'QPSK','16-QAM'});

% 3. Resulting throughput per interval
subplot(4,1,3);
bar(time_axis, throughput_bps, 'FaceColor','#D95319');
title('3. Raw Throughput per Interval (bits delivered)');
xlabel('Scheduling interval'); ylabel('Bits/interval'); grid on;

% 4. Measured BER per interval
subplot(4,1,4);
semilogy(time_axis, ber_measured+eps, 'o-', 'LineWidth',1.5,'Color','#7E2F8E');
title('4. Measured Bit Error Rate per Interval');
xlabel('Scheduling interval'); ylabel('BER (log scale)'); grid on;

sgtitle('Adaptive Modulation and Coding (AMC): QPSK vs 16-QAM Switching Based on Channel Quality');

%% Figure 2: Constellations - QPSK (bad channel) vs 16-QAM (good channel)
figure('Position',[50 50 900 450]);

subplot(1,2,1);
if ~isempty(example_qpsk_rx)
    plot(real(example_qpsk_rx), imag(example_qpsk_rx), '.', 'Color','#0072BD'); hold on;
    qpsk_map = (1/sqrt(2)) * [1+1i, -1+1i, -1-1i, 1-1i];
    plot(real(qpsk_map), imag(qpsk_map), 'ko','MarkerSize',10,'LineWidth',2);
end
title('QPSK Received Constellation (worst SNR interval)');
xlabel('I'); ylabel('Q'); grid on; axis equal; xlim([-2 2]); ylim([-2 2]);

subplot(1,2,2);
if ~isempty(example_16qam_rx)
    plot(real(example_16qam_rx), imag(example_16qam_rx), '.', 'Color','#D95319'); hold on;
    [I_levels, Q_levels] = meshgrid([-3 -1 1 3], [-3 -1 1 3]);
    const_points = (I_levels(:) + 1i*Q_levels(:))/sqrt(10);
    plot(real(const_points), imag(const_points), 'ko','MarkerSize',10,'LineWidth',2);
end
title('16-QAM Received Constellation (best SNR interval)');
xlabel('I'); ylabel('Q'); grid on; axis equal; xlim([-2 2]); ylim([-2 2]);

sgtitle('Constellation Comparison: Robust QPSK vs Denser 16-QAM');

%% Figure 3: Throughput vs BER tradeoff summary (why AMC exists)
figure('Position',[50 50 650 400]);
yyaxis left
plot(time_axis, throughput_bps, '-o','LineWidth',1.5);
ylabel('Throughput (bits/interval)');
yyaxis right
semilogy(time_axis, ber_measured+eps, '-s','LineWidth',1.5);
ylabel('BER (log scale)');
xlabel('Scheduling interval');
title('AMC Tradeoff: Throughput Gains Do Not Blow Up Error Rate');
grid on;