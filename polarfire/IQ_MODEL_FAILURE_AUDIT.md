# IQ tone model: failure audit

Run `test_iq_model_audit_smoke` and `run('evaluation/run_iq_model_failure_audit.m')` from the PolarFire project directory.

Why: In the preceding 60-trial benchmark, the IQ least-squares model produced zero strict reconstructions for separated-simultaneous sources at both 6 and 12 dB. This is an *audit*, not an attempt to change the algorithm without evidence.

The audit reproduces the five scenarios with new random seeds (40 trials per scenario and SNR). It records: number of candidates attempted and accepted, rejections by coherence/pixels/residual width, best estimated coherence and frequency, and a **retrospective oracle-window** fit for the known simulated narrowband emitter. A high oracle fit paired with low algorithm fit suggests window localization or estimator/model mismatch; a low oracle fit suggests the energy fraction/model itself cannot meet the coherence gate. Oracle statistics never influence any detection or grouping.

**Caveat**: The generator `make_hopping_tone` currently produces a stationary single sinusoid over its 1-ms burst, not a frequency-hopping trajectory *within* the burst. All numbers describe this narrow synthetic model, not real-world RF emitter separation. Metrics from prior research-guided grouping benchmarks rely on clean-source STFT power solely for evaluation and cannot establish source identification.

Next decision: If the oracle-window model succeeds but receiver-window model fails, study event localization and model fitting on data-selected local intervals; if both fail, study a signal model that admits interference and nonstationarity (e.g. band-limited filtering, robust sinusoidal regression with appropriate noise/noise-plus-interference statistics). Don't tune acceptance thresholds on the same test observations.
