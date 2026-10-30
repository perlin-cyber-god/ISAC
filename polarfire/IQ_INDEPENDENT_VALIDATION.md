# IQ localized estimator: independent domain-shift verification

## Purpose

The developmental benchmark achieved 100% strict oracle-attributed grouping for two simulated simultaneous cases at 12 dB. The new suite **does not re-tune any algorithm parameters**. It checks sensitivity to changed generation conditions, which is essential before promotion to the primary pipeline.

## Implementation

Run from the `polarfire` directory:

```matlab
run('evaluation/run_iq_localized_independent_validation.m')
```

The test compares `time_only_gap0`, `edge_guarded`, `iq_tone_ls`, `iq_tone_localized` using 60 fresh seeded scenes per condition/SNR, with 6 and 12 dB and six conditions: isolated, separated simultaneous, co-channel simultaneous, adjacent bursts, noise-only, and deliberately frequency-drifting simultaneous signals.

Randomly shifted factors per scene include WiFi-like multitone occupied width (280--435 kHz), packet duration (0.85--1.20 ms), onset, tone duration (0.75--1.15 ms), carrier frequency (outside-band: random sign and 260--400 kHz; co-channel: -65--65 kHz), and a 30--60 kHz chirp across one tone event for the drift stress condition. Noise and signal generation use fresh trial seeds. The drifting case deliberately violates the stationary-tone model and **is not expected** to match the 12 dB stationary-tone result.

## Decision metrics and safeguards

Per condition/SNR: strict one-to-one oracle-attributed grouping for four methods; paired bootstrap confidence interval for localized minus edge-guarded; number of localized tone-fit attempts, acceptance probability, median of maximum fitted coherence.

The same masked CFAR detections are supplied to all methods and source IQ is withheld until *evaluation*. The clean-source power ratio is retrospective diagnostic, not perfect physical separation: complex-source power is nonadditive, and passing a strict group count/attribution test does not prove correct waveform demixing or packet decoding. Empty noise scenes at only 60 trials cannot establish a very small Pfa (zero events implies an upper 95% binomial limit of roughly 4.9%). Model parameters and thresholds are fixed; do not tune to these held-out scenes and still call them a holdout.

## Research motivation

Classical spectral peak estimation and complex least-squares tone fitting are well-motivated when a narrowband emitter follows a stable sinusoidal model, but generalization must be tested under off-grid frequencies, variable dwell times, carrier drift, multitone interference, and correctly controlled false alarms. This is a signal-model stress test; it is not a claim that a single antenna can separate arbitrary co-channel sources.
