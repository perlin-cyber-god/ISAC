function st=scheduler_update_v2(st,ch,tSense,trueDetection)
    st.lastSensedTime(ch)=tSense;

    % ------------------------------------------------------------------
    % FIX#3/4: UPDATE step of the Bayes filter. Runs for the predictive
    % scheduler on EVERY action -- detection or not -- using an explicit
    % Pd/Pfa observation-likelihood model. This replaces the old logic,
    % which did nothing at all on a miss and hard-collapsed belief to a
    % one-hot vector on a hit (vulnerable to false alarms teleporting
    % full confidence onto the wrong channel).
    % ------------------------------------------------------------------
    if strcmp(st.kind,'predictive')
        nCh=st.nCh;
        % Belief should already be predicted to tSense by
        % scheduler_choose_v2 (beliefTime==nextSenseTime==tSense in the
        % normal call sequence). Guard in case of an unusual call order.
        if st.beliefTime~=tSense
            dt=max(0,tSense-st.beliefTime);
            st.belief=propagate_belief_v2(st.belief,st.transitionProb,dt,st.dwellEstimate);
            st.beliefTime=tSense;
        end

        L=st.pFA*ones(1,nCh);
        if trueDetection
            L(ch)=st.pDet;
        else
            L=1-L;             % 1-Pfa everywhere...
            L(ch)=1-st.pDet;   % ...except 1-Pd on the inspected channel
        end
        post=st.belief.*L;
        s=sum(post);
        if s>0
            st.belief=post/s;
        end
        % If s==0 (degenerate, shouldn't occur with Pd,Pfa strictly
        % inside (0,1)), leave belief as-is rather than divide by zero.
    end

    if ~trueDetection
        return;  % no further transition/dwell learning from a non-detection
    end

    st.lastDetectedTime(ch)=tSense;

    % FIX#2: cooldown now set uniformly for every scheduler kind that
    % reads it (reactive and predictive both check cooldownCh in
    % scheduler_choose_v2; roundrobin/random never read it, so setting
    % it here for them is harmless).
    st.cooldownCh=ch;
    st.cooldownUntil=tSense+st.cooldownDuration;

    if ~isnan(st.lastDetCh)
        dt=tSense-st.lastDetTime;
        if dt>0
            q=max(1,round(dt/st.dwellEstimate));
            candidate=dt/q;
            residual=abs(dt-q*st.dwellEstimate);
            dwellConsistent = candidate>=st.dwellMin && candidate<=st.dwellMax && residual<0.35*st.dwellEstimate;

            if dwellConsistent
                st.dwellEvidence(end+1)=candidate;
                if numel(st.dwellEvidence)>30
                    st.dwellEvidence=st.dwellEvidence(end-29:end);
                end
                med=median(st.dwellEvidence);
                st.dwellEstimate=0.85*st.dwellEstimate+0.15*med;
                st.dwellEstimate=min(max(st.dwellEstimate,st.dwellMin),st.dwellMax);
            end

            % --------------------------------------------------------
            % FIX#1: only attribute this pair of detections to a
            % single-hop transition when there is reasonable confidence
            % that EXACTLY ONE hop occurred between them (q==1 AND the
            % dwell-consistency check passed). The old code updated
            % transitionCounts(lastDetCh,ch) unconditionally on every
            % pair of consecutive detections, regardless of q -- so a
            % pair separated by several missed hops (q>1, common given
            % realistic Pd and sensing budget) was silently logged as a
            % direct single-hop transition, contaminating the learned
            % Markov model. If q>1, we skip learning rather than guess.
            % --------------------------------------------------------
            if q==1 && dwellConsistent
                st.transitionCounts(st.lastDetCh,ch)=st.transitionCounts(st.lastDetCh,ch)+1;
                st.transitionProb=normalize_rows_v2(st.transitionCounts);
            end
        end
    end

    st.lastDetCh=ch;
    st.lastDetTime=tSense;
end
