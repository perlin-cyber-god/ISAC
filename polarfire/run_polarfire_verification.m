function report = run_polarfire_verification(mode)
% PolarFire end-to-end verification. Does NOT auto-run the 120-slot demo.
% run_polarfire_verification('quick') : 18-slot smoke + 3x60-slot paired study
% run_polarfire_verification('full')  : 18-slot smoke + 5x120-slot paired study
if nargin<1, mode='quick'; end
assert(any(strcmpi(mode,{'quick','full'})),'Mode must be quick or full');
root=fileparts(mfilename('fullpath'));
addpath(genpath(root));
if strcmpi(mode,'quick'), nSeeds=3; nSlots=60; else, nSeeds=5; nSlots=120; end
fprintf('\n=== POLARFIRE INTEGRATION VERIFICATION: %s ===\n',upper(mode));
pf_e2e_memcheck(5,'verification preflight');
tests={'test_e2e_waveform_lengths','test_e2e_metrics_conservation',...
       'test_e2e_observation_invariants'};
for i=1:numel(tests)
  fprintf('[TEST %d/%d] %s\n',i,numel(tests),tests{i});
  feval(tests{i});
end
fprintf('[VALIDATE] %d independent scenes x %d slots x 3 schedulers\n',nSeeds,nSlots);
tStart=tic;
report=run_e2e_multiseed_validation('nSeeds',nSeeds,'nSlots',nSlots);
fprintf('[DONE] All structural checks passed; scheduler comparison completed in %.1f s.\n',toc(tStart));
fprintf('IMPORTANT: reported confidence intervals are descriptive; no superiority claim is established.\n');
end
