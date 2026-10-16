function metrics = compute_metrics(logData,hopSeq,hopDwell,nCh,retuneTime,rxDwell)
%COMPUTE_METRICS Wrapper around the original versioned metric calculation.
metrics = compute_metrics_v2(logData,hopSeq,hopDwell,nCh,retuneTime,rxDwell);
end
