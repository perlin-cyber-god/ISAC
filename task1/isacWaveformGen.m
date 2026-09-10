function [txTime, txGrid, cfg] = isacWaveformGen(cfg)
% isacWaveformGen - generate the OFDM ISAC transmit waveform
%
% txGrid: [N_sc x N_sym] frequency-domain QPSK symbols (the "known
%         reference" the reciprocal filter divides by at the RX)
% txTime: time-domain samples, symbols concatenated with CP prepended
%         to each, sample rate = N_sc * deltaF_Hz (critically sampled)

rng(42);  % fixed seed -> txGrid is reproducible/known at RX, as a real
% ISAC system would have (it's the transmitter's own data)

N_sc  = cfg.N_sc;
N_sym = cfg.N_sym;
Ncp   = cfg.Ncp;

% QPSK symbols, unit energy
bits = randi([0 3], N_sc, N_sym);
txGrid = exp(1i*pi/4 + 1i*pi/2*bits);   % QPSK constellation

% Per-symbol IFFT -> time domain, then prepend CP.
% IMPORTANT (past bug): CP must be the LAST Ncp samples of the IFFT
% output copied to the front, not the first Ncp samples.
symLen = N_sc;                    % IFFT length = N_sc (critically sampled)
fullSymLen = symLen + Ncp;
txTime = zeros(fullSymLen, N_sym);

for k = 1:N_sym
    td = ifft(txGrid(:,k), N_sc) * sqrt(N_sc);  % unit-energy IFFT
    cp = td(end-Ncp+1:end);                     % last Ncp samples
    txTime(:,k) = [cp; td];                      % CP prepended
end

txTime = txTime(:);   % serialize: N_sym symbols back to back

end