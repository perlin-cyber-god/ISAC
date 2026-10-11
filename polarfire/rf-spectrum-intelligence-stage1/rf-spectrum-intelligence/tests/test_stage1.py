"""Stage 1 definition-of-done checks. Run: python tests/test_stage1.py  (or pytest)."""
import sys, tempfile, filecmp
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from rfsi.config import ScanConfig
from rfsi.runner import replay, scan
from rfsi.scanplan import make_slices
from rfsi.sources import Emitter, SyntheticSource

CFG = ScanConfig(start_hz=118e6, stop_hz=137e6)
NOISE = -50.0


def test_scan_plan_covers_band():
    c = make_slices(CFG)
    half = CFG.usable_span_hz / 2
    assert c[0] - half <= CFG.start_hz + 1 and c[-1] + half >= CFG.stop_hz - 1
    assert np.all(np.diff(c) <= CFG.usable_span_hz)          # no gaps between usable spans


def test_known_emitters_detected_and_located():
    ems = [Emitter(121.5e6, 0, -35), Emitter(125.1e6, 12e3, -38),
           Emitter(131.0e6, 0, -36, period_s=0.5, duty=0.3)]      # bursty
    src = SyntheticSource(CFG.sample_rate, ems, NOISE, seed=1)
    cands, _, stats = scan(src, CFG, sweeps=3)
    for e in ems:
        hit = [c for c in cands if abs(c.freq_hz - e.freq_hz) < 15e3]
        assert hit, f"missed {e}"
        assert min(abs(c.freq_hz - e.freq_hz) for c in hit) < 5e3
    # nothing far from any emitter
    for c in cands:
        assert min(abs(c.freq_hz - e.freq_hz) for e in ems) < 30e3, c


def test_noise_only_false_alarms_low():
    src = SyntheticSource(CFG.sample_rate, [], NOISE, seed=2)
    cands, _, stats = scan(src, CFG, sweeps=20)
    n_visits = stats["slices"] * 20
    assert len(cands) / n_visits < 0.02, (len(cands), n_visits)   # < 2% of visits raise a candidate


def test_replay_reproducible():
    ems = [Emitter(124.0e6, 0, -40)]
    src = SyntheticSource(CFG.sample_rate, ems, NOISE, seed=3)
    with tempfile.TemporaryDirectory() as d:
        live, _, _ = scan(src, CFG, sweeps=2, out_dir=d)
        r1, r2 = replay(d), replay(d)
        assert [c.to_dict() for c in live] == [c.to_dict() for c in r1] == [c.to_dict() for c in r2]


def detection_curve():
    """Documented detection level: Pd vs per-sample signal power (tone & 12 kHz FM-like)."""
    print("emitter  power_dBFS  wideband_SNR  Pd(30 visits)")
    for kind, bw in (("tone", 0), ("12kHz", 12e3)):
        for p in (-85, -80, -75, -70, -65, -60, -50):
            hits = 0
            for s in range(30):
                src = SyntheticSource(CFG.sample_rate, [Emitter(124.2e6, bw, p)], NOISE, seed=100 + s)
                cfg = ScanConfig(start_hz=123.5e6, stop_hz=124.5e6)
                cands, _, _ = scan(src, cfg, sweeps=1)
                hits += any(abs(c.freq_hz - 124.2e6) < 15e3 for c in cands)
            print(f"{kind:7s}  {p:9d}  {p - NOISE:+6.0f} dB  {hits/30:.2f}")


if __name__ == "__main__":
    for name, fn in list(globals().items()):
        if name.startswith("test_"):
            fn(); print("PASS", name)
    detection_curve()
