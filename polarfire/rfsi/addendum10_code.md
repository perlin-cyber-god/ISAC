
### scanner2.py
```python
"""Step 8d: live scanner with a scheduler (rr or act). Detection per VISIT (one slice per visit), tracks joined across slices by time.
usage: python3 scanner2.py LO_MHz HI_MHz GAIN_DB MINUTES MODE [G=32] [DB=rfsi8d.db]      MODE = rr | act
rr  = round-robin over the slices.
act = priority = (time since last visit) x (1 + G x EMA(0.1) of the slice's recent hits); any slice waiting > MAXWAIT s is visited first."""
import sys, time, json, sqlite3, platform
from collections import deque
import numpy as np
import scan

SR, F, USE, OFF = scan.SR, scan.F, scan.USE, scan.OFF
THR, WB = 3.0, 9
HIST, WARM, REFRESH, MIND = 60, 20, 5, 5       # baseline history (visits of one slice), detection warm-up (visits), refresh interval, min visits for deripple
T = 64.0e3
TRK_GAP, MAXWAIT = 5.0, 5.0                    # s: a track survives this long without a hit; exploration cap per slice

SCHEMA = """
CREATE TABLE IF NOT EXISTS runs8(run_id INTEGER PRIMARY KEY, started TEXT, lo_hz REAL, hi_hz REAL, gain_db REAL, thr_db REAL, mode TEXT, g REAL, maxwait_s REAL, meta TEXT);
CREATE TABLE IF NOT EXISTS visits(run_id INT, visit INT, t_unix REAL, k INT, retune INT, dur_ms REAL, proc_ms REAL, clip_pct REAL, rms REAL, valid INT, n_events INT);
CREATE TABLE IF NOT EXISTS tracks8(track_id INTEGER PRIMARY KEY, run_id INT, f_hz REAL, first_visit INT, last_visit INT, first_t REAL, last_t REAL, n_visits INT, max_ex_db REAL);
CREATE TABLE IF NOT EXISTS obs8(run_id INT, visit INT, t_unix REAL, k INT, f_hz REAL, excess_db REAL, width_khz REAL, tags TEXT, track_id INT);
"""

class Det:
    def __init__(self, db, rid, centres, lo, hi):
        self.db, self.rid, self.C = db, rid, centres
        nk = len(centres)
        self.use = np.flatnonzero(np.abs(OFF) <= USE); x = OFF[self.use]
        self.g0 = lo - 200e3
        i0, i1 = int((lo - self.g0) / 1e3), int((hi - self.g0) / 1e3)
        self.loc, self.cnt, self.a, self.n, self.lim = [], [], [], [], []
        for fc in centres:
            idx = np.round((fc + x - self.g0) / 1e3).astype(int); a = int(idx.min()); n = int(idx.max()) - a + 1
            self.loc.append(idx - a); self.cnt.append(np.bincount(idx - a, minlength=n).astype(float)); self.a.append(a); self.n.append(n)
            self.lim.append((max(5, i0 - a), min(n - 5, i1 - a + 1)))
        self.V = np.vander(x / 9e5, 4); self.PV = np.linalg.pinv(self.V)
        Bu = np.stack([np.cos(2 * np.pi * x / T), np.sin(2 * np.pi * x / T)], axis=1); self.PB = np.linalg.pinv(Bu)
        self.Ba = np.stack([np.cos(2 * np.pi * OFF / T), np.sin(2 * np.pi * OFF / T)], axis=1)
        self.kern = np.ones(WB) / WB
        self.hD = [deque(maxlen=HIST) for _ in range(nk)]; self.hS = [deque(maxlen=HIST) for _ in range(nk)]
        self.medD = [None] * nk; self.medS = [None] * nk; self.vc = [0] * nk
        self.open = []; self.n_tr = 0

    def process(self, vis, t0, k, P, clip, rms):
        """Returns (hit, n_events). A clipped visit is skipped (cannot trigger, does not enter the baselines)."""
        if clip >= 0.01: return False, 0
        D = 10 * np.log10(P.astype(float) + 1e-20); raw = D.copy()
        if self.medD[k] is not None:                                   # per-visit 64 kHz ripple removal (same maths as scanner.py)
            R = (D - self.medD[k])[self.use]
            R = np.clip(R - self.V @ (self.PV @ R), -3, 6)
            D = D - self.Ba @ (self.PB @ R)
        self.hD[k].append(raw.astype(np.float32))
        spec = np.bincount(self.loc[k], weights=(10 ** (D / 10))[self.use], minlength=self.n[k]) / self.cnt[k]
        sm = 10 * np.log10(np.convolve(spec, self.kern, mode="same") + 1e-20)
        self.hS[k].append(sm); self.vc[k] += 1; n = self.vc[k]
        if len(self.hD[k]) >= MIND and (self.medD[k] is None or n % REFRESH == 0): self.medD[k] = np.median(np.stack(self.hD[k]), axis=0)
        if len(self.hS[k]) >= WARM and (self.medS[k] is None or n % REFRESH == 0): self.medS[k] = np.median(np.stack(self.hS[k]), axis=0)
        events = []
        if self.medS[k] is not None:
            ex = sm - self.medS[k]; l0, l1 = self.lim[k]
            ii = np.flatnonzero(ex[l0:l1] >= THR) + l0
            if len(ii):
                for g in np.split(ii, np.flatnonzero(np.diff(ii) > 5) + 1):
                    j = int(g[np.argmax(ex[g])])
                    events.append(dict(f=self.g0 + (self.a[k] + j) * 1e3, ex=float(ex[j]), w=int(g[-1] - g[0] + 1)))
        for e in events:
            tg = []
            if e["w"] > 30: tg.append("wide")
            if e["w"] <= 2: tg.append("narrow")
            e["tags"] = ",".join(tg)
            tr = next((t for t in self.open if t0 - t["last_t"] <= TRK_GAP and abs(t["f"] - e["f"]) <= 5e3), None)
            if tr:
                if tr["lv"] != vis: tr["n"] += 1
                tr.update(last_t=t0, lv=vis, mx=max(tr["mx"], e["ex"]), f=e["f"])
                self.db.execute("UPDATE tracks8 SET last_visit=?,last_t=?,n_visits=?,max_ex_db=?,f_hz=? WHERE track_id=?", (vis, t0, tr["n"], tr["mx"], e["f"], tr["id"]))
            else:
                cu = self.db.execute("INSERT INTO tracks8(run_id,f_hz,first_visit,last_visit,first_t,last_t,n_visits,max_ex_db) VALUES(?,?,?,?,?,?,1,?)", (self.rid, e["f"], vis, vis, t0, t0, e["ex"]))
                tr = dict(id=cu.lastrowid, f=e["f"], last_t=t0, lv=vis, n=1, mx=e["ex"]); self.open.append(tr); self.n_tr += 1
                print(f"  visit {vis:5d} NEW track {e['f'] / 1e6:9.3f} MHz +{e['ex']:5.1f} dB width {e['w']} kHz {e['tags']}", flush=True)
            self.db.execute("INSERT INTO obs8 VALUES(?,?,?,?,?,?,?,?,?)", (self.rid, vis, t0, k, e["f"], e["ex"], e["w"], e["tags"], tr["id"]))
        self.open = [t for t in self.open if t0 - t["last_t"] <= TRK_GAP]
        return len(events) > 0, len(events)

def choose(mode, cur, now, last, ew, G):
    nk = len(last)
    if mode == "rr": return (cur + 1) % nk
    waits = [now - l for l in last]
    kmax = int(np.argmax(waits))
    if waits[kmax] > MAXWAIT: return kmax                              # exploration guarantee
    return int(np.argmax([w * (1 + G * e) for w, e in zip(waits, ew)]))

def run(lo, hi, gain, minutes, mode, G, dbp):
    from gnuradio import gr
    import osmosdr

    class Collector(gr.sync_block):
        def __init__(self):
            gr.sync_block.__init__(self, name="collector", in_sig=[np.complex64], out_sig=None)
            self.need, self.parts = 0, []
        def work(self, input_items, output_items):
            x = input_items[0]
            if self.need > 0:
                t = x[: self.need]; self.parts.append(t.copy()); self.need -= len(t)
            return len(x)

    centres = scan.make_centres(lo, hi); nk = len(centres)
    db = sqlite3.connect(dbp); db.executescript(SCHEMA)
    rid = db.execute("INSERT INTO runs8(started,lo_hz,hi_hz,gain_db,thr_db,mode,g,maxwait_s,meta) VALUES(?,?,?,?,?,?,?,?,?)",
                     (time.strftime("%Y-%m-%d %H:%M:%S"), lo, hi, gain, THR, mode, G, MAXWAIT, "{}")).lastrowid; db.commit()
    det = Det(db, rid, centres, lo, hi)
    ARGS = f"numchan=1 rtl=0,buflen={scan.BUF[0]},buffers={scan.BUF[1]}"
    tb = gr.top_block(); src = osmosdr.source(args=ARGS)
    src.set_sample_rate(SR); src.set_center_freq(centres[0]); src.set_freq_corr(0)
    src.set_dc_offset_mode(0); src.set_iq_balance_mode(0); src.set_gain_mode(False); src.set_gain(gain); src.set_bandwidth(0)
    info = dict(gnuradio=gr.version(), actual_gain=src.get_gain(), args=ARGS, mode=mode, G=G, maxwait=MAXWAIT)
    print("args:", ARGS, "| actual gain:", info["actual_gain"], "| slices", nk, "| minutes", minutes, "| mode", mode, "| G", G, flush=True)
    col = Collector(); tb.connect(src, col); tb.start(); time.sleep(1.5)
    t_start = time.time(); t_end = t_start + minutes * 60; nextp = t_start + 30
    last = [t_start] * nk; ew = [0.0] * nk; cur = -1; vis = 0; short = 0; nret = 0; inv = 0; maxrms = 0.0
    vt, pt = [], []; slice_t = [[] for _ in range(nk)]
    try:
        while time.time() < t_end:
            t0 = time.time(); k = choose(mode, cur, t0, last, ew, G)
            col.parts = []; col.need = 0
            ret = int(k != cur)
            if ret: src.set_center_freq(centres[k]); cur = k; nret += 1
            col.need = scan.DISCARD + scan.DWELL
            while col.need > 0 and time.time() - t0 < 4: time.sleep(0.005)
            x = np.concatenate(col.parts) if col.parts else np.zeros(0, np.complex64)
            if len(x) < scan.DISCARD + scan.DWELL:
                short += 1; print(f"visit {vis} slice {k}: only {len(x)} samples"); last[k] = time.time(); continue
            P, clip, rms = scan.psd(x[scan.DISCARD:]); maxrms = max(maxrms, rms)
            tp = time.time(); hit, nev = det.process(vis, t0, k, P, clip, rms); pms = (time.time() - tp) * 1e3
            t1 = time.time(); last[k] = t1; ew[k] = 0.9 * ew[k] + 0.1 * float(hit)
            valid = int(clip < 0.01); inv += 1 - valid
            db.execute("INSERT INTO visits VALUES(?,?,?,?,?,?,?,?,?,?,?)", (rid, vis, t0, k, ret, (t1 - t0) * 1e3, pms, float(clip), float(rms), valid, nev))
            vt.append((t1 - t0) * 1e3); pt.append(pms); slice_t[k].append(t0); vis += 1
            if vis % 25 == 0: db.commit()
            if t1 >= nextp:
                nextp += 30
                print(f"t {t1 - t_start:5.0f} s | visits {vis} | mean visit {np.mean(vt):.0f} ms | tracks {det.n_tr} | {'detecting' if all(m is not None for m in det.medS) else 'warming up'}", flush=True)
    except KeyboardInterrupt:
        print("stopped by user")
    finally:
        tb.stop(); tb.wait()
    el = time.time() - t_start; info.update(short_visits=short, python=sys.version.split()[0], platform=platform.platform(), discard=scan.DISCARD, dwell=scan.DWELL)
    db.execute("UPDATE runs8 SET meta=? WHERE run_id=?", (json.dumps(info), rid)); db.commit()
    if not vis: print("no visits"); return
    c = db.cursor()
    print(f"\nRUN {rid} ({mode}, G={G}): {vis} visits in {el:.0f} s | visit time mean {np.mean(vt):.0f} ms, median {np.median(vt):.0f}, max {np.max(vt):.0f} | processing median {np.median(pt):.1f} ms, max {np.max(pt):.0f} | "
          f"visits with retune {100 * nret / vis:.0f} % | short visits {short} | clipped visits {inv} | max rms {maxrms:.3f}")
    print("per slice: centre MHz, visits, revisit gap median / p95 / max (s):")
    for k in range(nk):
        g = np.diff(slice_t[k]) if len(slice_t[k]) > 1 else np.array([np.nan])
        print(f"  {centres[k] / 1e6:6.1f}  {len(slice_t[k]):4d}   {np.nanmedian(g):5.2f} / {np.nanpercentile(g, 95):5.2f} / {np.nanmax(g):5.2f}")
    n, avgv, two = c.execute("SELECT count(*), avg(n_visits), avg(n_visits>=2) FROM tracks8 WHERE run_id=?", (rid,)).fetchone()
    if n: print(f"tracks {n} ({n / (el / 60):.1f} per min), mean visits per track {avgv:.2f}, share with >= 2 visits {100 * two:.0f} %")
    print("\nchannels (5 kHz bins): tracks / total visits-with-hit / max excess dB")
    for f, nt, nh, mx in c.execute("SELECT round(f_hz/5000.0)*5000, count(*), sum(n_visits), max(max_ex_db) FROM tracks8 WHERE run_id=? GROUP BY 1 ORDER BY 3 DESC LIMIT 15", (rid,)):
        print(f"  {f / 1e6:9.3f} MHz  {nt:3d} tracks  {nh:4d} hits  +{mx:5.1f} dB")

if __name__ == "__main__":
    lo, hi, gain, minutes = float(sys.argv[1]) * 1e6, float(sys.argv[2]) * 1e6, float(sys.argv[3]), float(sys.argv[4])
    mode = sys.argv[5]; G = float(sys.argv[6]) if len(sys.argv) > 6 else 32.0; dbp = sys.argv[7] if len(sys.argv) > 7 else "rfsi8d.db"
    assert mode in ("rr", "act"), "MODE must be rr or act"
    run(lo, hi, gain, minutes, mode, G, dbp)
```

### sim8c2.py
```python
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
```

### gscan.py
```python
"""Step 8c2 part 2: activity weight g scan for the plain activity-weighted scheduler (offline). Needs sim8c.py and sim8c2.py in the same folder."""
import numpy as np, sim8c2, sim8c
T, R = 3600, 20
print(f"{'g':>5} {'seen':>6} {'voice':>6} {'short':>6} {'lat s':>6} | idle slice 118.9 revisit median/p95 s | busy slice 125.3 median/p95 s")
for g in (8, 32, 64, 128, 256, 1000):
    res = [sim8c.simulate("act", s, T, g) for s in range(R)]
    m = lambda k: np.nanmean([r[k] for r in res]); gg = lambda k, i: np.nanmean([r[k][i] for r in res])
    print(f"{g:5d} {100 * m('det'):6.1f} {100 * m('voice'):6.1f} {100 * m('short'):6.1f} {m('lat'):6.2f} | {gg('g0', 0):6.1f}/{gg('g0', 1):6.1f} | {gg('g4', 0):5.1f}/{gg('g4', 1):5.1f}")
```

### report8d.py
```python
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
```

### report8e.py
```python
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
```
