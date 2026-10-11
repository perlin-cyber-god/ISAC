"""Divide a band into receiver-sized slices."""
from __future__ import annotations

import math

import numpy as np

from .config import ScanConfig


def make_slices(cfg: ScanConfig) -> np.ndarray:
    """Centre frequencies (Hz) such that the *usable* spans tile [start, stop] with overlap."""
    span = cfg.usable_span_hz
    step = span * (1.0 - cfg.overlap_fraction)
    width = cfg.stop_hz - cfg.start_hz
    if width <= span:
        return np.array([(cfg.start_hz + cfg.stop_hz) / 2.0])
    n = math.ceil((width - span) / step) + 1
    first = cfg.start_hz + span / 2.0
    last = cfg.stop_hz - span / 2.0
    return np.linspace(first, last, n)  # evenly spread, last slice ends exactly at stop_hz
