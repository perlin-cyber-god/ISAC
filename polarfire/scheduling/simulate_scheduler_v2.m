function log=simulate_scheduler_v2(hopSeq,hopDwell,schedKind,retuneTime,rxDwell,pDet,pFA,nCh)
    Ttotal=numel(hopSeq)*hopDwell;
    st=scheduler_init_v2(schedKind,nCh,pDet,pFA);
    cursor=0;
    k=0;

    log=struct('t',{},'ch',{},'detected',{},'isFalseAlarm',{}, ...
        'trueCh',{},'isPred',{},'predictedCh',{},'dwellEstimate',{}, ...
        'belief',{});

    while cursor<Ttotal
        [ch,isPred,st]=scheduler_choose_v2(st,cursor,retuneTime,rxDwell);
        tSense=cursor+retuneTime+rxDwell/2;
        trueCh=true_channel_at_v2(tSense,hopSeq,hopDwell);

        hit=(ch==trueCh) && (rand<pDet);
        fa=(~hit) && (rand<pFA);
        detected=hit || fa;

        k=k+1;
        log(k).t=tSense;
        log(k).ch=ch;
        log(k).detected=detected;
        log(k).isFalseAlarm=fa;
        log(k).trueCh=trueCh;
        log(k).isPred=isPred;
        log(k).predictedCh=ch;
        log(k).dwellEstimate=st.dwellEstimate;
        log(k).belief=st.belief;

        % The scheduler receives only its actual observation. trueCh is
        % retained in the simulation log strictly for offline evaluation.
        st=scheduler_update_v2(st,ch,tSense,detected && ~fa);

        cursor=cursor+retuneTime+rxDwell;
    end

    for ii=1:numel(log)
        log(ii).finalTransition=st.transitionProb;
        log(ii).finalDwellEstimate=st.dwellEstimate;
    end
end
