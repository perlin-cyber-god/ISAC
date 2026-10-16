function predBelief=propagate_belief_v2(belief,transitionProb,dt,dwellEstimate)
    % PREDICT step of the Bayes filter. nSteps is now usually 0 or 1,
    % because this runs every ~0.33ms sensing action instead of only
    % between detections (which could be many ms apart in the old code)
    % -- this is what keeps round(dt/dwellEstimate)'s rounding risk low
    % in practice, without needing a phase-aware model (per the project
    % spec's instruction not to add complexity without justifying it).
    nSteps=max(0,round(dt/dwellEstimate));
    predBelief=belief;
    for kk=1:nSteps
        predBelief=predBelief*transitionProb;
    end
    % Defensive renormalization against floating-point drift after
    % repeated multiplication by a row-stochastic matrix; not required
    % by the math (which preserves sum=1 exactly in exact arithmetic),
    % purely numerical hygiene per the project's own validation spec.
    s=sum(predBelief);
    if s>0, predBelief=predBelief/s; end
end
