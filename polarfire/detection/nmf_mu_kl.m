function [W,H,info]=nmf_mu_kl(V,rankK,opts)
% NMF_MU_KL Nonnegative matrix factorization, generalized KL updates.
% Lee & Seung, Algorithms for Non-negative Matrix Factorization (NeurIPS 2000).
% Pure MATLAB, no Statistics Toolbox or external NMF code required.
% V: frequency-by-time nonnegative matrix. V ~= W*H.
% No source labels or ground truth enter this function.
if nargin<3,opts=struct();end
if ~isfield(opts,'maxIter'),opts.maxIter=100;end
if ~isfield(opts,'seed'),opts.seed=11;end
if ~isfield(opts,'floor'),opts.floor=1e-10;end
if ~(ismatrix(V)&&isreal(V)&&all(isfinite(V(:)))&&all(V(:)>=0)),error('V must be a finite nonnegative 2D matrix');end
[nF,nT]=size(V);
if rankK<1 || rankK>min(nF,nT) || rankK~=floor(rankK),error('Invalid NMF rank');end
if all(V(:)==0),W=zeros(nF,rankK);H=zeros(rankK,nT);info=struct('kl',0,'relFro',0,'iterations',0);return;end
% Deterministic initialization WITHOUT modifying caller's random stream.
old=rng;restore=onCleanup(@()rng(old));rng(opts.seed,'twister');
W=max(rand(nF,rankK),opts.floor);H=max(rand(rankK,nT),opts.floor);
e=opts.floor; onesV=ones(nF,nT);
for k=1:opts.maxIter
 R=max(W*H,e); H=H.*(W'*(V./R))./max(W'*onesV,e);
 H=max(H,e); R=max(W*H,e);
 W=W.*((V./R)*H')./max(onesV*H',e);W=max(W,e);
 sc=sum(W,1); W=bsxfun(@rdivide,W,max(sc,e));H=bsxfun(@times,H,max(sc',e));
end
R=max(W*H,e);
info=struct('kl',sum(V(:).*log(max(V(:),e)./R(:))-V(:)+R(:)),...
 'relFro',norm(V-R,'fro')/max(norm(V,'fro'),e),'iterations',opts.maxIter);
end
