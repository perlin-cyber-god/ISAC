function test_iq_tone_localized()
root=fileparts(fileparts(mfilename('fullpath')));addpath(genpath(root));
Fs=1e6;nfft=512;N=5000;tAxis=((0:floor((N-nfft)/128))*128+nfft/2)/Fs;
mask=false(nfft,numel(tAxis));P=ones(size(mask));
% Empty record is never split.
[g,d]=iq_tone_localized_groups(zeros(N,1),P,mask,tAxis,nfft,Fs,6);
assert(isempty(g)&&d.accepted==0,'Empty negative control');
% A 1ms tone inside a 5ms record should be scored locally rather than diluted.
rng(200013,'twister');n=(0:N-1)';x=0.25*(randn(N,1)+1i*randn(N,1));
ix=1801:2800;x(ix)=x(ix)+exp(1i*2*pi*0.33*n(ix));
mask(70:72,12:22)=true;mask(190:340,12:22)=true;
[g,d]=iq_tone_localized_groups(x,P,mask,tAxis,nfft,Fs,6);
assert(d.attempted>=1&&~isempty(d.coherence),'Localization branch not exercised');
assert(max(d.coherence)>0.38,'Local tone coherence should exceed gate');
allpix=vertcat(g.pixelIdx);assert(numel(allpix)==numel(unique(allpix)),'Duplicated CFAR pixels');
assert(isequal(sort(allpix),sort(find(mask))),'Lost CFAR pixels');
% Noise must not be admitted by a deliberately strict coherence threshold.
y=randn(N,1)+1i*randn(N,1);
[~,q]=iq_tone_localized_groups(y,P,mask,tAxis,nfft,Fs,6,struct('minCoherence',0.95));
assert(q.accepted==0,'Noise negative control');
fprintf('Localized IQ tone structural tests passed.\n');
end
