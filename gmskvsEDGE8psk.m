%% GMSK (GPRS/GSM) vs 8PSK (EDGE) Comparison
%  Core idea: same slot/frame structure, but EDGE packs 3 bits/symbol instead of 1
clear; clc; close all;

%% 1. Common Parameters
sps = 16;          % samples per symbol
BT  = 0.3;         % Gaussian filter BT product (for GMSK)
L   = 4;           % filter truncation length

num_bits_gmsk = 24;              % GMSK: 1 bit per symbol
num_symbols_8psk = 8;            % 8PSK: 3 bits per symbol -> same total bits as GMSK
num_bits_8psk = num_symbols_8psk * 3;

fprintf('GMSK carries %d bits using %d symbols (1 bit/symbol)\n', num_bits_gmsk, num_bits_gmsk);
fprintf('8PSK carries %d bits using %d symbols (3 bits/symbol)\n', num_bits_8psk, num_symbols_8psk);

%% =============== PART A: GMSK (GPRS/GSM baseline) ===============
bits_gmsk = randi([0 1], 1, num_bits_gmsk);
nrz = kron(2*bits_gmsk - 1, ones(1, sps));

t_filt = (-L/2 : 1/sps : L/2);
alpha = sqrt(log(2)/2) / BT;
h = (alpha / sqrt(pi)) * exp(-(alpha * t_filt).^2);
h = h / sum(h);

freq_pulse = conv(nrz, h, 'same');
phase_gmsk = cumsum(freq_pulse) * (pi / (2 * sps));

I_gmsk = cos(phase_gmsk);
Q_gmsk = sin(phase_gmsk);
gmsk_signal = I_gmsk + 1i*Q_gmsk;

%% =============== PART B: 8PSK (EDGE) ===============
bits_8psk = randi([0 1], 1, num_bits_8psk);
% Group bits into sets of 3 -> map to one of 8 phase symbols
bit_groups = reshape(bits_8psk, 3, num_symbols_8psk)';
symbol_idx = bit_groups(:,1)*4 + bit_groups(:,2)*2 + bit_groups(:,3);  % 0-7
phases_8psk_symbols = symbol_idx * (2*pi/8);   % map to 8 phase positions

% Upsample: hold each symbol's phase for "sps" samples (rectangular pulse, no shaping filter here for clarity)
phase_8psk = kron(phases_8psk_symbols', ones(1,sps));
I_8psk = cos(phase_8psk);
Q_8psk = sin(phase_8psk);
psk8_signal = I_8psk + 1i*Q_8psk;

%% 2. Frequency domain (FFT) for both signals
Nfft = 2048;
spec_gmsk = fftshift(fft(gmsk_signal, Nfft));
spec_8psk = fftshift(fft(psk8_signal, Nfft));
mag_gmsk_dB = 20*log10(abs(spec_gmsk)/max(abs(spec_gmsk)) + eps);
mag_8psk_dB = 20*log10(abs(spec_8psk)/max(abs(spec_8psk)) + eps);
f_axis = (-Nfft/2:Nfft/2-1) * (sps/Nfft);   % normalized freq (cycles/symbol)

%% ================= PLOTS =================

figure('Position',[50 50 1000 950]);

% 1. Original bits comparison
subplot(4,2,1);
stairs(kron(bits_gmsk,ones(1,sps)), 'LineWidth',1.3,'Color','#0072BD');
title(sprintf('1a. GMSK Input Bits (%d bits, 1 bit/symbol)', num_bits_gmsk));
xlabel('Samples'); ylabel('Bit value'); grid on; ylim([-0.5 1.5]);

subplot(4,2,2);
stairs(kron(bit_groups(:,1)',ones(1,sps)), 'LineWidth',1.3,'Color','#D95319'); hold on;
title(sprintf('1b. 8PSK Input Bits (%d bits, 3 bits/symbol) - MSB shown', num_bits_8psk));
xlabel('Samples'); ylabel('Bit value'); grid on; ylim([-0.5 1.5]);

% 2. Phase trajectory: GMSK (continuous) vs 8PSK (discrete jumps)
subplot(4,2,3);
plot(phase_gmsk, 'LineWidth',1.5,'Color','#0072BD');
title('2a. GMSK Phase Trajectory - smooth, continuous');
xlabel('Samples'); ylabel('Phase (rad)'); grid on;

subplot(4,2,4);
plot(phase_8psk, 'LineWidth',1.5,'Color','#D95319');
title('2b. 8PSK Phase Trajectory - discrete jumps between 8 states');
xlabel('Samples'); ylabel('Phase (rad)'); grid on;
yticks((0:7)*(2*pi/8));
yticklabels({'0','\pi/4','\pi/2','3\pi/4','\pi','5\pi/4','3\pi/2','7\pi/4'});

% 3. Constellation diagrams - the clearest visual difference
subplot(4,2,5);
plot(I_gmsk, Q_gmsk, '.', 'Color','#0072BD'); hold on;
theta = linspace(0,2*pi,100); plot(cos(theta),sin(theta),'k--');
title('3a. GMSK "Constellation" - continuous circle (constant envelope)');
xlabel('I'); ylabel('Q'); grid on; axis equal; xlim([-1.5 1.5]); ylim([-1.5 1.5]);

subplot(4,2,6);
plot(I_8psk, Q_8psk, '.', 'Color','#D95319'); hold on;
plot(cos((0:7)*2*pi/8), sin((0:7)*2*pi/8), 'ko', 'MarkerSize',8,'LineWidth',1.5);
title('3b. 8PSK Constellation - 8 discrete points');
xlabel('I'); ylabel('Q'); grid on; axis equal; xlim([-1.5 1.5]); ylim([-1.5 1.5]);

% 4. Frequency domain spectra - bandwidth comparison
subplot(4,2,7);
plot(f_axis, mag_gmsk_dB, 'LineWidth',1.5,'Color','#0072BD');
title('4a. GMSK Spectrum - narrow, low sidelobes');
xlabel('Normalized Frequency'); ylabel('Magnitude (dB)'); grid on; ylim([-60 5]); xlim([-4 4]);

subplot(4,2,8);
plot(f_axis, mag_8psk_dB, 'LineWidth',1.5,'Color','#D95319');
title('4b. 8PSK Spectrum - wider due to sharp phase transitions');
xlabel('Normalized Frequency'); ylabel('Magnitude (dB)'); grid on; ylim([-60 5]); xlim([-4 4]);

sgtitle('GMSK (GPRS/GSM) vs 8PSK (EDGE): Same Slot, 3x More Bits per Symbol');

%% Figure 2: Throughput comparison bar chart
figure('Position',[50 50 650 400]);
bits_per_symbol = [1 3];
symbol_rate = 270.833e3;   % GSM symbol rate, symbols/sec (approx, real GSM value)
throughput_kbps = bits_per_symbol * symbol_rate / 1e3;
bar(throughput_kbps, 'FaceColor','flat');
set(gca,'XTickLabel',{'GMSK (GPRS)','8PSK (EDGE)'});
ylabel('Raw bit rate (kbps)');
title('Same Symbol Rate, More Bits/Symbol => Higher Throughput');
grid on;
for i=1:2
    text(i, throughput_kbps(i)+15, sprintf('%.0f kbps', throughput_kbps(i)), ...
        'HorizontalAlignment','center','FontWeight','bold');
end
ylim([0 max(throughput_kbps)*1.3]);