# PolarFire MATLAB — literature-grounded NMF reconstruction benchmark

## Why we are doing this
The edge-guarded method preserved isolated bursts, but reconstructed only 5% of frequency-separated simultaneous scenes at 12 dB and 0% co-channel simultaneous scenes. Instead of adjusting another threshold without a model, this stage evaluates **nonnegative matrix factorization** (NMF) of the observed STFT power.

## Research grounding
- D. D. Lee and H. S. Seung, *Algorithms for Non-negative Matrix Factorization*, NeurIPS 2000: KL-divergence multiplicative updates. https://papers.nips.cc/paper_files/paper/2000/hash/f9d1152547c0bde01830b7e8bd60024c-Abstract.html
- GNU Radio `gr-inspector`: distinct detector, signal separator and OFDM estimation stages. https://github.com/gnuradio/gr-inspector

Our code independently implements the standard KL multiplicative updates in MATLAB. It does not reproduce or copy `gr-inspector` and it is not a validated RF source-separation algorithm.

## MATLAB commands
```matlab
cd('/home/perlin/Documents/projects/ISAC/polarfire')
test_nmf_reconstruction
run('evaluation/run_nmf_reconstruction_benchmark.m')
```
Results: `evaluation/nmf_reconstruction_benchmark_results.mat`.

## Algorithm
1. Obtain the OS-CFAR mask from a **noisy mixture only**.
2. Keep legacy time-only groups as initial candidates.
3. Within each candidate, subtract a median frequency-bin background estimate from its local observed STFT power, then estimate W,H >= 0 such that V ~= W H with KL-divergence NMF.
4. Compare rank-1 and rank-2 relative Frobenius errors. Require substantial improvement (0.12) and peak separation (100 kHz) before splitting.
5. Assign **only original CFAR pixels** to one of the two factors. Preserve all pixels and forbid empty groups.
6. Score with the exact same held-out synthetic IQ trials used by the earlier edge-guarded benchmark. Ground-truth per-source STFTs are used only in scoring.

## Predeclared exploratory parameters
rank=2, 80 KL updates, minimum factor frequency-peak separation=100 kHz, rank improvement>=0.12, minimum six pixels per subgroup. These are *initial exploratory parameters*, not parameters validated on an unseen holdout.

## What to watch for
- False splitting of isolated signals: NMF may factor different parts of **one** broadband emission.
- Failure to separate truly co-channel signals: a nonnegative spectrogram does not necessarily provide identifiable sources.
- Spectral frequency resolution, temporal activations, NMF seed and iterations, KL convergence.
- Time-only grouping's inability to separate two transmitters remains the control.
- At most 60 paired scenes per condition per SNR; intervals require larger independent testing before final claims.

## Current limitations
- Signal identities are not inferred, only candidate pixel groups.
- Uses **batch STFT** and a whole-record median background; no causal streaming claim.
- The strict-score metric uses retrospective clean-source power shares and is a diagnostic, not deployable classification.
- Code has NOT been executed in MATLAB in this environment. An archive integrity test and static source checks were completed. Do not infer better performance until the experiment is run.
