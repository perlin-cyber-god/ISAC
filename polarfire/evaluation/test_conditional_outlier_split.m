function test_conditional_outlier_split()
% Basic assertions of conservative behavior; not a performance test.
Fs=1e6;nfft=512;ncol=30;t=((0:ncol-1)*128+nfft/2)/Fs;
empty=false(nfft,ncol);
[g,d]=conditional_outlier_split_groups(empty,t,nfft,Fs,6);
assert(isempty(g) && d.accepted==0);
% Isolated broadband event: should never split into multiple emitter labels
mask=false(nfft,ncol);
mask(190:192,8:18)=true;mask(220:222,8:18)=true;
[g,~]=conditional_outlier_split_groups(mask,t,nfft,Fs,6);
assert(numel(g)==1,'False split on nearby spectral components');
% Negative control: two narrow residual components do NOT meet the
% >=90 kHz residual-spread requirement; rejecting this split is correct.
mask=false(nfft,ncol);
mask(200:202,8:20)=true;mask(235:237,8:20)=true;
mask(430:431,8:20)=true;
[g,d]=conditional_outlier_split_groups(mask,t,nfft,Fs,6);
assert(numel(g)==1 && d.accepted==0, ...
    'Insufficiently broadband residual must not trigger a split');
% Positive control: broad residual (two components each >14 kHz wide)
% and one clearly isolated, persistent narrowband component.
mask=false(nfft,ncol);
mask(180:190,8:20)=true;mask(270:280,8:20)=true;
mask(430:431,8:20)=true;
[g,d]=conditional_outlier_split_groups(mask,t,nfft,Fs,6);
assert(numel(g)==2 && d.accepted==1, ...
    'Expected separated outlier split for broad residual + narrow tone');
original=find(mask); recovered=vertcat(g.pixelIdx);
assert(isequal(sort(original),sort(recovered)), ...
    'Splitting must preserve all detected mask pixels in this fixture');
fprintf('Conditional outlier grouping structural tests passed.\n');
end
