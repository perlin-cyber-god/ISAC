# Critical memory exhaustion fix — October 24, 2026

Root cause: `pf_e2e_generate_record.m` passed `nSig=round(0.00105*Fs)=1050` to waveform generators whose `dur` argument is in **seconds**. Each generator then computed `round(dur*Fs)`, attempting to allocate 1,050,000,000 samples instead of 1,050. `make_wifi_like` loops over 32 carriers, making the problem especially severe.

Correction: pass `sigDuration=1.05e-3` to waveform generators, assert correct output length, and add `test_e2e_waveform_lengths` plus per-class checks in the smoke test. No detector or scheduler logic has been changed.

**First run:** `test_e2e_waveform_lengths` in a freshly restarted MATLAB. Only after it passes run `run_e2e_smoke_and_demo` (18 slots only). If MATLAB remains memory constrained do not continue.

The ZIP was statically checked and CRC verified, not executed in MATLAB.
