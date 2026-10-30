# PolarFire: Hidden Dynamics Change Audit

## Why it exists

The original topology-grid tracker conditions each model's location posterior
on its OWN entire observation history. Adding `fixedShare` to the model
weights alone does not transfer location beliefs on a model change. A
previously unlikely model may revive with a stale position. We now compare
that approximation with an **exact joint (model, channel) finite-state HMM**
that transfers the full state distribution when changing models.

The exact switch filter carries joint probabilities `joint(model,channel)`.
At each slot it:

1. Transitions from old to new model with `S_ij=(1-share)*1{i=j}+share/M`;
2. Carries the channel's existing state to the new model;
3. Evolves the channel using the new model's transition matrix;
4. Scores the chosen channel with the ACTUAL IQ-derived CFAR bit;
5. Updates and normalizes the joint posterior.

This is *not* a Gaussian interacting-multiple-model (IMM) approximation.
It is the exact forward recursion of a finite-state switching HMM, within
its assumed candidate family and switching probability.

## Run

```matlab
cd('/home/perlin/Documents/projects/ISAC/polarfire')
addpath(genpath(pwd))
report = run_polarfire_regime_verification('quick');
% Only after successful quick suite:
report = run_polarfire_regime_verification('full');
```

Quick: 4 changes x 3 independent scenes x 140 slots x 9 policies.
Full: 4 changes x 12 independent scenes x 240 slots x 9 policies.
All variants see paired pregenerated noisy IQ when sensing same slot/channel.
The switch boundary and ground-truth channel are evaluation-only.

Tests:
- Duration units / 1536 samples.
- Existing 3^3-state enumeration for fixed-model HMM.
- New exhaustive enumeration of model-state switching over two transitions.
- Zero-switch reduction to original Bayesian model averaging.
- Correctly constructed regime boundary, transition directions and constant
  channel when a clockwise hopper becomes stationary.
- Policy order invariance and paired IQ reproducibility.
- Calibration detection consistency and standard memory preflight.

The benchmark uses these truth modes:
- `ring_to_static`
- `reverse_to_ring`
- `static_to_reverse`
- `ring_to_iid` (negative control: second half inherently unpredictable)

Three-stage yields are `meanPre`, `meanPostEarly`, `meanPostLate`.
`postCI95` is a **descriptive** across-scene normal approximation. With only
3 seeds, it is not evidence of statistical superiority.

## Policy ablations

- `topology_bayes` no share, no epsilon.
- `topology_eps05` no share, 5% randomized exploration.
- `topology_share01` weight-only share 1%, exploration 5% (original).
- `topology_share01_noeps`, `topology_share03_noeps` weight-only share,
  NO exploration; isolate the share parameter.
- `switch01_noeps`, `switch03_noeps` exact HMM switch 1%/3%, NO exploration.
- `switch01_eps05` exact HMM switch 1%, exploration 5%.
- `random` random baseline.

The exact switch filter is mathematically valid but NOT automatically best.
Its model-switching rate remains assumed and its family excludes irregular
bursts, multi-emitter events, and variable per-channel detection sensitivity.
No RF waveform demixing has been introduced.

## References

Blom & Bar-Shalom (1988), *The interacting multiple model algorithm for
systems with Markovian switching coefficients*, IEEE TAC,
DOI 10.1109/9.1299. Switching model-state transfer motivation.

Herbster & Warmuth (1998), *Tracking the Best Expert*, Machine Learning,
DOI 10.1023/A:1007424614876. Fixed-share tracking of changing experts.

Adams & MacKay (2007), *Bayesian Online Changepoint Detection*,
arXiv:0710.3742. Potential future extension for unknown switching hazard.

All MATLAB newly added tests require execution on the user's MATLAB machine.
