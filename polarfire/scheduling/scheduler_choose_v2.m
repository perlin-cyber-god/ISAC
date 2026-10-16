function [ch,isPred,st]=scheduler_choose_v2(st,tNow,retuneTime,rxDwell)
    nCh=st.nCh;
    nextSenseTime=tNow+retuneTime+rxDwell/2;

    switch st.kind
        case 'roundrobin'
            st.rrIndex=mod(st.rrIndex,nCh)+1;
            ch=st.rrIndex;
            isPred=false;

        case 'random'
            ch=randi(nCh);
            isPred=false;

        case 'reactive'
            age=tNow-st.lastDetectedTime;
            age(~isfinite(age))=0;
            recency=exp(-max(age,0)/3e-3);

            senseAge=tNow-st.lastSensedTime;
            senseAge(~isfinite(senseAge))=20e-3;
            exploration=min(max(senseAge,0),20e-3)/20e-3;

            score=recency+0.35*exploration;
            if st.cooldownCh>0 && tNow<st.cooldownUntil
                score(st.cooldownCh)=-inf;
            end

            if rand<0.10
                ch=randi(nCh);
            else
                [~,ch]=max(score);
            end
            isPred=false;

        case 'predictive'
            % ------------------------------------------------------------
            % TIME-AWARE PREDICTION -- now a proper PREDICT step of a
            % Bayes filter (FIX#3/4), not a one-off propagation anchored
            % to the last detection.
            % ------------------------------------------------------------
            dt=max(0,nextSenseTime-st.beliefTime);
            predBelief=propagate_belief_v2(st.belief,st.transitionProb,dt,st.dwellEstimate);
            st.belief=predBelief;
            st.beliefTime=nextSenseTime;

            % Mild exploration prevents permanent lock-in to one learned
            % transition, especially while the model is still immature.
            explorationWeight=0.08;
            uniformBelief=ones(1,nCh)/nCh;
            decisionBelief=(1-explorationWeight)*predBelief + ...
                           explorationWeight*uniformBelief;

            % If the predicted channel is still inside a short cooldown,
            % choose the next-best channel rather than immediately
            % hammering the same channel. This check is now actually
            % reachable (FIX#2 -- cooldown is set for every scheduler
            % kind in scheduler_update_v2, not only 'reactive').
            [~,order]=sort(decisionBelief,'descend');
            ch=order(1);
            if st.cooldownCh>0 && tNow<st.cooldownUntil && ch==st.cooldownCh
                nextIdx=find(order~=st.cooldownCh,1,'first');
                if ~isempty(nextIdx), ch=order(nextIdx); end
            end

            isPred=true;
            st.predictionCount=st.predictionCount+1;
            st.lastPrediction=ch;
            st.lastPredictionTime=nextSenseTime;
    end
end
