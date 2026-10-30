# Adaptive energy threshold — experimental ablation

Run from the `polarfire` project root:

```matlab
run('evaluation/run_adaptive_energy_noise_ablation.m')
```

New detector: `detection/normalized_broadband_energy_frames.m`.
New evaluation: `evaluation/run_adaptive_energy_noise_ablation.m`.

The analysis region is [-350,350] kHz; reference regions are [-480,-375] and [375,480] kHz. The reference spectral power is estimated per STFT time frame from the median of reference FFT cells. Detector score is mean in-band STFT power divided by that reference. A single score threshold is calibrated using 300 independent nominal-noise-only records, and never recalibrated on evaluation results. This is a *noise-reference normalized* detector, not a proof of CFAR under arbitrary noise or interferers.

Each method observes exactly the same synthetic IQ signal per paired trial. Noise changes in absolute scale at -3, 0, +3 dB. Both signal power and background noise power are adjusted to keep the stated in-band signal SNR constant. Accordingly the shifted-noise experiment isolates threshold sensitivity; it does NOT test sensitivity to falling SNR due to rising background noise for a fixed-power emitter.

Methods: OS gap0, fixed threshold energy, normalized threshold energy, OS+fixed reconciliation, OS+normalized reconciliation. Temporal event match only: >20% overlapping event time. One candidate is not source separation.

IMPORTANT LIMITATIONS: 750-kHz OFDM-like signal may occupy the reference bands, biasing the reference upwards and causing missed events. Reference-band assumption must be audited before use. Only stationary complex AWGN is modeled, and no hardware recordings are included. The finite 200-record noise holdouts cannot establish zero event false-alarm probability. MATLAB execution has not been tested in the assistant environment. Results are saved in `evaluation/adaptive_energy_noise_ablation_results.mat`.
