# CFAR Stage: Operating-point sweep + overlap ownership audit

Status: **MATLAB source prepared but not executed in MATLAB.** No new experimental outcomes are claimed. Two new scripts are added to the existing `polarfire/` tree. They do not replace earlier results, the classifiers, the EM scheduler, or `main.m`.

## Context: decisions supported by your completed robustness run

With a completely fresh robustness split, OS-CFAR gap=0 reconstructed and correctly classified WiFi-like bursts at 91% on the baseline and 89% for adjacent WiFi, versus 91% and 81% with gap=1. The adjacent-scene paired difference was +8.0 pp with bootstrap 95% interval [+3.5,+13.5] pp. Gap=1 also produced 22 cross-merges for variable-dwell scenes versus zero for gap=0. **Freeze gap=0 as the reference pipeline.** This selection is not proof that it is globally optimal.

The OFDM-like synthetic domain shift yielded 25% event detection and 7% strict WiFi reconstruction. Importantly, its ~750-kHz occupied bandwidth is larger than the original 200–500-kHz multitone training family, confounding waveform format and bandwidth; the new 750-kHz multitone control helps separate those factors. changing the classifier cannot rescue the 75% of events never detected under the temporal metric. Low-SNR scenes yielded 37% WiFi detection and 31% strict reconstruction. Variable dwell dropped hopping-tone classification to 26.3% on OS gap=0 while baseline hopping-tone classification was 98.3% — further evidence of duration cues in the matched classifier.

The overlap result is less conclusive than its 0% strict score suggests. The previous evaluator's `features_rb_` matches a candidate to any truth event with >20% **time** overlap. It cannot judge which frequency band the candidate belongs to. Moreover, `temporal_merge_cfar_regions.m` discards frequencies when returning intervals. A reported "merged emitter" under that scorer need not represent an inseparable radio-frequency component.

## Install

Unpack `polarfire_cfar_stage_next_patch.zip` in the **parent folder** of your `polarfire` directory. The patch adds only:

- `polarfire/evaluation/run_cfar_operating_sweep.m`
- `polarfire/evaluation/run_overlap_tf_audit.m`
- `polarfire/CFAR_STAGE_NEXT_README.md`

No existing MATLAB module is overwritten.

## Run 1 — Front-end operating-point sweep

```matlab
cd('/home/perlin/Documents/projects/ISAC/polarfire')
run('evaluation/run_cfar_operating_sweep.m')
```

Questions: Is the QPSK-OFDM-like failure primarily dependent on STFT resolution or OS-CFAR detection threshold? What measured false-alarm cost accompanies any improved detection?

Pre-set design: 3 waveform variants (32-tone 350-kHz multitone, 32-tone 750-kHz multitone, and 48-subcarrier QPSK-OFDM-like occupying ~750 kHz), 6 SNRs [0,3,6,9,12,15] dB, 3 STFT windows [256,512,1024] samples, 2 nominal design Pfa settings [1e-4,1e-3], **30 paired test records per condition** and **50 fresh pure-noise records per detector geometry**. Both CA-CFAR and OS-CFAR observe the same waveform and noise for a given test condition. Each record is a 4-ms synthetic noise interval containing a 1-ms event at 1.5 ms. Both methods use the same `gap=0` temporal merge. This is a detection-only experiment: classifiers are not run.

Metrics: temporal **Pd** (>20% event overlap), number of candidate regions, fraction with exactly one temporally overlapping region (not equivalent to accurate burst recovery), empirical cell Pfa and **false retained regions per 4-ms pure-noise record**. CA and OS are compared using identical STFT geometry within each point. Across FFT sizes, reference/guard **cell counts change** to maintain approximately similar physical bandwidth — interpret as a joint resolution/CFAR geometry study, not a perfectly isolated FFT experiment. Nominal alpha formula assumes independent exponential noise-cell powers; empirical values may differ under overlapping Hann STFTs.

Saves `polarfire/evaluation/cfar_operating_sweep_results.mat`. It also attempts to save `cfar_snr_CA.png` and `cfar_snr_OS.png` comparison charts at the 512-point / 1e-4 design point (plotting errors are nonfatal). This is an **exploratory development** sweep; selecting its best operating point requires an independent confirmation set. It is not suitable to enter directly as the EM scheduler's Pd/Pfa: the scheduler's sensing dwell is 0.25 ms, which is shorter than this controlled test event, and scheduler Pfa is **per sensing action**, not per STFT cell.

## Run 2 — Audit overlapping sources in the TIME–FREQUENCY plane

```matlab
run('evaluation/run_overlap_tf_audit.m')
```

Questions: Does the underlying OS mask contain distinguishable components for two emitters transmitting simultaneously? Does time-only merging combine frequency-separated components which could otherwise remain separate?

Pre-set design: 80 fresh trials per pair, 2 band configurations:

- `separate_frequency`: ~200-kHz multitone WiFi-like band centered on DC, and tone at +330 kHz. Nominal frequency bands do not overlap.
- `overlapping_frequency`: ~400-kHz multitone WiFi-like band and tone at +40 kHz, within the multitone band.

Each is repeated at 6 dB and 12 dB synthetic SNR. The same composite received IQ is used for raw 4-connected component grouping and time-only `gap=0` component merging. **Truth clean-source STFT powers are retained only for retrospective scoring**, never for detection/grouping. For each candidate group, we sum each clean source's STFT energy at its detected cells, flag a mixture if BOTH sources represent at least 10% of those clean powers, and count pure-dominant (>90%) groups. We also report how much of each clean source's STFT power lands on OS-detected cells.

The measured energy fractions are **descriptive diagnostics**, not detection probability, source separation, localization or exact probability of correct classification. The clean-source powers do not necessarily sum to the composite received power because RF waves combine coherently. The audit does not propose or validate a deployable separator.

Saves `polarfire/evaluation/overlap_tf_audit_results.mat`.

## Rules for the next decision

1. If QPSK-OFDM detection improves under a feasible new geometry/threshold with an acceptable empirical **false-event** rate, confirm it on fresh seeds and **then** assess classifier transfer. Do not report results from the tuning split as confirmation.
2. If raw connected components are reasonably source-pure when bands are separate, investigate a **time–frequency-aware group association** instead of time-only union. Ensure the new algorithm never uses simulator oracle source IQ or truth to infer ownership. Assess true overlapping-band cases separately; the sources may genuinely be inseparable with one receiver.
3. If low-SNR behavior remains poor, investigate coherent/noncoherent time integration and minimum observable dwell, measuring detection latency and false-alarm cost.
4. Retrain the classifier using varied hop dwell and more than one waveform generator, but hold out a genuinely different generator (or captured IQ) for validation. The prior 26.3% hop-classification result under variable dwell is substantial.
5. Only after front-end robustness: generate detection calibration under actual **0.25-ms receiver sensing windows**, measure P(detect | SNR, waveform, channel) and P(false alarm | window) and couple those probability models into the fixed Bayesian EM scheduling simulation.

**Scientific scope:** all signals in this patch are synthetic; no SDR, over-the-air RF, PolarFire FPGA or measured receiver sensitivity is included.
