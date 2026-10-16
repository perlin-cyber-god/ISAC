function v=sample_discrete_v2(vals,p)
    p=max(p,0); p=p/sum(p);
    c=cumsum(p);
    r=rand;
    idx=find(r<=c,1,'first');
    if isempty(idx), idx=numel(vals); end
    v=vals(idx);
end
