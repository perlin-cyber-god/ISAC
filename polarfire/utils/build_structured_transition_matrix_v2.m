function Tmat = build_structured_transition_matrix_v2(nCh)
    Tmat=zeros(nCh,nCh);
    for i=1:nCh
        others=setdiff(1:nCh,i);
        p=others(randperm(numel(others),2));
        primary=p(1); secondary=p(2);
        rest=setdiff(others,p);
        Tmat(i,primary)=0.60;
        Tmat(i,secondary)=0.30;
        Tmat(i,rest)=0.10/numel(rest);
    end
end
