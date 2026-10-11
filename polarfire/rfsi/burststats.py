"""Step 7q (offline, no hardware): burst statistics from a continuous recording made by cont.py.
Prints: burst list per channel, duration histogram, idle gaps vs a Poisson process (clustering), remaining-duration survival (for an INVESTIGATE state),
and how the burst count depends on the gap tolerance (are the shortest bursts fragments of longer ones?).
usage: python3 burststats.py captures/cont_TAG_*.npz     (cont.py must be in the same folder)"""
import sys, json
import numpy as np
from cont import DT, BOFF, NBLK, THR

d = np.load(sys.argv[1]); meta = json.loads(str(d["meta"])); B = d["B"].astype(float); fc = meta["fc"]
nf = len(B); T = nf * DT
P3 = B.copy(); P3[:, 1:] += B[:, :-1]; P3[:, :-1] += B[:, 1:]                       # same 3-block channel power as cont.py
ex = 10 * np.log10(P3 + 1e-20); ex -= np.median(ex, axis=0); H = ex >= THR

def find(gap):
    open_, out = [], []
    for f in range(nf):
        pk = [b for b in np.flatnonzero(H[f]) if ex[f, b] >= ex[f, max(b - 2, 0):b + 3].max()]
        used = set()
        for b in pk:
            o = next((o for o in open_ if id(o) not in used and abs(o["b"] - b) <= 2), None)
            if o: o["last"] = f; o["b"] = b; o["n"] += 1; o["sx"] += float(ex[f, b])
            else: o = dict(b=int(b), first=f, last=f, n=1, sx=float(ex[f, b])); open_.append(o)
            used.add(id(o))
        out += [o for o in open_ if f - o["last"] > gap]; open_ = [o for o in open_ if f - o["last"] <= gap]
    return out + open_

def channels(bs):
    rem, ch = list(bs), []
    while rem:
        cnt = np.bincount([o["b"] for o in rem], minlength=NBLK); b0 = int(np.argmax(np.convolve(cnt, np.ones(5), "same")))
        mine = [o for o in rem if abs(o["b"] - b0) <= 2]; rem = [o for o in rem if abs(o["b"] - b0) > 2]
        if mine: ch.append(mine)
    ch.sort(key=lambda m: -sum(o["n"] for o in m)); return ch

dur = lambda o: (o["last"] - o["first"] + 1) * DT
bursts = find(3)
print(f"{nf} frames, {T:.1f} s, centre {fc / 1e6:.3f} MHz, gain {meta['gain']}; bursts (gap tolerance 3 frames): {len(bursts)}")
for m in channels(bursts)[:3]:
    m = sorted(m, key=lambda o: o["first"]); fq = fc + np.average([BOFF[o["b"]] for o in m], weights=[o["n"] for o in m])
    D = np.array([dur(o) for o in m]); on = D.sum()
    print(f"\n=== channel {fq / 1e6:.3f} MHz: {len(m)} bursts, on-air {on:.1f} s = {100 * on / T:.1f} % of {T:.0f} s")
    if len(m) >= 3:
        print("  burst list (start s, duration s, mean excess dB):")
        print("   " + "; ".join(f"{o['first'] * DT:.1f} {dur(o):.2f} {o['sx'] / o['n']:.0f}" for o in m))
        edges = [0, 0.1, 0.25, 0.5, 1, 2, 3, 5, 10, 1e9]
        hist = np.histogram(D, bins=edges)[0]
        print("  duration histogram (s): " + " ".join(f"{a:g}-{b:g}:{h}" if b < 1e9 else f">{a:g}:{h}" for a, b, h in zip(edges[:-1], edges[1:], hist) if h))
        st = np.array([o["first"] * DT for o in m]); en = np.array([(o["last"] + 1) * DT for o in m]); gaps = st[1:] - en[:-1]
        lam = len(m) / max(T - on, 1)
        print(f"  idle gaps between bursts: median {np.median(gaps):.1f} s | share < 1 s / < 5 s / < 15 s: " + " / ".join(f"{100 * np.mean(gaps < x):.0f} %" for x in (1, 5, 15)) +
              f" | Poisson with the same rate would give " + " / ".join(f"{100 * (1 - np.exp(-lam * x)):.0f} %" for x in (1, 5, 15)))
        print("  if a burst is found at a random moment of its on-air time, chance it is still on after dt: " +
              " ".join(f"{dt:g} s: {100 * np.sum(np.maximum(D - dt, 0)) / on:.0f} %" for dt in (0.25, 0.5, 1, 2, 3, 5)))
print("\nsensitivity to the gap tolerance (frames of 20.48 ms inside one burst):")
print(f"{'gap frames':>10} {'ms':>6} {'bursts':>7} {'< 0.1 s':>8} {'median s':>9} {'longest s':>10}")
for g in (0, 1, 3, 10, 25):
    bs = find(g); D = np.array([dur(o) for o in bs])
    print(f"{g:10d} {g * DT * 1e3:6.0f} {len(bs):7d} {int((D < 0.1).sum()):8d} {np.median(D):9.2f} {D.max():10.2f}")
