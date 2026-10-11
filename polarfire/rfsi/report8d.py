"""Step 8d2: offline report on rfsi8d.db (runs of scanner2.py). No hardware.
usage: python3 report8d.py [DB=rfsi8d.db] [RUNS=9,10,11]
Table A per run, Table B per channel group, Table C paired thinning (act data cut down to a round-robin cadence), Table D burst durations."""
import sys, sqlite3
import numpy as np

dbp = sys.argv[1] if len(sys.argv) > 1 else "rfsi8d.db"
runs = [int(x) for x in sys.argv[2].split(",")] if len(sys.argv) > 2 else [9, 10, 11]
db = sqlite3.connect(dbp)
GAP, DF, THIN = 5.0, 5e3, 2.0                        # track rule of scanner2.py; thinning spacing per slice (s)
GROUPS = [("123.900", 123.900e6), ("124.750", 124.750e6), ("125.903", 125.903e6), ("126.655", 126.655e6), ("127.523", 127.523e6),
          ("131.725", 131.725e6), ("131.824", 131.824e6), ("132.250", 132.250e6), ("132.352", 132.352e6), ("133.650", 133.650e6), ("136.975", 136.975e6)]

def group(f):
    j = min(range(len(GROUPS)), key=lambda i: abs(GROUPS[i][1] - f))
    return GROUPS[j][0] if abs(GROUPS[j][1] - f) <= 12e3 else "other"

def build(obs):
    """obs = [(t, f, tags, visit)] sorted by t -> tracks with the scanner2.py joining rule."""
    open_, allt = [], []
    for t, f, tags, v in obs:
        open_ = [tr for tr in open_ if t - tr["last"] <= GAP]
        tr = next((x for x in open_ if abs(x["f"] - f) <= DF), None)
        if tr is None:
            tr = dict(f=f, first=t, last=t, lv=v, n=1, narrow=("narrow" in tags)); open_.append(tr); allt.append(tr)
        else:
            if tr["lv"] != v: tr["n"] += 1
            tr.update(f=f, last=t, lv=v); tr["narrow"] = tr["narrow"] and ("narrow" in tags)
    return allt

data = {}
for r in runs:
    mode, started = db.execute("SELECT mode, started FROM runs8 WHERE run_id=?", (r,)).fetchone()
    vis = db.execute("SELECT visit, t_unix, k, n_events FROM visits WHERE run_id=? ORDER BY t_unix", (r,)).fetchall()
    obs = db.execute("SELECT t_unix, f_hz, tags, visit, k FROM obs8 WHERE run_id=? ORDER BY t_unix, visit", (r,)).fetchall()
    data[r] = dict(mode=mode, vis=vis, obs=obs, t0=vis[0][1], T=vis[-1][1] - vis[0][1])

print("TABLE A: per run (tracks rebuilt from obs8 with the scanner2 rule; per-minute counts give the standard error)")
print(f"{'run':>4} {'mode':>5} {'visits':>7} {'tracks':>7} {'per min':>11} {'wobble-only':>11} {'looks/trk':>9} {'>=2 looks':>9} {'top-2 slice time':>16}")
for r in runs:
    d = data[r]; tr = build([(t, f, tg, v) for t, f, tg, v, k in d["obs"]])
    mins = np.bincount(((np.array([x["first"] for x in tr]) - d["t0"]) // 60).astype(int), minlength=int(d["T"] // 60) + 1)[: int(d["T"] // 60)]
    kk = np.bincount([v[2] for v in d["vis"]]); top2 = np.sort(kk)[-2:].sum() / kk.sum()
    nar = sum(1 for x in tr if x["narrow"]); n = np.array([x["n"] for x in tr])
    print(f"{r:4d} {d['mode']:>5} {len(d['vis']):7d} {len(tr):7d} {mins.mean():5.1f}+-{mins.std(ddof=1) / np.sqrt(len(mins)):.1f} {nar:11d} {n.mean():9.2f} {100 * np.mean(n >= 2):8.0f}% {100 * top2:15.0f}%")
    d["tr"] = tr

print("\nTABLE B: tracks / hit visits / median duration of tracks with >= 2 looks (s), per channel group (merged within +-12 kHz)")
print(f"{'group':>8} " + " ".join(f"{'run ' + str(r) + ' ' + data[r]['mode']:>22}" for r in runs))
for g in [x[0] for x in GROUPS] + ["other"]:
    cells = []
    for r in runs:
        sel = [x for x in data[r]["tr"] if group(x["f"]) == g]; two = [x["last"] - x["first"] for x in sel if x["n"] >= 2]
        cells.append(f"{len(sel):4d}/{sum(x['n'] for x in sel):4d}/{(np.median(two) if two else float('nan')):6.2f}")
    print(f"{g:>8} " + " ".join(f"{c:>22}" for c in cells))

print(f"\nTABLE C: paired thinning (visits cut down to >= {THIN} s spacing per slice, a round-robin cadence), tracks from the SAME run")
print(f"{'run':>4} {'mode':>5} {'tracks all visits':>18} {'tracks thinned':>15} {'difference':>11} {'kept visits':>12}")
for r in runs:
    d = data[r]; last = {}; keep = set()
    for v, t, k, ne in d["vis"]:
        if k not in last or t - last[k] >= THIN - 0.05: keep.add(v); last[k] = t
    full = build([(t, f, tg, v) for t, f, tg, v, k in d["obs"]]); thin = build([(t, f, tg, v) for t, f, tg, v, k in d["obs"] if v in keep])
    print(f"{r:4d} {d['mode']:>5} {len(full):18d} {len(thin):15d} {len(full) - len(thin):+11d} {len(keep):6d}/{len(d['vis'])}")

print("\nTABLE D: durations first-hit to last-hit of tracks with >= 2 looks, strong channels (s): median / p90 / max")
for g in ("132.352", "125.903", "124.750", "131.725"):
    row = []
    for r in runs:
        du = [x["last"] - x["first"] for x in data[r]["tr"] if group(x["f"]) == g and x["n"] >= 2]
        row.append(f"{np.median(du):5.2f}/{np.percentile(du, 90):5.2f}/{np.max(du):5.2f} (n={len(du)})" if du else "   none")
    print(f"{g:>8} " + "   ".join(f"run {r} {data[r]['mode']}: {c}" for r, c in zip(runs, row)))
