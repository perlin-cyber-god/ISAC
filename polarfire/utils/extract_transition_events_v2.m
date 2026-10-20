function [ev, det] = extract_transition_events_v2(log, hopSeq, hopDwell, dwellAssumed)
    % Offline replica of the live transition-learning gate in
    % scheduler_update_v2 (different-channel consecutive detections,
    % q==1, candidate in [dwellMin,dwellMax], residual<0.35*dwell), PLUS
    % ground-truth labelling of each admitted event (for diagnosis only):
    %   cat 1 = pure: both detections true hits, exactly 1 hop apart
    %   cat 2 = multi-hop: both true hits, >=2 hops apart (not a 1-step sample)
    %   cat 3 = false-alarm involved
    % hopSeq/hopDwell are used ONLY here, never by the scheduler.
    dwellMin = 0.40e-3;  dwellMax = 2.00e-3;
    detMask = logical([log.detected]);
    tAll = [log.t];  chAll = [log.ch];  faAll = logical([log.isFalseAlarm]);
    idx = find(detMask);
    det = struct('t', tAll(idx), 'ch', chAll(idx), 'fa', faAll(idx));
    ev = struct('c1',[],'c2',[],'hops',[],'cat',[]);
    for n = 2:numel(idx)
        t1 = det.t(n-1);  t2 = det.t(n);
        c1 = det.ch(n-1); c2 = det.ch(n);
        dt = t2 - t1;
        if dt <= 0 || c1 == c2, continue; end
        q = max(1, round(dt/dwellAssumed));
        cand = dt/q;
        res = abs(dt - q*dwellAssumed);
        if ~(q == 1 && cand >= dwellMin && cand <= dwellMax && res < 0.35*dwellAssumed)
            continue;
        end
        hops = floor(t2/hopDwell) - floor(t1/hopDwell);
        if det.fa(n-1) || det.fa(n)
            cat = 3;
        elseif hops == 1
            cat = 1;
        else
            cat = 2;
        end
        ev.c1(end+1) = c1;  ev.c2(end+1) = c2;
        ev.hops(end+1) = hops;  ev.cat(end+1) = cat;
    end
end
