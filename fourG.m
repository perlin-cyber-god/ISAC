%% 3G -> 4G Transition Demo: CDMA vs OFDMA, and the Cyclic Prefix
% This script builds physical intuition for the two core architectural
% shifts described in the transition doc:
%   PART A: CDMA (3G/WCDMA) spreading vs OFDMA (4G/LTE) subcarrier division
%   PART B: Why the cyclic prefix (CP) eliminates ISI structurally,
%           instead of fighting it with a rake receiver
%
% Run section-by-section (Ctrl+Enter in MATLAB) to see each plot build.

close all; clear; clc;

%% ======================================================================
%% PART A1: CDMA -- one wideband code-spread signal
%% ======================================================================
% In WCDMA, EVERY user's narrowband data symbol is multiplied by a long
% high-rate spreading code, smearing it across the whole 5 MHz channel.
% Multiple users occupy the SAME time and frequency simultaneously,
% separated only by the (quasi-)orthogonality of their codes.

rng(1);

Nsym   = 8;              % number of data symbols per user
SF     = 16;              % spreading factor (chip rate / symbol rate)
Nusers = 3;

% Walsh-Hadamard codes give perfectly orthogonal spreading sequences
Wh = hadamard(SF);

% Random BPSK data symbols for each user
data = 2*randi([0 1], Nusers, Nsym) - 1;

% Spread each user's symbols with their own code, then sum -> shared channel
chipStream = zeros(1, Nsym*SF);
for u = 1:Nusers
    code = Wh(u,:);                          % this user's spreading code
    spreadUser = kron(data(u,:), code);      % symbol-by-symbol spreading
    chipStream = chipStream + spreadUser;    % all users share the same chips
end

figure('Name','CDMA: shared wideband chip stream');
subplot(2,1,1);
stem(data(1,:), 'filled'); hold on;
stem(data(2,:), 'filled'); stem(data(3,:), 'filled');
title('Original narrowband symbols, 3 users (one symbol each here)');
xlabel('Symbol index'); ylabel('Amplitude'); legend('User1','User2','User3');

subplot(2,1,2);
plot(chipStream);
title(sprintf('CDMA composite chip stream (SF=%d): all users overlap in time AND frequency', SF));
xlabel('Chip index'); ylabel('Amplitude');

% Receiver: despread by correlating with each user's own code
fprintf('--- CDMA despreading check ---\n');
for u = 1:Nusers
    code = Wh(u,:);
    recovered = zeros(1, Nsym);
    for k = 1:Nsym
        chunk = chipStream((k-1)*SF+1 : k*SF);
        recovered(k) = sum(chunk .* code) / SF;   % correlate = despread
    end
    fprintf('User %d: original = %s | recovered = %s\n', ...
        u, mat2str(data(u,:)), mat2str(round(recovered)));
end
% Notice: this only works cleanly because the codes are orthogonal AND
% because we ignored multipath. Add multipath and the rake receiver has
% to do real work to re-align echoes before this correlation still holds.

%% ======================================================================
%% PART A2: OFDMA -- the same "channel" divided into narrow subcarriers
%% ======================================================================
% Instead of spreading one signal across the whole band, LTE slices the
% band into many narrow orthogonal subcarriers. Different users (or
% different data streams) simply get DIFFERENT subcarriers -- no code
% design needed, orthogonality comes for free from the FFT/IFFT structure.

Nfft = 64;              % subcarriers (simplified toy grid)
usedSubcarriers = 1:48; % 48 active, rest are guard bands (like LTE edges)

% Three "users" get non-overlapping resource block groups
user1_sc = 1:16;
user2_sc = 17:32;
user3_sc = 33:48;

X = zeros(1, Nfft);
X(user1_sc) = (2*randi([0 1],1,16)-1);
X(user2_sc) = (2*randi([0 1],1,16)-1) * 1;   % same power, different subcarriers
X(user3_sc) = (2*randi([0 1],1,16)-1);

