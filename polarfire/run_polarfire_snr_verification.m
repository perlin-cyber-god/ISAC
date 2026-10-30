function report=run_polarfire_snr_verification(mode)
% Unified IQ-level SNR stress: quick then full. No independent patch setup.
if nargin<1,mode='quick';end
assert(any(strcmpi(mode,{'quick','full'})),'Use quick or full');
root=fileparts(mfilename('fullpath'));addpath(genpath(root));
fprintf('\n=== POLARFIRE SNR & REGIME VERIFICATION: %s ===\n',upper(mode));
pf_e2e_memcheck(5,'SNR verification preflight');
feval('test_e2e_waveform_lengths');
feval('test_e2e_topology_exact_enumeration');
feval('test_e2e_switching_exact');
feval('test_e2e_regime_generation');
feval('test_e2e_snr_controls');
feval('test_e2e_detector_consistency');
if strcmpi(mode,'quick')
 report=run_e2e_snr_stress_audit('nSeeds',3,'nSlots',140,...
   'snrBands',[8 12;0 4],...
   'scenarios',{'ring_to_static','static_to_reverse','ring_to_iid'},...
   'hopRates',.72,'calPerClass',60,'calNoise',180);
else
 report=run_e2e_snr_stress_audit('nSeeds',6,'nSlots',240,...
   'snrBands',[8 12;0 4;-2 2],...
   'scenarios',{'ring_to_static','reverse_to_ring',...
   'static_to_reverse','ring_to_iid'},...
   'hopRates',[.45 .72],'calPerClass',160,'calNoise',480);
end
fprintf('[DONE] SNR robustness run complete. Previous experiments unchanged.\n');
end
