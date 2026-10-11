"""Step 7m: (1) 64 kHz floor ripple vs frequency and time, (2) which frequencies hit inside the 125.9 / 132.356 MHz clusters. Offline, no hardware.
usage: python3 ripple.py captures/scan_TAG.npz"""
import sys, json
import numpy as np

d = np.load(sys.argv[1]); meta = json.loads(str(d["meta"]))
P = d["P"].astype(float); C = d["centres"]; ns, nk, F = P.shape
OFF = (np.arange(F) - F // 2) * meta["SR"] / F
use = np.where(np.abs(OFF) <= 900e3)[0]; x = OFF[use]; N = len(use)
Ts = np.arange(60e3, 68.01e3, 0.25e3)
W = np.exp(-2j * np.pi * x[:, None] / Ts[None, :])                 # N x periods
hw = np.hanning(N)
V = np.vander(x / 9e5, 4); PV = np.linalg.pinv(V)                    # cubic trend removal
D = 10 * np.log10(P[:, :, use] + 1e-20)                              # sweeps x slices x bins (dB)
med = np.median(D, axis=0)

def detrend(R):
    return R - (R @ PV.T) @ V.T

def fit(R):                                                          # R: (m, N) residual in dB -> peak amplitude and period of the best sinusoid
    Z = (R * hw) @ W * (2 / hw.sum())
    A = np.abs(Z); j = A.argmax(axis=1)
    return A[np.arange(len(R)), j], Ts[j]

print(f"{ns} sweeps x {nk} slices; ripple = best sinusoid of period 60-68 kHz in the dB spectrum (peak amplitude, dB)")
print("\n(1) static ripple (median spectrum) and dynamic ripple (per-sweep excess over that median):")
print(f"{'centre':>7} {'static dB':>10} {'period':>8} | {'dyn median':>10} {'dyn p95':>8} {'dyn max':>8} {'sweeps>0.5':>11}")
DYN = {}
for k in range(nk):
    sa, sT = fit(np.clip(detrend(med[k][None, :]), -3, 3))
    E = D[:, k, :] - med[k]
    fd = np.median(E, axis=1)                                         # floor change per sweep (dB)
    A, T = fit(np.clip(detrend(E), -3, 6))
    DYN[k] = (A, T, fd)
    print(f"{C[k] / 1e6:7.1f} {sa[0]:10.3f} {sT[0] / 1e3:8.2f} | {np.median(A):10.3f} {np.percentile(A, 95):8.3f} {A.max():8.3f} {int((A > 0.5).sum()):11d}")

for k in range(nk - 3, nk):
    A, T, fd = DYN[k]
    print(f"\nslice {C[k] / 1e6:.1f} MHz, per 20 sweeps (~41 s):")
    print("  dynamic ripple median dB : " + " ".join(f"{np.median(A[i:i + 20]):.2f}" for i in range(0, ns, 20)))
    print("  floor change median dB   : " + " ".join(f"{np.median(fd[i:i + 20]):+.1f}" for i in range(0, ns, 20)))
k = nk - 1; A, T, fd = DYN[k]
print(f"\ntop 10 sweeps by dynamic ripple in slice {C[k] / 1e6:.1f} MHz (THR 3 clusters were hit in sweeps 8,16,34,37,44,62,63,66,72):")
for s in np.argsort(-A)[:10]:
    print(f"  sweep {s:3d} amp {A[s]:.2f} dB period {T[s] / 1e3:.2f} kHz floor change {fd[s]:+.2f} dB")

print("\n(2) hits inside the clusters (4.7 kHz blocks, >= 4 dB over the block's median over sweeps), +/-100 kHz around the cluster:")
BW = 8
for f in (125.900e6, 132.356e6):
    k = int(np.argmin(np.abs(C - f))); o = f - C[k]
    sel = np.where(np.abs(OFF - o) <= 100e3)[0]; nb = len(sel) // BW; sel = sel[:nb * BW]
    Pb = P[:, k, sel].reshape(ns, nb, BW).mean(axis=2)
    ex = 10 * np.log10(Pb + 1e-20); ex = ex - np.median(ex, axis=0)
    fb = (OFF[sel].reshape(nb, BW).mean(axis=1) - o) / 1e3                # block offset from f in kHz
    hit = ex >= 4.0
    near = hit[:, np.abs(fb) <= 5].any(axis=1)
    print(f"  {f / 1e6:.3f} MHz (slice {C[k] / 1e6:.1f}, offset {o / 1e3:+.0f} kHz): sweeps with a hit within +/-5 kHz {int(near.sum())}, anywhere within +/-100 kHz {int(hit.any(axis=1).sum())}, only elsewhere {int((hit.any(axis=1) & ~near).sum())}")
    print("   hits per block (offset kHz:count, >= 3): " + " ".join(f"{fb[i]:+.0f}:{int(hit[:, i].sum())}" for i in range(nb) if hit[:, i].sum() >= 3))
