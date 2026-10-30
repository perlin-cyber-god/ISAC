# Conditional outlier split — research evaluation

**Context.** The prior `hybrid_narrowband_protected_groups` performed 0% strict event reconstruction on isolated and adjacent broadband scenes; do not use it as a primary baseline. Time-only merging remains stronger on those scenes but collapses simultaneous emitters.

**New method.** `detection/conditional_outlier_split_groups.m` begins with the gap=0 time-only groups. A split is considered only when an original 4-connected component (i) is persistent and narrow, (ii) is separated by >=220 kHz from the median of residual detections, (iii) overlaps the residual detections in time, and (iv) leaves an adequately broad residual cluster. It splits at most one component per time group. **No ground-truth information or clean source signal is used during grouping.** This is a deliberately conservative frequency-separated outlier heuristic, not co-channel source separation, not a validated receiver algorithm.

**Run:**
```matlab
cd('/home/perlin/Documents/projects/ISAC/polarfire')
test_conditional_outlier_split
run('evaluation/run_conditional_outlier_benchmark.m')
```

The new benchmark repeats the established scenarios using the same fixed seeds and evaluates five former approaches plus the conditional splitter on paired noisy recordings. Results: `evaluation/conditional_outlier_benchmark_results.mat`. It leaves the previous `hybrid_event_benchmark_results.mat` unchanged. You may include it in `run_verification_suite('full')`.

**Limitations:** The 220-kHz spectral gap is hand-picked as a conservative structural criterion, not learned or tuned by cross-validation; explicit generalization tests on new bandwidths, frequency offsets, and SNRs are required. Clean-source spectral powers are used exclusively for retrospective metric scoring. Strict success relies on oracle attribution thresholds and does not constitute an independently identified emitter. A better long-term approach is a preregistered validation set for selecting parameters, then a sealed held-out test set, followed by more physical RF channel models and classification integration. Do not claim deployable co-channel separation.

**MATLAB validation:** The new scripts have not been executed in MATLAB by the assistant. An archive integrity check is not a substitute for runtime verification.
