# PolarFire End-to-End MATLAB V1

## Run

```matlab
cd('/home/perlin/Documents/projects/ISAC/polarfire')
test_polarfire_e2e
result = run_polarfire_end_to_end('nSlots',120,'seed',20261024);
```

The ZIP has `polarfire/` as its top-level directory. Add all subdirectories to MATLAB path as the runner automatically does. Outputs are saved in `evaluation/e2e_outputs/`.

## Architecture

Offline source generation makes a paired IQ recording for every (slot,channel), and independently trains a decision tree on synthetic labeled waveform features. At each simulated sensing action the selected scheduler tunes a channel, obtains the corresponding **complex noisy IQ recording**, computes an STFT, detects via **OS-CFAR**, groups surviving components into temporal events, extracts actual-IQ features, and predicts a class. The resulting observed detection boolean (including false positives) is fed to `scheduler_update_v2`; there are NO ground-truth detections used in the scheduler calls. Scheduler controls the next channel choice. Ground truth is consulted solely for post-hoc hits, false reports, and conditional classification accuracy.

Same IQ bank for each policy ensures paired comparisons. Includes round-robin, random, predictive. `predictive` is the existing Bayes/EM scheduler, with an assumed Pd=0.70 and Pfa=0.01 (not calibrated to detector here).

## Scope and honest limitations

- Exactly **one transmitter in one channel per time slot**. No simultaneous emitter separation claim. Retired groupers remain in project for research.
- A complete end-to-end **smoke baseline**, not a production-quality or statistically validated system.
- Synthetic source sequence is a simple Markov process. Actual sensing per slot is narrower than a fully asynchronous multichannel system.
- Classifier trained on separate synthetic examples, but not on pipeline-matched scene outputs; its accuracy must be evaluated and improved.
- OS-CFAR design Pfa is a **per-cell design parameter**, not achieved per-record false-event rate.
- Scheduler sensor likelihoods are approximate assumptions. Calibrate on held-out IQ then compare against actual conditional observation statistics.
- Classes are illustrative waveform types; names are not protocol identification.
- Class accuracy is conditional on true detections, not end-to-end recall.
- Output metrics can vary by RNG seed. Use several independent trajectories before drawing scheduler superiority conclusions.

## Follow-on milestones

1. Baseline smoke test and fixes in the integrated path; determine actual hit/false-event statistics.
2. Held-out calibration of detector Pd and Pfa, and multi-seed paired policy comparison with uncertainty.
3. Pipeline-matched classifier and novelty handling.
4. Add asynchronous multi-channel activity, concurrent sources, and preserve source-ambiguity flags; rigorously qualify reconstruction.
5. Full report and dashboards for end-to-end figures and ablations.
