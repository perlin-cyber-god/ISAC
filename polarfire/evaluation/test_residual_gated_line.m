function test_residual_gated_line()
Fs=2e6;nfft=512;ncol=20;ta=((1:ncol)*128+nfft/2)/Fs;
P=ones(nfft,ncol);mask=false(nfft,ncol);
[g,d]=residual_gated_line_groups(P,mask,ta,nfft,Fs,4);
assert(isempty(g) && d.accepted==0,'Empty mask must produce no events');
% External persistent tone above broad residual.
mask(215:260,4:16)=true;P(215:260,4:16)=2;
mask(330,4:16)=true;P(330,4:16)=100;
[g,d]=residual_gated_line_groups(P,mask,ta,nfft,Fs,4);
assert(numel(g)==2 && d.accepted==1,'External line should split');
px=vertcat(g.pixelIdx);
assert(numel(px)==nnz(mask) && numel(unique(px))==nnz(mask),'Pixel conservation');
% A strong spectral line inside the broadband envelope MUST NOT split.
P=ones(nfft,ncol);mask=false(nfft,ncol);
mask(215:260,4:16)=true;P(215:260,4:16)=2;
P(237,4:16)=100;
[g,d]=residual_gated_line_groups(P,mask,ta,nfft,Fs,4);
assert(numel(g)==1 && d.accepted==0,'Internal line must not split');
assert(numel(g(1).pixelIdx)==nnz(mask),'Retained-group pixels missing');
fprintf('Residual-gated spectral-line structural tests passed.\n');
end
