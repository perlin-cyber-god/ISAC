# PolarFire: deeper scheduler bottleneck audit (2026-10-24)

**Working objective:** fully simulate and verify the RF sensing/classification/adaptive-scheduling loop in MATLAB. No FPGA or hardware work is required.

## Fastest safe run

Extract the **entire** ZIP to `/home/perlin/Documents/projects/ISAC/polarfire` (the ZIP itself has a top-level `polarfire/` directory). Use a fresh MATLAB session:

```matlab
cd('/home/perlin/Documents/projects/ISAC/polarfire')
addpath(genpath(pwd))
report = run_polarfire_deep_diagnostics('quick');
```

Quick: regression checks, an independent detector calibration, **3 ring-hopping + 3 IID-hopping IQ scenes**, **80 slots per scene**, 11 sensing policies on **paired IQ recordings**. Includes policy-order reproducibility and direct observation equivalence checks. A single file has all outputs:

- `evaluation/e2e_outputs/e2e_deep_audit_trials.csv`
- `evaluation/e2e_outputs/e2e_deep_audit_summary.csv`
- `evaluation/e2e_outputs/e2e_deep_audit.mat`

For deeper validation **after quick passes**:

```matlab
report = run_polarfire_deep_diagnostics('full');
```

Full: 12 seeds × 240 slots for **ring**, **IID**, and **static** environments (36 scenes, 11 policies each); independent detector calibration (480 active, 480 noise examples). ~45 MiB raw IQ records per scene plus MATLAB overhead. Memory safeguards remain enabled. Runs are sequential, not a giant concatenated IQ tensor. For manual custom runs:

```matlab
report = run_e2e_scheduler_bottleneck_audit('nSeeds',6,'nSlots',120,'scenarios',{'ring','iid'});
```

**Do not run the full configuration before the quick checks pass.**  MAT-file output and CSV results from previously completed experiments are not overwritten during internal per-policy runs (`saveOutputs=false`). The audit report itself uses distinct filenames.

## Competing hypotheses and ablation policies

| Policy | Knowledge and purpose |
|---|---|
| roundrobin / random | Reference policies |
| legacy_em | Original `Pd=.70`, `Pfa=.01`, 64 pseudocounts/row |
| calibrated_em | Calibrated binary sensor model, original strong uniform transition prior |
| em_lowprior | Fully unknown transition matrix but 0.05 pseudocount per entry |
| em_lowprior_eps | Same as above, **actual** 15% epsilon-greedy random exploration |
| structured_prior | **Assumes clockwise topology** and 60% move rate; not told true 72% |
| structured_learning | Clockwise-biased positive Dirichlet prior; online EM updates |
| oracle_transition | **Diagnostic-only**: receives true environment transition matrix, *not true states* |
| oracle_old_sensor | Same known transition matrix, deliberately wrong Pd/Pfa |
| ring_grid | Experimental online Bayesian model averaging of ring hop probabilities [.05,.20,.35,.50,.65,.80,.95]; 5% actual exploration |

The oracle transition models are an **ablation control only**, not valid deployable schedulers. The structure-informed and grid models **assume the clockwise ring topology**; they are also not universal spectrum trackers. The IID negative control will reveal what happens when that assumption is false. The 'static' negative control tests an entirely different persistence regime.

## Why these tests exist

