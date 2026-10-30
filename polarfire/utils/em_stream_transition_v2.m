function [T, expCounts] = em_stream_transition_v2(obsCh, obsDet, obsT, T0, priorCounts, dwellEst, pDet, pFA, nIter)
% EM (Baum-Welch) estimate of the channel transition matrix from the FULL
% observation stream: every sensing action, detections AND misses.
%
% Why: the old gate (scheduler_update_v2, learnMode 'gate') admits a transition
% only from two consecutive detections on different channels about one dwell
% apart. That throws away roughly 90% of the data (48 admitted events vs 441 on
% the oracle stream in 800 hops). Here every action contributes through the
% same observation model and the same time-based kernel the belief filter uses:
%
%   P_k = (1-a_k)*I + a_k*T,   a_k = clip(dt_k/dwellEst, 0, 1)
%   L_k(s) = pDet if (s==ch_k & detected), pFA if (s~=ch_k & detected),
%            1-pDet if (s==ch_k & missed),  1-pFA if (s~=ch_k & missed)
%
% Only the "jump" component a_k*T of the kernel is attributed to T, so the
% expected count for cell (i,j) at step k is
%   a_k * alphaPrev_k(i) * T(i,j) * L_k(j) * beta_k(j) / c_k
% which needs no division by P_k. M-step: T = rownormalise(priorCounts + counts).
% priorCounts carries the shrinkage (row mass) exactly as in the gate learner.
%
% Causality: the scheduler calls this with history up to NOW only; the smoother
% uses later observations inside that history, never the future.
%
% Inputs  obsCh, obsDet, obsT : action channel, detected flag, sense time (s)
%         T0          : warm-start matrix (current transitionProb)
%         priorCounts : [nCh x nCh] prior pseudo-counts
%         dwellEst    : receiver's dwell assumption (s), same as the filter's
%         nIter       : EM iterations per call (2 is enough when warm-started)
% Outputs T (nCh x nCh row-stochastic), expCounts (jump counts, last iteration)

    obsCh  = obsCh(:);
    obsDet = logical(obsDet(:));
    obsT   = obsT(:);
    N   = numel(obsCh);
    nCh = size(T0, 1);

    T = T0;
    expCounts = zeros(nCh);
    if N < 2
        return;
    end

    % Observation likelihood matrix, N x nCh.
    L = zeros(N, nCh);
    L(obsDet, :)  = pFA;
    L(~obsDet, :) = 1 - pFA;
    lin = sub2ind([N nCh], (1:N).', obsCh);
    L(lin(obsDet))  = pDet;
    L(lin(~obsDet)) = 1 - pDet;

    dt = diff([0; obsT]);
    a  = min(max(dt ./ dwellEst, 0), 1);

    for it = 1:nIter
        % ---- scaled forward pass (belief starts uniform at t = 0) ----
        prevA = zeros(N, nCh);
        c     = zeros(N, 1);
        prev  = ones(1, nCh) / nCh;
        for k = 1:N
            prevA(k, :) = prev;
            pred = (1 - a(k)) * prev + a(k) * (prev * T);
            x = pred .* L(k, :);
            c(k) = max(sum(x), realmin);
            prev = x / c(k);
        end

        % ---- scaled backward pass ----
        beta = ones(N, nCh);
        for k = N-1:-1:1
            v = (L(k+1, :) .* beta(k+1, :)).';
            beta(k, :) = ((1 - a(k+1)) * v + a(k+1) * (T * v)).' / c(k+1);
        end

        % ---- E-step jump counts (one matrix product) and M-step ----
        LB = (L .* beta) ./ c;
        expCounts = T .* ((prevA .* a).' * LB);
        Tn = priorCounts + expCounts;
        T = Tn ./ sum(Tn, 2);
    end
end
