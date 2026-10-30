function obs = pf_e2e_observe(x,Fs,model,opts)
% Pure observable sensing pipeline. No scene labels or channel truth input.
% Returns detection and classification from observed complex IQ alone.
x=x(:); L=opts.fftLen; hop=L/4; win=hann(L); U=sum(win.^2);
nCol=floor((numel(x)-L)/hop)+1;
P=zeros(L,nCol);
for c=1:nCol
    ii=(c-1)*hop+(1:L);
    P(:,c)=abs(fftshift(fft(x(ii).*win))).^2/(Fs*U);
end
tAxis=((0:nCol-1)*hop+L/2)/Fs;
[~,mask]=cfar_pair_spectrogram(P,opts.guard,opts.refSide,opts.pfa);
[spans,nComponents]=temporal_merge_cfar_regions(mask,tAxis,L,Fs,opts.minCells,0);
obs=struct('detected',~isempty(spans),'nEvents',size(spans,1), ...
    'spans',spans,'classes',{{}},'nRawComponents',nComponents,...
    'cfarPixels',nnz(mask),'features',zeros(0,5));
for b=1:size(spans,1)
    i0=max(1,floor(spans(b,1)*Fs)+1); i1=min(numel(x),ceil(spans(b,2)*Fs));
    if i1<i0, continue; end
    ft=extract_features_from_burst(x(i0:i1),Fs,256,hann(256),sum(hann(256).^2));
    pred=predict(model,ft);
    obs.features(end+1,:)=ft;
    obs.classes{end+1,1}=char(string(pred));
end
end
