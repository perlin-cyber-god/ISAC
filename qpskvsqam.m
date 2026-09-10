%% Understanding QPSK and QAM from First Principles
%  Builds up: bits -> I/Q values -> constellation -> actual carrier waveform -> noise sensitivity
clear; clc; close all;

%% 1. Common carrier parameters
fc = 5;              % carrier frequency (Hz, kept low for visualization)
sps = 200;           % samples per symbol (fine resolution for smooth waveform plotting)
Tsym = 1;            % symbol duration (sec)
t_sym = (0:sps-1)/sps * Tsym;   % time vector for ONE symbol

%% ===================== PART A: QPSK from scratch =====================
% 4 phase points, constant amplitude, 45/135/225/315 degrees
bits_per_symbol_qpsk = 2;
qpsk_bit_pairs = [0 0; 0 1; 1 0; 1 1];
qpsk_phases_deg = [45 135 225 315];   % Gray-coded mapping choice
qpsk_I = cosd(qpsk_phases_deg);
qpsk_Q = sind(qpsk_phases_deg);

fprintf('--- QPSK constellation ---\n');
for i=1:4
    fprintf('Bits %d%d -> Phase %d deg -> I=%.3f, Q=%.3f\n', ...
        qpsk_bit_pairs(i,1), qpsk_bit_pairs(i,2), qpsk_phases_deg(i), qpsk_I(i), qpsk_Q(i));
end

% Pick ONE example symbol to build the actual carrier waveform (bits = 01 -> index 2)
example_idx_qpsk = 2;
I_val = qpsk_I(example_idx_qpsk);
Q_val = qpsk_Q(example_idx_qpsk);
s_qpsk = I_val*cos(2*pi*fc*t_sym) - Q_val*sin(2*pi*fc*t_sym);

%% ===================== PART B: 16-QAM from scratch =====================
% I and Q each independently take one of 4 levels: -3,-1,1,3 -> 16 combinations
levels = [-3 -1 1 3];
[I_grid, Q_grid] = meshgrid(levels, levels);
qam16_I = I_grid(:)/sqrt(10);   % normalize average symbol energy to 1
qam16_Q = Q_grid(:)/sqrt(10);

% Pick one example point to build its waveform (say I=1,Q=3 normalized)
example_idx_qam = find(I_grid(:)==1 & Q_grid(:)==3);
I_val_qam = qam16_I(example_idx_qam);
Q_val_qam = qam16_Q(example_idx_qam);
s_qam = I_val_qam*cos(2*pi*fc*t_sym) - Q_val_qam*sin(2*pi*fc*t_sym);

%% ================= PLOTS: Building intuition step by step =================

figure('Position',[50 50 1000 850]);

% 1. QPSK constellation
subplot(3,2,1);
plot(qpsk_I, qpsk_Q, 'o','MarkerSize',12,'MarkerFaceColor','#0072BD','Color','#0072BD'); hold on;
for i=1:4
    text(qpsk_I(i)*1.25, qpsk_Q(i)*1.25, sprintf('%d%d',qpsk_bit_pairs(i,1),qpsk_bit_pairs(i,2)), ...
        'HorizontalAlignment','center','FontWeight','bold');
end
theta=linspace(0,2*pi,100); plot(cos(theta),sin(theta),'k--');
plot(I_val,Q_val,'rp','MarkerSize',16,'MarkerFaceColor','r');
title('1. QPSK Constellation - 4 points, constant amplitude, only phase varies');
xlabel('I'); ylabel('Q'); grid on; axis equal; xlim([-1.6 1.6]); ylim([-1.6 1.6]);

% 2. 16-QAM constellation
subplot(3,2,2);
plot(qam16_I, qam16_Q, 'o','MarkerSize',10,'MarkerFaceColor','#D95319','Color','#D95319'); hold on;
plot(I_val_qam,Q_val_qam,'rp','MarkerSize',16,'MarkerFaceColor','r');
title('2. 16-QAM Constellation - 16 points, BOTH amplitude and phase vary');
xlabel('I'); ylabel('Q'); grid on; axis equal; xlim([-1.6 1.6]); ylim([-1.6 1.6]);

