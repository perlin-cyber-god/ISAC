function test_e2e_observation_invariants
% Self-contained low-resource invariants using real observed IQ.
root=fileparts(mfilename('fullpath'));addpath(genpath(root));
Fs=1e6; sigma2=1; N=1536;
rng(2026102407,'twister');
classes=1:3;
for cls=classes
  iq=pf_e2e_generate_record(Fs,sigma2,N,true,cls,10,2e4);
  assert(isvector(iq) && numel(iq)==N,'IQ length invariant failed');
  assert(all(isfinite(real(iq(:)))) && all(isfinite(imag(iq(:)))),'Nonfinite IQ');
  assert(~isreal(iq),'IQ must be complex');
end
noise=pf_e2e_generate_record(Fs,sigma2,N,false,1,10,2e4);
assert(numel(noise)==N && all(isfinite(noise(:))),'Noise control generation failed');
fprintf('E2E IQ record-shape and finite-sample invariants passed.\n');
end
