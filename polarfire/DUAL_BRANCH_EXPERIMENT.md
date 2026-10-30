# Dual-branch RF detector: controlled experimental implementation

## Purpose
Test whether a frequency-integrated power statistic can complement 1D OS-CFAR on broadband QPSK-OFDM-like signals. This is a synthetic, single-event diagnostic and is not a claim of complete RF emitter reconstruction.

## Run
From the `polarfire` directory in MATLAB:

```matlab
run('evaluation/run_dual_branch_detector_ablation.m')
```

The script generates `evaluation/dual_branch_detector_ablation_results.mat`. It does not require earlier `.mat` outputs.

## Methods
- OS: historical frequency OS-CFAR (10 guards, 12 reference cells on each side, design Pfa 1e-4); retains regions containing at least 6 detection cells, merged only if they share STFT time columns.
- Energy: average absolute STFT power across the predeclared baseband [-400,+400] kHz, thresholded with an empirical 99.9th-percentile tail from 300 independent AWGN 4-ms calibration records; retain runs of >=2 frames.
- Union: concatenates candidates from both branches. It *does not* deduplicate them or solve overlapping-source assignment. Detection probability measures whether at least one candidate overlaps >20% of the true burst.

## Data splits and controls
- Independent RNG seed ranges: calibration 710001+, signal test 720001+, noise-only holdout 730001+.
- 100 signal records per waveform per SNR (0,3,6,9,12,15 dB).
- 300 noise-only holdout records, disjoint from calibration.
- Paired IQ realization and event truth across the three detector branches.
- 512-sample Hann STFT, 128-sample hop, 1 MHz sample rate, four-millisecond records and centered one-millisecond pulses.
- Multitone bandwidth controls 350 kHz and 750 kHz; generic QPSK-OFDM-like 750 kHz (not IEEE 802.11).

## Interpretation constraints
- The energy detector is trained on *white Gaussian noise only*. Colored noise, variable gain, jammers, heterogeneous interference and real SDR data are out of scope.
- Empirical frame-Pfa is not event-level Pfa; false candidate count and per-record probability are separately estimated on holdout noise.
- Union keeps duplicates, making `one` columns a diagnostic of candidates rather than an event reconstruction score. For strict reconstruction use future candidate reconciliation and time-frequency association.
- The OFDM burst generator is intentionally matched to the prior controlled sweep, but standard-compliant OFDM is not modeled.
- No predictions are precomputed. The project is not executable here without MATLAB; inspect MATLAB console output and saved results to judge success.
- Do not substitute the detector's empirical frame-level performance for the EM scheduler's sensing-action Pd/Pfa without an observation-window calibration study.
