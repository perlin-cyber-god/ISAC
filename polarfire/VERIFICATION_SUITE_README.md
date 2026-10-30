# PolarFire consolidated MATLAB verification suite

This ZIP is the **entire MATLAB project**, not a patch. It preserves the prior experiments and adds `evaluation/run_verification_suite.m`.

From the `polarfire` directory:

```matlab
run_verification_suite('structural')   % 3 deterministic structural tests
run_verification_suite('focused')      % structural + change point + piecewise PSD + TF grouping
run_verification_suite('full')         % focused + occupancy + contamination + CFAR robustness + classifier
```

**Recommended:** run `run_verification_suite('focused')` first, paste the console output and attach the `evaluation/verification_suite_focused_summary.csv`. Run `full` only when you want the much longer, wider evaluation. No manual script-by-script invocations are required.

All experiments preserve their existing random seeds and data splits. The runner executes each script in a separate function workspace, catches MATLAB errors, and creates a CSV summary. The summary PASS means the script finished without an exception, **not** that the detector met an acceptance criterion. Each test retains its original `.mat` results and its original limitations (batch/noncausal noise estimation, simulated RF, temporal truth-association bias). This does **not** make the simulation statistically or physically validated on its own.

## Questions covered in a single package

1. Does time-frequency grouping respect simultaneous frequency-separated emitters?
2. Does candidate reconciliation avoid duplicate detection on structural cases?
3. Does blind change-point PSD handle noise steps away from the recording midpoint?
4. Does blind change-point selection confuse true signal onset with background changes?
5. Does short-window adaptation improve step-noise false events but hurt persistent OFDM?
6. How do segmentation algorithms handle simultaneous transmitters in noisy scenes?
7. (Full) At what OFDM duty cycle does a record-local noise estimate self-mask the signal?
8. (Full) How do colored noise and reference-band interference change false-event rates?
9. (Full) Does OS-CFAR generalize under altered SNR, dwell, OFDM signals and overlap?
10. (Full) Does merged WiFi detection improve strict one-event/one-label reconstruction?

## Interpretation rules

- `P(any)` is measured over noise-only records and differs from per-cell CFAR Pfa.
- 0 false detections in a small holdout is not proof of zero false-alarm probability.
- Time-only matching can falsely credit interference; do not report it as independently identified target detection.
- Signal at 100% occupancy has censored boundaries in the 4-ms record.
- Change-point estimates are computed over complete records (noncausal); hardware is out of scope.
- No tests are represented as having run successfully in this packaging environment.

If you replace your project directory, save locally generated `.mat`, `.png`, and `.csv` files first. The ZIP ships with source and bundled earlier artifacts, not necessarily the latest files generated on your machine.
