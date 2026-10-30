function test_e2e_snr_controls()
% Reject unsafe ranges and verify evaluation SNR is controlled and hidden.
root=fileparts(fileparts(mfilename('fullpath')));addpath(genpath(root));
allSpecs=pf_e2e_regime_specs(.95,.08);
ix=find(strcmp({allSpecs.name},'random'),1);
specs=allSpecs(ix);
opts={'nSlots',18,'seed',817331,'truthMode','ring_to_static',...
 'policySpecs',specs,'progressEvery',0,'saveOutputs',false,...
 'makePlots',false,'memoryGuardGiB',5};
r1=run_polarfire_end_to_end(opts{:},'signalSNRDbRange',[0 0]);
r2=run_polarfire_end_to_end(opts{:},'signalSNRDbRange',[10 10]);
assert(all(r1.truthSNRDb==0) && all(r2.truthSNRDb==10));
assert(isequal(r1.truthCh,r2.truthCh));
assert(isequal(r1.truthClass,r2.truthClass));
assert(isequal(r1.policies.random.trace.chosenCh,...
               r2.policies.random.trace.chosenCh));
assert(all(isfinite(r1.policies.random.trace.observed)));
assert(all(isfinite(r2.policies.random.trace.observed)));
assert(~isfield(r1.policies.random.trace,'truthSNRDb'),...
    'SNR metadata has leaked into receiver observation traces');
% Verify that independent detector calibration respects the SNR range.
cal=calibrate_e2e_observation_model('seed',810245,...
    'nActivePerClass',10,'nNoise',30,'signalSNRDbRange',[0 0],...
    'saveOutputs',false);
assert(isequal(cal.config.signalSNRDbRange,[0 0]));
assert(all(cal.perClassRate>=0 & cal.perClassRate<=1));
assert(cal.empiricalPfa>=0 && cal.empiricalPfa<=1);
% Input-parser guard: inverted SNR band must not be accepted.
wasRejected=false;
try
 run_polarfire_end_to_end('nSlots',18,'signalSNRDbRange',[4 0],...
    'progressEvery',0,'saveOutputs',false,'makePlots',false);
catch
 wasRejected=true;
end
assert(wasRejected,'Inverted SNR interval should be rejected');
fprintf('PASS: SNR control, paired truth, noise calibration and parameter guards.\n');
end
