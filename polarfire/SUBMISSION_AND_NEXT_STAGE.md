# Current project status and next diagnostic

MATLAB-based synthetic RF sensing proof of concept. NOT deployed on FPGA or RF hardware.

Next diagnostic: `run('evaluation/run_paired_whitening_diagnostic.m')`.

The experiment introduces matched noise/interference realizations with and without a target, and a frozen frequency-dependent noise profile estimated from independent nominal AWGN calibration records. Target-absent comparisons are ORACLE/counterfactual tests for evaluation only; they are not deployable target attribution and must not be called validated Pd. Raw target-present temporal overlap remains confounded by interferers. No algorithms in main.m or scheduling/ are modified.

The next genuine source-association validation needs frequency-aware candidate matching, separated spectral masks, and blind transmitter recognition under co-channel overlap.

For the competition, the selected candidate board is PolarFire SoC Icicle Kit (subject to organizer eligibility). External SDR feeds IQ to SoC, with proposed streaming FPGA FFT and CFAR, RISC-V control/classification/scheduler. Hardware port not yet performed.
