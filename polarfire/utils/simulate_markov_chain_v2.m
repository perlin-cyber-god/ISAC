function seq=simulate_markov_chain_v2(Tmat,nHops,startCh)
    nCh=size(Tmat,1);
    seq=zeros(nHops,1);
    seq(1)=startCh;
    for k=2:nHops
        seq(k)=sample_discrete_v2(1:nCh,Tmat(seq(k-1),:));
    end
end
