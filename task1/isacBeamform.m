function w = isacBeamform(N_elem, d_over_lambda, theta_deg, mode)
    % isacBeamform - ULA steering vector for TX or RX beamforming
    %
    % Kept as a standalone, optional utility -- NOT used inside the
    % range-Doppler pipeline in this rewrite, to avoid re-mixing the
    % conjugation bug from before into the (now-working) radar chain.
    % Use this separately for angle-of-arrival / beam-scanning demos.
    %
    % mode = 'tx' : steering vector to STEER a beam toward theta_deg.
    %               Convention: w_tx(n) = exp(-j*2*pi*d_over_lambda*n*sind(theta))
    %               Applying this to each element's transmit signal
    %               causes constructive addition at angle theta_deg.
    %
    % mode = 'rx' : combining vector to RECEIVE from theta_deg.
    %               Convention: w_rx = conj(w_tx computed the same way)
    %               Combine as: y = w_rx' * x_elements   (or sum(conj(w_rx).*x))
    %               The conjugate here undoes the phase progression a
    %               wavefront from theta_deg accumulates across the array,
    %               so all elements add in phase after combining.
    %
    % This file exists specifically so "which one needs conj()" is
    % answered once, here, with the reasoning attached -- not re-derived
    % ad hoc in each script that needs beamforming.

    n = (0:N_elem-1).';
    w_steer = exp(-1i*2*pi*d_over_lambda*n*sind(theta_deg));

    switch lower(mode)
        case 'tx'
            w = w_steer;
        case 'rx'
            w = conj(w_steer);
        otherwise
            error('isacBeamform: mode must be ''tx'' or ''rx''');
    end
end