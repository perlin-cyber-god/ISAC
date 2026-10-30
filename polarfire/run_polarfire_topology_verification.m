function report=run_polarfire_topology_verification(mode)
% Unified memory-bounded tests followed by paired-IQ scheduler experiment.
if nargin<1,mode='quick';end
assert(any(strcmpi(mode,{'quick','full'})),'Choose quick or full');
root=fileparts(mfilename('fullpath'));addpath(genpath(root));
fprintf('\n=== POLARFIRE BEHAVIOR-ADAPTIVE SCHEDULER: %s ===\n',upper(mode));
pf_e2e_memcheck(5,'topology verification preflight');
feval('test_e2e_waveform_lengths');
feval('test_e2e_belief_and_exploration');
feval('test_e2e_grid_filter');
feval('test_e2e_topology_inference');
feval('test_e2e_topology_exact_enumeration');
feval('test_e2e_topology_reproducibility');
feval('test_e2e_detector_consistency');
feval('test_e2e_observation_invariants');
if strcmpi(mode,'quick')
 report=run_e2e_topology_audit('nSeeds',3,'nSlots',100);
else
 report=run_e2e_topology_audit('nSeeds',12,'nSlots',240,...
   'calPerClass',160,'calNoise',480);
end
fprintf('[DONE] Behavior-adaptive IQ scheduler experiment finished.\n');
end
