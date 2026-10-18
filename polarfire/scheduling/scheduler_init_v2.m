function st=scheduler_init_v2(kind,nCh,pDet,pFA)
    st.kind=kind;
    st.nCh=nCh;
    st.rrIndex=0;

    % Observation history only.
    st.lastSensedTime=-inf(1,nCh);
    st.lastDetectedTime=-inf(1,nCh);

    % FIX#2: cooldown is now tracked uniformly for every scheduler kind.
    % Previously only 'reactive' ever wrote cooldownCh/cooldownUntil
    % (inside the old scheduler_update_v2), which left the predictive
    % branch's own cooldown check in scheduler_choose_v2 permanently
    % unreachable -- it looked like a working anti-repeat mechanism but
    % never actually fired. Harmless for roundrobin/random (they never
    % read it), but now consistent and actually functional everywhere
    % that checks it.
    st.cooldownCh=0;
    st.cooldownUntil=-inf;
    st.cooldownDuration=0;

    % Predictive state.
    st.transitionCounts=0.25*ones(nCh,nCh);
    st.transitionProb=normalize_rows_v2(st.transitionCounts);

    % FIX#3/4: belief is now a continuously-maintained Bayes filter
    % (predict every action via scheduler_choose_v2, update every action
    % -- hit or miss -- via scheduler_update_v2), anchored by beliefTime,
    % not just a value that only changes at detection events.
    st.belief=ones(1,nCh)/nCh;
    st.beliefTime=0;

    st.lastDetCh=NaN;
    st.lastDetTime=-inf;

    % Sensor model parameters the belief filter needs. Passed in
    % explicitly (rather than hardcoded) so a future experiment can give
    % the scheduler a MISMATCHED Pd/Pfa vs the simulation's true values,
    % to study robustness to sensor-model error -- out of scope for this
    % pass, but the plumbing is now in place for it.
    st.pDet=pDet;
    st.pFA=pFA;

    % The receiver does NOT know the true 1 ms dwell.
    % Start with a deliberately imperfect generic prior and learn from data.
    st.dwellEstimate=0.75e-3;
    st.dwellMin=0.40e-3;
    st.dwellMax=2.00e-3;
    st.dwellEvidence=[];
    st.sameChannelIntervals=[];

    st.predictionCount=0;
    st.predictionCorrect=0;
    st.lastPrediction=NaN;
    st.lastPredictionTime=-inf;
end
