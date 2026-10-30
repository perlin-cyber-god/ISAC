function spans = broadband_frame_spans(score, threshold, tAxis, fftLen, Fs, minFrames)
%BROADBAND_FRAME_SPANS Convert consecutive above-threshold STFT frames to spans.
% Frame support is expanded to window edges (same convention as CFAR merger).
flag=(score(:).' > threshold);
d=diff([false,flag,false]); starts=find(d==1); ends=find(d==-1)-1;
valid=(ends-starts+1)>=minFrames;
starts=starts(valid);ends=ends(valid);
spans=[reshape(tAxis(starts),[],1)-fftLen/(2*Fs), reshape(tAxis(ends),[],1)+fftLen/(2*Fs)];
if isempty(starts), spans=zeros(0,2);end
end
