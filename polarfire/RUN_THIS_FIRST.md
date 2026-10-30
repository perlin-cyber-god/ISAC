# PolarFire end-to-end bundled verification (2026-10-24)

This ZIP contains the COMPLETE project, including all prior reconstruction experiments.

## Installation
Extract the ZIP. It contains one `polarfire/` folder; replace your old project folder with it or merge its contents carefully. Open a fresh MATLAB process.

## One-command QUICK suite (recommended first)
```matlab
cd('/home/perlin/Documents/projects/ISAC/polarfire')
clearvars; close all; clc
report = run_polarfire_verification('quick');
```
Includes waveform-duration regression, actual 18-slot accounting regression, IQ sample-length/finite-value controls and 3 paired independent 60-slot scenes across roundrobin/random/predictive. Outputs in `evaluation/e2e_outputs/`.

## FULL suite (optional after quick succeeds)
```matlab
report = run_polarfire_verification('full');
```
Includes the same structural tests plus 5 seeds x 120 slots each. No code automatically runs the full suite without asking for it.

## Verify output
`evaluation/e2e_outputs/e2e_multiseed_trials.csv` contains per-seed policy statistics.
`evaluation/e2e_outputs/e2e_multiseed_summary.csv` contains aggregate rates.
`evaluation/e2e_outputs/e2e_multiseed_results.mat` contains paired differences.

Caution: the model uses one active emitter per slot, generic waveforms, and ASSUMED Bayesian scheduler Pd/Pfa. Confidence intervals with 3-5 seeds are exploratory and not proof of performance. The system has been statically inspected here, but MATLAB run tests require the user's MATLAB environment.
