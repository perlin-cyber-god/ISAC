"""Step 7l: offline timeline analysis of a scan recording (no hardware).
usage: python3 timeline.py captures/scan_TAG.npz"""
import sys, json
import numpy as np

d = np.load(sys.argv[1]); meta = json.loads(str(d["meta"]))
P = d["P"].astype(float); C = d["centres"]; rms = d["rms"]; times = d["times"]
ns, nk, F = P.shape
OFF = (np.arange(F) - F // 2) * meta["SR"] / F
use = np.where(np.abs(OFF) <= 900e3)[0]
SW = float(np.median(times))
print(f"{ns} sweeps x {nk} slices, sweep {SW:.2f} s = {ns * SW / 60:.1f} min, gain {meta['gain']}, recorded {meta['time']}")

blocks = np.array_split(use, 9)                                   # 9 blocks of ~200 kHz inside the usable +/-900 kHz
B = np.stack([10 * np.log10(np.median(P[:, :, b], axis=2) + 1e-20) for b in blocks], axis=2)   # sweeps x slices x blocks
dev = B - np.median(B, axis=0)

print("\n(a) floor per slice (median of the 200 kHz block medians):")
print(f"{'centre':>7} {'floor dB':>9} {'sigma dB':>9} {'drift dB':>9} {'max dev':>8} {'sweeps>1dB':>11}")
for k in range(nk):
    fl = np.median(B[:, k, :], axis=1)
    sig = 1.4826 * np.median(np.abs(fl - np.median(fl)))
    drift = np.median(fl[-50:]) - np.median(fl[:50])
    dk = np.abs(dev[:, k, :]).max(axis=1)
    print(f"{C[k] / 1e6:7.1f} {np.median(fl):9.2f} {sig:9.3f} {drift:+9.2f} {dk.max():8.2f} {int((dk > 1).sum()):11d}")

ev = np.argwhere(dev >= 2.0)
print(f"\n(b) 200 kHz floor blocks >= 2 dB above their own median: {len(ev)} block-visits in {len(set(ev[:, 0].tolist()))} sweeps")
for i in np.argsort(-dev[ev[:, 0], ev[:, 1], ev[:, 2]])[:25]:
    s, k, j = ev[i]
    print(f"  sweep {s:3d} block {(C[k] + OFF[blocks[j]].mean()) / 1e6:8.3f} MHz  +{dev[s, k, j]:5.1f} dB  slice rms {rms[s, k]:.3f}")

print("\n(c) highest rms visits:")
for i in np.argsort(-rms, axis=None)[:8]:
    s, k = np.unravel_index(i, rms.shape)
    print(f"  sweep {s:3d} slice {C[k] / 1e6:6.1f} MHz rms {rms[s, k]:.3f} (median rms of this slice {np.median(rms[:, k]):.3f})")

def chan(f, half):
    k = int(np.argmin(np.abs(C - f))); o = f - C[k]
    return k, o, np.abs(OFF - o) <= half

def runs(h, gap):
    idx = np.flatnonzero(h)
    if len(idx) == 0: return []
    out, a, b = [], idx[0], idx[0]
    for v in idx[1:]:
        if v - b <= gap + 1: b = v
        else: out.append((a, b)); a = b = v
    out.append((a, b)); return out

k, o, sel = chan(126.650e6, 4e3)
ring = (np.abs(OFF - o) >= 40e3) & (np.abs(OFF - o) <= 150e3)
exc = 10 * np.log10(P[:, k, sel].mean(axis=1) + 1e-20) - 10 * np.log10(np.median(P[:, k, :][:, ring], axis=1) + 1e-20)
q = np.percentile(exc, [5, 25, 50, 75, 95])
print(f"\n(d) 126.650 MHz carrier above its local floor, per sweep: percentiles 5/25/50/75/95 = " + " / ".join(f"{v:.1f}" for v in q) + f" dB; sweeps > 6 dB: {int((exc > 6).sum())}/{ns}")
print("    median per 10 sweeps (~21 s): " + " ".join(f"{np.median(exc[i:i + 10]):.0f}" for i in range(0, ns, 10)))

print(f"\n(e) channel runs (hit = 9 kHz channel power >= 4 dB over its median over sweeps; sweep = {SW:.2f} s):")
t3 = ns // 3
for f in (125.899, 132.356, 124.746, 133.650, 131.726, 131.824, 123.903):
    k, o, sel = chan(f * 1e6, 4.5e3)
    x = 10 * np.log10(P[:, k, sel].mean(axis=1) + 1e-20)
    hit = (x - np.median(x)) >= 4.0
    r0, r1 = runs(hit, 0), runs(hit, 1)
    if not r0: print(f"  {f:8.3f} MHz no hits"); continue
    L0 = [b - a + 1 for a, b in r0]; L1 = [b - a + 1 for a, b in r1]
    idx = np.flatnonzero(hit); gaps = np.diff(idx) - 1 if len(idx) > 1 else np.array([0])
    th = [int(hit[i * t3:(i + 1) * t3].sum()) for i in range(3)]
    print(f"  {f:8.3f} MHz hit {int(hit.sum()):3d}/{ns} ({100 * hit.mean():.0f} %) | runs {len(r0)}, median {np.median(L0):.0f}, max {max(L0)} sweeps | "
          f"gap<=1 merged: {len(r1)} runs, longest {max(L1)} sweeps = {max(L1) * SW:.0f} s | longest quiet gap {int(gaps.max())} sweeps | hits per third {th}")
