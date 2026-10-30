function test_e2e_waveform_lengths()
% Fast standalone regression, no classifier or scheduler.
root=fileparts(mfilename('fullpath'));addpath(genpath(root));
for cls=1:3
 x=pf_e2e_generate_record(1e6,1,1536,true,cls,10,40e3);
 assert(isequal(size(x),[1536,1]) && all(isfinite(x)), ...
   'PolarFire:RecordLength','Wrong IQ record length');
end
fprintf('PASS: all three E2E waveforms generate 1536 samples.\n');
end
