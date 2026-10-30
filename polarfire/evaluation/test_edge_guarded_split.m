function test_edge_guarded_split()
% Structural controls, not evidence of performance.
Fs=1e6;nfft=512;ncol=30;t=((0:ncol-1)*128+nfft/2)/Fs;
mask=false(nfft,ncol);
[g,d]=edge_guarded_split_groups(mask,t,nfft,Fs,6);
assert(isempty(g)&&d.accepted==0);
% Internal narrow structure should remain one event.
mask(180:190,8:20)=true;mask(270:280,8:20)=true;
mask(220:221,8:20)=true;
[g,d]=edge_guarded_split_groups(mask,t,nfft,Fs,6);
assert(numel(g)==1&&d.accepted==0,'Internal WiFi carrier should not split');
% External narrowband tone beside broadband emitter should split.
mask(430:431,8:20)=true;
[g,d]=edge_guarded_split_groups(mask,t,nfft,Fs,6);
assert(numel(g)==2&&d.accepted==1,'Expected external-tone split');
assert(isequal(sort(find(mask)),sort(vertcat(g.pixelIdx))), 'Pixels were lost or duplicated');
% Two adjacent bursts separated in time should remain separate.
mask=false(nfft,ncol);
mask(180:190,4:11)=true;mask(270:280,4:11)=true;
mask(180:190,18:26)=true;mask(270:280,18:26)=true;
[g,d]=edge_guarded_split_groups(mask,t,nfft,Fs,6);
assert(numel(g)==2&&d.accepted==0,'Distinct bursts incorrectly altered');
fprintf('Edge-guarded split structural controls passed.\n');
end
