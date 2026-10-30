# PolarFire: Behavior-adaptive Bayesian scheduler validation

## Why
The full 12-seed MATLAB benchmark showed strongly scenario-dependent scheduling:
- Ring topology: fixed 60%-hop clockwise prior 68.65% detection yield, random 12.36%.
- Static emitter: structured learning 92.22%, fixed clockwise prior 12.99%.
- IID hopping: all strategies near chance, as expected.

A single robust tracker must not be told the true movement model. This package
adds four *experimental* `topology_*` policies. Candidate models include
stationary, independent hopping, four clockwise rates, and four reverse rates.
All candidate transition matrices are hypotheses defined before observing the
scene. They do not depend on the evaluation truth matrix.

`topology_bayes`: standard Bayesian model averaging, no random exploration.
`topology_eps05`: standard Bayesian model averaging, 5% actual exploration.
`topology_share01`: 5% exploration plus 1% fixed-share weight mixing each step,
  for recovery from a strongly disfavored transition hypothesis.
`topology_fwd_only`: ablation with no counterclockwise candidates.

This is HMM model averaging over *hand-specified motion hypotheses*, NOT
unrestricted discovery of an unknown channel topology. The `oracle_transition`
control uses the true transition matrix strictly for scoring an information
upper diagnostic, and must never be selected as a deployable model.

## Run on Linux MATLAB

```
cd('/home/perlin/Documents/projects/ISAC/polarfire')
addpath(genpath(pwd))
report = run_polarfire_topology_verification('quick');
```

Quick: 4 scenarios x 3 seeds x 100 slots x 12 policies, with regression tests.
Full: 4 scenarios x 12 seeds x 240 slots x 12 policies.

```
report = run_polarfire_topology_verification('full');
```

Results: evaluation/e2e_outputs/e2e_topology_{summary.csv,trials.csv,audit.mat}.
The MAT file stores one model-family-weight trajectory per topology policy and
scenario (first scene only). Family posterior columns are ordered [static, iid,
clockwise, reverse]. Detector calibration uses a separately seeded IQ dataset.

## Scientific caveats
- The synthetic benchmark still assumes one emitter each slot, eight channels,
  1.536-ms 1MHz IQ records, a 2ms slot, and the original classifier/detector.
- The candidate list contains the true *family* for each audited scenario; it
  is not a completely unknown transition matrix estimator.
- Performance depends on how often the active channel is detected. The 1% share
  and 5% exploration coefficients are hypotheses, not optimized parameters.
- All policies get the same per-(slot,channel) IQ observations, never future
  truth; the policy's own action history differs as it should.
- A numerical reference implementation can test the update equations but cannot
  replace running MATLAB on the complete IQ/CFAR pipeline.
- No MATLAB execution is possible in the artifact construction environment;
  the regression and benchmark need to be run on the user's machine.

## Research context
Multiple-model filters for maneuvering-target tracking are surveyed in:
Li & Jilkov, "Survey of Maneuvering Target Tracking. Part V: Multiple-Model
Methods," IEEE Trans. AES (2005), doi:10.1109/TAES.2005.1561886.

The experimental 1%-share policy is motivated by fixed-share expert tracking,
but our implementation mixes *model prior weights before each observation*
and retains distinct state filters. It is a parallel HMM-bank heuristic,
**not** a complete interacting multiple-model (IMM) filter and **not** the
fixed-share algorithm exactly as analyzed in online learning.
For background, see Mourtada and Maillard, "Efficient Tracking of a Growing
Number of Experts," 2017: https://proceedings.mlr.press/v76/mourtada17a.html

## Independent abstract-detector reference (NOT MATLAB)

```
python3 analysis/test_reference_topology_math.py
python3 analysis/reference_topology_audit.py
python3 analysis/verify_topology_release.py
```

The first checks the forward-filter evidence against exhaustive enumeration.
The second compares 70 seeded 180-slot trajectories for each stationary
behavior scenario, and 40 seeded trajectories for each mid-run regime-change
scenario, using Bernoulli detections independent of MATLAB waveform generation.
The regime-change tests are independent Python reference cases only; the
end-to-end MATLAB audit currently includes four fixed-behavior scenarios. The third
checks source-file interfaces and test registrations. See
`analysis/reference_topology_summary.csv` for the measured reference rates.
