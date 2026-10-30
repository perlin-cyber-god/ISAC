# RF Spectrum Intelligence — modular MATLAB refactor

## Run
Open this folder in MATLAB and run `main.m`. It adds project subfolders to the path and executes the blocks in order. The block scripts intentionally share the main script workspace, so their variables remain available to later blocks.

## Structure
- `config.m`: common simulation settings.
- `signal_generation/`: synthetic waveform generators and scene construction.
- `detection/`: STFT, CA-CFAR, connected-region grouping.
- `features/`: burst feature extraction.
- `classification/`: training, validation, and classification.
- `scheduling/`: receiver continuity, TDOA demonstration, adaptive scheduler experiments.
- `evaluation/`: metrics wrapper, multi-seed validation (`run_multiseed_validation.m`), dwell-sensitivity study (`run_dwell_sensitivity.m`). `validate_dwell_estimator.m` is deprecated/invalid (see `PROGRESS_LOG.md`).
- `utils/`: transition-model and shared helper functions.
- `visualization/`: plotting entry point notes; plots remain beside the relevant processing block to preserve ordering.
- `blocks/`: reserved for future extraction into smaller pure functions.

## Important caveats retained from the source
1. The noise power uses a `5e12` scale factor and is not a calibrated receiver-noise model.
2. CFAR empirical false-alarm rate must be checked against the design target.
3. The classifier's reported holdout accuracy is only on synthetic data.
4. The TDOA section generates a jitter distribution independently of the number of jointly detected hops; it is illustrative, not end-to-end TDOA validation.
5. The adaptive scheduler's update path currently receives `detected && ~fa`, which leaks simulator ground truth about false alarms into the estimator. A real receiver only knows whether it observed a detection. Fix this before interpreting scheduler performance as deployable.
6. The original source explicitly states that its phase-6 numbers were not executed/verified during the prior revision. Re-run and validate in MATLAB.

This is a structural refactor of the supplied source, not a scientific validation or algorithm redesign.

## Update 2026-10-18: dwell handling
- `scheduler_init_v2(kind,nCh,pDet,pFA,dwellPrior,adaptDwell)`: dwell is now **frozen by default** at `dwellPrior` (0.75 ms); online dwell learning only runs when `adaptDwell=true`. The `DWELL TRACE` print is off unless `st.traceDwell=true`.
- `simulate_scheduler_v2(...,detStream,verboseTrace,schedOpts)`: optional `schedOpts.dwellPrior` / `.adaptDwell`. Old calls behave as before (frozen 0.75 ms).
- `run_dwell_sensitivity.m`: sweeps the assumed dwell (0.4-2.0 ms, true = 1.0 ms) plus an adaptive variant, paired against round-robin. Its 0.75 ms row must reproduce the main harness headline; writes `dwell_sensitivity_output.txt`.
- Not executed in the authoring environment (no MATLAB/Octave) -- run it and send back the output file.

## Update 2026-10-18 (later): dwell-effect ablation
- `scheduler_init_v2(...,learnTransitions,oracleTransition)` and matching `schedOpts` fields: `learnTransitions=false` freezes the transition matrix; `oracleTransition` seeds it (e.g. with the true matrix). Defaults reproduce old behaviour.
- `run_dwell_ablation.m` (flag `runDwellAblation` in `main.m`): C and D scenarios, dwell 0.4-3.0 ms x {uniform, learned, oracle} transitions, paired vs round-robin. Its `learned` column must reproduce `run_dwell_sensitivity.m`'s frozen rows. Writes `dwell_ablation_output.txt`.

## Update 2026-10-18 (late): learning diagnostic
- New option `transPseudo` (transition-count pseudocount, default 0.25) via `schedOpts`/`scheduler_init_v2`; `simulate_scheduler_v2` now also logs `finalTransitionCounts`.
- `run_learning_diagnostic.m` (flag `runLearningDiagnostic`): C/D at true dwell 1.0 ms, pseudocount {0.25,0.05,0.01} x {800,3200} hops, reporting gain vs round-robin, TV distance learned-vs-true matrix, and admitted transition events. Writes `learning_diagnostic_output.txt`.

## Update 2026-10-18 (evening): event-purity diagnostic
- New utils: `extract_transition_events_v2.m` (offline replica of the live transition gate + ground-truth purity labels, diagnosis only), `em_transition_estimate_v2.m` (hop-count-aware EM estimator, offline only, NOT in the scheduler), `tv_offdiag_v2.m` (off-diagonal TV distance to a true matrix).
- `run_event_purity.m` (flag `runEventPurity`): for C/D at true dwell, 800/3200 hops, reports purity of admitted events, row coverage, and TV distance of scheduler-own / admitted / pure-only / EM / uniform estimates on the learned-mode and oracle-mode detection streams. Writes `event_purity_output.txt`.

