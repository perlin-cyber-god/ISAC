# PolarFire RF Spectrum Intelligence — prototype roadmap

## Status (2026-10-24)
Algorithm research is extensive but **no end-to-end live SDR -> PolarFire SoC FPGA path has been validated**. Readiness estimates are subjective engineering planning ratings, not measured percentages.

- Synthetic waveforms, STFT, CA/OS-CFAR, isolated broadband detection: working MATLAB experiments.
- Normalized energy: good under AWGN power shift, failed colored-noise holdout.
- Frozen spectral whitening: 100% false-event records under shifted/colored background in tests.
- Frequency-aware emitter association: not validated end-to-end.
- Classifier: synthetic baseline strong; under shifted waveform/dwell poor.
- EM predictive scheduler: validated independently with probabilistic observation model, not hardware detector.
- Hardware: external SDR integration, FPGA RTL, DDR/DMA, real-time telemetry and field testing not demonstrated.

## Next minimal demonstrable prototype (MVP)
1. Capture complex IQ samples with an SDR and record reproducible real RF sample files.
2. Process captured IQ offline with MATLAB pipeline and known timing metadata.
3. Implement STFT (or first simpler energy detector) in PolarFire RTL, verifying bit-accurate outputs against a quantized MATLAB model.
4. Establish actual streaming link (Ethernet, PCIe or other supported interface chosen with board constraints), buffering and framing.
5. Demonstrate hardware-generated detector flags and throughput/latency/resource measurements.
6. Add classifier and adaptive receiver scheduler after the preceding steps, with tested observation model.

## Current experiment
`run('evaluation/run_self_referenced_psd_ablation.m')` compares white-frozen PSD and record-local temporal-quantile PSD normalization. It is **batch/nonstreaming** and assumes sufficiently many noise-dominant frames. False records are measured on independent noise-only holdouts; threshold is calibrated using independent maxima (event-based). Temporal-only target hits under interferer conditions remain confounded, so interpret with caution. A continuous or high-duty emitter is a known failure case for record-local estimation.
