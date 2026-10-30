# End-to-end scheduling validation: paired multiseed stage

The existing 120-slot E2E run is operational and memory stable after correcting waveform units. This stage adds **accounting** and **repeatability**, not a new scheduler algorithm.

## Running

```matlab
cd('/home/perlin/Documents/projects/ISAC/polarfire')
addpath(genpath(pwd))
test_e2e_metrics_conservation
report = run_e2e_multiseed_validation('nSeeds',5,'nSlots',120);
```

Start with 2 seeds if concerned about runtime. Each run prints a compact per-policy result. No plots or individual run MAT files are generated during batch operation, and a 5 GiB minimum available-RAM check remains active.

Files saved in `evaluation/e2e_outputs/`: `e2e_multiseed_trials.csv`, `e2e_multiseed_summary.csv`, `e2e_multiseed_results.mat`.

`selectionRate` measures choosing the truly active channel. `detectionYield` measures a correct detection per time slot. `conditionalPd` measures detection given the selected channel was active. `conditionalPfa` measures a false report given the selected channel was inactive. Truth is used to score results **after** scheduler observation/update; it is not used by `scheduler_choose_v2` or `scheduler_update_v2`.

Each seed uses the same IQ bank for every policy, and a fresh bank across seeds. A normal-approximation paired CI is descriptive with 5 seeds; increase seed count for stable inference.

Limitations: single emitter per slot; synthetic modulation; assumed scheduler observation likelihoods; conditional class accuracy may be based on very few hits. Do not interpret the oracle selection rate of 100% as achievable without truth.
