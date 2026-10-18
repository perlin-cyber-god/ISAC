function predBelief = propagate_belief_v2(belief, transitionProb, dt, dwellEstimate)

    alpha = min(max(dt / dwellEstimate, 0), 1);

    nCh = numel(belief);
    I = eye(nCh);

    Pdt = (1 - alpha) * I + alpha * transitionProb;

    predBelief = belief * Pdt;

    s = sum(predBelief);
    if s > 0
        predBelief = predBelief / s;
    end
end