%% Self-test for em_stream_transition_v2 (run this BEFORE the 30-trial confirmation).
% Passive test: the receiver senses channels uniformly at random (so the data are
% not selection-biased), the emitter follows the structured C chain, and EM must
% (1) return a valid row-stochastic matrix, (2) return non-negative counts, and
% (3) land closer to the truth than the uniform prior (off-diagonal TV down by >= 0.02).
% Passive random sensing detects the emitter on only ~6% of actions, so the
% improvement is modest: the Python replica gave TV about 0.72-0.73 vs 0.767
% (5 seeds). If TV stays at 0.767 the function is broken. Takes a few seconds.
rng(12345);
nCh = 16; hopDwell = 1e-3; nHops = 1500; rt = 0.08e-3; rx = 0.25e-3;
pDet = 0.95; pFA = 0.01; dwellEst = 0.75e-3;
Ttrue = build_structured_transition_matrix_v2(nCh);
hop = simulate_markov_chain_v2(Ttrue, nHops, 1);
nAct = 4000; t = 0; ch = zeros(nAct,1); det = false(nAct,1); ts = zeros(nAct,1);
for k = 1:nAct
    tS = t + rt + rx/2;
    if tS >= nHops*hopDwell, nAct = k-1; break; end
    ch(k) = randi(nCh);
    trueCh = true_channel_at_v2(tS, hop, hopDwell);
    hit = (ch(k)==trueCh) && (rand < pDet);
    fa  = ~hit && (rand < pFA);
    det(k) = hit || fa; ts(k) = tS; t = t + rt + rx;
end
ch = ch(1:nAct); det = det(1:nAct); ts = ts(1:nAct);
prior = (16/nCh)*ones(nCh);                 % row mass 16
T0 = prior ./ sum(prior,2);
[T, ec] = em_stream_transition_v2(ch, det, ts, T0, prior, dwellEst, pDet, pFA, 5);
rowOK = max(abs(sum(T,2)-1)) < 1e-9;
cntOK = all(ec(:) >= 0) && all(isfinite(ec(:)));
tvEM = tv_offdiag_v2(T, Ttrue);
tvUni = tv_offdiag_v2(T0, Ttrue);
fprintf('actions=%d | rows sum to 1: %d | counts valid: %d | TVoff EM=%.3f vs uniform=%.3f\n', ...
    nAct, rowOK, cntOK, tvEM, tvUni);
if rowOK && cntOK && tvEM < tvUni - 0.02
    fprintf('PASS\n');
else
    fprintf('FAIL -- do not run the confirmation; send me this line.\n');
end
