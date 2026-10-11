"""Step 7o: remove the 64 kHz comb ripple from every visit of a recording and write a new recording (same format).
usage: python3 deripple.py captures/scan_TAG.npz NEWTAG
The ripple (fixed period 64.000 kHz, free amplitude+phase per visit) is fitted to each visit's excess over the per-bin median across sweeps
(cubic trend removed, clipped to -3..+6 dB so that bursts hardly matter) and divided out of the power spectrum over all bins of the visit."""
import sys, json
import numpy as np

fn, tag = sys.argv[1], sys.argv[2]
d = np.load(fn); meta = json.loads(str(d["meta"]))
P = d["P"].astype(float); C = d["centres"]; ns, nk, F = P.shape
OFF = (np.arange(F) - F // 2) * meta["SR"] / F
use = np.where(np.abs(OFF) <= 900e3)[0]; x = OFF[use]
T = 64.0e3
basis = lambda z: np.stack([np.cos(2 * np.pi * z / T), np.sin(2 * np.pi * z / T)], axis=1)     # len(z) x 2
Bu, Ba = basis(x), basis(OFF)
V = np.vander(x / 9e5, 4); PV = np.linalg.pinv(V); PB = np.linalg.pinv(Bu)
D = 10 * np.log10(P + 1e-20)                                                                   # dB, sweeps x slices x bins
med = np.median(D, axis=0)                                                                     # per-bin median over sweeps

def coef(E):                                                                                   # E: (sweeps, F) excess dB -> (sweeps, 2) cos/sin coefficients
    R = E[:, use]; R = R - (R @ PV.T) @ V.T; R = np.clip(R, -3, 6)
    return R @ PB.T

P2 = P.copy()
print("peak ripple amplitude of the per-sweep excess (dB):")
print(f"{'centre':>7} | {'before: median':>14} {'p95':>6} {'max':>6} | {'after: median':>13} {'p95':>6} {'max':>6}")
for k in range(nk):
    c = coef(D[:, k, :] - med[k]); A0 = np.hypot(c[:, 0], c[:, 1])
    P2[:, k, :] = P[:, k, :] * 10 ** (-(c @ Ba.T) / 10)                                         # divide the fitted ripple out of all bins
    D2 = 10 * np.log10(P2[:, k, :] + 1e-20)
    c2 = coef(D2 - np.median(D2, axis=0)); A1 = np.hypot(c2[:, 0], c2[:, 1])
    print(f"{C[k] / 1e6:7.1f} | {np.median(A0):14.3f} {np.percentile(A0, 95):6.3f} {A0.max():6.3f} | {np.median(A1):13.3f} {np.percentile(A1, 95):6.3f} {A1.max():6.3f}")

meta["tag"] = tag; meta["deripple"] = "64 kHz sinusoid per visit"
out = f"captures/scan_{tag}_{meta['lo'] / 1e6:.0f}-{meta['hi'] / 1e6:.0f}MHz_g{meta['gain']}.npz"
np.savez_compressed(out, P=P2.astype(np.float32), clip=d["clip"], rms=d["rms"], times=d["times"], centres=d["centres"], meta=json.dumps(meta))
print("saved", out)
