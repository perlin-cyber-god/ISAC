function [ch,isPred,st] = scheduler_choose(st,tNow,retuneTime,rxDwell)
%SCHEDULER_CHOOSE Wrapper around the original versioned scheduler policy.
[ch,isPred,st] = scheduler_choose_v2(st,tNow,retuneTime,rxDwell);
end
