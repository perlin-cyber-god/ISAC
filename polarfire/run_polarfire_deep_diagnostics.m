function report=run_polarfire_deep_diagnostics(mode)
% One command: bounded tests + detector calibration + IQ-based policy study.
% quick: 3 ring + 3 iid seeds, 80 slots. full: 12 ring + 12 iid + 12 static,
% 240 slots each. Change neither the live CFAR threshold nor classifier.
if nargin<1,mode='quick';end
assert(any(strcmpi(mode,{'quick','full'})),'Choose quick or full');
root=fileparts(mfilename('fullpath'));addpath(genpath(root));
fprintf('\n=== POLARFIRE DEEP SCHEDULER DIAGNOSTICS: %s ===\n',upper(mode));
pf_e2e_memcheck(5,'deep verification preflight');
feval('test_e2e_waveform_lengths');
feval('test_e2e_belief_and_exploration');
feval('test_e2e_grid_filter');
feval('test_e2e_detector_consistency');
feval('test_e2e_observation_invariants');
feval('test_e2e_audit_reproducibility');
if strcmpi(mode,'quick')
 report=run_e2e_scheduler_bottleneck_audit('nSeeds',3,'nSlots',80,...
     'scenarios',{'ring','iid'},'calPerClass',60,'calNoise',180);
else
 report=run_e2e_scheduler_bottleneck_audit('nSeeds',12,'nSlots',240,...
     'scenarios',{'ring','iid','static'},'calPerClass',160,'calNoise',480);
end
fprintf('[DONE] Deep diagnostics finished. Report is based on IQ/CFAR outcomes.\n');
end
