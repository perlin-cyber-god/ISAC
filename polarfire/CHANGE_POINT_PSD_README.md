# Blind change-point PSD verification (MATLAB)

Run from the `polarfire` directory:

```matlab
run('evaluation/run_change_point_psd_verification.m')
```

**Purpose:** Retain the established whole-record and exact-midpoint methods while comparing a *blind*, power-trajectory-driven PSD split. Noise steps are inserted at 25%, 50%, 75%, and 35% of the recording. The detector is not given the true step location. The blind rule uses a median-smoothed broadband frame power, finds the largest contrast of neighboring frames, and splits only if its magnitude exceeds 2 dB. This threshold is an exploratory heuristic, not optimized or validated. The `split` flag and frequencies are never inferred from truth labels.

**Methods:** All three use per-frequency 20th-percentile estimates. Whole record always uses one baseline; midpoint splits at half the recording; blind splits at its estimated change point if triggered. All methods are **batch/noncausal** and should not be described as streaming receivers. Calibration uses 250 independent white-noise records, 99th percentile of the per-record maximum score. Evaluation uses 200 independent noise-only records per background and 40 target trials per waveform, occupancy, SNR, and background. Seed ranges are separate.

**Metrics:** Noise-only probability of any retained candidate, mean false candidates per record, temporal hit rate, exactly-one-matching-event rate, and frequency of blind splits with and without target present. The matching definition is time overlap only and cannot validate emitter identity. Fully occupied event boundaries are censored.

**Interpretation:** A blind change-point detector can split on a real transmitter turning on, incorrectly modeling that transmission as a noise change; examine `cpRateCP` and target recall together. Results do not resolve persistent OFDM or simultaneous-emitter separation automatically.

**Required MATLAB functions:** Existing project dependencies plus `prctile`, `hann`, `movmedian`, `broadband_frame_spans`, `make_wifi_like`.

**Status:** Static/package checks only; execute the experiment in MATLAB and inspect the resulting `.mat` and console log before drawing conclusions.
