# Research stage: complex-IQ parametric tone model + broadband residual

Run `test_iq_tone_residual` then `run('evaluation/run_iq_tone_ls_benchmark.m')`.

The current structural benchmark compares all previous methods on the same paired seeds.
This is an **experimental source-blind** reconstruction method, not a proven independent-source separator.

## Mathematical model
For a candidate interval, the received samples are modeled as
`x[n] = a exp(j 2 pi f n/Fs) + r[n]`. A peak in the zero-padded periodogram
proposes `f`. Complex amplitude is fit by least squares on even-indexed
samples and evaluated on **held-out odd-indexed samples** through normalized
out-of-sample explained energy `1 - ||x_odd - a e(f)_odd||²/||x_odd||²`.
Only if the coherence exceeds a predeclared experimental threshold does the
code attempt to partition CFAR pixels near the estimated frequency; otherwise
the time-only result is unchanged. Pixel conservation is asserted.

This is a restricted parametric **single steady tone** model. It is not valid
for arbitrary multitone WiFi, OFDM, frequency-drifting tones, or nonstationary
hop patterns. Coherent multitone carriers may also pass this model; it is not
proof of two emitters. Group labels are determined without source or oracle
information. The clean individual sources are used *only* post-hoc in
benchmark attribution, which is not a physically realizable label oracle.

Research foundations: Rife & Boorstyn, *Single Tone Parameter Estimation from
Discrete-Time Observations*, IEEE Transactions on Information Theory 1974;
Fu & Kam, *MAP/ML Estimation of the Frequency and Phase of a Single Sinusoid
in Noise*, IEEE Transactions on Signal Processing, 2007;
Almoosawy et al., *Frequency Estimation of Single-Tone Sinusoids Under
Additive and Phase Noise*, IJACSA 2014 (open access), DOI 10.14569/IJACSA.2014.050916.
The code is our simplified implementation, not a paper replication.

Important evaluation limitations: 60 trials/condition/SNR is not adequate
for low false-alarm-rate proof; repeated benchmark seeds are development data;
strict clean-source STFT energy attributions are heuristic under coherent
mixtures; only matched 6/12 dB synthetic scenes are included. A production
candidate requires blinded heldout parameter/scene testing.
