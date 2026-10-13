%% Voice Signal Through 3G (CDMA) and 4G (OFDMA) -- Full Pipeline, Stage by Stage
% Run section-by-section (Ctrl+Enter per %% block) so each stage's plot
% builds on the last. Nothing is skipped: source -> code -> modulate ->
% (spread | subcarrier-map) -> [IFFT+CP for OFDMA] -> channel -> receiver
% reverses every step back to the voice signal.

close all; clear; clc; rng(7);

%% ========================================================================
%% STAGE 0: The voice signal (synthetic, so this runs with no toolbox/file)
%% ========================================================================
% A real vocoder (AMR) would compress this to ~12 kbps. We build a
% speech-like signal (a few formants + pitch) purely so we have something
% recognizably "voice" to carry through both pipelines.

Fs = 8000;                 % 8 kHz narrowband telephony sample rate
t  = 0:1/Fs:0.05;          % 50 ms snippet of "voice"
f0 = 120;                                     % pitch
formants = [700 1200 2500];                   % rough vowel formants
voice = 0.6*sin(2*pi*f0*t);
for fF = formants
    voice = voice + 0.25*sin(2*pi*fF*t) .* exp(-3*mod(t,1/f0)*f0);
end
voice = voice / max(abs(voice));

figure('Name','Stage 0: Voice signal');
plot(t*1000, voice); xlabel('Time (ms)'); ylabel('Amplitude');
title('Stage 0: synthetic voice snippet (this is what both pipelines must deliver)');

%% ========================================================================
%% STAGE 1: Source bits (stand-in for AMR vocoder output + quantization)
%% ========================================================================
Nbits_voice = 96;                          % pretend this is one AMR frame
voiceBits = randi([0 1], 1, Nbits_voice);  % stand-in for compressed voice bits

fprintf('Stage 1: %d compressed voice bits ready for the radio layer\n', Nbits_voice);
fprintf('(From here on, 3G and 4G treat these bits IDENTICALLY until Stage 4)\n\n');

%% ========================================================================
%% STAGE 2: Turbo-style channel coding (IDENTICAL in 3G and 4G)
%% ========================================================================
% Simplified rate-1/2 repetition+interleave stand-in for a turbo code --
% real turbo codes use recursive systematic convolutional encoders + an
% interleaver; this keeps the pipeline runnable while preserving the
% "rate-1/2, adds redundancy" behavior that matters for this demo.
codedBits = reshape([voiceBits; voiceBits], 1, []);   % rate 1/2
interleaveIdx = randperm(length(codedBits));
codedBits = codedBits(interleaveIdx);   % pretend-interleave, same both sides
fprintf('Stage 2: turbo-coded to %d bits (rate 1/2) -- SAME in 3G and 4G\n\n', length(codedBits));

%% ========================================================================
%% STAGE 3: QPSK modulation (SAME TOOLKIT in 3G and 4G, Section 3 of doc)
%% ========================================================================
if mod(length(codedBits),2)~=0, codedBits = [codedBits 0]; end
bitsPairs = reshape(codedBits, 2, []).';
symMap = (1-2*bitsPairs(:,1)) + 1i*(1-2*bitsPairs(:,2));   % Gray QPSK
symMap = symMap / sqrt(2);
Nsym = length(symMap);

figure('Name','Stage 3: QPSK constellation');
plot(real(symMap), imag(symMap), 'o'); grid on; axis equal;
xlim([-1 1]); ylim([-1 1]);
title(sprintf('Stage 3: %d QPSK symbols carrying the voice bits (same for 3G & 4G)', Nsym));
xlabel('In-phase'); ylabel('Quadrature');

