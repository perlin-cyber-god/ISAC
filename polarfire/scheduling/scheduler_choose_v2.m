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
            %
            % ROW-COVERAGE-AWARE EXPLORATION (2026-10-18):
            % The event-purity diagnostic showed only ~2.6-4.0 of 16
            % channel "rows" (as a transition FROM-state) ever collect
            % rows>=3 real observations, regardless of estimator choice
            % (EM ~= simple admitted-count gate on both the learned and
            % the near-pure oracle stream). A flat uniform exploration
            % blend spends sensing actions on already-well-covered
            % channels just as often as starved ones, so it does nothing
            % to fix that. 'uncertainty' mode instead biases exploration
            % toward channels with the LEAST real transition evidence.
            if isfield(st,'explorationMode') && strcmp(st.explorationMode,'uncertainty')
                % Real (non-pseudocount) observation mass per FROM-row.
                % Every cell starts at transPseudo, so subtracting
                % transPseudo*nCh from each row sum leaves just the
                % genuine admitted transition counts for that row.
                rowReal=max(0, sum(st.transitionCounts,2).' - st.transPseudo*nCh);
                % Inverse-coverage weighting: starved rows (rowReal~0) get
                % the most exploration mass; well-covered rows decay
                % toward ~0 so exploration stops wasting actions there.
                explBelief=1./(1+rowReal);
                explBelief=explBelief/sum(explBelief);
            else
                explBelief=ones(1,nCh)/nCh;
            end
            explorationWeight=st.explorationWeight;
            decisionBelief=(1-explorationWeight)*predBelief + ...
                           explorationWeight*explBelief;

            % If the predicted channel is still inside a short cooldown,
            % choose the next-best channel rather than immediately
            % hammering the same channel. This check is now actually
            % reachable (FIX#2 -- cooldown is set for every scheduler
            % kind in scheduler_update_v2, not only 'reactive').
            [~,order]=sort(decisionBelief,'descend');
            ch=order(1);
            % Actual epsilon-greedy exploration: unlike blending with a
            % uniform vector, this changes the action with probability eps.
            % Only enabled explicitly; historical 'fixed' mode is unchanged.
            if isfield(st,'explorationMode') && strcmp(st.explorationMode,'epsilon')
                if rand < st.explorationWeight
                    ch=randi(nCh);
                end
            end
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
