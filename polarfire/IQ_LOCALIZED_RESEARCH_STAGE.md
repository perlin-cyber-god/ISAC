# Window-localized complex-IQ sinusoid estimator (exploratory)

The audit showed a receiver window coherence of approximately 0.24-0.29 in mixtures, versus retrospective true-tone-window coherence of approximately 0.45-0.50. The existing 0.38 decision threshold was never passed. A 5-ms record contains only ~1 ms of coherent tone, so fitting across padded/noisy boundaries dilutes the explained energy.

This experimental variant searches a predeclared three-duration grid (0.65, 1.0, 1.4 ms) in steps of 25% of each window's duration within the group interval. In each window it computes a Hann-windowed periodogram frequency estimate with quadratic peak interpolation and fits complex amplitude on alternating train samples. Coherence is measured on the alternating validation samples. No known transmitter frequency or exact target time is supplied to the detector.

## Known limitations

- The largest score is selected using the same held-out samples later used to report coherence; this is multiple-comparison selection bias. This is not a statistically calibrated detector, even if performance improves. A genuinely independent validation record or null-calibrated maximum statistic is required in the next phase.
- Alternating samples are temporally correlated for narrowband signals; not a fully independent generalization check.
- CFAR-pixel assignment remains frequency-row proximity, not complex-IQ sample-level subtraction.
- Multitone carriers may be mistaken for an independent tone; co-channel mixture separation remains unresolved.
- The 60-trial benchmark uses already-examined development seeds; results are EXPLORATORY and not fresh generalization evidence.
- MATLAB tests cannot be run in this environment; archive/structural checks alone are not evidence of numerical success.

## Commands

```matlab
cd('/home/perlin/Documents/projects/ISAC/polarfire')
test_iq_tone_localized
run('evaluation/run_iq_tone_localized_benchmark.m')
```

## Research basis

Classical periodogram-based frequency estimation, least-squares projection onto complex exponentials, and matched-filter/local-window searches. These are established signal-processing methods; the window grid and event assignment are project-specific exploratory engineering choices rather than a reproduction of a paper.
