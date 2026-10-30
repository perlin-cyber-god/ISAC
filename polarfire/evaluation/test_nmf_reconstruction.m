function test_nmf_reconstruction()
% Structural tests: numerical NMF, single-source conservation, zero-mask.
root=fileparts(fileparts(mfilename('fullpath')));addpath(genpath(root));
a=[1;2;6;2;1;0.1];b=[0.1;0.1;0.4;3;7;3];
V=a*[1 2 5 4 1 0]+b*[0 0 1 3 4 5];
[W,H,info]=nmf_mu_kl(V,2,struct('seed',4,'maxIter',350));
assert(isequal(size(W),[6,2])&&isequal(size(H),[2,6]));
assert(info.relFro<0.24,'NMF numeric reconstruction insufficient on rank-2 fixture');
N=64;T=20;mask=false(N,T);mask(20:22,4:12)=true;
P=ones(N,T)*1e-8;P(mask)=1e-4;t=((1:T)-0.5)*0.000128;
[g,d]=nmf_reconstruct_groups(P,mask,t,N,1e6,6);
assert(numel(g)==1 && d.accepted==0,'Single-band fixture should remain one event');
assert(isequal(sort(g(1).pixelIdx),sort(find(mask))),'Pixel conservation failed');
[g0,~]=nmf_reconstruct_groups(P,false(N,T),t,N,1e6,6);
assert(isempty(g0),'Noise-only empty mask should yield no candidate');
% Regression: invoke the exact factor-attribution branch that previously
% produced an N-by-N logical array via MATLAB implicit expansion.
N=64;T=22;mask2=false(N,T);
mask2(10:17,4:16)=true;mask2(36:43,4:16)=true;
P2=ones(N,T)*1e-9;
for col=4:16
 P2(10:17,col)=1e-5*(1+0.4*sin(0.6*col));
 P2(36:43,col)=1e-5*(1+0.4*cos(0.6*col));
end
t2=((1:T)-0.5)*0.000128;
opts=struct('minImprovement',-Inf,'minSpectralSeparationHz',-Inf, ...
 'minComponentPixels',1,'iterations',120,'seed',9);
[g2,d2]=nmf_reconstruct_groups(P2,mask2,t2,N,1e6,3,opts);
assert(d2.attempted>=1,'Attribution regression did not reach NMF fit');
assert(d2.accepted>=1,'Attribution regression did not exercise pixel split');
allPix=vertcat(g2.pixelIdx);
assert(numel(allPix)==numel(unique(allPix)), ...
 'Factor attribution must not duplicate any CFAR pixel');
assert(isequal(sort(allPix),sort(find(mask2))), ...
 'Factor attribution must conserve all CFAR pixels');
fprintf('NMF numerical and grouping structural tests passed.\n');
end
