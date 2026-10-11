"""Step 3b: look at the RAW IQ ourselves: DC spike, noise floor, floor ripple, clipping."""
import json, sys
import numpy as np
from scipy.ndimage import median_filter
from scipy.signal import find_peaks
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt

def avg_psd(x, n):
    w = np.hanning(n); m = len(x) // n
    X = np.fft.fftshift(np.fft.fft(x[: m * n].reshape(m, n) * w, axis=1), axes=1)
    return 10 * np.log10(np.mean(np.abs(X) ** 2, axis=0) / np.sum(w ** 2) + 1e-20)

path = sys.argv[1]
x = np.load(path); meta = json.load(open(path.replace(".npy", ".json")))
sr, fc = meta["sample_rate"], meta["center_hz"]
print(f"file: {path}\n{len(x)} samples, sr={sr/1e6} MS/s, centre={fc/1e6} MHz, gain={meta['gain_db']} dB")

raw_i = np.round(x.real * 127.5 + 127.5)
print(f"mean I={x.real.mean():+.4f} mean Q={x.imag.mean():+.4f}   (0 would be no DC offset)")
print(f"max |I|={np.abs(x.real).max():.3f} max |Q|={np.abs(x.imag).max():.3f}   "
      f"samples near full scale: {np.mean((np.abs(x.real) > .98) | (np.abs(x.imag) > .98)) * 100:.4f} %")
print(f"distinct 8-bit I levels used: {len(np.unique(raw_i))} of 256")

for n in (1024, 2048, 4096, 8192):
    p = avg_psd(x, n); bh = sr / n; c = n // 2
    ring = np.r_[p[c - 40:c - 6], p[c + 7:c + 41]]
    base = median_filter(p, size=int(150e3 / bh) | 1, mode="nearest")
    r = p - base
    sigma = 1.4826 * np.median(np.abs(r - np.median(r)))
    # ripple test on QUIET bins only (away from stations), masked autocorrelation
    quiet = median_filter(p, size=int(100e3 / bh) | 1, mode="nearest") < np.median(p) + 4
    quiet[c - 20:c + 21] = False
    quiet[: c - int(0.75 * c)] = False; quiet[c + int(0.75 * c):] = False   # stay inside the usable span
    r = p - median_filter(p, size=int(400e3 / bh) | 1, mode="nearest")      # wide baseline keeps 20-150 kHz ripple
    L = len(r); rm = np.where(quiet, r - r[quiet].mean(), 0.0)
    spec = np.abs(np.fft.rfft(rm * np.hanning(L)))
    per_hz = np.where(np.arange(len(spec)) > 0, L / np.maximum(np.arange(len(spec)), 1) * bh, np.inf)
    band = (per_hz >= 10e3) & (per_hz <= 200e3)               # look for ripple periods of 10-200 kHz
    k = np.flatnonzero(band)[np.argmax(spec[band])]
    prom = spec[k] / np.median(spec[band])
    lags = f"dominant period {per_hz[k] / 1e3:.1f} kHz (peak is {prom:.1f}x the median of that band)"
    M = len(x) // n; exp_sig = 4.34 / np.sqrt(M)
    q_sig = 1.4826 * np.median(np.abs(r[quiet] - np.median(r[quiet]))) if quiet.sum() > 50 else float("nan")
    excess = np.sqrt(max(q_sig ** 2 - exp_sig ** 2, 0.0)) if quiet.sum() > 50 else float("nan")
    print(f"\nFFT {n:5d} (bin {bh:7.1f} Hz): floor median {np.median(p):7.2f} dB | "
          f"DC bin is {p[c] - np.median(ring):+.2f} dB vs neighbours | "
          f"residual sigma {sigma:.2f} dB\n   quiet bins {quiet.mean() * 100:.0f} %: sigma {q_sig:.2f} dB vs "
          f"{exp_sig:.2f} dB expected for pure noise -> excess ripple {excess:.2f} dB\n"
          f"   ripple period in quiet bins: {lags}")

p = avg_psd(x, 4096); f = (fc + np.fft.fftshift(np.fft.fftfreq(4096, 1 / sr))) / 1e6
k = np.argmax(p)
print(f"\nstrongest peak: {f[k]:.3f} MHz at {p[k]:.1f} dB (floor median {np.median(p):.1f} dB)")
fig, ax = plt.subplots(2, 1, figsize=(11, 7))
ax[0].plot(f, p, lw=.6); ax[0].set_title(f"PSD, FFT 4096, centre {fc/1e6} MHz (relative dB, uncalibrated)")
ax[1].plot(f, p, lw=.6); ax[1].set_ylim(np.median(p) - 8, np.median(p) + 12); ax[1].set_title("zoom on the floor")
for a in ax: a.set_xlabel("MHz"); a.grid(alpha=.3)
plt.tight_layout(); out = path.replace(".npy", "_psd.png"); plt.savefig(out, dpi=110); print("plot:", out)
