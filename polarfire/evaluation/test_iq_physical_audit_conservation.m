function test_iq_physical_audit_conservation()
% Regression: a CFAR-positive singleton must be filtered by minCells=6,
% but the IQ grouping must preserve every retained pixel exactly once.
root=fileparts(fileparts(mfilename('fullpath')));addpath(genpath(root));
Fs=1e6;nfft=64;ncol=16;T=((0:ncol-1)*16+nfft/2)/Fs;
mask=false(nfft,ncol);mask(20:23,4:6)=true;mask(58,15)=true;
P=ones(nfft,ncol);x=zeros(1024,1);
[base,~]=tf_band_merge_cfar_regions(mask,T,nfft,Fs,6,0,Inf);
[group,~]=iq_tone_localized_groups(x,P,mask,T,nfft,Fs,6);
raw=find(mask);expected=vertcat(base.pixelIdx);actual=vertcat(group.pixelIdx);
assert(numel(raw)==13 && numel(expected)==12,'Test fixture invalid');
assert(isequal(sort(expected(:)),sort(actual(:))),'Lost a retained pixel');
assert(numel(unique(actual))==numel(actual),'Duplicated a pixel');
assert(~ismember(sub2ind(size(mask),58,15),actual),'Rejected singleton was retained');
fprintf('Physical-audit retained-pixel conservation regression passed.\n');
end
