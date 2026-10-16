function logData = simulate_scheduler(hopSeq,hopDwell,schedKind,retuneTime,rxDwell,pDet,pFA,nCh)
%SIMULATE_SCHEDULER Wrapper around the original versioned simulation.
logData = simulate_scheduler_v2(hopSeq,hopDwell,schedKind,retuneTime,rxDwell,pDet,pFA,nCh);
end
