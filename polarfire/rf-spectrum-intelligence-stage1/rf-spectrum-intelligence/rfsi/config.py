"""Run configuration. Everything band-specific lives here, never in code."""
from __future__ import annotations

import json
import math
from dataclasses import asdict, dataclass


@dataclass
class ScanConfig:
    start_hz: float = 118e6
    stop_hz: float = 137e6
    sample_rate: float = 2.4e6
    usable_fraction: float = 0.75   # RTL-SDR band edges roll off; trust the centre only
    overlap_fraction: float = 0.10  # overlap between adjacent usable spans
    gain_db: float = 30.0           # recorded with every run; baselines are gain-specific
    fft_size: int = 2048
    avg_ffts: int = 8               # FFTs averaged into one PSD frame
    dwell_s: float = 0.10           # time spent on each slice per visit
    retune_s: float = 0.05          # assumed retune + settle cost (measure this on hardware)
    # detector
    k_sigma: float = 6.0            # margin = max(min_margin_db, k_sigma * robust noise sigma)
    min_margin_db: float = 3.0
    baseline_window_hz: float = 150e3   # median-filter width across frequency
    min_hit_frames: int = 2         # persistence: bin must exceed threshold in >= N frames
    min_width_bins: int = 2
    dc_mask_bins: int = 4           # RTL-SDR DC spike lives at the slice centre
    seed: int = 0

    # -- derived -----------------------------------------------------------
    @property
    def usable_span_hz(self) -> float:
        return self.sample_rate * self.usable_fraction

    @property
    def bin_hz(self) -> float:
        return self.sample_rate / self.fft_size

    @property
    def frames_per_visit(self) -> int:
        return max(1, math.ceil(self.dwell_s * self.sample_rate / (self.avg_ffts * self.fft_size)))

    def validate(self) -> None:
        if self.stop_hz <= self.start_hz:
            raise ValueError("stop_hz must be greater than start_hz")
        if not 0.2 <= self.usable_fraction <= 1.0:
            raise ValueError("usable_fraction must be in [0.2, 1.0]")
        if not 0.0 <= self.overlap_fraction < 0.5:
            raise ValueError("overlap_fraction must be in [0, 0.5)")
        if self.sample_rate > 2.56e6:
            raise ValueError("RTL-SDR is only stable up to ~2.4 MS/s; got %.3g" % self.sample_rate)
        if self.fft_size & (self.fft_size - 1):
            raise ValueError("fft_size must be a power of two")
        if self.frames_per_visit < self.min_hit_frames:
            raise ValueError("dwell too short for min_hit_frames persistence check")

    def to_json(self) -> str:
        return json.dumps(asdict(self), indent=2, sort_keys=True)

    @classmethod
    def from_json(cls, s: str) -> "ScanConfig":
        cfg = cls(**json.loads(s))
        cfg.validate()
        return cfg
