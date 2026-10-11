"""First-pass adaptive detector. Results are CANDIDATES, not confirmed transmissions.

Per visit (frames x bins of PSD dB):
  baseline(f)  = median over time, then median filter across frequency  (robust, signal-tolerant)
  sigma        = 1.4826 * MAD of residuals                              (robust noise spread)
  margin       = max(min_margin_db, k_sigma * sigma)
  hit(t, f)    = psd(t, f) > baseline(f) + margin
  candidate    = contiguous bins that are hit in >= min_hit_frames frames, >= min_width_bins wide
DC bins and bins outside the usable span are never reported.
"""
from __future__ import annotations

from dataclasses import asdict, dataclass

import numpy as np
from scipy.ndimage import median_filter

from .config import ScanConfig


@dataclass
class Candidate:
    t: float
    slice_center_hz: float
    freq_hz: float
    bandwidth_hz: float
    peak_db_above_baseline: float
    baseline_db: float
    margin_db: float
    hit_fraction: float      # fraction of frames in which the region was above threshold
    state: str = "candidate"

    def to_dict(self) -> dict:
        return asdict(self)


def estimate_baseline(frames_db: np.ndarray, cfg: ScanConfig) -> tuple[np.ndarray, float]:
    w = int(cfg.baseline_window_hz / cfg.bin_hz) | 1
    w = max(31, min(w, frames_db.shape[1] // 2 * 2 - 1))
    base = median_filter(np.median(frames_db, axis=0), size=w, mode="nearest")
    resid = frames_db - base
    sigma = 1.4826 * np.median(np.abs(resid - np.median(resid)))
    return base, float(sigma)


def detect(frames_db: np.ndarray, center_hz: float, t: float, cfg: ScanConfig) -> list[Candidate]:
    n = frames_db.shape[1]
    freqs = center_hz + np.fft.fftshift(np.fft.fftfreq(n, 1.0 / cfg.sample_rate))
    base, sigma = estimate_baseline(frames_db, cfg)
    margin = max(cfg.min_margin_db, cfg.k_sigma * sigma)

    hits = (frames_db - base) > margin                       # (F, N)
    valid = np.abs(freqs - center_hz) <= cfg.usable_span_hz / 2
    valid &= np.abs(np.arange(n) - n // 2) > cfg.dc_mask_bins
    hit_count = hits.sum(axis=0)
    persistent = (hit_count >= cfg.min_hit_frames) & valid

    out: list[Candidate] = []
    idx = np.flatnonzero(persistent)
    if idx.size == 0:
        return out
    # group contiguous bins (allow a 1-bin gap)
    groups = np.split(idx, np.flatnonzero(np.diff(idx) > 2) + 1)
    resid_mean = np.mean(frames_db - base, axis=0)
    for g in groups:
        if g.size < cfg.min_width_bins:
            continue
        lin = 10 ** (resid_mean[g] / 10)
        f0 = float(np.sum(freqs[g] * lin) / np.sum(lin))
        out.append(Candidate(
            t=t, slice_center_hz=center_hz, freq_hz=f0,
            bandwidth_hz=float(g.size * cfg.bin_hz),
            peak_db_above_baseline=float(np.max(frames_db[:, g] - base[g])),
            baseline_db=float(np.median(base[g])), margin_db=float(margin),
            hit_fraction=float(hit_count[g].max() / frames_db.shape[0]),
        ))
    return out
