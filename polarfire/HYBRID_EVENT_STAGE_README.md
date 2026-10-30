# Hybrid source-aware grouping experiment — 24 Oct 2026

## Key prior results
- Isolated WiFi (6 dB): time-only gap0 strict success 88.3%, TF150 0%.
- Separated concurrent WiFi/tone (12 dB): time-only 0%, TF150 5%.
- Cochannel concurrent (12 dB): neither approach achieves strict reconstruction.
These are synthetic, post-hoc oracle-scored results, **not deployed source separation**.

## New experimental heuristic
`detection/hybrid_narrowband_protected_groups.m` protects persistent compact narrowband components before applying time-only merging to residual broadband CFAR cells. Protection decisions use only the binary CFAR mask. A protected band's neighborhood is removed during its time span to avoid a bridging merge.

It is a deliberate **testable hypothesis**: a persistent narrowband component is not necessarily a separate emitter. Dense multitone signals may have stable individual carriers; frequency-overlapping signals may be inseparable; weak tone components may fail compactness tests. Algorithm parameters have NOT been optimized using test results.

## Execute
From MATLAB at project root:
```matlab
test_hybrid_narrowband_protected
run('evaluation/run_hybrid_event_benchmark.m')
```
The new script tests the original four grouping methods plus `hybrid_protected` on fresh synthetic IQ realizations with the preexisting source-aware event-scoring scheme. It saves `evaluation/hybrid_event_benchmark_results.mat` and prints paired bootstrap intervals against time-only gap0.

## IMPORTANT evaluation limitations
The current oracle metric uses clean-source STFT power fractions, which are non-additive for coherent signals. The event matcher is research-only. A strict one-to-one success score does not establish physical emitters' identities. Noise-only sample count (60 per condition) cannot prove false-alarm probability zero.

## Interpretation
Do not replace existing grouping pipeline based on this single experiment. Compare strict reconstruction on isolated, adjacent, separated and cochannel concurrent cases, alongside the number of mixed and fragmented groups. If isolated performance collapses, reconsider the narrowband protection rule before proceeding to complex changes. MATLAB/Octave execution was not available in the packaging environment.
