"""Step 8a: live scanner core. Sweep -> per-visit 64 kHz deripple -> rolling baseline -> THR 3 detector -> 5 kHz channel tracks -> SQLite.
usage: python3 scanner.py LO_MHz HI_MHz GAIN_DB MINUTES [DB=rfsi.db]"""
import sys, time, json, sqlite3, queue, threading, platform
from collections import deque
import numpy as np
from scipy.signal import find_peaks
import scan

SR, F, USE, OFF = scan.SR, scan.F, scan.USE, scan.OFF
THR, WB = 3.0, 9
HIST, WARM, REFRESH, MIND = 60, 20, 5, 5      # baseline history (sweeps), detection warm-up, baseline refresh interval, min sweeps for deripple
T, TAGHZ = 64.0e3, 20e3

SCHEMA = """
CREATE TABLE IF NOT EXISTS runs(run_id INTEGER PRIMARY KEY, started TEXT, lo_hz REAL, hi_hz REAL, gain_db REAL, thr_db REAL, wb_khz INTEGER, meta TEXT);
CREATE TABLE IF NOT EXISTS sweeps(run_id INT, sweep INT, t_unix REAL, dur_s REAL, proc_ms REAL, n_events INT);
CREATE TABLE IF NOT EXISTS slices(run_id INT, sweep INT, k INT, centre_hz REAL, clip_pct REAL, rms REAL, valid INT, floor_db REAL);
CREATE TABLE IF NOT EXISTS tracks(track_id INTEGER PRIMARY KEY, run_id INT, f_hz REAL, first_sweep INT, last_sweep INT, first_t REAL, last_t REAL, n_hits INT, max_ex_db REAL);
CREATE TABLE IF NOT EXISTS observations(run_id INT, sweep INT, t_unix REAL, f_hz REAL, excess_db REAL, width_khz REAL, tags TEXT, track_id INT);
"""

