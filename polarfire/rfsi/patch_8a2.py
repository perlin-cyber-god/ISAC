s = open("scanner.py").read()
def rep(old, new):
    global s
    assert s.count(old) == 1, "pattern not found exactly once: " + old[:60]
    s = s.replace(old, new)
rep("        self.n_ev = self.n_tr = 0; self.pms = []; self.maxq = 0",
    "        self.n_ev = self.n_tr = 0; self.pms = []; self.maxq = 0\n        self.rawP, self.rawc, self.rawr, self.rawt = [], [], [], []")
rep("        tp = time.time(); nk = len(self.C)\n",
    "        tp = time.time(); nk = len(self.C)\n        self.rawP.append(P.astype(np.float32)); self.rawc.append(clip.copy()); self.rawr.append(rms.copy()); self.rawt.append(dur)\n")
rep("pk, _ = find_peaks(w, prominence=10, distance=150)", "pk, _ = find_peaks(w, prominence=8, distance=150)")
rep('            if e["w"] > 30: tg.append("wide")', '            if e["w"] > 30: tg.append("wide")\n            if e["w"] <= 2: tg.append("narrow")')
rep("    c = db.cursor()\n",
    """    c = db.cursor()
    print("steady peaks at end (MHz):", " ".join(f"{p / 1e6:.3f}" for p in proc.peaks) or "none")
    if proc.rawP:
        import os
        os.makedirs("captures", exist_ok=True)
        fn = f"captures/scan_live{rid}_{lo / 1e6:.0f}-{hi / 1e6:.0f}MHz_g{gain}.npz"
        meta = dict(lo=lo, hi=hi, gain=gain, sweeps=len(proc.rawP), SR=SR, F=F, USE=USE, STEP=scan.STEP, DISCARD=scan.DISCARD, DWELL=scan.DWELL,
                    buf=scan.BUF, gnuradio=info.get("gnuradio"), time=time.strftime("%Y-%m-%d %H:%M:%S"), tag=f"live{rid}")
        np.savez_compressed(fn, P=np.stack(proc.rawP), clip=np.stack(proc.rawc), rms=np.stack(proc.rawr), times=np.array(proc.rawt), centres=centres, meta=json.dumps(meta))
        print("saved raw recording", fn, f"({os.path.getsize(fn) / 1e6:.1f} MB)")
""")
open("scanner.py", "w").write(s)
print("patched scanner.py")
