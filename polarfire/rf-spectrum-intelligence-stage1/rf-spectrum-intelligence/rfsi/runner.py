"""Scan loop + replay. Live and replay share one detector path so results are comparable."""
from __future__ import annotations

import json
from pathlib import Path

import numpy as np

from .config import ScanConfig
from .detector import Candidate, detect
from .psd import psd_frame
from .scanplan import make_slices
from .sources import IQSource


def scan(source: IQSource, cfg: ScanConfig, sweeps: int, out_dir: str | Path | None = None):
    """Visit every slice `sweeps` times. Returns (candidates, visits, coverage_stats).

    Time is simulated here (t advances by dwell + retune_s). With real hardware, replace with
    wall-clock timestamps from the acquisition chain.
    """
    cfg.validate()
    centers = make_slices(cfg)
    n_per_frame = cfg.avg_ffts * cfg.fft_size
    frame_s = n_per_frame / cfg.sample_rate
    t = 0.0
    visits_frames, visits_meta, cands = [], [], []
    observing = 0.0
    for _ in range(sweeps):
        for c in centers:
            t += cfg.retune_s
            t_visit = t
            frames = []
            for _f in range(cfg.frames_per_visit):
                frames.append(psd_frame(source.read(float(c), n_per_frame, t), cfg))
                t += frame_s
            observing += cfg.frames_per_visit * frame_s
            frames = np.asarray(frames, dtype=np.float32)
            visits_frames.append(frames)
            visits_meta.append((t_visit, float(c)))
            cands += detect(frames, float(c), t_visit, cfg)
    stats = {
        "slices": int(len(centers)), "sweeps": sweeps, "total_time_s": t,
        "observing_time_s": observing, "retune_overhead_fraction": 1 - observing / t,
        "sweep_period_s": t / sweeps,   # revisit interval of any one slice
    }
    if out_dir:
        save_run(out_dir, cfg, visits_frames, visits_meta, cands, stats)
    return cands, (visits_frames, visits_meta), stats


def save_run(out_dir, cfg, frames, meta, cands, stats):
    d = Path(out_dir)
    d.mkdir(parents=True, exist_ok=True)
    (d / "config.json").write_text(cfg.to_json())
    np.savez_compressed(d / "psd.npz", frames=np.asarray(frames),
                        t=np.array([m[0] for m in meta]), center=np.array([m[1] for m in meta]))
    with open(d / "candidates.jsonl", "w") as fh:
        for c in cands:
            fh.write(json.dumps(c.to_dict(), sort_keys=True) + "\n")
    (d / "stats.json").write_text(json.dumps(stats, indent=2, sort_keys=True))


def replay(run_dir: str | Path, cfg: ScanConfig | None = None) -> list[Candidate]:
    """Re-run detection on saved PSD frames. Pass a modified cfg to test detector settings."""
    d = Path(run_dir)
    cfg = cfg or ScanConfig.from_json((d / "config.json").read_text())
    z = np.load(d / "psd.npz")
    cands: list[Candidate] = []
    for frames, t, c in zip(z["frames"], z["t"], z["center"]):
        cands += detect(frames, float(c), float(t), cfg)
    return cands
