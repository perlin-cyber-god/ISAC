function test_e2e_metrics_conservation
% Verify updated per-slot accounting with a bounded 18-slot run.
root=fileparts(fileparts(mfilename('fullpath')));addpath(genpath(root));
r=run_polarfire_end_to_end('nSlots',18,'seed',90661,'progressEvery',0,'makePlots',false,'saveOutputs',false);
ks={'roundrobin','random','predictive'};
for i=1:numel(ks)
 t=r.policies.(ks{i}).trace;
 assert(all(t.trueHit==(t.selectedActive & t.observed)));
 assert(all(t.falseAlarm==(~t.selectedActive & t.observed)));
 assert(sum(t.selectedActive)+sum(~t.selectedActive)==18);
end
fprintf('E2E scheduling outcome-accounting regression passed.\n');
end
