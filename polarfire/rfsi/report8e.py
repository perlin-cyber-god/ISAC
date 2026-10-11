"""Step 8e: report on ONE long scanner2.py run (rfsi8e.db). Offline, no hardware.
usage: python3 report8e.py [DB=rfsi8e.db] [RUN=latest]
A: 10-minute blocks (stability), B: per slice visits and revisit gaps, C: channel groups over the whole run, D: totals."""
import sys, sqlite3
import numpy as np

dbp = sys.argv[1] if len(sys.argv) > 1 else "rfsi8e.db"
db = sqlite3.connect(dbp)
rid = int(sys.argv[2]) if len(sys.argv) > 2 else db.execute("SELECT max(run_id) FROM runs8").fetchone()[0]
GAP, DF, BLK = 5.0, 5e3, 600.0
GROUPS = [("123.900", 123.900e6), ("124.750", 124.750e6), ("125.903", 125.903e6), ("126.655", 126.655e6), ("127.523", 127.523e6),
          ("131.725", 131.725e6), ("131.824", 131.824e6), ("132.250", 132.250e6), ("132.352", 132.352e6), ("133.650", 133.650e6), ("136.975", 136.975e6)]

def group(f):
    j = min(range(len(GROUPS)), key=lambda i: abs(GROUPS[i][1] - f))
    return GROUPS[j][0] if abs(GROUPS[j][1] - f) <= 12e3 else "other"

mode, g, started, lo, hi, gain = db.execute("SELECT mode, g, started, lo_hz, hi_hz, gain_db FROM runs8 WHERE run_id=?", (rid,)).fetchone()
vis = db.execute("SELECT visit, t_unix, k, dur_ms, proc_ms, clip_pct, rms, valid, n_events FROM visits WHERE run_id=? ORDER BY t_unix", (rid,)).fetchall()
obs = db.execute("SELECT t_unix, f_hz, excess_db, tags, visit FROM obs8 WHERE run_id=? ORDER BY t_unix, visit", (rid,)).fetchall()
t0 = vis[0][1]; T = vis[-1][1] - t0; nb = max(1, int(np.ceil(T / BLK)))
open_, tracks = [], []
for t, f, ex, tg, v in obs:                                          # same joining rule as scanner2.py
    open_ = [x for x in open_ if t - x["last"] <= GAP]
    x = next((y for y in open_ if abs(y["f"] - f) <= DF), None)
    if x is None:
        x = dict(f=f, first=t, last=t, lv=v, n=1, mx=ex, narrow=("narrow" in tg)); open_.append(x); tracks.append(x)
    else:
        if x["lv"] != v: x["n"] += 1
        x.update(f=f, last=t, lv=v, mx=max(x["mx"], ex)); x["narrow"] = x["narrow"] and ("narrow" in tg)
print(f"run {rid}: mode {mode}, G {g}, {lo / 1e6:.0f}-{hi / 1e6:.0f} MHz, gain {gain}, started {started}, {len(vis)} visits in {T / 60:.1f} min, {len(tracks)} tracks")
vt = np.array([v[1] for v in vis]); kk = np.array([v[2] for v in vis]); nk = int(kk.max()) + 1

print(f"\nTABLE A: {BLK / 60:.0f}-minute blocks")
print(f"{'block':>5} {'visits':>7} {'visit ms':>9} {'proc max':>9} {'clipped':>8} {'max rms':>8} {'tracks':>7} {'wobble':>7} {'hit visits':>11} {'top-2 slice share':>18}")
for b in range(nb):
    sel = [v for v in vis if b * BLK <= v[1] - t0 < (b + 1) * BLK]
    if not sel: continue
    tr = [x for x in tracks if b * BLK <= x["first"] - t0 < (b + 1) * BLK]
    c = np.bincount([v[2] for v in sel], minlength=nk)
    print(f"{b + 1:5d} {len(sel):7d} {np.mean([v[3] for v in sel]):9.1f} {max(v[4] for v in sel):9.1f} {sum(1 - v[7] for v in sel):8d} {max(v[6] for v in sel):8.3f} {len(tr):7d} {sum(x['narrow'] for x in tr):7d} {sum(x['n'] for x in tr):11d} {100 * np.sort(c)[-2:].sum() / c.sum():17.0f}%")

print("\nTABLE B: per slice: visits, revisit gap median / p95 / max (s)")
for k in range(nk):
    t = vt[kk == k]; d = np.diff(t)
    print(f"  slice {k:2d} {lo / 1e6 + 0.9 + 1.6 * k:7.1f} MHz {len(t):6d}   {np.median(d):5.2f} / {np.percentile(d, 95):5.2f} / {d.max():6.2f}")

print("\nTABLE C: channel groups over the whole run: tracks, hit visits, median looks, strongest excess dB, first seen (min), tracks per block")
for gname in [x[0] for x in GROUPS] + ["other"]:
    sel = [x for x in tracks if group(x["f"]) == gname]
    if not sel: continue
    per = [sum(1 for x in sel if b * BLK <= x["first"] - t0 < (b + 1) * BLK) for b in range(nb)]
    print(f"{gname:>8} {len(sel):6d} {sum(x['n'] for x in sel):6d} {np.median([x['n'] for x in sel]):5.1f} {max(x['mx'] for x in sel):6.1f} {(min(x['first'] for x in sel) - t0) / 60:7.1f}   {per}")

n = np.array([x["n"] for x in tracks]); mins = np.bincount(((np.array([x["first"] for x in tracks]) - t0) // 60).astype(int), minlength=int(T // 60) + 1)[: int(T // 60)]
print(f"\nTABLE D: totals: tracks {len(tracks)} = {mins.mean():.1f} +- {mins.std(ddof=1) / np.sqrt(len(mins)):.1f} per min; wobble-only tracks {sum(x['narrow'] for x in tracks)}; looks per track {n.mean():.2f}; tracks with >= 2 looks {100 * np.mean(n >= 2):.0f} %; "
      f"visit time mean {np.mean([v[3] for v in vis]):.1f} ms; processing median {np.median([v[4] for v in vis]):.2f} ms, max {max(v[4] for v in vis):.0f} ms; clipped visits {sum(1 - v[7] for v in vis)}; max rms {max(v[6] for v in vis):.3f}")
