# PolarFire IQ physical-recovery audit (exploratory)

Execute `run('evaluation/run_iq_physical_recovery_audit.m')` from the `polarfire` project root. This independent-seed audit evaluates the *existing, unchanged* `iq_tone_localized_groups` estimator, with 40 records per scenario at 6 and 12 dB. It is intended to determine whether high strict CFAR-pixel reconstruction represents genuine signal recovery.

Model: `x = broadband + finite-duration complex sinusoid (or linear-frequency drift) + AWGN`. The blind estimator receives `x`, the observed STFT and observed CFAR mask only. The synthesized source arrays are retained outside the estimator and used only to compute diagnostics after the estimate is returned.

Reported quantities:
- **Fit and split**: percentage of records where the estimator searches a candidate and where it accepts a split.
- **Coherence**: its maximum held-out stationary-tone coherence score.
- **Frequency error**: difference between fitted frequency and true tone's mean instantaneous frequency, in Hz. For drift this is NOT proof of chirp tracking.
- **Time IoU**: intersection over union of the selected IQ fit window and the simulated tone-active window.
- **Tone error improvement (dB)**: `10log10(||s_tone||^2 / ||s_tone - s_hat||^2)`. Positive is better than estimating no tone. This measures reconstruction only on the selected window; it is *not* a deployable cancellation performance metric.
- **Broadband damage**: `||s_hat - s_tone||^2 / ||s_broadband||^2`, which includes missed tone energy as well as leaked broadband energy; interpret with the tone improvement and time IoU.
- **Residual NMSE**: `10log10(||x-s_hat-s_broadband||^2 / ||s_broadband||^2)`; includes irreducible AWGN. Lower is better.
- **Isolated false extraction**: tone-like estimated energy relative to actual broadband power.

**Caveats:** IQ-fit windows may cover only part of the true emitter. This deliberately exposes model mismatch. The experiment is separate from the previous source-attribution scoring. The existing estimator may be adequate for binary pixel partitioning but inadequate for waveform recovery. Conditions are synthetic, do not represent actual WiFi-standard packets or independent RF hardware measurements. No paper or prior source guarantees separation from one antenna under arbitrary co-channel mixtures.
