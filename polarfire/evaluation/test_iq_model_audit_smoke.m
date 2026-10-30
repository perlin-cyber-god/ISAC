function test_iq_model_audit_smoke()
root=fileparts(fileparts(mfilename('fullpath')));addpath(genpath(root));
Fs=1e6;nfft=512;N=4096;n=(0:N-1)';
t=((0:floor((N-nfft)/(nfft/4)))*nfft/4+nfft/2)/Fs;
mask=false(nfft,numel(t));P=ones(size(mask));
mask(120:124,4:20)=true;mask(190:300,4:20)=true;
x=exp(1i*2*pi*0.32*n);
[g,d]=iq_tone_residual_groups(x,P,mask,t,nfft,Fs,6);
assert(isstruct(d) && isfield(d,'attempted') && isfield(d,'coherence'),'Diagnostic fields unavailable');
assert(isstruct(g),'Invalid groups output');
if ~isempty(g)
 px=vertcat(g.pixelIdx);
 assert(numel(unique(px))==numel(px),'Duplicate detected pixels');
end
fprintf('IQ-model audit smoke test passed.\n');
end
