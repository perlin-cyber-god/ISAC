"""IQ sources. The scanner only needs read(center_hz, n, t) -> complex64.

SyntheticSource lets every algorithm be developed and tested with known ground truth
before the RTL-SDR (or GNU Radio) is involved.
"""
from __future__ import annotations

from dataclasses import dataclass
from typing import Protocol

import numpy as np


class IQSource(Protocol):
    def read(self, center_hz: float, n: int, t: float) -> np.ndarray: ...


@dataclass(frozen=True)
class Emitter:
    freq_hz: float
    bw_hz: float          # 0 -> pure tone
    power_dbfs: float     # total power relative to full scale (per-sample)
    period_s: float = 0.0  # 0 -> always on
    duty: float = 1.0
    phase_s: float = 0.0

    def active(self, t: float) -> bool:
        if self.period_s <= 0:
            return True
        return ((t - self.phase_s) % self.period_s) < self.duty * self.period_s


class SyntheticSource:
    def __init__(self, sample_rate: float, emitters: list[Emitter] | None = None,
                 noise_dbfs: float = -50.0, dc_offset: float = 0.003, seed: int = 0):
        self.sr = sample_rate
        self.emitters = emitters or []
        self.noise_amp = 10 ** (noise_dbfs / 20)
        self.dc = dc_offset
        self.seed = seed

    def _rng(self, center_hz: float, t: float) -> np.random.Generator:
        # Deterministic per (seed, centre, time) so repeated runs are bit-identical.
        return np.random.default_rng([self.seed, int(center_hz) & 0xFFFFFFFF, int(round(t * 1e6))])

    def read(self, center_hz: float, n: int, t: float) -> np.ndarray:
        rng = self._rng(center_hz, t)
        sigma = self.noise_amp / np.sqrt(2)
        x = sigma * (rng.standard_normal(n) + 1j * rng.standard_normal(n))
        x += self.dc * (1 + 1j)
        tt = np.arange(n) / self.sr
        freqs = np.fft.fftfreq(n, 1.0 / self.sr)
        for e in self.emitters:
            off = e.freq_hz - center_hz
            if abs(off) > self.sr / 2 or not e.active(t):
                continue
            amp = 10 ** (e.power_dbfs / 20)
            if e.bw_hz <= 0:
                x += amp * np.exp(2j * np.pi * off * tt)
            else:
                spec = rng.standard_normal(n) + 1j * rng.standard_normal(n)
                spec[np.abs(freqs - off) > e.bw_hz / 2] = 0
                s = np.fft.ifft(spec)
                s *= amp / np.sqrt(np.mean(np.abs(s) ** 2) + 1e-30)
                x += s
        return x.astype(np.complex64)
