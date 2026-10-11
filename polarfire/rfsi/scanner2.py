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
