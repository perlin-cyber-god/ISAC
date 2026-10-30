function test_e2e_topology_reproducibility
% Paired IQ result invariant to order in which policies are evaluated.
root=fileparts(fileparts(mfilename('fullpath')));addpath(genpath(root));
sp=pf_e2e_topology_specs(.999,.082,pf_e2e_truth_transition(8,'ring',.72));
sp=sp(ismember({sp.name},{'random','topology_bayes','topology_share01'}));
a=run_polarfire_end_to_end('nSlots',18,'seed',784411,'policySpecs',sp,...
    'progressEvery',0,'saveOutputs',false,'makePlots',false);
b=run_polarfire_end_to_end('nSlots',18,'seed',784411,'policySpecs',sp(end:-1:1),...
    'progressEvery',0,'saveOutputs',false,'makePlots',false);
assert(isequal(a.truthCh,b.truthCh),'Truth changed with policy order');
assert(isequal(a.truthClass,b.truthClass),'Class labels changed with policy order');
for k=1:numel(sp)
 key=sp(k).name;
 assert(isequal(a.policies.(key).trace.chosenCh,b.policies.(key).trace.chosenCh));
 assert(isequal(a.policies.(key).trace.observed,b.policies.(key).trace.observed));
end
fprintf('PASS: topology policy-order invariance and IQ pairing.\n');
end
