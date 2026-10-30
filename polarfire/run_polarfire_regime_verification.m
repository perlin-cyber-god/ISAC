function report=run_polarfire_regime_verification(mode)
% Single-command, memory-bounded stress test for changing transmitter dynamics.
if nargin<1,mode='quick';end
assert(any(strcmpi(mode,{'quick','full'})),'Mode must be quick or full');
root=fileparts(mfilename('fullpath'));addpath(genpath(root));
fprintf('\n=== POLARFIRE REGIME-CHANGE VERIFICATION: %s ===\n',upper(mode));
pf_e2e_memcheck(5,'regime-change preflight');
feval('test_e2e_waveform_lengths');
feval('test_e2e_topology_exact_enumeration');
feval('test_e2e_switching_exact');
feval('test_e2e_regime_generation');
feval('test_e2e_detector_consistency');
if strcmpi(mode,'quick')
 report=run_e2e_regime_change_audit('nSeeds',3,'nSlots',140);
else
 report=run_e2e_regime_change_audit('nSeeds',12,'nSlots',240,...
  'calPerClass',160,'calNoise',480);
end
fprintf('[DONE] Regime-change IQ validation complete.\n');
end
