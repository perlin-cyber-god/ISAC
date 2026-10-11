"""Step 8c2 part 2: activity weight g scan for the plain activity-weighted scheduler (offline). Needs sim8c.py and sim8c2.py in the same folder."""
import numpy as np, sim8c2, sim8c
T, R = 3600, 20
print(f"{'g':>5} {'seen':>6} {'voice':>6} {'short':>6} {'lat s':>6} | idle slice 118.9 revisit median/p95 s | busy slice 125.3 median/p95 s")
for g in (8, 32, 64, 128, 256, 1000):
    res = [sim8c.simulate("act", s, T, g) for s in range(R)]
    m = lambda k: np.nanmean([r[k] for r in res]); gg = lambda k, i: np.nanmean([r[k][i] for r in res])
    print(f"{g:5d} {100 * m('det'):6.1f} {100 * m('voice'):6.1f} {100 * m('short'):6.1f} {m('lat'):6.2f} | {gg('g0', 0):6.1f}/{gg('g0', 1):6.1f} | {gg('g4', 0):5.1f}/{gg('g4', 1):5.1f}")
