function m=compute_metrics_v2(log,hopSeq,hopDwell,nCh,retuneTime,rxDwell)
    % NOTE: signature now takes retuneTime,rxDwell explicitly (the old
    % version's trailing 'trueDwell' argument was never actually used in
    % the function body -- replaced here with the two parameters FIX#7's
    % new time-based metrics genuinely need).

    nHops=numel(hopSeq);
    nActions=numel(log);

    tAll=[log.t].';
    chAll=[log.ch].';
    trueChAll=[log.trueCh].';

    detectedAll=[log.detected].';
    falseAlarmAll=[log.isFalseAlarm].';
    predAll=[log.isPred].';

    trueDet = detectedAll & ~falseAlarmAll & (chAll==trueChAll);
    falseDet = falseAlarmAll;

    % ---------------------------------------------------------------
    % Hop coverage
    % ---------------------------------------------------------------
    hopCovered=false(nHops,1);
    for i=1:nActions
        if trueDet(i)
            idx=floor(tAll(i)/hopDwell)+1;
            idx=min(max(idx,1),nHops);
            hopCovered(idx)=true;
        end
    end
    m.continuity=mean(hopCovered);
    m.missedHops=sum(~hopCovered);

    % ---------------------------------------------------------------
    % Detection / sensing metrics
    % ---------------------------------------------------------------
    m.falseDetections=sum(falseDet);
    m.sensingEfficiency=sum(trueDet)/max(nActions,1);
    m.nActions=nActions;

    % FIX#7: false-alarm RATE (the old code only reported a raw count).
    m.falseAlarmRatePerAction = m.falseDetections/max(nActions,1);

    % ---------------------------------------------------------------
    % Retunes
    % ---------------------------------------------------------------
    if nActions>1
        m.nRetunes=sum(diff(chAll)~=0);
    else
        m.nRetunes=0;
    end

    % FIX#7: time-based retuning overhead and useful-sensing-fraction,
    % distinct from the action-count-based sensingEfficiency above (the
    % project spec explicitly wants both as separate metrics with
    % explicit denominators).
    totalElapsed = nActions*(retuneTime+rxDwell);
    m.retuningOverhead = (nActions*retuneTime)/max(totalElapsed,eps);
    m.usefulSensingFraction = (sum(trueDet)*rxDwell)/max(totalElapsed,eps);

    % ---------------------------------------------------------------
    % Channel coverage
    % ---------------------------------------------------------------
    if nActions>0
        m.channelCoverage=numel(unique(chAll))/nCh;
    else
        m.channelCoverage=0;
    end

    % ===============================================================
    % TRUE REACQUISITION TIME
    % ===============================================================
    reacq=NaN(nHops,1);
    for h=1:nHops
        hopStart=(h-1)*hopDwell;
        hopEnd=h*hopDwell;
        idx=find(trueDet & tAll>=hopStart & tAll<hopEnd, 1, 'first');
        if ~isempty(idx)
            reacq(h)=tAll(idx)-hopStart;
        end
    end
    if any(~isnan(reacq))
        m.avgReacqTime=mean(reacq,'omitnan');
    else
        m.avgReacqTime=NaN;
    end
    m.reacqPerHop=reacq;

    % ===============================================================
    % CHANNEL REVISIT INTERVAL -- mean AND max (FIX#7 adds max)
    % ===============================================================
    revisit=[];
    for ch=1:nCh
        channelMask=(chAll==ch);
        channelTimes=tAll(channelMask);
        if numel(channelTimes)>1
            revisit=[revisit; diff(channelTimes)]; %#ok<AGROW>
        end
    end
    if isempty(revisit)
        m.revisitInterval=NaN;
        m.maxRevisitInterval=NaN;
    else
        m.revisitInterval=mean(revisit);
        m.maxRevisitInterval=max(revisit);
    end

    % ===============================================================
    % FIX#6: prediction metrics split into two distinct questions --
    % (a) did the scheduler SELECT the channel the emitter was truly on
    %     at sensing time ("predictionAccuracy", selection-only), vs
    % (b) given that correct selection, did sensing actually SUCCEED
    %     there ("predictionToDetectionRate", which also depends on Pd
    %     and is NOT automatically 100% even for a perfect prediction).
    % The old code only computed (a) and called it "predictionAccuracy"
    % without ever separating out (b), which the project spec flagged
    % explicitly as a metric-definition problem.
    % ===============================================================
    if any(predAll)
        predCh=chAll(predAll);
        predTrue=trueChAll(predAll);
        predDetected=trueDet(predAll);

        correctSelection = (predCh==predTrue);
        m.predictionAccuracy = mean(correctSelection);
        m.predictionFraction = mean(predAll);

        if any(correctSelection)
            m.predictionToDetectionRate = mean(predDetected(correctSelection));
        else
            m.predictionToDetectionRate = NaN;
        end
    else
        m.predictionAccuracy=NaN;
        m.predictionFraction=0;
        m.predictionToDetectionRate=NaN;
    end

    if nActions > 0
        m.finalDwellEstimate = log(end).finalDwellEstimate;
    else
        m.finalDwellEstimate = NaN;
    end
end