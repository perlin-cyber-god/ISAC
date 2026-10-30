# Residual-gated spectral-line benchmark (exploratory)

Run:
```matlab
test_residual_gated_line
run('evaluation/run_residual_gated_line_benchmark.m')
```

The added method, `residual_gated_line`, starts with time-only event groups,
uses the existing spectral-line extractor as a candidate generator, and rejects
the proposed split when the candidate line lies inside the central
power-weighted frequency envelope of the residual. It also requires
substantial temporal coexistence, a compact line, and a broadband residual.
This is a conservative two-model selection gate, **not a published RF source
separator**. A broadband multitone with internal high-contrast carriers is an
important negative control. The approach may fail if a narrowband emitter lies
within broadband occupied spectrum, or if source spectra are inseparable.

The study reuses existing synthetic scenes (60 paired trials/condition at 6 and
12 dB) to allow direct baseline comparisons. These scenes have already informed
algorithm design: treat all scores as exploratory, not independent held-out
validation. Source-only STFT powers are used solely for retrospective scoring,
not in inference. Because sources add coherently, individual STFT power
contributions are not additive under interference.

Primary results: `evaluation/residual_gated_line_benchmark_results.mat`.
Compare `residual_gated_line` with `edge_guarded`, `spectral_line`, and
`time_only_gap0`; pay attention to isolated/adjacent regressions, mixed groups,
and per-source coverage. Do not infer real-world source identification.

Motivation: explicit spectral feature extraction rather than interpreting any
CFAR peak as an emitter. Relevant foundations include classic spectral
estimation, selective filtering, and GNU Radio gr-inspector signal separation.
