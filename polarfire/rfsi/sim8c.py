"""Step 8c: scheduler simulator (offline, no hardware). World = 12 airband slices with burst processes built from the measured statistics.
Compares round-robin, random, activity-weighted, each with and without an INVESTIGATE state (stay on the slice while the burst is on).
usage: python3 sim8c.py [hours=1] [runs=20]"""
import sys, math, bisect
import numpy as np

DW, OV, NS = 0.1, 0.072, 12                       # dwell, retune+discard overhead per slice change, slices (118.9 ... 136.5 MHz)
THR = 3.0
STRONG = [2.33, 5.82, 2.93, 2.31, 0.29, 3.09, 3.81, 2.79, 2.13, 0.78, 5.61, 2.21, 0.29, 0.76, 3.71, 3.93, 2.17, 0.49, 2.07, 2.48, 2.83, 0.31]   # 7q: 132.357 strong bursts
ACARS = [0.55, 0.23, 0.16, 0.14, 0.39, 0.14, 0.16, 0.23]                                                                                     # 7q: 131.725
# channel, slice index, on-air share, duration list, burst excess dB   (occupancies: 7p/7q for slice 8, hit-sweep fractions of live run 2 elsewhere)
CH = [("123.903", 3, 0.018, STRONG, 18), ("124.746", 4, 0.090, STRONG, 25), ("125.897", 4, 0.116, STRONG, 25), ("125.908", 4, 0.170, STRONG, 25),
      ("127.523", 5, 0.029, STRONG, 6), ("131.725", 8, 0.007, ACARS, 15), ("132.357", 8, 0.177, STRONG, 25), ("133.650", 9, 0.065, STRONG, 25)]

def gen(rng, T):
    """Renewal process per channel: durations drawn from the measured list, idle gaps exponential (mean set by the on-air share)."""
    B = []
    for name, k, occ, durs, ex in CH:
        md = float(np.mean(durs)); mg = md * (1 - occ) / occ; t = rng.uniform(0, mg)
        while t < T:
            d = float(rng.choice(durs)); B.append([t, t + d, ex, k, None, 0.0]); t += d + rng.exponential(mg)
    B.sort(key=lambda b: b[0])
    per = [[j for j, b in enumerate(B) if b[3] == k] for k in range(NS)]
    ps = [[B[j][0] for j in per[k]] for k in range(NS)]
    return B, per, ps

def window(B, per, ps, k, w0, w1):
    d = w1 - w0; hit = False
    for j in per[k][bisect.bisect_left(ps[k], w0 - 12.0):]:
        b = B[j]
        if b[0] >= w1: break
        ov = min(b[1], w1) - max(b[0], w0)
        if ov <= 0: continue
        b[5] += ov
        if 10 * math.log10(1 + ov / d * (10 ** (b[2] / 10) - 1)) >= THR:
            hit = True
            if b[4] is None: b[4] = w1
    return hit

def simulate(policy, seed, T, g=8.0):
    B, per, ps = gen(np.random.default_rng(seed), T); rng = np.random.default_rng(1000 + seed)
    inv = policy.endswith("_inv"); base = policy.replace("_inv", "")
    t, cur, retune = 0.0, -1, 0.0; last = [0.0] * NS; lastv = [None] * NS; ew = [0.0] * NS; gaps = [[] for _ in range(NS)]; visits = 0
    while t < T:
        if base == "rr": k = (cur + 1) % NS
        elif base == "rnd": k = int(rng.integers(NS))
        else: k = max(range(NS), key=lambda i: (t - last[i]) * (1 + g * ew[i]))
        if k != cur: t += OV; retune += OV
        cur = k; w0 = t; t += DW; hit = window(B, per, ps, k, w0, t); visits += 1
        if lastv[k] is not None: gaps[k].append(w0 - lastv[k])
        lastv[k] = w0; last[k] = t; ew[k] = 0.9 * ew[k] + 0.1 * hit
        if hit and inv:
            miss, t_in = 0, t
            while miss < 2 and t - t_in < 8.0 and t < T:       # stay: back-to-back dwells until 2 empty windows in a row (0.2 s) or 8 s
                w0 = t; t += DW; miss = 0 if window(B, per, ps, k, w0, t) else miss + 1
            last[k] = t; lastv[k] = None
    Bs = [b for b in B if b[1] < T - 10]
    dur = lambda b: b[1] - b[0]
    det = lambda sel: float(np.mean([b[4] is not None for b in sel])) if sel else float("nan")
    voice = [b for b in Bs if dur(b) >= 1.0]; short = [b for b in Bs if dur(b) < 1.0]
    dd = [b for b in Bs if b[4] is not None]
    lat = [b[4] - b[0] for b in dd]
    share = float(np.mean([min(b[5], dur(b)) / dur(b) for b in dd])) if dd else float("nan")
    gp = lambda k: (float(np.median(gaps[k])) if gaps[k] else float("nan"), float(np.percentile(gaps[k], 95)) if gaps[k] else float("nan"))
    return dict(det=det(Bs), voice=det(voice), short=det(short), lat=float(np.median(lat)) if lat else float("nan"), share=share,
                visits=visits, retune=retune / T, g8=gp(8), g4=gp(4), g0=gp(0), n=len(Bs))

def table(rows, T, R):
    print(f"{'policy':>12} {'seen all':>9} {'voice>=1s':>10} {'short<1s':>9} {'latency s':>10} {'observed share':>15} {'retune %':>9} | revisit median/p95 s: slice 131.7 | 125.3 | 118.9")
    for name, res in rows:
        m = lambda key: np.nanmean([r[key] for r in res])
        s = lambda key: np.nanstd([r[key] for r in res]) / math.sqrt(len(res))
        g = lambda key: (np.nanmean([r[key][0] for r in res]), np.nanmean([r[key][1] for r in res]))
        print(f"{name:>12} {100 * m('det'):6.1f}+-{100 * s('det'):.1f} {100 * m('voice'):9.1f}% {100 * m('short'):8.1f}% {m('lat'):10.2f} {100 * m('share'):14.0f}% {100 * m('retune'):8.1f}% | "
              + " | ".join(f"{a:5.1f}/{b:5.1f}" for a, b in (g('g8'), g('g4'), g('g0'))))

if __name__ == "__main__":
    hours = float(sys.argv[1]) if len(sys.argv) > 1 else 1.0; R = int(sys.argv[2]) if len(sys.argv) > 2 else 20; T = hours * 3600
    print(f"world: {len(CH)} channels in 12 slices, simulated {hours} h x {R} runs per policy, visit = {OV * 1e3:.0f} ms overhead (only when the slice changes) + {DW * 1e3:.0f} ms dwell; detection = dwell-averaged excess >= {THR} dB")
    exp = sum(c[2] * T / np.mean(c[3]) for c in CH); print(f"expected bursts per run: ~{exp:.0f}; on-air share of the whole band: {100 * sum(c[2] for c in CH) / NS:.1f} % (per slice-time)\n")
    rows = []
    for p in ("rr", "rnd", "rr_inv", "act", "act_inv"):
        rows.append((p, [simulate(p, s, T) for s in range(R)]))
    table(rows, T, R)
    print("\nactivity weight g (priority = age x (1 + g x recent hit rate)), with INVESTIGATE:")
    rows = [(f"act_inv g={g}", [simulate("act_inv", s, T, g) for s in range(R)]) for g in (2, 4, 16, 32)]
    table(rows, T, R)