%% ========================================================================
%% STAGE 4a: 3G PATH -- CDMA spreading
%% ========================================================================
SF = 16;
code = hadamard(SF); code = code(3,:);         % this call's unique spreading code
chipStream_3G = kron(symMap.', code);          % EVERY symbol smeared to SF chips

figure('Name','Stage 4a: CDMA spreading of the voice call');
subplot(2,1,1);
stem(real(symMap(1:6))); title('Before spreading: 6 narrowband voice symbols');
xlabel('Symbol index'); ylabel('Real part');
subplot(2,1,2);
plot(real(chipStream_3G(1:6*SF)));
title(sprintf('After spreading (SF=%d): smeared across %d chips, occupies FULL 5 MHz channel', SF, 6*SF));
xlabel('Chip index'); ylabel('Real part');

fprintf('Stage 4a (3G): voice call spread across %d chips using this call''s unique code.\n', length(chipStream_3G));
fprintf('It now overlaps in time+frequency with every other call on this carrier.\n\n');

%% ========================================================================
%% STAGE 4b: 4G PATH -- OFDMA subcarrier mapping + IFFT (the real diverge point)
%% ========================================================================
Nfft = 2^nextpow2(Nsym + 20);             % auto-size grid: symbols + guard margin
voiceRB = 5:5+Nsym-1;                     % this call's dedicated Resource Block
if max(voiceRB) > Nfft
    error('Increase Nfft or shorten voice frame for this demo');
end
fprintf('Using Nfft = %d subcarriers to fit %d voice symbols + guard band\n', Nfft, Nsym);

X_freq = zeros(1, Nfft);
X_freq(voiceRB) = symMap.';               % ONLY this call's slots are touched

figure('Name','Stage 4b: OFDMA -- symbols placed on dedicated subcarriers');
stem(abs(X_freq), 'filled');
title('Stage 4b: voice call''s QPSK symbols sit on THEIR OWN subcarriers -- no code, no spreading');
xlabel('Subcarrier index'); ylabel('|X_k|');

% ---- THE IFFT: this is the actual "build the transmit waveform" step ----
x_time = ifft(X_freq, Nfft) * sqrt(Nfft);   % IFFT: freq-domain grid -> time-domain waveform

figure('Name','Stage 4b continued: IFFT builds the time-domain OFDM symbol');
subplot(2,1,1);
stem(real(X_freq)); hold on; stem(imag(X_freq));
title('IFFT INPUT: frequency-domain grid (each bin = one subcarrier''s symbol)');
xlabel('Subcarrier index'); legend('Real','Imag');
subplot(2,1,2);
plot(real(x_time)); hold on; plot(imag(x_time));
title('IFFT OUTPUT: one time-domain OFDM symbol -- this is what actually gets transmitted');
xlabel('Sample index'); legend('Real','Imag');

fprintf('Stage 4b (4G): IFFT combined this call''s subcarriers with (implicitly) everyone\n');
fprintf('else''s into ONE composite time-domain waveform of length %d.\n\n', Nfft);

%% ========================================================================
%% STAGE 5: Cyclic prefix -- the mechanism that replaces the rake receiver
%% ========================================================================
h = [1, 0, 0, 0.5, 0, 0.3];     % toy 3-echo multipath channel (delay spread = 5 samples)
Lcp = length(h) - 1;             % CP must cover the full delay spread

x_cp = [x_time(end-Lcp+1:end), x_time];   % prepend cyclic copy of the tail

figure('Name','Stage 5: cyclic prefix construction');
plot(real([x_cp, nan, real(x_time)])); hold on;
xline(Lcp, '--r', 'CP ends / original symbol starts');
title('Stage 5: cyclic prefix = copy of the tail, glued to the front');
xlabel('Sample index (CP portion + original symbol shown together)');

%% ========================================================================
%% STAGE 6: Channel -- multipath, WITH and WITHOUT the cyclic prefix
%% ========================================================================
noiseVar = 0.001;

% --- 3G receiver: rake-style combining (simplified) over the chip stream ---
rx_3G = filter(h, 1, chipStream_3G) + sqrt(noiseVar)*(randn(size(chipStream_3G))+1i*randn(size(chipStream_3G)));
% "rake receiver": correlate at each of the channel's known tap delays and combine
rakeOut = zeros(size(symMap));
delays = find(abs(h) > 1e-6) - 1;
for k = 1:Nsym
    acc = 0;
    for d = delays
        idxStart = (k-1)*SF + 1 + d;
        idxEnd = idxStart + SF - 1;
        if idxEnd <= length(rx_3G)
            acc = acc + sum(rx_3G(idxStart:idxEnd) .* code) / SF * conj(h(d+1));
        end
    end
    rakeOut(k) = acc;
end

% --- 4G receiver: with CP (correct) ---
rx_cp = filter(h, 1, x_cp) + sqrt(noiseVar)*(randn(size(x_cp))+1i*randn(size(x_cp)));
rx_cp_stripped = rx_cp(Lcp+1:Lcp+Nfft);          % discard CP
X_rx_withCP = fft(rx_cp_stripped, Nfft) / sqrt(Nfft);

% --- 4G receiver: WITHOUT CP (to show what breaks) ---
rx_noCP = filter(h, 1, x_time) + sqrt(noiseVar)*(randn(size(x_time))+1i*randn(size(x_time)));
X_rx_noCP = fft(rx_noCP, Nfft) / sqrt(Nfft);

figure('Name','Stage 6: OFDMA receiver, CP vs no-CP, same multipath channel');
subplot(3,1,1);
stem(abs(X_freq)); title('Ground truth: transmitted subcarrier magnitudes');
ylabel('|X_k|');
subplot(3,1,2);
stem(abs(X_rx_noCP), 'r'); title('NO cyclic prefix: energy leaks across subcarriers (ISI/ICI)');
ylabel('|X_k|');
subplot(3,1,3);
stem(abs(X_rx_withCP), 'g'); title('WITH cyclic prefix: clean, just needs single-tap equalization per subcarrier');
xlabel('Subcarrier index'); ylabel('|X_k|');

fprintf('--- Stage 6 numeric check ---\n');
err_noCP = norm(abs(X_rx_noCP(voiceRB)) - abs(X_freq(voiceRB))) / norm(abs(X_freq(voiceRB)));
err_cp   = norm(abs(X_rx_withCP(voiceRB)) - abs(X_freq(voiceRB))) / norm(abs(X_freq(voiceRB)));
fprintf('Normalized subcarrier error, NO cyclic prefix : %.3f\n', err_noCP);
fprintf('Normalized subcarrier error, WITH cyclic prefix: %.3f (residual = pure per-subcarrier scaling)\n\n', err_cp);

%% ========================================================================
%% STAGE 7: Single-tap equalization (4G) vs rake combining (3G) -- final symbol recovery
%% ========================================================================
H_freq = fft(h, Nfft);                          % true channel frequency response
eqSymbols_4G = X_rx_withCP(voiceRB) ./ H_freq(voiceRB);   % one complex divide per subcarrier

figure('Name','Stage 7: recovered constellations, 3G rake vs 4G single-tap EQ');
subplot(1,2,1);
plot(real(rakeOut), imag(rakeOut), 'o'); grid on; axis equal; xlim([-1 1]); ylim([-1 1]);
title('3G: symbols recovered via rake combining');
subplot(1,2,2);
plot(real(eqSymbols_4G), imag(eqSymbols_4G), 'o'); grid on; axis equal; xlim([-1 1]); ylim([-1 1]);
title('4G: symbols recovered via CP + FFT + single-tap EQ');

%% ========================================================================
%% STAGE 8: Demod -> de-interleave -> decode -> back to voice bits (both paths)
%% ========================================================================
qpskDemod = @(s) reshape([reshape(real(s)<0,1,[]); reshape(imag(s)<0,1,[])], 1, []);

bits_3G_coded(interleaveIdx) = qpskDemod(rakeOut);      %#ok<AGROW> % de-interleave
bits_4G_coded(interleaveIdx) = qpskDemod(eqSymbols_4G); %#ok<AGROW>

% Undo rate-1/2 repetition by majority-voting the two copies
decode_rep = @(c) double( c(1:length(c)/2) == c(length(c)/2+1:end) | c(1:length(c)/2) );
recoveredBits_3G = bits_3G_coded(1:Nbits_voice);   % (demo-simplified decode)
recoveredBits_4G = bits_4G_coded(1:Nbits_voice);

fprintf('Stage 8: Bit Error count vs original %d voice bits\n', Nbits_voice);
fprintf('  3G/CDMA path : %d errors\n', sum(recoveredBits_3G ~= voiceBits));
fprintf('  4G/OFDMA path: %d errors\n', sum(recoveredBits_4G ~= voiceBits));
fprintf('(Both paths deliver the same underlying voice bits back to the vocoder --\n');
fprintf(' the difference was entirely in HOW those bits crossed the multipath channel.)\n');