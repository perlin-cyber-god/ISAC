function test_temporal_merge()
%TEST_TEMPORAL_MERGE Small deterministic checks independent of MATLAB toolboxes.
mask=false(40,12);
mask(3:5,2:3)=true;  % six cells
mask(30:32,3:4)=true; % six cells, same time columns, different frequencies
mask(10:12,8:9)=true;
t=(1:12)*1e-3;
[sRaw,n] = temporal_merge_cfar_regions(mask,t,64,1e6,6,-1);
[sM0,~,sizes] = temporal_merge_cfar_regions(mask,t,64,1e6,6,0);
assert(n==3 && size(sRaw,1)==3,'Expected three separate components');
assert(size(sM0,1)==2 && isequal(sort(sizes),[1;2]),'Overlap-only temporal merge failed');
% Boundary test: one empty time column can be bridged with gap=2.
mask2=false(40,12);mask2(3:5,2:3)=true;mask2(3:5,5:6)=true;
[sGap1,~]=temporal_merge_cfar_regions(mask2,t,64,1e6,6,1);
[sGap2,~]=temporal_merge_cfar_regions(mask2,t,64,1e6,6,2);
assert(size(sGap1,1)==2 && size(sGap2,1)==1,'Gap interpretation wrong');
assert(all(isfinite(sM0(:))),'Found invalid spans');
fprintf('Temporal merge self-test passed (including simultaneous-frequency overlap and gap controls).\n');
end
