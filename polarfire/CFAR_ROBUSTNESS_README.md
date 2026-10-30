# Follow-up experiment: robustness of OS-CFAR burst reconstruction

**Status:** Code prepared, **not run in MATLAB**. Do not present these tests as completed until the script has been run and its raw `.mat` result inspected.

## Why this is the next experiment

The immediately preceding 100-scene experiment found:

| Method | Strict one-region, one-emitter, correct-label WiFi recall | Fragmentation (candidate regions/WiFi) | Cross-emitter merged regions |
| --- | ---: | ---: | ---: |
| CA raw | 3/100 | 0.19 | 0 |
| OS raw | 0/100 | 15.87 | 0 |
| OS gap=0 | **88/100** | **1.00** | **0** |
| OS gap=1 | **88/100** | **1.00** | 1 |
| OS gap=2 | 87/100 | 1.00 | 5 |

The prespecified previous comparison was OS gap=1 vs CA raw: **+85.0 percentage points**, paired bootstrap 95% interval **[+77,+92] pp**. This is convincing for the previous synthetic data generator, not for real RF.

Why stress next? The old scenes place emitters sequentially. A **time-only** merging rule can accidentally join independent transmissions that overlap in time or arrive back-to-back, even when their spectrum occupies distinct frequencies. Also, the previous model was trained and tested on signals from the same toy generator. The 12% WiFi misclassification rate after OS merging and ~0.23 ms median boundary error merit examination.

## Installation and run

Extract the patch ZIP into the **parent directory containing `polarfire/`**. Only the new file `polarfire/evaluation/run_cfar_robustness.m` and this README are included. The original code, prior results and `main.m` are left untouched.

In MATLAB:

```matlab
cd('PATH/TO/polarfire')
run('evaluation/run_cfar_robustness.m')
```

Expected output file:

`polarfire/evaluation/cfar_robustness_results.mat`

The default experiment uses **160** freshly generated matched training scenes, **100** fresh paired test scenes **per scenario**, and **100** noise-only scenes. Six test scenarios means **600 test scenes** in total. The script prints updates every 25 testing scenes. You can lower `nTrainRB`, `nTestRB`, and `nNoiseRB` for a *functionality smoke test*, but restore the defaults for reporting. In particular, a small training set may fail to provide enough CA-CFAR WiFi training regions.

This code requires the same MATLAB toolboxes/functions as the previous end-to-end test (`fitctree`, `pdist2`, `prctile`, `hann`, project helper functions). No Octave-compatible version is supplied.

## Four paired pipelines, retrained once and then frozen

1. CA-CFAR with raw 4-connected regions.
2. OS-CFAR with raw 4-connected regions.
3. OS-CFAR, time-overlap-only merging (`gap=0`).
4. OS-CFAR, adjoining-column merging (`gap=1`).

The fifth old arm `gap=2` is excluded because it had 5 cross-emitter merges and 87% strict recall on the previous exploratory test. Each of the four arms trains its own pipeline-matched decision tree and nearest-neighbor UNKNOWN rejector on **identical new, baseline synthetic IQ training scenes**. All arms are then frozen for every test condition: no retraining with test data.

## Six fresh test scenarios

| Scenario | What changes | Question |
| --- | --- | --- |
| `baseline` | Fresh seeds, same sequential synthetic generator family, 8–15 dB SNR | Does the result replicate on new random scenes? Does gap=0 match or beat gap=1? |
| `low_snr` | Each signal uses uniform 0–6 dB SNR | How rapidly does WiFi reconstruction/classification degrade? |
| `variable_dwell` | Hop duration 0.4–1.6 ms, WiFi duration 0.3–1.8 ms; shorter randomized gaps | Was fixed hop duration a classifier shortcut? |
| `ofdm_shift` | Replace the 32 continuous randomly phased tones with **QPSK OFDM-like bursts** (64-point IFFT, 16-sample cyclic prefix, 48 occupied subcarriers). | Is the decision tree learning waveform properties or generator artifacts? |
| `overlap` | Force WiFi and a hopping tone to transmit at overlapping times, with another two hops, drone and chirp placed separately. | Does time-only merging incorrectly combine different transmitters? |
| `adjacent_wifi` | Two distinct WiFi-like bursts separated by just 0.10–0.25 ms, plus other transmitters. | Can the merger preserve *two* transmissions instead of joining them? |

**Important:** This QPSK-OFDM-like signal is not compliant with 802.11 WiFi. It is intentionally a different synthetic generator and should not be represented as captured WiFi traffic. `low_snr` uses waveform power relative to synthetic noise, not a calibrated SDR-receiver SNR.

All test scenes share the same waveform realization **between detector arms within a seed**. Different scenarios have disjoint seed blocks. A long sequential scene may skip a final event if it cannot fit in 20 ms, matching the historical experiment; event denominators are recorded and scenes with no WiFi are excluded from the WiFi paired bootstrap.

## Measurements

- Event *detection* (>20% temporal overlap), event *correct classification* (at least one unambiguous correct candidate), and **strict one-region + unambiguous + correct-label** recall.
- WiFi candidate fragmentation, number of mixed-emitter candidate regions, and spurious regions.
- WiFi region confusion: predicted hop / WiFi / drone / UNKNOWN, for uniquely matched regions only.
- Median signed start/end time bias to expose the half-window STFT boundary inflation.
- Noise-only *retained false regions per scene* and cell-level empirical Pfa (not interchangeable quantities).
- 2,000-sample paired scene bootstrap intervals for gap=0 vs gap=1 and gap=0 vs CA in baseline/overlap/adjacent-WiFi scenarios. These are **not multiplicity-adjusted**; additional comparisons are exploratory.

## Predeclared interpretation

**Main choice to test on fresh scenes:** Between `OS gap=0` and `OS gap=1`, prefer the method with fewer wrong cross-emitter merges **provided that strict WiFi recall is not materially sacrificed**. The earlier 100-scene result was a development observation; the fresh `baseline` set is needed before choosing `gap=0` as the default. There is no claim of a formally powered equivalence or noninferiority trial.

**Robustness failure rules:** A large fall in strict WiFi recall under QPSK OFDM shift, very short WiFi bursts, or concurrent transmitters means **the current detector-plus-classifier is not ready to drive the scheduler**. Diagnose whether the loss is at detection, merging, or classification before making changes. Do not tune hyperparameters using the fresh holdout and then call that same holdout a confirmation.

**Noise caveat:** Even 0 false *retained regions* across 100 independent 20 ms scenes leaves an approximate one-sided Poisson 95% upper bound of **0.030 false regions/scene**; it does not prove the false-event probability is zero. STFT cell-level false alarms exceed the nominal 1e-4 design target in the earlier experiment.

## What follows after these results

1. If the fixed detector survives these shifts: perform a **paired SNR sweep**, estimate `Pd(SNR, waveform, dwell)` and event false-alarm rates, and replace the scheduler's flat `Pd=0.95`/`Pfa=0.01` with calibrated empirical models.
2. If overlap or adjacency breaks reconstruction: replace time-only merging with **time-frequency-aware component association** and re-confirm on a new seed block.
3. If OFDM transfer fails despite detection: compare higher-fidelity spectral features and training with a second waveform generator, then hold out a third generator or capture real IQ for external validation.

This is still **synthetic** research. No over-the-air classification or FPGA timing claim is justified yet.
