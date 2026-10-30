# Research-guided MATLAB verification — October 2026

## Research foundations (not claimed implementations)

1. GNU Radio `gr-inspector`: https://github.com/gnuradio/gr-inspector
   Its architecture separates signal detection, signal separation, and OFDM-specific analysis. This motivates evaluating detected time-frequency candidates *before* assigning signal identities. We do **not** copy its implementation.
2. Deshpande et al. (2026), *Robust Spectrum Sensing under Realistic Radio Impairments: A Unified Evaluation of Classical and Learning-Based Methods*, https://doi.org/10.1007/s13369-026-11704-1 — stresses comparative sensing evaluation under noise uncertainty, fading, frequency offset, and controlled false alarms. Our next stress suite should add Rayleigh fading/CFO; the current benchmark does not include them.
3. Shams et al. (2026), *Adaptive frequency-domain CFAR for robust spectrum sensing under jamming and administrator-controlled counter-access*, https://doi.org/10.1038/s41598-026-48876-7 — supports studying frequency-local CFAR noise references. Our OS-CFAR implementation predates this stage and is not a reproduction of their work.
4. *Blind spectrum sensing using symmetry property of cyclic autocorrelation function: from theory to practice* (2014), https://doi.org/10.1186/1687-1499-2014-26 — motivates cyclostationary methods as an optional later comparator for persistent OFDM-like transmissions.

## New test: source-aware grouping benchmark

From the project root:

```matlab
run('evaluation/run_research_guided_event_benchmark.m')
```

It uses 60 fresh paired scenes per SNR and condition (6, 12 dB), and compares raw 4-connected components, time-only gap=0, frequency-gap 75 kHz and 150 kHz groupings on the identical noisy IQ/CFAR mask. Conditions include isolated WiFi-like signal, simultaneous disjoint-frequency WiFi-like+tone, simultaneous co-channel sources, adjacent broadband bursts, and pure noise. The last two-source scenario contains two WiFi-like bursts separated in time.

**Stricter scoring:** `strict=1` for two-source scenes ONLY when exactly two output groups are present, each uniquely associated with a different source using clean-source spectral-power attribution, with no mixed groups. For isolated scenes exactly one source-attributed group is required. Noise-only scenes require zero retained groups. This avoids the old error of awarding two emitter detections for one time-overlapping group.

A *paired trial bootstrap* gives 95% intervals for strict-reconstruction differences between the 150 kHz frequency-aware grouping and the time-only baseline. Source STFT powers and emitter truth are only used for scoring, never as an algorithm input. Note that the attribution threshold is heuristic and coherent-source energies do not add exactly; do not confuse this with validated blind emitter separation.

No method is promoted to production and no ML/scheduler code is changed. Original tests remain runnable.

## Run the integrated suite

```matlab
run_verification_suite('focused')  % original focused checks
run_verification_suite('full')     % now includes source-aware benchmark
```

The full suite reports execution success separately from detection quality. Generated `.mat` files are not included in the ZIP because they are specific to your MATLAB run. Keep results in versioned backups before replacing project folders.

## Verification status

The ZIP archive and source-file checks were performed here. MATLAB was unavailable; numerical test outputs are not asserted. Please provide the new benchmark console output and `.mat` for analysis.
