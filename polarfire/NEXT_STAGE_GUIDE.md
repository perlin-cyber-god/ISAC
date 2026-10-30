# Dual-branch stress stage — 2026-10-24

Complete project archive. Existing code/experiments preserved.

From MATLAB, in the `polarfire` directory:

```matlab
run('evaluation/run_dual_branch_stress.m')
```

Also verify candidate reconciliation in isolation:

```matlab
test_reconcile_dual_candidates
```

## Scope
- Calibration: 300 AWGN nominal-noise records, fixed absolute-energy threshold.
- Held-out: -3, 0, +3 dB noise power relative to calibration; 200 noise-only records per shift.
- Signals: 350-kHz multitone and 750-kHz generic QPSK-OFDM, 0/6/12 dB signal SNR relative to the *actual* noise power.
- 60 paired trials per signal/SNR/noise setting. Four methods: OS gap0, broadband energy, raw union, conservative reconciliation.
- Deduplication is temporal only and is **not** source separation. Do not report it as correct two-emitter recovery.
- Zero observed false events has a nonzero upper confidence bound.

## Unresolved next stage
A mixture-level frequency-ownership audit and a dedicated frequency-aware source separator are required before claiming simultaneous emitter reconstruction. The existing `evaluation/run_overlap_tf_audit.m` remains intact as the diagnostic baseline. Reconciler deliberately flags ambiguity and cannot separate co-channel signals.

## Provenance
No `.mat` data are included: generated results are local outputs. Preserve your local `evaluation/*.mat` and `*.png` before extracting a replacement ZIP.
