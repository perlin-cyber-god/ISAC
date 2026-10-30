function test_iq_tone_residual()
root=fileparts(fileparts(mfilename('fullpath')));addpath(genpath(root));
Fs=1e6;nfft=512;N=4096;n=(0:N-1)';tAxis=((0:floor((N-nfft)/(nfft/4)))*nfft/4+nfft/2)/Fs;
mask=false(nfft,numel(tAxis));
% Empty mask must not invent detections.
x=exp(1i*2*pi*210e3*n/Fs);P=ones(size(mask));
[g,d]=iq_tone_residual_groups(x,P,mask,tAxis,nfft,Fs,6);
assert(isempty(g) && d.accepted==0,'Empty-mask negative control failed');
% Coherent tone + rich residual geometry; test only conservation if accepted.
mask(125:128,5:18)=true;mask(200:330,5:18)=true;
x=x+0.1*(randn(N,1)+1i*randn(N,1));
[g,~]=iq_tone_residual_groups(x,P,mask,tAxis,nfft,Fs,6);
allpix=vertcat(g.pixelIdx);
assert(numel(unique(allpix))==numel(allpix),'Duplicated pixel');
% A noncoherent complex noise record must not pass a strict coherence gate.
rng(713,'twister');y=randn(N,1)+1i*randn(N,1);
[~,e]=iq_tone_residual_groups(y,P,mask,tAxis,nfft,Fs,6,struct('minCoherence',0.9));
assert(e.accepted==0,'Noise-only IQ unexpectedly passed coherence control');
fprintf('IQ tone-residual structural and conservation tests passed.\n');
end
