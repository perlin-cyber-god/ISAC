"""Windowed-FFT power spectra.

Units are *relative dB per bin* (dBFS-like, uncalibrated). Do not call these dBm.
"""
from __future__ import annotations

import numpy as np

from .config import ScanConfig


def bin_freqs(center_hz: float, cfg: ScanConfig) -> np.ndarray:
    return center_hz + np.fft.fftshift(np.fft.fftfreq(cfg.fft_size, 1.0 / cfg.sample_rate))


def psd_frame(iq: np.ndarray, cfg: ScanConfig) -> np.ndarray:
    """One PSD frame (dB, fft-shifted) from avg_ffts*fft_size complex samples."""
    n = cfg.fft_size
    x = iq[: cfg.avg_ffts * n].reshape(cfg.avg_ffts, n)
    w = np.hanning(n)
    spec = np.fft.fftshift(np.fft.fft(x * w, axis=1), axes=1)
    p = np.mean(np.abs(spec) ** 2, axis=0) / np.sum(w ** 2)
    return 10.0 * np.log10(p + 1e-20)
