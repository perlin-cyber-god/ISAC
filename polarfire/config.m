%% Shared simulation configuration
% Values preserved from the supplied monolithic script.
Fs = 1e6;
k_boltz = 1.380649e-23; T0 = 290; NF_dB = 6; F = 10^(NF_dB/10);
sigma2 = k_boltz*T0*Fs*F*5e12; % Original rescaled noise level; not calibrated receiver noise.
