function st = scheduler_update_v2(st, ch, tSense, trueDetection)

    % Record the last sensing time for this channel.
    st.lastSensedTime(ch) = tSense;

    % ------------------------------------------------------------------
    % FIX #3/#4: BAYESIAN BELIEF UPDATE
    %
    % Update the predictive scheduler's belief after EVERY observation,
    % including detections and misses.
    %
    % trueDetection is the observable detection flag supplied by the
    % simulator. It must NOT use hidden ground-truth information to
    % distinguish true hits from false alarms.
    % ------------------------------------------------------------------

    if strcmp(st.kind, 'predictive')

        nCh = st.nCh;

        % Normally scheduler_choose_v2 has already propagated belief
        % to tSense. Handle unusual call order defensively.
        if abs(st.beliefTime - tSense) > 1e-12

            dtBelief = max(0, tSense - st.beliefTime);

            st.belief = propagate_belief_v2( ...
                st.belief, ...
                st.transitionProb, ...
                dtBelief, ...
                st.dwellEstimate);

            st.beliefTime = tSense;
        end

        % Observation likelihood for each channel.
        L = st.pFA * ones(1, nCh);

        if trueDetection

            % A detection was observed on channel ch.
            L(ch) = st.pDet;

        else

            % No detection was observed.
            L = 1 - L;
            L(ch) = 1 - st.pDet;

        end

        % Bayesian correction step.
        post = st.belief .* L;
        s = sum(post);

        if s > 0
            st.belief = post / s;
        end

    end

    % ------------------------------------------------------------------
    % STREAM-EM TRANSITION LEARNING (learnMode 'em')
    %
    % Uses every action (hits AND misses), not just detection pairs.
    % Only the observable flag trueDetection is stored -- no ground truth.
    % ------------------------------------------------------------------
    if strcmp(st.kind, 'predictive') && st.learnTransitions && strcmp(st.learnMode, 'em')
        n = st.histN + 1;
        st.histN = n;
        st.histCh(n) = ch;
        st.histDet(n) = logical(trueDetection);
        st.histT(n) = tSense;
        if mod(n, st.emEvery) == 0
            [Tnew, ec] = em_stream_transition_v2( ...
                st.histCh(1:n), st.histDet(1:n), st.histT(1:n), ...
                st.transitionProb, st.priorCounts, st.dwellEstimate, ...
                st.pDet, st.pFA, st.emIters);
            st.transitionProb = Tnew;
            st.transitionCounts = st.priorCounts + ec;
        end
    end

    % ------------------------------------------------------------------
    % NO DETECTION
    %
    % A miss still updates the Bayesian belief above, but does not
    % provide a detected-channel timestamp for transition learning.
    % ------------------------------------------------------------------

    if ~trueDetection
        return;
    end

    % Record detection time.
    st.lastDetectedTime(ch) = tSense;

    % ------------------------------------------------------------------
    % COOLDOWN UPDATE
    % ------------------------------------------------------------------

    st.cooldownCh = ch;
    st.cooldownUntil = tSense + st.cooldownDuration;

    % ------------------------------------------------------------------
    % DWELL ESTIMATION AND TRANSITION LEARNING
    %
    % Compare this detected channel against the previous detected
    % channel. Same-channel detections are not channel transitions.
    % ------------------------------------------------------------------

    if ~isnan(st.lastDetCh)

        dt = tSense - st.lastDetTime;

        if dt > 0

            if ch == st.lastDetCh

                % ------------------------------------------------------
                % SAME-CHANNEL RE-DETECTION
                %
                % Store the observation interval for diagnostics.
                % Do not treat this interval as a confirmed hop duration.
                % ------------------------------------------------------

                st.sameChannelIntervals(end + 1) = dt;

                if numel(st.sameChannelIntervals) > 30
                    st.sameChannelIntervals = ...
                        st.sameChannelIntervals(end-29:end);
                end

            else

                % ------------------------------------------------------
                % DIFFERENT-CHANNEL DETECTION
                %
                % Estimate how many dwell intervals may have elapsed.
                % This is an estimate, not ground-truth hop information.
                % ------------------------------------------------------

                oldDwellEstimate = st.dwellEstimate;

                q = max(1, round(dt / oldDwellEstimate));

                candidate = dt / q;

                residual = abs(dt - q * oldDwellEstimate);

                dwellConsistent = ...
                    candidate >= st.dwellMin && ...
                    candidate <= st.dwellMax && ...
                    residual < 0.35 * oldDwellEstimate;

                % ------------------------------------------------------
                % DIAGNOSTIC TRACE
                %
                % Prints evidence used by the dwell estimator.
                % ------------------------------------------------------

                if st.traceDwell
                fprintf( ...
                    ['DWELL TRACE | oldCh=%2d newCh=%2d | ' ...
                     'dt=%.3f ms | estimate=%.3f ms | ' ...
                     'q=%d | candidate=%.3f ms | ' ...
                     'residual=%.3f ms | consistent=%d\n'], ...
                    st.lastDetCh, ...
                    ch, ...
                    1e3 * dt, ...
                    1e3 * oldDwellEstimate, ...
                    q, ...
                    1e3 * candidate, ...
                    1e3 * residual, ...
                    dwellConsistent);
                end

                % ------------------------------------------------------
                % DWELL ESTIMATE UPDATE
                %
                % Only retain intervals passing the current consistency
                % test. The median reduces sensitivity to outliers.
                % ------------------------------------------------------

                if st.adaptDwell && dwellConsistent
                 
                    st.dwellEvidence(end + 1) = candidate;
                
                    if numel(st.dwellEvidence) > 30
                        st.dwellEvidence = ...
                            st.dwellEvidence(end-29:end);
                    end
                
                    med = median(st.dwellEvidence);
                
                    st.dwellEstimate = ...
                        0.85 * oldDwellEstimate + 0.15 * med;
                
                    st.dwellEstimate = min( ...
                        max(st.dwellEstimate, st.dwellMin), ...
                        st.dwellMax);
                
                end

                % ------------------------------------------------------
                % TRANSITION LEARNING
                %
                % Only learn a transition if the interval is consistent
                % with exactly one estimated dwell interval.
                %
                % Do not infer a direct transition when multiple hops
                % may have occurred between observed detections.
                % ------------------------------------------------------

                if st.learnTransitions && strcmp(st.learnMode, 'gate') && q == 1 && dwellConsistent

                    st.transitionCounts( ...
                        st.lastDetCh, ch) = ...
                        st.transitionCounts( ...
                        st.lastDetCh, ch) + 1;

                    st.transitionProb = ...
                        normalize_rows_v2(st.transitionCounts);

                end

            end

        end

    end

    % ------------------------------------------------------------------
    % UPDATE LAST DETECTED STATE
    %
    % Do this after processing the interval so that dt uses the previous
    % detection's timestamp.
    % ------------------------------------------------------------------

    st.lastDetCh = ch;
    st.lastDetTime = tSense;

end