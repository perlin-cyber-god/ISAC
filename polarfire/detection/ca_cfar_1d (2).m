function [det,thr] = ca_cfar_1d(power, Nguard, Nref, alpha)
    Ncells = numel(power); det=false(Ncells,1); thr=nan(Ncells,1);
    win_ = Nguard+Nref;
    for i=1:Ncells
        loLead=max(i-win_,1); hiLead=i-Nguard-1;
        loLag=i+Nguard+1; hiLag=min(i+win_,Ncells);
        leadIdx=[]; lagIdx=[];
        if hiLead>=loLead, leadIdx=loLead:hiLead; end
        if hiLag>=loLag, lagIdx=loLag:hiLag; end
        if numel(leadIdx)<Nref || numel(lagIdx)<Nref, continue; end
        noiseEst = mean([power(leadIdx); power(lagIdx)]);
        thr(i)=alpha*noiseEst; det(i)=power(i)>thr(i);
    end
end
