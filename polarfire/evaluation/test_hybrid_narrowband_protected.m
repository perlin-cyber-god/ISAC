function test_hybrid_narrowband_protected()
% Structural invariants: empty mask; non-oracle grouping; no duplicate pixels.
Fs=1e6;nfft=512; ncol=32; tAxis=((0:ncol-1)*128+nfft/2)/Fs;
m=false(nfft,ncol);
[g,d]=hybrid_narrowband_protected_groups(m,tAxis,nfft,Fs,6);
assert(isempty(g) && d.nProtected==0);
% One persistent narrowband component and one disjoint broadband cloud.
m(380,7:23)=true;
m(180:187,10:12)=true;
m(195:202,10:12)=true;
[g,d]=hybrid_narrowband_protected_groups(m,tAxis,nfft,Fs,6);
assert(d.nProtected>=1,'Persistent narrowband component should be protected');
allPix=[];
for i=1:numel(g),allPix=[allPix;g(i).pixelIdx(:)];end %#ok<AGROW>
assert(numel(unique(allPix))==numel(allPix),'Groups duplicate CFAR cells');
fprintf('Hybrid narrowband protection structural tests passed.\n');
end
