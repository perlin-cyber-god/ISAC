function test_e2e_audit_reproducibility
% Environment paired across arbitrary policy list order. Distinct policies
% use independent deterministic RNG streams, preventing hidden order effects.
root=fileparts(fileparts(mfilename('fullpath')));addpath(genpath(root));
T=pf_e2e_truth_transition(8,'ring',.72);
sp=pf_e2e_audit_specs(.999,.082,T,'ring');
q=sp([2 7 9]);
r1=run_polarfire_end_to_end('nSlots',18,'seed',88321,'policySpecs',q,...
      'makePlots',false,'saveOutputs',false,'progressEvery',0,'oracleCounterfactual',true);
r2=run_polarfire_end_to_end('nSlots',18,'seed',88321,'policySpecs',q([3 1 2]),...
      'makePlots',false,'saveOutputs',false,'progressEvery',0,'oracleCounterfactual',true);
assert(isequal(r1.truthCh,r2.truthCh),'Scene changed after rearranging policies');
assert(isequal(r1.truthClass,r2.truthClass),'Waveform classes changed');
for k=1:numel(q)
 name=q(k).name;
 assert(isequal(r1.policies.(name).trace.chosenCh,r2.policies.(name).trace.chosenCh),...
    ['Random stream or policy state order-dependent: ' name]);
 assert(isequal(r1.policies.(name).trace.observed,r2.policies.(name).trace.observed),...
    ['IQ observation not paired: ' name]);
end
assert(r1.oracleCounterfactualYield==r2.oracleCounterfactualYield);
fprintf('PASS: policy order invariance, paired observation integrity, evaluation-only oracle.\n');
end