class Proc:
    def __init__(self, db, rid, centres, lo, hi, q):
        self.db, self.rid, self.C, self.lo, self.hi, self.q = db, rid, centres, lo, hi, q
        self.m = np.abs(OFF) <= USE; self.use = np.flatnonzero(self.m); x = OFF[self.use]
        self.g0 = lo - 200e3; self.ng = int((hi - lo + 400e3) / 1e3) + 1
        self.i0, self.i1 = int((lo - self.g0) / 1e3), int((hi - self.g0) / 1e3)
        self.ix = []
        for fc in centres:
            idx = np.round((fc + x - self.g0) / 1e3).astype(int); ok = (idx >= 0) & (idx < self.ng); self.ix.append((idx[ok], ok))
        self.V = np.vander(x / 9e5, 4); self.PV = np.linalg.pinv(self.V)
        Bu = np.stack([np.cos(2 * np.pi * x / T), np.sin(2 * np.pi * x / T)], axis=1); self.PB = np.linalg.pinv(Bu)
        self.Ba = np.stack([np.cos(2 * np.pi * OFF / T), np.sin(2 * np.pi * OFF / T)], axis=1)
        self.kern = np.ones(WB) / WB
        self.hD, self.hS = deque(maxlen=HIST), deque(maxlen=HIST)
        self.medD = self.medS = None; self.peaks = []; self.open = []
        self.n_ev = self.n_tr = 0; self.pms = []; self.maxq = 0
        self.rawP, self.rawc, self.rawr, self.rawt = [], [], [], []

    def refresh(self, sw):
        if len(self.hD) >= MIND and (self.medD is None or sw % REFRESH == 0):
            self.medD = np.median(np.stack(self.hD), axis=0)
        if len(self.hS) >= WARM and (self.medS is None or sw % REFRESH == 0):
            self.medS = np.median(np.stack(self.hS), axis=0)
            w = 10 * np.log10(np.convolve(10 ** (self.medS / 10), np.ones(61) / 61, mode="same") + 1e-20)
            pk, _ = find_peaks(w, prominence=8, distance=150)
            self.peaks = [self.g0 + (max(p - 31, 0) + int(np.argmax(self.medS[max(p - 31, 0):p + 32]))) * 1e3 for p in pk]

    def process(self, sw, t0, dur, P, clip, rms):
        tp = time.time(); nk = len(self.C)
        self.rawP.append(P.astype(np.float32)); self.rawc.append(clip.copy()); self.rawr.append(rms.copy()); self.rawt.append(dur)
        D = 10 * np.log10(P.astype(float) + 1e-20); raw = D.copy(); valid = clip < 0.01
        if self.medD is not None:                                   # per-visit 64 kHz ripple removal (same maths as deripple.py)
            for k in range(nk):
                if not valid[k]: D[k] = self.medD[k]; continue      # clipped visit: replace by baseline (cannot trigger)
                R = (D[k] - self.medD[k])[self.use]
                R = np.clip(R - self.V @ (self.PV @ R), -3, 6)
                D[k] = D[k] - self.Ba @ (self.PB @ R)
        self.hD.append(raw.astype(np.float32))
        acc = np.zeros(self.ng); cnt = np.zeros(self.ng)
        for k in range(nk):
            idx, ok = self.ix[k]; v = (10 ** (D[k] / 10))[self.use][ok]
            acc += np.bincount(idx, weights=v, minlength=self.ng)[:self.ng]; cnt += np.bincount(idx, minlength=self.ng)[:self.ng]
        good = cnt > 0
        spec = np.interp(np.arange(self.ng), np.flatnonzero(good), acc[good] / cnt[good])
        sm = 10 * np.log10(np.convolve(spec, self.kern, mode="same") + 1e-20)
        self.hS.append(sm); self.refresh(sw)
        events = []
        if self.medS is not None:
            ex = sm - self.medS
            ii = np.flatnonzero(ex[self.i0:self.i1 + 1] >= THR) + self.i0
            if len(ii):
                for g in np.split(ii, np.flatnonzero(np.diff(ii) > 5) + 1):      # gap > 5 kHz = different signal
                    j = g[np.argmax(ex[g])]
                    events.append(dict(f=self.g0 + j * 1e3, ex=float(ex[j]), w=int(g[-1] - g[0] + 1)))
        strong = [e for e in events if e["ex"] >= 30]
        for e in events:
            tg = []
            near = [p for p in self.peaks if abs(e["f"] - p) < TAGHZ]
            if near: tg.append(f"near_steady={near[0] / 1e6:.3f}")
            for st in strong:
                if st is not e and abs(abs(e["f"] - st["f"]) - SR) < 10e3 and e["ex"] < st["ex"] - 25: tg.append(f"alias_of={st['f'] / 1e6:.3f}")
            if e["w"] > 30: tg.append("wide")
            if e["w"] <= 2: tg.append("narrow")
            e["tags"] = ",".join(tg)
        for e in events:
            tr = None
            if "alias_of" not in e["tags"]:
                tr = next((t for t in self.open if sw - t["last"] <= 2 and abs(t["f"] - e["f"]) <= 5e3), None)
                if tr:
                    tr.update(last=sw, n=tr["n"] + 1, mx=max(tr["mx"], e["ex"]), f=e["f"])
                    self.db.execute("UPDATE tracks SET last_sweep=?,last_t=?,n_hits=?,max_ex_db=?,f_hz=? WHERE track_id=?", (sw, t0, tr["n"], tr["mx"], e["f"], tr["id"]))
                else:
                    cur = self.db.execute("INSERT INTO tracks(run_id,f_hz,first_sweep,last_sweep,first_t,last_t,n_hits,max_ex_db) VALUES(?,?,?,?,?,?,1,?)", (self.rid, e["f"], sw, sw, t0, t0, e["ex"]))
                    tr = dict(id=cur.lastrowid, f=e["f"], last=sw, n=1, mx=e["ex"]); self.open.append(tr); self.n_tr += 1
                    print(f"  sweep {sw:4d} NEW track {e['f'] / 1e6:9.3f} MHz +{e['ex']:5.1f} dB width {e['w']} kHz {e['tags']}", flush=True)
            self.db.execute("INSERT INTO observations VALUES(?,?,?,?,?,?,?,?)", (self.rid, sw, t0, e["f"], e["ex"], e["w"], e["tags"], tr["id"] if tr else None))
        self.open = [t for t in self.open if sw - t["last"] <= 2]
        self.n_ev += len(events)
        self.db.executemany("INSERT INTO slices VALUES(?,?,?,?,?,?,?,?)", [(self.rid, sw, k, float(self.C[k]), float(clip[k]), float(rms[k]), int(valid[k]), float(np.median(raw[k][self.use]))) for k in range(nk)])
        ms = (time.time() - tp) * 1e3; self.pms.append(ms)
        self.db.execute("INSERT INTO sweeps VALUES(?,?,?,?,?,?)", (self.rid, sw, t0, dur, ms, len(events)))
        self.db.commit()
        if sw % 30 == 0:
            print(f"sweep {sw:4d} | queue {self.q.qsize()} | proc median {np.median(self.pms):.0f} ms | events {self.n_ev} | tracks {self.n_tr} | {'detecting' if self.medS is not None else 'warming up'}", flush=True)

def worker(proc, q):
    import traceback
    while True:
        item = q.get()
        if item is None: break
        try: proc.process(*item)
        except Exception: traceback.print_exc()
        proc.maxq = max(proc.maxq, q.qsize())

