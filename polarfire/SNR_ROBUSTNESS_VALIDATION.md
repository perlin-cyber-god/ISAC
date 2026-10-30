# PolarFire: SNR Robustness and Regime-Change Validation

The existing regime-change IQ/CFAR audit shows that weight-only fixed share (1%,
no forced exploration) is a competitive simple baseline. Exact switching HMM
was not consistently superior across motion changes. This release tests **whether
that advantage survives actual detector misses** and mismatched sensor
likelihoods rather than adding another scheduling heuristic.

## First command

```matlab
cd('/home/perlin/Documents/projects/ISAC/polarfire')
addpath(genpath(pwd))
report = run_polarfire_snr_verification('quick');
```

Once it passes:

```matlab
report = run_polarfire_snr_verification('full');
```

Quick: 2 SNR bands x 3 change scenarios x 3 independent seeds x 140 slots x
6 policies. Full: 3 SNR bands x 4 change scenarios x 2 hop rates x 6 seeds
x 240 slots x 6 policies. Both share pregenerated IQ across compared
policies and calibrate the detector on independent IQ for EACH SNR band.

Default end-to-end SNR range remains [8 12] dB. New options:

```matlab
result = run_polarfire_end_to_end('nSlots',120, ...
 'truthMode','ring_to_static','signalSNRDbRange',[0 4], ...
 'seed',914201,'makePlots',false);
cal = calibrate_e2e_observation_model('signalSNRDbRange',[0 4], ...
 'nActivePerClass',120,'nNoise',360);
```

## Outputs

`evaluation/e2e_outputs/e2e_snr_stress_trials.csv`
`evaluation/e2e_outputs/e2e_snr_stress_summary.csv`
`evaluation/e2e_outputs/e2e_snr_stress.mat`

Core metrics: whole/pre/post/early-post/late-post detection yield,
active-channel selection rate, detector Pd conditional on selecting an active
channel, false-report rate conditional on selecting an inactive channel,
classification accuracy conditional on true reports, and mean true-state
negative log-likelihood for each scheduler.

The observation model is a **single averaged binary detection likelihood**;
per-class calibration is reported separately. At low SNR it can be poorly
specified if different signal classes have different miss probabilities.
A `PolarFire:UninformativeDetector` error is raised if independently calibrated
Pd <= Pfa, rather than silently fabricating a useful sensor model. Increasing
CFAR sensitivity or explicitly modeling signal class would then be the next
scientific problem.

All SNR metadata (`truthSNRDb`) and scene transition boundaries are stored
for *evaluation only*, not passed to policy choose/update functions.

Prior regime-change results were only 3-seed estimates: no unique optimal
switching scheme has been statistically established.

## Verification boundaries

- Existing exhaustive HMM and switching-HMM math tests still included.
- New SNR-range test checks the generator, calibration, paired truth,
  policy selection under two SNRs, and invalid range rejection.
- New benchmark measures detection losses independently from channel-selection
  losses across multiple SNRs and scene behaviors.
- Static Python source assertions and original mathematical-reference checks
  can run outside MATLAB, but MATLAB IQ execution is still required.

No physical RF/FPGA hardware is included; this is MATLAB-only research code.