% 3. I and Q carrier components separately for the example QPSK symbol
subplot(3,2,3);
plot(t_sym, I_val*cos(2*pi*fc*t_sym), 'LineWidth',1.5,'Color','#0072BD'); hold on;
plot(t_sym, -Q_val*sin(2*pi*fc*t_sym), 'LineWidth',1.5,'Color','#77AC30');
title('3. QPSK: I-component (cos) and Q-component (sin) - separately');
xlabel('Time (s)'); ylabel('Amplitude'); grid on;
legend('I \times cos(2\pi f_c t)','-Q \times sin(2\pi f_c t)','Location','best');

% 4. The combined transmitted waveform for that QPSK symbol
subplot(3,2,4);
plot(t_sym, s_qpsk, 'LineWidth',1.8,'Color','k');
title(sprintf('4. QPSK Actual Transmitted Waveform (bits=%d%d)', qpsk_bit_pairs(example_idx_qpsk,1), qpsk_bit_pairs(example_idx_qpsk,2)));
xlabel('Time (s)'); ylabel('Amplitude'); grid on;

% 5. The combined transmitted waveform for the 16-QAM example symbol
subplot(3,2,5);
plot(t_sym, s_qam, 'LineWidth',1.8,'Color','k');
title('5. 16-QAM Actual Transmitted Waveform (I=1,Q=3 normalized)');
xlabel('Time (s)'); ylabel('Amplitude'); grid on;

% 6. Overlay: QPSK waveform vs QAM waveform - notice QAM waveform has different amplitude
subplot(3,2,6);
plot(t_sym, s_qpsk, 'LineWidth',1.5,'Color','#0072BD'); hold on;
plot(t_sym, s_qam, 'LineWidth',1.5,'Color','#D95319');
title('6. QPSK vs 16-QAM Waveform - amplitude AND phase differ for QAM');
xlabel('Time (s)'); ylabel('Amplitude'); grid on;
legend('QPSK symbol','16-QAM symbol','Location','best');

sgtitle('Building QPSK and 16-QAM From First Principles: Bits -> I/Q -> Waveform');

%% ================= Figure 2: Noise robustness comparison =================
% Transmit many random symbols through AWGN at a FIXED SNR, compare error patterns
rng(2);
num_symbols = 500;
SNR_dB_test = 10;   % pick one SNR to expose the robustness difference
snr_lin = 10^(SNR_dB_test/10);

% QPSK symbols
qpsk_idx = randi(4, 1, num_symbols);
qpsk_symbols = (qpsk_I(qpsk_idx) + 1i*qpsk_Q(qpsk_idx));
noise_qpsk = sqrt(1/(2*snr_lin))*(randn(1,num_symbols)+1i*randn(1,num_symbols));
rx_qpsk = qpsk_symbols + noise_qpsk;

% 16-QAM symbols
qam_idx = randi(16, 1, num_symbols);
qam_symbols = (qam16_I(qam_idx) + 1i*qam16_Q(qam_idx)).';
noise_qam = sqrt(1/(2*snr_lin))*(randn(1,num_symbols)+1i*randn(1,num_symbols));
rx_qam = qam_symbols + noise_qam;

% Decode via nearest neighbor and count errors
qpsk_const = qpsk_I + 1i*qpsk_Q;
qam_const = (qam16_I + 1i*qam16_Q).';

qpsk_decoded = zeros(1,num_symbols);
qam_decoded = zeros(1,num_symbols);
for s = 1:num_symbols
    [~, qpsk_decoded(s)] = min(abs(rx_qpsk(s) - qpsk_const));
    [~, qam_decoded(s)] = min(abs(rx_qam(s) - qam_const));
end