% IFFT builds the composite time-domain OFDM symbol (this IS "1" symbol,
% carrying all users' data in parallel across frequency, not time)
x_time = ifft(X, Nfft);

figure('Name','OFDMA: frequency-separated users, single time-domain symbol');
subplot(2,1,1);
stem(abs(X)); 
title('OFDMA: each user gets a disjoint block of subcarriers (frequency axis)');
xlabel('Subcarrier index'); ylabel('|X_k|');

subplot(2,1,2);
plot(real(x_time)); hold on; plot(imag(x_time));
title('Resulting single time-domain OFDM symbol (all users overlapped in TIME now)');
xlabel('Sample index'); ylabel('Amplitude'); legend('Real','Imag');

% Receiver: FFT separates everyone back out perfectly (no multipath yet)
X_rx = fft(x_time, Nfft);
fprintf('\n--- OFDMA subcarrier recovery check (User 2 block) ---\n');
fprintf('Original : %s\n', mat2str(round(real(X(user2_sc)))));
fprintf('Recovered: %s\n', mat2str(round(real(X_rx(user2_sc)))));

% THE KEY CONCEPTUAL FLIP:
%   CDMA:  many users share TIME+FREQ, separated by CODE
%   OFDMA: many users share TIME, separated by FREQUENCY (subcarrier index)
% This is exactly section 2 of your doc's table.

%% ======================================================================
%% PART B: Why the Cyclic Prefix eliminates ISI (the real "why OFDMA works")
%% ======================================================================
% This is the crux of "OFDMA sidesteps multipath structurally." We'll
% send the OFDM symbol from Part A2 through a toy 2-path multipath
% channel, once WITHOUT a cyclic prefix and once WITH one, and show
% orthogonality survives only in the CP case.

h = [1, 0, 0.6];   % 2-tap multipath channel (echo at delay of 2 samples)
Lcp = length(h)-1 + 2;  % CP length must be >= channel delay spread

% --- Case 1: NO cyclic prefix ---
rx_noCP = filter(h, 1, x_time);   % linear convolution -> smears into next symbol territory
X_rx_noCP = fft(rx_noCP, Nfft);   % naive FFT, no CP removed (nothing to remove)

% --- Case 2: WITH cyclic prefix ---
x_cp = [x_time(end-Lcp+1:end), x_time];   % prepend a copy of the tail
rx_cp = filter(h, 1, x_cp);
rx_cp_stripped = rx_cp(Lcp+1:Lcp+Nfft);   % receiver discards the CP
X_rx_cp = fft(rx_cp_stripped, Nfft);      % circular convolution now -> clean per-subcarrier scaling

figure('Name','Cyclic Prefix: the mechanism that replaces the rake receiver');
subplot(3,1,1);
stem(abs(X)); title('Transmitted subcarrier amplitudes (ground truth)');
ylabel('|X_k|');

subplot(3,1,2);
stem(abs(X_rx_noCP));
title('NO cyclic prefix: multipath smears energy across subcarriers (ICI/ISI)');
ylabel('|X_k|');

subplot(3,1,3);
stem(abs(X_rx_cp));
title('WITH cyclic prefix: orthogonality restored, channel becomes a clean per-subcarrier scalar');
xlabel('Subcarrier index'); ylabel('|X_k|');

fprintf('\n--- CP vs no-CP distortion check ---\n');
err_noCP = norm(abs(X_rx_noCP) - abs(X)) / norm(abs(X));
err_cp   = norm(abs(X_rx_cp)   - abs(X)) / norm(abs(X));
fprintf('Normalized error WITHOUT cyclic prefix: %.3f\n', err_noCP);
fprintf('Normalized error WITH cyclic prefix:    %.3f\n', err_cp);
% You should see err_cp << err_noCP. The residual error in the CP case
% is just a per-subcarrier complex scalar (the channel's frequency
% response) which a single-tap equalizer per subcarrier fixes trivially
% -- versus the noCP case needing full-blown equalization across symbols.

%% ======================================================================
%% PART C: Optional -- SC-FDMA vs OFDMA (why LTE uplink differs)
%% ======================================================================
% Quick PAPR comparison: SC-FDMA (uplink) pre-spreads with an FFT before
% mapping to subcarriers, keeping the time-domain waveform closer to a
% single-carrier signal -> lower peak-to-average power ratio -> better
% for a battery-powered phone's power amplifier.

Nu = 16; % user's allocated subcarriers out of Nfft
data_u = (2*randi([0 1],1,Nu)-1);

% OFDMA: symbols placed directly onto subcarriers
X_ofdma = zeros(1,Nfft); X_ofdma(1:Nu) = data_u;
x_ofdma = ifft(X_ofdma, Nfft);

% SC-FDMA: precode with FFT first (DFT-spread-OFDM), THEN map to subcarriers
X_scfdma = zeros(1,Nfft); X_scfdma(1:Nu) = fft(data_u, Nu);
x_scfdma = ifft(X_scfdma, Nfft);

papr = @(x) 20*log10(max(abs(x)) / rms(abs(x)));
fprintf('\n--- PAPR check (lower = more battery-friendly) ---\n');
fprintf('OFDMA  PAPR: %.2f dB\n', papr(x_ofdma));
fprintf('SC-FDMA PAPR: %.2f dB\n', papr(x_scfdma));
% SC-FDMA typically comes out several dB lower -- this is exactly why
% your doc's table marks SC-FDMA as "lower PAPR, phone-battery-friendly."