function test_e2e_regime_generation
% Validate changed RF dynamics and strict non-use of regime truth in filters.
root=fileparts(fileparts(mfilename('fullpath')));addpath(genpath(root));
[names,changeSlot]=pf_e2e_regime_schedule('reverse_to_ring',32);
assert(changeSlot==17 && all(strcmp(names(1:16),'reverse')) && ...
 all(strcmp(names(17:32),'ring')),'Invalid regime boundary');
[names,changeSlot]=pf_e2e_regime_schedule('static',32);
assert(changeSlot==0 && all(strcmp(names,'static')));
sp=pf_e2e_regime_specs(.995,.08);
sp=sp(ismember({sp.name},...
 {'random','topology_bayes','topology_share01_noeps','switch01_noeps'}));
a=run_polarfire_end_to_end('nSlots',32,'seed',889100,...
 'truthMode','ring_to_static','policySpecs',sp,'progressEvery',0,...
 'saveOutputs',false,'makePlots',false);
assert(a.truthSwitchSlot==17);
assert(all(diff(a.truthCh(17:end))==0),'Post-switch stationary dynamics broken');
assert(all(ismember(mod(diff(a.truthCh(1:16)),8),[0 1])),'Ring dynamics broken');
assert(all(isnan(a.truthTransition(:))),'Changing truth must have no single oracle matrix');
assert(all(strcmp(a.truthModeSchedule(17:end),'static')));
b=run_polarfire_end_to_end('nSlots',32,'seed',889100,...
 'truthMode','ring_to_static','policySpecs',sp(end:-1:1),...
 'progressEvery',0,'saveOutputs',false,'makePlots',false);
assert(isequal(a.truthCh,b.truthCh),'Truth depends on policy ordering');
for k=1:numel(sp)
 key=sp(k).name;
 assert(isequal(a.policies.(key).trace.chosenCh,...
 b.policies.(key).trace.chosenCh),'Policy ordering changes choices');
 assert(isequal(a.policies.(key).trace.observed,...
 b.policies.(key).trace.observed),'IQ pairing not reproducible');
end
c=run_polarfire_end_to_end('nSlots',32,'seed',889110,...
 'truthMode','reverse_to_ring','policySpecs',sp,'progressEvery',0,...
 'saveOutputs',false,'makePlots',false);
assert(c.truthSwitchSlot==17);
assert(all(ismember(mod(diff(c.truthCh(1:16)),8),[0 7])),...
 'Reverse transition violated');
assert(all(ismember(mod(diff(c.truthCh(17:end)),8),[0 1])),...
 'Forward transition after switch violated');
assert(all(isnan(c.truthTransition(:))));
fprintf('PASS: changing channel regimes, state conservation, policy order and IQ pairing.\n');
end
