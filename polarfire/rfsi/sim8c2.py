"""Step 8c2: hybrid scheduler = activity-weighted visits + QUICK REVISITS after a hit (no staying). Offline, no hardware. Needs sim8c.py in the same folder.
After a hit on slice k the scheduler goes on with other slices and comes back to k after Q seconds (one revisit window of the normal dwell);
if that revisit is a hit again it schedules another one, up to NQ revisits per burst. A revisit is an ordinary visit (72 ms retune + 100 ms dwell).
usage: python3 sim8c2.py [hours=1] [runs=20]"""
import sys, math
import numpy as np
import sim8c
from sim8c import gen, DW, OV, NS, THR
import bisect

SEEN = []                                           # voice bursts that were detected at least once (filled by window2)
def window2(B, per, ps, k, w0, w1):
    """Same as sim8c.window, but counts for every burst the number of separate windows in which it was a hit."""
    d = w1 - w0; hit = False
    for j in per[k][bisect.bisect_left(ps[k], w0 - 12.0):]:
        b = B[j]
        if b[0] >= w1: break
        ov = min(b[1], w1) - max(b[0], w0)
        if ov <= 0: continue
        b[5] += ov
        if 10 * math.log10(1 + ov / d * (10 ** (b[2] / 10) - 1)) >= THR:
            hit = True
            if b[4] is None: b[4] = w1; b.append(0); SEEN.append(b)
            b[6] += 1
    return hit
sim8c.window = window2; window = window2

def looks(T):
    v = [b for b in SEEN if b[1] - b[0] >= 1.0 and b[1] < T - 10]
    return (float(np.mean([b[6] >= 2 for b in v])) if v else float("nan"), float(np.mean([b[6] for b in v])) if v else float("nan"))

def run(fn, T):
    del SEEN[:]; r = fn(); r["two"], r["nwin"] = looks(T); return r

def simulate(g, q, nq, seed, T):
    B, per, ps = gen(np.random.default_rng(seed), T)
    t, cur, retune, visits = 0.0, -1, 0.0, 0
    last = [0.0] * NS; ew = [0.0] * NS; due = {}; cnt = {}; lastv = [None] * NS; gaps = [[] for _ in range(NS)]
    while t < T:
        ready = [k for k, d in due.items() if d <= t]
        if ready: k = min(ready, key=lambda i: due[i]); isq = True
        else: k = max(range(NS), key=lambda i: (t - last[i]) * (1 + g * ew[i])); isq = False
        if k != cur: t += OV; retune += OV
        cur = k; w0 = t; t += DW; hit = window(B, per, ps, k, w0, t); visits += 1
        if lastv[k] is not None: gaps[k].append(w0 - lastv[k])
        lastv[k] = w0; last[k] = t; ew[k] = 0.9 * ew[k] + 0.1 * hit
        if isq: del due[k]
        if hit and q > 0:
            c = cnt.get(k, 0) if isq else 0
            if c < nq: due[k] = t + q; cnt[k] = c + 1
            else: cnt.pop(k, None)
        elif not hit: cnt.pop(k, None)
    Bs = [b for b in B if b[1] < T - 10]; dur = lambda b: b[1] - b[0]
    det = lambda sel: float(np.mean([b[4] is not None for b in sel])) if sel else float("nan")
    voice = [b for b in Bs if dur(b) >= 1.0]; short = [b for b in Bs if dur(b) < 1.0]
    dd = [b for b in Bs if b[4] is not None]; lat = [b[4] - b[0] for b in dd]
    share = float(np.mean([min(b[5], dur(b)) / dur(b) for b in dd])) if dd else float("nan")
    return dict(det=det(Bs), voice=det(voice), short=det(short), lat=float(np.median(lat)) if lat else float("nan"), share=share,
                retune=retune / T, vis=visits / T, g8=(0, 0), g4=(0, 0), g0=(0, 0))

if __name__ == "__main__":
    hours = float(sys.argv[1]) if len(sys.argv) > 1 else 1.0; R = int(sys.argv[2]) if len(sys.argv) > 2 else 20; T = hours * 3600
    print(f"{hours} h x {R} runs per row, same world as sim8c.py; q = delay of the quick revisit, nq = max revisits per burst\n")
    rows = [("rr", [run(lambda: sim8c.simulate("rr", s, T), T) for s in range(R)]),
            ("act g=32", [run(lambda: sim8c.simulate("act", s, T, 32), T) for s in range(R)]),
            ("act+stay g=32", [run(lambda: sim8c.simulate("act_inv", s, T, 32), T) for s in range(R)])]
    for g in (16, 32):
        for q, nq in ((0.5, 1), (0.5, 3), (1.0, 1), (1.0, 3), (2.0, 2)):
            rows.append((f"g={g} q={q} n={nq}", [run(lambda: simulate(g, q, nq, s, T), T) for s in range(R)]))
    print(f"{'policy':>16} {'seen all':>10} {'voice>=1s':>10} {'short<1s':>9} {'latency s':>10} {'observed share':>15} {'retune %':>9} {'voice with >=2 looks':>21} {'looks/burst':>12}")
    for name, res in rows:
        m = lambda key: np.nanmean([r[key] for r in res]); s = lambda key: np.nanstd([r[key] for r in res]) / math.sqrt(len(res))
        print(f"{name:>16} {100 * m('det'):6.1f}+-{100 * s('det'):.1f} {100 * m('voice'):9.1f}% {100 * m('short'):8.1f}% {m('lat'):10.2f} {100 * m('share'):14.0f}% {100 * m('retune'):8.1f}% {100 * m('two'):20.0f}% {m('nwin'):12.2f}")
