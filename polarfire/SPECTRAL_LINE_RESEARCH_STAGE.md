# Spectral-line plus broadband source-model experiment

## Motivation and provenance
GNU Radio gr-inspector uses a staged detector then band-aware signal separator architecture (https://gnuradio.github.io/gr-inspector/). This code does NOT port gr-inspector; it implements an original exploratory stationary-line extractor based on spectral contrast, with a time-only fallback.

## Model and limitations
The test synthesizes a constant-frequency complex sinusoid plus a broadband multitone. For a stationary sinusoid, STFT magnitude concentrates near one frequency row over consecutive frames. A spectral line can be identified using local power ratio P(f,t)/median(P(f+-2..4,t)). Candidate line pixels within one FFT bin are removed from the broadband CFAR pixel group, conserving the original detected pixels.

This is not a full matched-filter estimator or sample-level cancellation. Cochannel emitters and hopping within a packet cannot be guaranteed separable. The method will miss tones if local contrast is poor, and might spuriously split isolated multitone signals. No oracle labels or clean-source STFT enter reconstruction. The previous benchmark's retrospective oracle shares are purely diagnostic, and the same 60-trial scenes are exploratory, not held out from development.

## Run
`test_spectral_line_separation` then `run('evaluation/run_spectral_line_benchmark.m')`. The script saves `evaluation/spectral_line_benchmark_results.mat` with per-trial metrics, bootstrap paired comparison vs edge_guarded.

## Next experiment after review
Use independent scenes, frequency drift/CFO, multitone false-line controls, and a calibrated noise false-alarm rate before promotion to production.