def capture_loop(centres, gain, minutes, q):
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
    ARGS = f"numchan=1 rtl=0,buflen={scan.BUF[0]},buffers={scan.BUF[1]}"
    tb = gr.top_block(); src = osmosdr.source(args=ARGS)
    src.set_sample_rate(SR); src.set_center_freq(centres[0]); src.set_freq_corr(0)
    src.set_dc_offset_mode(0); src.set_iq_balance_mode(0); src.set_gain_mode(False); src.set_gain(gain); src.set_bandwidth(0)
    info = dict(gnuradio=gr.version(), actual_gain=src.get_gain(), args=ARGS)
    print("args:", ARGS, "| actual gain:", info["actual_gain"], "| slices", len(centres), "| minutes", minutes, flush=True)
    col = Collector(); tb.connect(src, col); tb.start(); time.sleep(1.5)
    nk, sw, t_end, short = len(centres), 0, time.time() + minutes * 60, 0
    try:
        while time.time() < t_end:
            ts = time.time(); P = np.zeros((nk, F), np.float32); clip = np.zeros(nk); rms = np.zeros(nk)
            for k, fc in enumerate(centres):
                col.parts = []; col.need = 0; t0 = time.time()
                src.set_center_freq(fc); col.need = scan.DISCARD + scan.DWELL
                while col.need > 0 and time.time() - t0 < 4: time.sleep(0.005)
                x = np.concatenate(col.parts) if col.parts else np.zeros(0, np.complex64)
                if len(x) < scan.DISCARD + scan.DWELL:
                    short += 1; print(f"sweep {sw} centre {fc / 1e6:.1f}: only {len(x)} samples"); x = np.zeros(scan.DISCARD + scan.DWELL, np.complex64) + 1e-6
                P[k], clip[k], rms[k] = scan.psd(x[scan.DISCARD:])
            q.put((sw, ts, time.time() - ts, P, clip, rms)); sw += 1
    finally:
        tb.stop(); tb.wait()
    info["short_visits"] = short
    return info

if __name__ == "__main__":
    lo, hi, gain, minutes = float(sys.argv[1]) * 1e6, float(sys.argv[2]) * 1e6, float(sys.argv[3]), float(sys.argv[4])
    dbp = sys.argv[5] if len(sys.argv) > 5 else "rfsi.db"
    centres = scan.make_centres(lo, hi)
    db = sqlite3.connect(dbp, check_same_thread=False); db.executescript(SCHEMA)
    cur = db.execute("INSERT INTO runs(started,lo_hz,hi_hz,gain_db,thr_db,wb_khz,meta) VALUES(?,?,?,?,?,?,?)",
                     (time.strftime("%Y-%m-%d %H:%M:%S"), lo, hi, gain, THR, WB, "{}")); rid = cur.lastrowid; db.commit()
    q = queue.Queue(); proc = Proc(db, rid, centres, lo, hi, q)
    th = threading.Thread(target=worker, args=(proc, q)); th.start()
    info = {}
    try: info = capture_loop(centres, gain, minutes, q)
    except KeyboardInterrupt: print("stopped by user")
    finally: q.put(None); th.join()
    info.update(python=sys.version.split()[0], platform=platform.platform(), discard=scan.DISCARD, dwell=scan.DWELL, hist=HIST, warm=WARM)
    db.execute("UPDATE runs SET meta=? WHERE run_id=?", (json.dumps(info), rid)); db.commit()
    c = db.cursor()
    print("steady peaks at end (MHz):", " ".join(f"{p / 1e6:.3f}" for p in proc.peaks) or "none")
    if proc.rawP:
        import os
        os.makedirs("captures", exist_ok=True)
        fn = f"captures/scan_live{rid}_{lo / 1e6:.0f}-{hi / 1e6:.0f}MHz_g{gain}.npz"
        meta = dict(lo=lo, hi=hi, gain=gain, sweeps=len(proc.rawP), SR=SR, F=F, USE=USE, STEP=scan.STEP, DISCARD=scan.DISCARD, DWELL=scan.DWELL,
                    buf=scan.BUF, gnuradio=info.get("gnuradio"), time=time.strftime("%Y-%m-%d %H:%M:%S"), tag=f"live{rid}")
        np.savez_compressed(fn, P=np.stack(proc.rawP), clip=np.stack(proc.rawc), rms=np.stack(proc.rawr), times=np.array(proc.rawt), centres=centres, meta=json.dumps(meta))
        print("saved raw recording", fn, f"({os.path.getsize(fn) / 1e6:.1f} MB)")
    n, dur, pm, pmax = c.execute("SELECT count(*), avg(dur_s), avg(proc_ms), max(proc_ms) FROM sweeps WHERE run_id=?", (rid,)).fetchone()
    print(f"\nRUN {rid} done: {n} sweeps, mean sweep {dur:.2f} s, processing mean {pm:.0f} ms (max {pmax:.0f}), max queue backlog {proc.maxq}, short visits {info.get('short_visits')}")
    print("invalid (clipped) visits:", c.execute("SELECT count(*) FROM slices WHERE run_id=? AND valid=0", (rid,)).fetchone()[0],
          "| max rms:", round(c.execute("SELECT max(rms) FROM slices WHERE run_id=?", (rid,)).fetchone()[0], 3),
          "| alias-tagged observations:", c.execute("SELECT count(*) FROM observations WHERE run_id=? AND tags LIKE '%alias%'", (rid,)).fetchone()[0])
    print("\nchannels (5 kHz bins): tracks / total hit-sweeps / max excess dB")
    for f, nt, nh, mx in c.execute("SELECT round(f_hz/5000.0)*5000, count(*), sum(n_hits), max(max_ex_db) FROM tracks WHERE run_id=? GROUP BY 1 ORDER BY 3 DESC LIMIT 15", (rid,)):
        print(f"  {f / 1e6:9.3f} MHz  {nt:3d} tracks  {nh:4d} hits  +{mx:5.1f} dB")
