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
- `evaluation/`: metrics wrapper.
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
