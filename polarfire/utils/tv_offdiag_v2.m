function tv = tv_offdiag_v2(P, T)
    % Mean total-variation distance between rows of P and T, comparing only
    % the OFF-diagonal part (diagonal zeroed, rows renormalized). The live
    % learner never observes same-channel transitions, so the diagonal is not
    % learnable by it and would only add a constant to the distance.
    n = size(P,1);
    mask = ~eye(n);
    P = P .* mask;  T = T .* mask;
    P = P ./ max(sum(P,2), eps);
    T = T ./ max(sum(T,2), eps);
    tv = 0.5 * mean(sum(abs(P - T), 2));
end
