# PolarFire RF spectrum intelligence — next diagnostic stage

Updated: 23 October 2026. This is the **complete** project tree; it retains
all earlier modules and their files. New files are additions; the one-line
console reporting fix is the only modification to an existing `.m` file.

## Evidence from the latest MATLAB runs (provided by the user)

### Operating-point sweep

Paired scene comparisons ran at SNR 0/3/6/9/12/15 dB, FFT 256/512/1024,
nominal Pfa 1e-4/1e-3, with 30 scenes at each point. Three signals were
simulated: 350-kHz multitone, 750-kHz multitone, and 750-kHz QPSK-OFDM-like.
**The older script printed only the first two forms**, owing to
`for wiSW=1:2` in the results loop. It did allocate/store all three in
`nHitSW`, `nOneSW` etc. That reporting bug is fixed in this package.

At FFT=512, nominal Pfa=1e-4, the 350-kHz multitone OS detection was
3.3%/43.3%/100%/100%/100%/100% as SNR increased 0/3/6/9/12/15 dB.
For the 750-kHz multitone, corresponding OS results were
16.7%/100%/100%/100%/100%/100%.
Do **not** infer what happened for the OFDM-like waveform until the saved
third-form numbers are printed. Noise-only cell false-alarm rates exceeded
nominal design Pfa; compare *measured* false-event rates before changing
operating points. No over-the-air measurements were performed.

### Time-frequency overlap audit

At 12 dB, in the frequency-separated WiFi-plus-tone scene, the four-connected
OS mask had 6.42 pure-WiFi and 1.00 pure-tone components (averages) and
~0.01 mixed; the time-only gap=0 merger produced one group with both
source contributions per scene on average. The time-only rule cannot retain
frequency ownership even for frequency-separated simultaneous transmissions.

In the same scene at 6 dB, oracle clean-source STFT energy falling on OS
detected mask cells was 7.1% for WiFi, 97.7% for the tone. At 12 dB it
was 18.8% vs 98.3%. These are **oracle power-coverage diagnostics**, not
independent detected-event probabilities or physical source separation.

## Files added for this stage

- `evaluation/report_cfar_operating_sweep.m`: reprints all three saved
  waveform families from the **already measured** `.mat` file, plus
  targeted 512-point bandwidth-control table. Does not rerun trials.
- `detection/tf_band_merge_cfar_regions.m`: groups retained 4-connected
  mask components when they overlap in time *and* are near in frequency;
  handles original raw-component and time-only grouping as controls.
- `evaluation/test_tf_band_merge.m`: deterministic structural self-test.
- `evaluation/run_tf_frequency_merge_ablation.m`: exploratory matched-noise
  comparison with the original OS-CFAR detector, FFT=512 and Pfa=1e-4.
  Compares raw components, time-only gap=0, and frequency tolerances of
  25, 75, and 150 kHz at SNR 6 and 12 dB in an isolated 350-kHz WiFi
  condition and simultaneous separate-frequency and co-channel conditions.
  Contains no classifier and no ground truth in the grouping algorithm.

## How to run

1. Back up your active `polarfire/` directory if you have made edits since
   the copy sent to ChatGPT. Extract this ZIP into the parent directory
   (`/home/perlin/Documents/projects/ISAC/`) to obtain `polarfire/`.
   The ZIP is complete; it is **not** a patch ZIP.
2. Run in MATLAB:

```matlab
cd('/home/perlin/Documents/projects/ISAC/polarfire')
run('evaluation/report_cfar_operating_sweep.m')
run('evaluation/run_tf_frequency_merge_ablation.m')
```

3. Saved output of the new ablation:
   `evaluation/tf_frequency_merge_ablation_results.mat`.

**Important:** Your Oct 23 local `.mat` result files are not attached here;
they reside on your laptop and are NOT recreated or copied into the ZIP.
When extracting, avoid deleting those locally generated results. The
saved sweep reporter needs your local `cfar_operating_sweep_results.mat`.
The 2D grouping ablation will create its own new results file in MATLAB.

## How to interpret the new ablation

`diagnostic%` for isolated WiFi requires one group with at least 5% of
clean WiFi power covered by that group's detected cells. In a two-source
scene it requires at least one WiFi-pure and one tone-pure group, and zero
mixed groups. Purity is computed *after grouping* from oracle per-source
STFT power; it is **not deployable classification**, and coherent mixture
powers are not additive. These are qualitative feasibility criteria, not
a finalized detector performance specification. The three TF frequency
thresholds are exploratory; do not choose a winner then test it on the
same scenes as if independent confirmation.

A frequency gate will probably fragment genuine broadband emissions if it
is too narrow; if it is too large, it can still merge simultaneous signals.
Some co-channel signals cannot be separated from a binary CFAR mask alone.
Do not insert the new method into `main.m` until results justify it.

## Next gate after results

1. Recover OFDM Pd curves from the saved sweep; quantify detection failure
   separately from later merging and classification failures.
2. Quantify the raw versus time-only versus TF band-merge trade-off on
   isolation and simultaneous-frequency-separated cases.
3. Only if a TF rule is promising, predeclare its threshold and evaluate
   on independent held-out scenes, also auditing timing and false events.
4. Longer-term: calibrate empirical Pd and false-event probabilities for
   use by the EM sensing scheduler; then consider RF hardware validation.

No new MATLAB experiment was executed inside this authoring environment.
