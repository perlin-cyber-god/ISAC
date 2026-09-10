function rxTime = isacChannel(txTime, cfg)
% isacChannel - bistatic propagation: TX -> target -> RX for each
% target, summed, plus thermal noise. Reuses rfLinkUtils for the
% one-way free-space and atmospheric loss building blocks; combines
% them into the bistatic RADAR equation (NOT the one-way comms link
% budget -- these are different formulas, kept explicit here so the
% distinction is never lost again).

c      = cfg.c;
fc     = cfg.fc_Hz;
lambda = cfg.lambda;
fs     = cfg.N_sc * cfg.deltaF_Hz;   % sample rate
Ts     = 1/fs;

N = length(txTime);
rxTime = zeros(N, 1);

for t = 1:size(cfg.targets, 1)
    x  = cfg.targets(t,1);
    y  = cfg.targets(t,2);
    vx = cfg.targets(t,3);
    vy = cfg.targets(t,4);
    rcs_dBsm = cfg.targets(t,5);

    tgt_pos = [x, y];
    vec_tx  = tgt_pos - cfg.tx_pos;
    vec_rx  = tgt_pos - cfg.rx_pos;
    Rt = norm(vec_tx);
    Rr = norm(vec_rx);

    % Bistatic delay: round trip TX->target->RX
    tau = (Rt + Rr) / c;

    % Bistatic Doppler: fd = -(1/lambda) * d/dt(Rt + Rr)
    % dRt/dt = (unit vector TX->target) . velocity
    % dRr/dt = (unit vector RX->target) . velocity
    v_tgt = [vx, vy];
    dRt_dt = dot(vec_tx/Rt, v_tgt);
    dRr_dt = dot(vec_rx/Rr, v_tgt);
    fd = -(1/lambda) * (dRt_dt + dRr_dt);   % Hz, positive = closing

    % --- Attenuation: bistatic radar equation, built from rfLinkUtils ---
    % Pr = Pt*Gt*Gr*lambda^2*sigma / ((4pi)^3 * Rt^2 * Rr^2)
    % Expressed via one-way free-space loss Lfs(R) = (4*pi*R/lambda)^2 :
    %   Pr_dBm = Pt_dBm + Gt_dBi + Gr_dBi + RCS_dB
    %            - Lfs_dB(Rt) - Lfs_dB(Rr)
    %            - Latm_dB(Rt) - Latm_dB(Rr)
    %            + apertureTerm_dB
    % where apertureTerm_dB = 10*log10(4*pi/lambda^2) corrects for the
    % mismatch between two cascaded one-way Friis losses and the true
    % two-way radar equation (see derivation note in project docs).
    Lfs_t  = rfLinkUtils.freeSpacePathLoss(Rt, fc);
    Lfs_r  = rfLinkUtils.freeSpacePathLoss(Rr, fc);
    Latm_t = rfLinkUtils.atmosphericAttenuation(Rt, fc);
    Latm_r = rfLinkUtils.atmosphericAttenuation(Rr, fc);
    apertureTerm_dB = 10*log10(4*pi/lambda^2);

    Pr_dBm = cfg.Ptx_dBm + cfg.Gtx_dBi + cfg.Grx_dBi + rcs_dBsm ...
        - Lfs_t - Lfs_r - Latm_t - Latm_r + apertureTerm_dB;

    gain_lin = 10^((Pr_dBm - cfg.Ptx_dBm)/20);  % voltage-domain scale
    % (dividing power ratio by 2 in dB-> /20 not /10, since gain_lin
    %  multiplies the complex baseband amplitude, not power)

    % Apply delay (fractional sample, via frequency-domain phase ramp)
    % and Doppler (per-sample phase rotation) to a copy of txTime.
    delaySamples = tau * fs;
    nInt = floor(delaySamples);
    frac = delaySamples - nInt;

    sig = [zeros(nInt,1); txTime];
    sig = sig(1:N);   % truncate/pad back to original length

    % Fractional-delay correction via linear interpolation (small frac,
    % sufficient given oversampling from the CP guard interval)
    if nInt < N-1
        sig = (1-frac)*sig + frac*[0; sig(1:end-1)];
    end

    n = (0:N-1).';
    dopplerPhase = exp(1i*2*pi*fd*n*Ts);

    rxTime = rxTime + gain_lin * sig .* dopplerPhase;
end

% --- Add thermal noise using rfLinkUtils ---
N_dBm = rfLinkUtils.thermalNoiseFloor(fs, cfg.T_K) + cfg.NF_dB;
noisePower_W = 10^(N_dBm/10) * 1e-3;
noise = sqrt(noisePower_W/2) * (randn(N,1) + 1i*randn(N,1));

rxTime = rxTime + noise;

end