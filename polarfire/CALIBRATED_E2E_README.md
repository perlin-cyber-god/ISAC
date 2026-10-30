# PolarFire MATLAB E2E calibration and scheduler validation

Run from a fresh MATLAB session, project root:

```matlab
cd('/home/perlin/Documents/projects/ISAC/polarfire');
addpath(genpath(pwd));
report = run_polarfire_calibrated_validation('quick');
```

Extended run: `run_polarfire_calibrated_validation('full')`.

**Scope:** independent detector calibration based on 1.05-ms fixed-geometry synthetic signal/noise records, followed by paired comparisons of scheduler belief parameters: old `Pd=0.70, Pfa=0.01` vs detector-calibrated smoothed rates. Each policy only sees observed CFAR reports; evaluation ground truth is withheld from scheduler inputs. No post-selection oracle adjustment. Detector thresholds are unchanged.

**Limitations:** per-class detection probabilities can differ; global average Pd is simplified, and an event-unconditional Pfa applies only to this noise distribution. Calibration reuses the same waveform family, SNR range, and 1536-sample observation length, so it does not validate domain shift. Random seeds are separate from both calibration and previous benchmark; multiple seeds are exploratory, not guaranteed power for significance. The synthetic environment has one active channel per slot. Co-channel separation and drift are not tested here. This is an end-to-end policy ablation, not a claim that calibrated beliefs improve performance.

**Outputs:** `evaluation/e2e_outputs/e2e_detector_calibration.mat`, class CSV, `e2e_assumed_vs_calibrated.csv`, `e2e_calibration_comparison.mat`. All are generated only on MATLAB execution. Memory guard 5 GiB; neither runner generates a giant waveform.