1. With `8` channels, a full transition matrix has `64` parameters (`56` degrees of freedom). Sparse one-channel-at-a-time observations weakly identify these parameters; a 64-count/row uniform Dirichlet prior overwhelms them at 60–120 sensing slots.
2. The original `fixed` "exploration" score `(1-epsilon)*belief + epsilon*uniform` leaves the argmax exactly unchanged for any epsilon < 1. It never performs randomized exploration. The explicit `epsilon` mode fixes this without changing previous experiments.
3. Propagation at 2-ms increments clips `dt/dwell` at `1`, so changing 0.75ms to 2ms alone does **not** change ordinary interslot predictions. Only the initial half-slot (and otherwise shorter intervals) are affected.
4. When the learned transition matrix is fully uniform, `belief * T` is uniform *after each full transition*, destroying past sensor evidence; calibrating Pd/Pfa cannot solve that alone.
5. An oracle-transition model helps isolate whether model learning, observation filtering, or action selection is limiting the system. The counterfactual active-channel IQ detector yield is an *evaluation-only* upper bound; the policy cannot see it.
6. For all predictive models, diagnostics record negative log probability assigned **before observation** to the withheld true state and the mean absolute transition-matrix error. Truth is never used to choose a channel or update a model, except in the explicitly marked oracle-transition control.

## Independent tests actually run in the assistant's environment

These are **not MATLAB runs**. They are tests of independently implemented probability mechanics with synthetic Bernoulli detector outcomes, not actual IQ/CFAR signals. They were executed in the assistant's Python environment:

- `python3 analysis/reference_scheduler_audit.py --seeds 200 --slots 120`: **200 paired trajectories of 120 steps** each for ring, IID and static environments. 9 policies; machine-readable results in `analysis/reference_results.csv` and `reference_summary.csv`.
- `python3 analysis/test_em_math.py`: compared the forward-backward expected transition counts against an exhaustive **648-path enumeration**, max difference **4.44e-16**.
- 1,000 independent argmax tests confirmed that uniform score mixing cannot produce exploratory decisions.
- Norm and Bayes-posterior invariant checks passed for random beliefs.

Mean yields on 200 abstract-detector ring scenes: random **12.31%**, uniform-transition predictor **12.33%**, structure-informed 60%-move predictor **66.89%**, grid model **61.26%**, oracle true-transition predictor **67.09%**. These **do not predict exact MATLAB results** and cannot establish real-world RF performance. For IID-hopping scenes all these policies were about 12–13%, showing the gains are *pattern-dependent*.

## Novel implementation and research context

- HMM filtering and scaled forward-backward method: L. R. Rabiner, *A tutorial on hidden Markov models and selected applications in speech recognition*, **Proceedings of the IEEE** (1989). https://www.fceia.unr.edu.ar/prodivoz/Rabiner_1989.pdf
- Cognitive radio sensing is a partially observable control task: Ahmad, Liu, Javidi, Zhao & Krishnamachari, *Optimality of Myopic Sensing in Multi-Channel Opportunistic Access*, preprint 2008: https://arxiv.org/abs/0811.0637 (note: their independent channel assumptions differ from our single active ring model).
- Bayesian model averaging of competing parameter hypotheses: Hinne et al., *A Conceptual Introduction to Bayesian Model Averaging*, **Advances in Methods and Practices in Psychological Science** (2020), https://doi.org/10.1177/2515245919898657 . The `ring_grid` prototype applies the general model-weighting idea to a small discrete set of hop probabilities, not the paper's specific application.
- Exploring before exploiting when unknown Markov dynamics matter: Jiang et al., *Online Restless Bandits with Unobserved States*, **ICML 2023**, https://proceedings.mlr.press/v202/jiang23d.html (their theoretical setting also differs; no regret theorem is claimed for this implementation).

## Verification status

- **Executed:** Python abstract policy study, Bayesian posterior checks, exact-enumeration HMM test, static source/required-file checks, full archive integrity check.
- **Not executed:** MATLAB runtime for the *new* function variants; the user's previous MATLAB logs established the baseline 120-slot and calibration suites.
- **Important:** strong improvements from an assumed clockwise topology do not establish that the transition structure can be discovered automatically, nor that the algorithm generalizes beyond the simulator. Evaluate IID/static controls and eventually unseen hopping topologies.

If any MATLAB assertion fails, send the exact error and line number plus the output of `which run_polarfire_deep_diagnostics -all` to verify that the updated files are on MATLAB's search path.
