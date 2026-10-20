function T = em_transition_estimate_v2(detT, detCh, nCh, dwell, pseudo, nIter, dtMax)
    % Hop-count-aware EM estimate of the transition matrix from a stream of
    % (time, channel) detections, given the dwell.
    % Model: two consecutive detections dt apart are k hops apart, with
    % k = floor(dt/dwell) w.p. 1-f and k+1 w.p. f (f = frac(dt/dwell), random
    % hop-boundary phase). Likelihood of the second channel given the first is
    % then the mixture over k of T^k(c1,c2). EM distributes each pair's
    % evidence over the unobserved intermediate hops (forward-backward within
    % the pair). Uses ALL consecutive detection pairs with dt<=dtMax, including
    % same-channel ones (which carry self-transition information the live gate
    % throws away). OFFLINE diagnostic estimator, not wired into the scheduler.
    if nargin < 5 || isempty(pseudo), pseudo = 0.1; end
    if nargin < 6 || isempty(nIter),  nIter = 30;  end
    if nargin < 7 || isempty(dtMax),  dtMax = 4*dwell; end

    c1 = detCh(1:end-1);  c2 = detCh(2:end);  dt = diff(detT);
    keep = dt > 0 & dt <= dtMax;
    c1 = c1(keep);  c2 = c2(keep);  dt = dt(keep);
    kMax = ceil(dtMax/dwell) + 1;
    m = floor(dt/dwell);  f = dt/dwell - m;
    nP = numel(dt);

    T = ones(nCh)/nCh;
    for it = 1:nIter
        Tp = cell(kMax+2,1);              % Tp{k+1} = T^k
        Tp{1} = eye(nCh);
        for k = 1:(kMax+1), Tp{k+1} = Tp{k}*T; end
        C = pseudo*ones(nCh);
        for p = 1:nP
            ks = [m(p), m(p)+1];
            ws = [1-f(p), f(p)];
            L = [ws(1)*Tp{ks(1)+1}(c1(p),c2(p)), ws(2)*Tp{ks(2)+1}(c1(p),c2(p))];
            Z = sum(L);
            if Z <= 0, continue; end
            for a = 1:2
                k = ks(a);  r = L(a)/Z;
                if k == 0 || r <= 0, continue; end
                den = max(Tp{k+1}(c1(p),c2(p)), realmin);
                acc = zeros(nCh);
                for s = 0:(k-1)
                    al = Tp{s+1}(c1(p),:).';        % P(state after s hops)
                    be = Tp{k-s}(:,c2(p));          % P(reach c2 in k-s-1 hops)
                    acc = acc + al*be.';
                end
                C = C + (r/den)*(acc .* T);
            end
        end
        T = C ./ sum(C,2);
    end
end
