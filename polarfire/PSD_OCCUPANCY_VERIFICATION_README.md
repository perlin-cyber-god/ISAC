# MATLAB-only simulation/verification stage: batch PSD occupancy

## Run
```matlab
cd('/home/perlin/Documents/projects/ISAC/polarfire')
run('evaluation/run_psd_occupancy_verification.m')
```

## What is evaluated
The existing 20th-percentile record-local spectral PSD detector is left unchanged. The new independent held-out experiment tests signal occupancy 25%, 50%, 75%, 90%, and 100% of a 4-ms record; multitone and generic OFDM synthetic waveforms; SNR 0/6/12 dB; and white, +3-dB white, colored, +3-dB colored, and abrupt halfway noise-power change backgrounds.

A separate 250-record white-noise calibration estimates a 99th-percentile **record maximum** threshold. Each background has 200 new noise-only records. Each waveform/duty/SNR/background cell uses 60 new signal records, with matched signal-absent noise used ONLY for post hoc score diagnosis, not as detector input. Injection position is randomized where possible.

## Interpretation
`recallOV` is temporal candidate overlap, and `oneOV` counts exactly one temporally associated candidate. Neither proves waveform classification or multiple-source separation. `scoreDeltaOV` is a paired *oracle* diagnostic comparing target-present and target-absent data with the ground-truth event interval; it MUST NOT be called deployable detection accuracy. A continuously present target has no observable on/off edge inside the capture, so frequency sensing, presence classification, and event boundary reconstruction are distinct tasks.

Zero false-event records in 200 trials still permits a ~1.49% one-sided 95% upper bound. All signals and backgrounds are synthetic. The 20th percentile is computed over the full capture and is **noncausal**. Time-varying noise and persistent emitter occupancy can bias background estimation.

## Output
`evaluation/psd_occupancy_verification_results.mat` with raw named test axes, rates, score statistics and conditional timing bias.

## Scope
This is MATLAB simulation/verification ONLY; no SDR, FPGA or hardware work is part of this stage. No preexisting MATLAB scripts have been replaced.
