# Noise-reference contamination and colored-noise experiment

From the `polarfire` directory in MATLAB:

```matlab
run('evaluation/run_reference_contamination_ablation.m')
```

New results are saved to `evaluation/reference_contamination_ablation_results.mat`.
This is an independent experiment and does not modify the existing detector, classifier, scheduler, or prior outputs.

## Conditions

- `white_nominal`: white complex Gaussian noise, calibration matched.
- `white_plus3dB`: white noise, 3 dB higher noise floor.
- `colored_noise`: filtered Gaussian noise from a two-tap FIR, scaled to nominal average power.
- `reference_tone`: narrowband +420-kHz CW interference in the reference region, constant throughout each 4-ms recording.
- `colored_plus_reference_tone`: both challenges.

Thresholds are calibrated ONLY on 300 independent nominal-white-noise records. The same condition is used for noise-only and signal test holdouts, but calibration is never repeated. Signals: 350-kHz synthetic multitone and generic 750-kHz QPSK-OFDM-like burst, 0/6/12 dB, 60 trials each. Noise holdouts: 200 records per condition. The five detectors are OS-gap0, fixed energy, normalized energy, and corresponding reconciled unions.

## Interpretation and limitations

Noise-only false-event probability is per 4-ms record, not per-cell Pfa. A zero out of 200 corresponds to a one-sided 95% upper bound of about 1.49%. These are single-emitter time-overlap detection rates, not classification, source association, or correct burst reconstruction. Colored noise may invalidate stationary white-noise assumptions. The reference-tone challenge deliberately violates the signal-free noise-reference assumption. A narrowband tone might not strongly bias the reference *median*, so success under a single tone does not establish robustness to broadband occupancy. The interferer itself may create detected OS candidates (a legitimate out-of-vocabulary emission rather than necessarily a false alarm in a real receiver). In this simulation, interferer-only records are intentionally treated as background and any candidate counts as a false alarm **relative to the target events**. Results should therefore be interpreted as target-specific nuisance detections rather than generic spectrum activity false alarms.

## Research safeguard

All new functions are local to the experiment except existing reusable detector functions. Prior MAT files are not modified. No hardware, multipath, AGC, real interferer, standards-compliant 802.11 frames, or emitter separation is claimed.
