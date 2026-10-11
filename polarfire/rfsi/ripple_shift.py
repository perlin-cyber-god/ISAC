"""Step 4c: is the floor ripple fixed to the receiver (baseband) or to absolute RF frequency?"""
import json, sys
import numpy as np
from scipy.ndimage import median_filter

N = 4096
def resid(path):
    x = np.load(path); m = json.load(open(path.replace(".npy", ".json")))
    sr, fc = m["sample_rate"], m["center_hz"]
    w = np.hanning(N); k = len(x) // N
    X = np.fft.fftshift(np.fft.fft(x[: k * N].reshape(k, N) * w, axis=1), axes=1)
    p = 10 * np.log10(np.mean(np.abs(X) ** 2, axis=0) / np.sum(w ** 2) + 1e-20)
    bh = sr / N
    off = (np.arange(N) - N // 2) * bh
    r = p - median_filter(p, size=int(400e3 / bh) | 1, mode="nearest")
    quiet = median_filter(p, size=int(100e3 / bh) | 1, mode="nearest") < np.median(p) + 4
    quiet &= (np.abs(off) < 850e3) & (np.abs(off) > 12e3)
    return fc, off, r, quiet

fc1, off1, r1, q1 = resid(sys.argv[1])
fc2, off2, r2, q2 = resid(sys.argv[2])
print(f"centres {fc1/1e6:.3f} and {fc2/1e6:.3f} MHz, shift {(fc2 - fc1)/1e3:.1f} kHz = {(fc2 - fc1)/64.9e3:.2f} ripple periods")

q = q1 & q2
c_bb = np.corrcoef(r1[q], r2[q])[0, 1]
a1, a2 = fc1 + off1, fc2 + off2
r2i = np.interp(a1, a2, r2)
q2i = np.interp(a1, a2, q2.astype(float)) > 0.99
qa = q1 & q2i & (a1 >= a2.min()) & (a1 <= a2.max())
c_abs = np.corrcoef(r1[qa], r2i[qa])[0, 1]
print(f"aligned by offset from centre (receiver-fixed): corr {c_bb:+.2f}  ({q.sum()} bins)")
print(f"aligned by absolute frequency (RF-fixed)      : corr {c_abs:+.2f}  ({qa.sum()} bins)")
