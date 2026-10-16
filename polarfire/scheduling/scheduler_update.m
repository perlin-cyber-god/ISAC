function st = scheduler_update(st,ch,tSense,observedDetection)
%SCHEDULER_UPDATE Wrapper for the current source's scheduler update.
% IMPORTANT: the source implementation accepts a trueDetection argument,
% which currently exposes simulator-only truth about false alarms. Do not
% treat this interface as hardware-ready until that leakage is fixed.
st = scheduler_update_v2(st,ch,tSense,observedDetection);
end
