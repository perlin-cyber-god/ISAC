function report=run_polarfire_calibrated_validation(mode)
% One-command end-to-end detector calibration and paired policy comparison.
if nargin<1,mode='quick';end
assert(any(strcmpi(mode,{'quick','full'})),'Choose quick or full');
root=fileparts(mfilename('fullpath'));addpath(genpath(root));
pf_e2e_memcheck(5,'calibration launch');
test_e2e_waveform_lengths;
test_e2e_detector_consistency;
if strcmpi(mode,'quick')
 report=run_e2e_calibration_comparison('nSeeds',3,'nSlots',60,'nActivePerClass',40,'nNoise',120);
else
 report=run_e2e_calibration_comparison('nSeeds',8,'nSlots',120,'nActivePerClass',160,'nNoise',480);
end
end
