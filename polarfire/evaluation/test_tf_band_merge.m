function test_tf_band_merge()
% Lightweight deterministic structural checks of nonoracle TF grouping.
Fs=1e6;nfft=128;times=(0:13)*32/Fs+nfft/(2*Fs);
m=false(nfft,numel(times));
m(20:22,4:7)=true;       % WiFi-like patch A
m(90:92,4:7)=true;       % simultaneous tone, far in frequency
[timeOnly,raw]=tf_band_merge_cfar_regions(m,times,nfft,Fs,6,0,Inf);
assert(raw==2 && numel(timeOnly)==1, 'Time-only merging reference failed.');
[separate,~]=tf_band_merge_cfar_regions(m,times,nfft,Fs,6,0,25e3);
assert(numel(separate)==2, 'Separated simultaneous frequency objects merged.');
m(25:27,4:7)=true;       % frequency-near fragment of WiFi
[near,original]=tf_band_merge_cfar_regions(m,times,nfft,Fs,6,0,25e3);
assert(original==3 && numel(near)==2, 'Near-frequency grouping failed.');
assert(any([near.nOriginalComponents]==2), 'Expected two-piece WiFi group.');
[single,three]=tf_band_merge_cfar_regions(m,times,nfft,Fs,6,-1,Inf);
assert(three==3 && numel(single)==3, 'Raw component count changed.');
m(20:22,11:13)=true;     % later packet at same frequency
[later,~]=tf_band_merge_cfar_regions(m,times,nfft,Fs,6,0,25e3);
assert(numel(later)==3, 'Non-overlapping event in time incorrectly merged.');
assert(sum([later.nPixels])==nnz(m),'Grouping must not drop or invent cells.');
fprintf('TF band-merge self-test passed (same-time separation, nearby bridging, distinct packets).\n');
end
