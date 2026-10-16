function ch=true_channel_at_v2(t,hopSeq,hopDwell)
    idx=floor(t/hopDwell)+1;
    idx=min(max(idx,1),numel(hopSeq));
    ch=hopSeq(idx);
end