## Update 2026-10-18 (night): CFAR alpha fix + classifier retrain + OOD rejection
- `detection/run_cfar_detection.m`: alpha now uses N = 2*Nref total reference cells (old formula was a factor of 2 low; Pfa 6.4e-3 -> ~1e-4).
- `classification/generate_pipeline_training_set.m` (new): random scenes pushed through STFT -> CA-CFAR -> grouping -> features; labels by ground-truth overlap. Also returns per-class detection recall.
- `classification/train_classifier.m`: trains on pipeline-matched bursts (flag `useMatchedTraining`; `false` = old clean-signal training), tree capped at 7 splits, plus a nearest-neighbour novelty threshold (`oodThr`, `Ztr`, `oodMu`, `oodSd`).
- `classification/apply_classifier.m`: bursts beyond `oodThr` are labelled UNKNOWN.
- `evaluation/run_classifier_multiscene.m` (called from `main.m`): 100 fresh scenes with the chirp as OOD; prints detection recall, confusion matrix, rejection rates.
- Side effect: training no longer consumes the global RNG, so Part M's single-run table will differ slightly from earlier printouts (multi-seed harnesses are unaffected).
- NOT executed in the authoring environment (no MATLAB); behaviour was prototyped in a Python replica only.

## Update 2026-10-18 (night, later): persistence-only baseline
- `evaluation/run_persistence_baseline.m` (flag `runPersistenceBaseline`, default false): predictive scheduler with learned / frozen-uniform / frozen persistence-prior (0.50, 0.25) / frozen true transition matrix, vs round-robin, on C and D with paired CIs. Motivated by the exploration ablation (row coverage fell, continuity unchanged). Not executed (no MATLAB).

## Update 2026-10-18 (night, later still): shrinkage sweep
- `simulate_scheduler_v2` `schedOpts.priorMatrix` / `.priorStrength`: learning starts from counts = priorStrength*rownormalise(priorMatrix). Defaults reproduce old behaviour.
- `evaluation/run_shrinkage_sweep.m` (flag `runShrinkageSweep`): learned with flat prior row-mass {4,16,64} and with a persistence prior {4,16,64}, vs frozen-uniform and round-robin, on C and D. Not executed (no MATLAB).

## Update 2026-10-18 (night, final): shrinkage result + held-out confirmation
- Shrinkage sweep (user-run): learned with flat prior row-mass 64 beat frozen-uniform on both C (+4.3 pp) and D (+2.4 pp) and round-robin on both (+2.7, +14.7). Persistence priors did not help.
- `evaluation/run_shrinkage_confirm.m` (flag `runShrinkageConfirm`): fresh seeds, 40 trials, all 4 scenarios, rm in {4,64,128,256}. Primary test declared in advance: rm=64 minus frozen-uniform on C and D. Not executed.


## 2026-10-22 fresh EM headline re-baseline (pending MATLAB run)

The default predictive learner is now stream EM, with uniform prior row mass 64
(`transPseudo = 64/nCh`), refit every 100 actions for 2 EM iterations.
The original gate algorithm remains available by setting `learnMode='gate'`.
The historical 25-trial `run_multiseed_validation.m` explicitly pins gate
and row mass 4 so prior headline results can be reproduced.

Run `main.m` (at the end: `runHeadlineRebaseline=true`, `headlineTrials=40`).
The experiment is `evaluation/run_headline_em_rebaseline.m`, using fresh
seeds for emitter sequences and detection draws, all four schedulers over
A/B/C/D. Primary comparisons were declared in advance: predictive EM64
minus round-robin in C and D, paired Student-t 95% CIs. A and B are
secondary, and all CIs are unadjusted. The script saves raw per-trial data
and protocol metadata to `evaluation/headline_em_rebaseline_results.mat`.
These results have NOT been run in MATLAB or verified by this package.


## Oct 23 diagnostic follow-up

See `NEXT_EXPERIMENT_2026_10_23.md` for the corrected OFDM sweep reporting
and the experimental frequency-aware merger comparison. These scripts are
standalone and do not change the default end-to-end pipeline or scheduler.


## Dual-branch detector ablation
See `DUAL_BRANCH_EXPERIMENT.md` and run `evaluation/run_dual_branch_detector_ablation.m`. Independent noise calibration, paired signal evaluation, held-out noise controls.
