"""Step 7n analysis: is the 64 kHz ripple fixed to the slice centre (baseband) or to absolute RF frequency?"""
import sys, json
import numpy as np
T = 64.0e3
for fn in sys.argv[1:]:
    d = np.load(fn); meta = json.loads(str(d["meta"])); P = d["P"].astype(float); C = d["centres"]
    F = P.shape[2]; OFF = (np.arange(F) - F // 2) * meta["SR"] / F
    use = np.where(np.abs(OFF) <= 900e3)[0]; x = OFF[use]
    r = np.median(10 * np.log10(P[:, 0, :][:, use] + 1e-20), axis=0)
    V = np.vander(x / 9e5, 4); r = np.clip(r - V @ (np.linalg.pinv(V) @ r), -3, 3)
    hw = np.hanning(len(x))
    z = np.sum(r * hw * np.exp(-2j * np.pi * x / T)) * 2 / hw.sum()
    ph = (np.angle(z) / (2 * np.pi)) % 1
    print(f"{fn.split('/')[-1]:45s} centre {C[0] / 1e6:.3f} MHz  sweeps {P.shape[0]}  amp {abs(z):.3f} dB | phase vs centre {ph:.3f} cyc | phase vs absolute RF {(ph - C[0] / T) % 1:.3f} cyc")
