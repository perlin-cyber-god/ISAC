# PSD occupancy and noise-step follow-up

Run from the `polarfire` root:

```matlab
run('evaluation/run_piecewise_psd_ablation.m')
```

This new experiment compares two deliberately simple noncausal batch noise PSD estimators, using paired signal trials and independently seeded noise-only holdouts:

- whole_record: per-bin 20th percentile over all 4 ms (established baseline);
- half_record: independent per-bin 20th percentile over each temporal half, retaining per-bin 9-bin median smoothing.

Each method gets its own record-level maximum threshold calibrated on 250 independent *nominal white-noise* recordings. Both use the same candidate extraction and >20% time-overlap match; the metric does not validate source identity. Neither uses target-absent counterfactuals when making detections. Five noise backgrounds, two waveforms, five occupancies, two SNRs, 40 scenes per point, 200 independent noise-only holdouts per background. Inference should be cautious due to limited sample sizes and multiple configurations.

Purpose: isolate whether piecewise background adaptation mitigates the noise-step false event rate and quantify any additional suppression of high-duty OFDM bursts. A half-record percentile with only ~14 STFT frames is itself statistically unstable and may create edge artifacts. No positive effect should be presumed. Do not overwrite or discard previous result files.

Results are written to `evaluation/piecewise_psd_ablation_results.mat`. Existing modules, studies, and scheduler are unchanged. MATLAB/Octave execution has not been performed in the packaging environment.
