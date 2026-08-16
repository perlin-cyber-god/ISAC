%% ========================================================================
%  Simple OFDM Link Simulation: Bits -> QPSK -> IFFT -> CP -> Channel ->
%  FFT -> Channel Estimate -> Equalization -> QPSK Detector -> BER
% ========================================================================
clear; clc; close all;

%% ---------------- Parameters ----------------
Nfft        = 64;              % FFT/IFFT size (number of subcarriers)
Ncp         = 16;               % Cyclic prefix length (samples)
Nsym        = 1000;             % Number of OFDM symbols to simulate
bitsPerSym  = 2;                % QPSK -> 2 bits/symbol
EbN0dB_vec  = 0:2:20;           % Range of Eb/N0 values to test
h           = [1 0.6+0.3i 0.2-0.1i].';  % A short multipath channel (static, known length)
Lh          = length(h);

BER = zeros(size(EbN0dB_vec));

for idx = 1:length(EbN0dB_vec)
    EbN0dB = EbN0dB_vec(idx);
    totalBitErrors = 0;
    totalBits      = 0;

    for symIdx = 1:Nsym

        %% ---------- TRANSMITTER ----------
        % 1. Generate random bits
        bits = randi([0 1], Nfft*bitsPerSym, 1);

        % 2. QPSK modulation  (Gray mapping)
        bitPairs = reshape(bits, 2, Nfft).';
        I = 1 - 2*bitPairs(:,1);   % 0->+1, 1->-1
        Q = 1 - 2*bitPairs(:,2);
        X = (I + 1i*Q)/sqrt(2);    % X[k]: frequency-domain QPSK symbols (unit energy)

        % 3. IFFT: move symbols from FREQUENCY domain -> TIME domain
        %    (creates the actual transmit waveform, one sample per subcarrier
        %     combined together = OFDM symbol)
        x = ifft(X, Nfft);

        % 4. Add Cyclic Prefix: copy the last Ncp samples to the front
        %    (this converts the LINEAR convolution of the channel into a
        %     CIRCULAR convolution, which is what makes single-tap
        %     frequency-domain equalization possible)
        x_cp = [x(end-Ncp+1:end); x];

        %% ---------- CHANNEL ----------
        % 5. Pass through multipath channel h[n] (linear convolution)
        y_ch = conv(x_cp, h);
        y_ch = y_ch(1:length(x_cp));   % truncate to same length (channel is short vs CP)

        % 6. Add AWGN noise based on Eb/N0
        EsN0dB = EbN0dB + 10*log10(bitsPerSym);   % Es/N0 from Eb/N0
        snrLin = 10^(EsN0dB/10);
        signalPower = mean(abs(x_cp).^2);
        noisePower  = signalPower / snrLin;
        noise = sqrt(noisePower/2) * (randn(size(y_ch)) + 1i*randn(size(y_ch)));
        y_noisy = y_ch + noise;

        %% ---------- RECEIVER ----------
        % 7. Remove Cyclic Prefix
        y = y_noisy(Ncp+1:end);

        % 8. FFT: move received signal from TIME domain -> FREQUENCY domain
        %    (undoes the IFFT; because CP made the channel's effect circular,
        %     this converts channel convolution into simple per-subcarrier
        %     MULTIPLICATION: Y[k] = H[k]*X[k] + N[k])
        Y = fft(y, Nfft);

        % 9. Channel estimation
        %    Here we know h[n] (used to build the channel), so the TRUE
        %    frequency response is:
        H_true = fft(h, Nfft);
        %    In practice you'd estimate this using pilot symbols; here we
        %    demonstrate with an estimate that includes a small estimation
        %    error to be realistic:
        est_noise = 0.01*(randn(Nfft,1)+1i*randn(Nfft,1));
        H_est = H_true + est_noise;

        % 10. Equalization: X_hat = Y / H_est  (per-subcarrier division)
        %     This is only valid because of steps 4 & 8 (CP + FFT) which
        %     converted convolution into multiplication.
        X_hat = Y ./ H_est;

        % 11. QPSK detector (nearest-constellation-point / sign decisions)
        I_hat = real(X_hat);
        Q_hat = imag(X_hat);
        bits_hat = zeros(2*Nfft,1);
        bits_hat(1:2:end) = I_hat < 0;
        bits_hat(2:2:end) = Q_hat < 0;

        %% ---------- BER accumulation ----------
        totalBitErrors = totalBitErrors + sum(bits ~= bits_hat);
        totalBits      = totalBits + length(bits);
    end

    BER(idx) = totalBitErrors / totalBits;
    fprintf('Eb/N0 = %2d dB -> BER = %.6f\n', EbN0dB, BER(idx));
end

%% ---------------- Plot BER curve ----------------
figure;
semilogy(EbN0dB_vec, BER, 'o-', 'LineWidth', 1.5); grid on;
xlabel('E_b/N_0 (dB)'); ylabel('Bit Error Rate');
title('OFDM QPSK over Multipath Channel: BER vs E_b/N_0');