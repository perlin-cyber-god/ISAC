function [detected,details] = pf_e2e_detect_only(x,Fs,opts)
% Exact detector branch of pf_e2e_observe, without classifier overhead.
% This function never receives the environment activity label.
x=x(:); L=opts.fftLen; hop=L/4; win=hann(L); U=sum(win.^2);
nCol=floor((numel(x)-L)/hop)+1;
assert(nCol>=1 && numel(x)<=1e6,'PolarFire:CalibrationBounds','Unsafe IQ length');
P=zeros(L,nCol);
for c=1:nCol
    ii=(c-1)*hop+(1:L);
    P(:,c)=abs(fftshift(fft(x(ii).*win))).^2/(Fs*U);
end
tAxis=((0:nCol-1)*hop+L/2)/Fs;
[~,mask]=cfar_pair_spectrogram(P,opts.guard,opts.refSide,opts.pfa);
[spans,nComponents]=temporal_merge_cfar_regions(mask,tAxis,L,Fs,opts.minCells,0);
detected=~isempty(spans);
details=struct('spans',spans,'cfarPixels',nnz(mask),'nComponents',nComponents);
end
