function test_e2e_detector_consistency
% Fixed-seed direct check: classifier-bearing observer and detector-only path agree.
root=fileparts(fileparts(mfilename('fullpath')));addpath(genpath(root));
rng(992001,'twister');Fs=1e6;N=1536;
opts=struct('fftLen',256,'guard',5,'refSide',6,'pfa',1e-3,'minCells',4);
% Both can process the same IQ. Classification model is a dummy trained tree.
Z=[zeros(8,5);ones(8,5)]; labels=categorical([repmat({'A'},8,1);repmat({'B'},8,1)]);
model=fitctree(Z,labels);
for caseId=1:4
  x=pf_e2e_generate_record(Fs,1,N,caseId~=1,max(1,caseId-1),10,0);
  [d,detail]=pf_e2e_detect_only(x,Fs,opts);
  obs=pf_e2e_observe(x,Fs,model,opts);
  assert(isequal(d,obs.detected)&&isequal(size(detail.spans),size(obs.spans))&&...
   detail.cfarPixels==obs.cfarPixels,'Detector-only and full-observer mismatch');
end
fprintf('E2E detector-only calibration path matches classifier-bearing observer.\n');
end
