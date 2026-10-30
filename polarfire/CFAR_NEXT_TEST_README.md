# Experiment: OS-CFAR burst merging + end-to-end classification

Status: **written, NOT executed in MATLAB**. The original WiFi-only diagnostic and all historical results are unchanged.

## Why this experiment

The supplied `run_wifi_cfar_ablation.m` measured:

| Detector | WiFi overlap recall | Retained regions per WiFi-only scene | Noise-only cell false-alarm rate |
| --- | ---: | ---: | ---: |
| CA-CFAR | 2/100 | 0.02 mean | 980 / 3,580,200 = 2.737e-4 |
| OS-CFAR (12th order of 24) | 100/100 | 12.98 mean | 746 / 3,580,200 = 2.084e-4 |

These are *event overlap* and *region counts*, not correct reconstructed-burst or classification rates. They motivated the next ablation.

## How to run

Open MATLAB, change directory to `polarfire/`, and run:

```matlab
run('evaluation/run_wifi_merge_classification.m')
```

The experiment has a built-in deterministic region-merging self-test, prints training-region counts, end-to-end results, the region-level confusion matrices and paired confidence interval. All raw scores and protocol metadata are saved in:

`evaluation/wifi_merge_classification_results.mat`

You can decrease `nTrainWM`, `nTestWM` and `nNoiseWM` near the top for a *smoke test*, then restore **160 training scenes, 100 fresh testing scenes, 60 fresh pure-noise scenes** for the reportable run. A smoke test is not a confirmatory result. Do not modify the five arms or the primary comparison after examining outcomes.

## Five paired arms (same IQ scenes for each)

1. Historical CA-CFAR + 4-connected components, no temporal merge.
2. OS-CFAR + 4-connected components, no temporal merge.
3. OS-CFAR + time-column overlap merging (`gap=0`).
4. **OS-CFAR + adjacent-time-column merging (`gap=1`)** (prespecified primary).
5. OS-CFAR + one-empty-column merging (`gap=2`).

No 2D frequency dilation is used. Post-CFAR 4-connected regions with fewer than six cells are excluded. Temporal grouping only clusters the surviving regions by their occupied STFT-time intervals. This can merge two distinct simultaneous or closely timed transmitters; the experiment counts such errors rather than hiding them.

## Ground truth versus algorithm input

- Training: 160 fresh random 20 ms mixed scenes, *without* CHIRP; each arm trains its **own** matched decision tree and nearest-neighbor out-of-distribution rejector on unambiguously matched known-class regions.
- Test: 100 new random 20 ms mixed scenes, *with* CHIRP (unseen/OOD). The random scene/realization is identical across CFAR arms.
- Noise test: 60 independent 20 ms noise-only scenes shared across arms; reports cell-level false alarm and region-level false-event count.
- Signal generator, STFT, 5-element feature extractor, nominal CFAR design-Pfa, training classifier complexity and rejection procedure are otherwise matched to the supplied project.
- The algorithm **never** receives true waveform labels or times. These are used only for training labels and **offline evaluation**.

## Reported metrics

- **Event detection recall**: at least one kept (or merged) region overlaps >20% of a true event's duration. Identical principle to the prior evaluation.
- **Any-correct classified event recall**: at least one matching region is *unambiguous* (no second ground-truth event overlaps it by >20% of that second event's duration), and its predicted label is correct. For CHIRP, the label must be `UNKNOWN`. Other incorrect fragments may coexist.
- **Strict one-to-one correctly reconstructed event recall**: *exactly one* region matches a given event, that region matches no second true event, and its predicted class is correct. This avoids crediting an OS detector for a correct fragment when the same burst remains broken into many separate events.
- **WiFi fragmentation**: number of candidate regions overlapping each true WiFi event (>20% temporal overlap), averaged per WiFi event. The historical WiFi-only 'mean regions per scene' counts *all* regions, so do not compare the two measures as though identical.
- **Incorrect merging**: number of candidate regions each matching >=2 different true transmit events under that overlap definition.
- **Spurious candidate**: candidate matching no transmitter by >20% of its true duration.
- **Noise-only false events per scene** and **cell-level measured Pfa**.
- **Localization**: median per-end absolute boundary error on the best unambiguous WiFi candidate.
- **Region-level confusion**: matrix including `(no overlap)` and `(merged)` truth rows; classification scores alone cannot hide these groups.

## Primary comparison

**OS gap=1 versus CA raw on STRICT one-to-one correctly reconstructed WiFi event recall** in the 100 fixed, fresh test scenes. The report gives paired difference in percentage points and a 2,000-resample paired *scene* bootstrap 95% interval (exploratory; no multiple-comparison adjustment). The other gap settings are sensitivity checks. If `gap=0` or `gap=2` looks better, select/confirm it only on a **new, untouched test seed set**.

## Limitations

1. All signals are synthetic (32 deterministic random-phase carrier WiFi-like generator, not standards-compliant 802.11 OFDM, real multipath or captured RF). Do not claim over-the-air capability.
2. Same simulated generator family across training and testing, so no cross-generator generalization is established.
3. Empirical STFT noise-cell Pfa is larger than the independent-cell nominal design target; the script reports both, but does not empirically calibrate the thresholds.
4. The prototype uses *time-only* region linking: simultaneous emitters with overlapping time columns may merge. Count this in `mergedWM`.
5. The old fixed hop duration can help a classifier through the duration feature. A next-stage robustness test must vary hop dwell and SNR.
6. If any CA arm has no WiFi training regions, classification is flagged as unavailable rather than fabricating a trained class.
7. Fragmentation, merged detections and classification are assessed separately; a single high overlap-recall percentage does not by itself validate burst reconstruction.

## Next stage after reviewing the saved scores

If OS gap=1 raises correct WiFi event recall without unacceptable merged regions/false-event rate, use the chosen detector in the *full original pipeline*, then empirically estimate detection `Pd(SNR, emitter class, dwell)` and false-alarm probabilities to drive the scheduler. If temporal-only merging performs poorly, test frequency-aware component linking and independent burst segmentation, using a fresh seed set for confirmation.
