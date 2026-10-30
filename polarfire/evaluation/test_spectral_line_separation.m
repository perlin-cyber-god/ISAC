function test_spectral_line_separation()
% Test edge behavior, pixel conservation and a genuine line-plus-broadband scene.
Fs=2e6;nfft=512;nc=20;ta=(1:nc)/1000;
P=ones(nfft,nc);mask=false(nfft,nc);
[g,d]=spectral_line_separate_groups(P,mask,ta,nfft,Fs,4);
assert(isempty(g)&&d.accepted==0,'Noise mask should produce no events');
% Broad detected cloud + a strong persistent sinusoidal ridge.
mask(210:260,4:16)=true;P(210:260,4:16)=2;
mask(330,4:16)=true;P(330,4:16)=100;
[g,d]=spectral_line_separate_groups(P,mask,ta,nfft,Fs,4);
assert(d.accepted>=1 && numel(g)==2,'Expected line-plus-broadband decomposition');
joined=vertcat(g.pixelIdx);
assert(numel(joined)==nnz(mask)&&numel(unique(joined))==nnz(mask),'Pixel conservation failed');
% No high-contrast ridge: don't split, even when spectrum is broad.
P(mask)=2;
[g,d]=spectral_line_separate_groups(P,mask,ta,nfft,Fs,4);
assert(numel(g)==1 && d.accepted==0,'A broadband mask without line evidence must stay intact');
fprintf('Spectral-line separation structural tests passed.\n');
end