qpsk_errors = sum(qpsk_decoded ~= qpsk_idx);
qam_errors = sum(qam_decoded ~= qam_idx);

fprintf('\n--- Noise robustness at SNR = %d dB ---\n', SNR_dB_test);
fprintf('QPSK symbol errors : %d / %d (%.2f%%)\n', qpsk_errors, num_symbols, 100*qpsk_errors/num_symbols);
fprintf('16-QAM symbol errors: %d / %d (%.2f%%)\n', qam_errors, num_symbols, 100*qam_errors/num_symbols);

figure('Position',[50 50 950 450]);

subplot(1,2,1);
plot(real(rx_qpsk), imag(rx_qpsk), '.', 'Color',[0.3 0.5 0.9 0.5]); hold on;
plot(real(qpsk_const), imag(qpsk_const), 'ko','MarkerSize',12,'LineWidth',2,'MarkerFaceColor','y');
title(sprintf('QPSK Received Points at SNR=%ddB (%d errors)', SNR_dB_test, qpsk_errors));
xlabel('I'); ylabel('Q'); grid on; axis equal; xlim([-2 2]); ylim([-2 2]);

subplot(1,2,2);
plot(real(rx_qam), imag(rx_qam), '.', 'Color',[0.9 0.5 0.3 0.5]); hold on;
plot(real(qam_const), imag(qam_const), 'ko','MarkerSize',12,'LineWidth',2,'MarkerFaceColor','y');
title(sprintf('16-QAM Received Points at SNR=%ddB (%d errors)', SNR_dB_test, qam_errors));
xlabel('I'); ylabel('Q'); grid on; axis equal; xlim([-2 2]); ylim([-2 2]);

sgtitle('Same Noise Level, Different Robustness: Why QPSK survives better than 16-QAM at low SNR');

%% ================= Figure 3: BER vs SNR curve for both - the full tradeoff picture =================
SNR_range_dB = 0:2:20;
ber_qpsk_curve = zeros(size(SNR_range_dB));
ber_qam_curve = zeros(size(SNR_range_dB));
num_symbols_ber = 3000;

for si = 1:length(SNR_range_dB)
    snr_lin = 10^(SNR_range_dB(si)/10);

    idx = randi(4,1,num_symbols_ber);
    tx = qpsk_I(idx)+1i*qpsk_Q(idx);
    noise = sqrt(1/(2*snr_lin))*(randn(1,num_symbols_ber)+1i*randn(1,num_symbols_ber));
    rx = tx + noise;
    dec = zeros(1,num_symbols_ber);
    for s=1:num_symbols_ber
        [~,dec(s)] = min(abs(rx(s)-qpsk_const));
    end
    ber_qpsk_curve(si) = sum(dec~=idx)/num_symbols_ber;

    idx2 = randi(16,1,num_symbols_ber);
    tx2 = (qam16_I(idx2)+1i*qam16_Q(idx2)).';
    noise2 = sqrt(1/(2*snr_lin))*(randn(1,num_symbols_ber)+1i*randn(1,num_symbols_ber));
    rx2 = tx2 + noise2;
    dec2 = zeros(1,num_symbols_ber);
    for s=1:num_symbols_ber
        [~,dec2(s)] = min(abs(rx2(s)-qam_const));
    end
    ber_qam_curve(si) = sum(dec2~=idx2)/num_symbols_ber;
end

figure('Position',[50 50 650 400]);
semilogy(SNR_range_dB, ber_qpsk_curve+eps, 'o-','LineWidth',1.8,'Color','#0072BD'); hold on;
semilogy(SNR_range_dB, ber_qam_curve+eps, 's-','LineWidth',1.8,'Color','#D95319');
title('Symbol Error Rate vs SNR: QPSK vs 16-QAM');
xlabel('SNR (dB)'); ylabel('Symbol Error Rate (log scale)'); grid on;
legend('QPSK','16-QAM','Location','best');