function [rangeAxis, velAxis, RDmap_dB] = isacRangeDoppler(rxTime, txGrid, cfg)
% isacRangeDoppler - reciprocal-filter range-Doppler processing
%
% Method (Braun/Sturm OFDM radar processing):
%   1. Strip CP from each received symbol, FFT -> RX freq-domain grid
%   2. Divide RX grid by known TX grid, subcarrier-by-subcarrier,
%      symbol-by-symbol  ->  this is the "reciprocal filter": it
%      cancels the transmitted data modulation and leaves only the
%      channel response (delay + Doppler + attenuation).
%   3. IFFT across subcarriers (fast-time)  -> range profile per symbol
%   4. FFT across symbols (slow-time)        -> Doppler
%
% No conj() ambiguity here: division directly inverts the known TX
% symbols, which is unambiguous regardless of sign convention.

N_sc  = cfg.N_sc;
N_sym = cfg.N_sym;
Ncp   = cfg.Ncp;
fullSymLen = N_sc + Ncp;

rxTime = rxTime(1:fullSymLen*N_sym);   % guard against length mismatch
rxGrid = zeros(N_sc, N_sym);

for k = 1:N_sym
    idxStart = (k-1)*fullSymLen + 1;
    symWithCP = rxTime(idxStart : idxStart+fullSymLen-1);
    symNoCP   = symWithCP(Ncp+1:end);     % strip CP (first Ncp samples)
    rxGrid(:,k) = fft(symNoCP, N_sc) / sqrt(N_sc);
end

% --- Reciprocal filter ---
H = rxGrid ./ txGrid;   % [N_sc x N_sym] channel estimate per subcarrier/symbol

% --- Range: IFFT across subcarriers, per symbol ---
% Apply a Hann window across the subcarrier axis first to suppress
% range sidelobes (this is the piece that was missing before, causing
% the range-Doppler map to not converge to clean peaks).
win_range = hann(N_sc);
Hwin = H .* win_range;
rangeProfile = ifft(Hwin, N_sc, 1) * sqrt(N_sc);   % [N_sc x N_sym]

% --- Doppler: FFT across symbols, per range bin ---
win_dop = hann(N_sym).';
dopIn = rangeProfile .* win_dop;
RDmap = fftshift(fft(dopIn, N_sym, 2), 2);         % [N_sc x N_sym]

RDmap_dB = 20*log10(abs(RDmap) + eps);

% --- Axes ---
rangeAxis = (0:N_sc-1) * cfg.rangeRes_m;
% keep only unambiguous half (beyond N_sc/2 is aliased/negative range)
rangeAxis = rangeAxis(1:floor(N_sc/2));
RDmap_dB  = RDmap_dB(1:floor(N_sc/2), :);

velAxis = linspace(-cfg.velMax_mps, cfg.velMax_mps, N_sym);

end