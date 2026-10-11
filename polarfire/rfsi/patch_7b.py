"""Step 7b patch: scan.py activity report gets hit-sweep runs, steady-peak (sideband) tags, and replay-time THR/WB arguments."""
s = open("scan.py").read()
def rep(old, new):
    global s
    assert s.count(old) == 1, "pattern not found exactly once: " + old[:60]
    s = s.replace(old, new)
rep("""    for i, p in enumerate(pk):
        c = float(p)
""", """    pkf = []
    for i, p in enumerate(pk):
        c = float(p)
""")
rep("""        f = g0 + c * 1e3
        if f < lo or f > hi: continue
        print(f"  {f / 1e6:8.3f} MHz  {sm[p] - floor:5.1f} dB above floor\"""", """        f = g0 + c * 1e3
        if f < lo or f > hi: continue
        pkf.append(f)
        print(f"  {f / 1e6:8.3f} MHz  {sm[p] - floor:5.1f} dB above floor\"""")
rep("""        rows.append((f, float(ex[:, g].max()), int(hit[:, g].any(axis=1).sum())))""",
    """        rows.append((f, float(ex[:, g].max()), int(hit[:, g].any(axis=1).sum()), np.where(hit[:, g].any(axis=1))[0]))""")
rep("""    for f, mx, n in sorted(rows, key=lambda r: -r[1])[:40]:
        print(f"  {f / 1e6:9.3f} MHz  max +{mx:5.1f} dB  hit in {n:2d}/{ns} sweeps" + ("  [near slice centre / DC bin]" if any(abs(f - c0) < 5e3 for c0 in centres) else ""))
""", """    def runs(ix):
        out, a, b = [], ix[0], ix[0]
        for v in list(ix[1:]) + [None]:
            if v is not None and v == b + 1: b = v; continue
            out.append(f"{a}-{b}" if b > a else f"{a}")
            if v is not None: a = b = v
        return ",".join(out)
    for f, mx, n, sws in sorted(rows, key=lambda r: -r[1])[:40]:
        tag = ""
        if pkf:
            pf = min(pkf, key=lambda q: abs(q - f))
            if abs(f - pf) < 250e3: tag = f"  [{(f - pf) / 1e3:+.0f} kHz from steady peak {pf / 1e6:.3f}]"
        dcf = "  [near slice centre / DC bin]" if any(abs(f - c0) < 5e3 for c0 in centres) else ""
        print(f"  {f / 1e6:9.3f} MHz  max +{mx:5.1f} dB  hit in {n:2d}/{ns} sweeps (sweeps {runs(sws)}){tag}{dcf}")
    iso = sum(1 for r in rows if not pkf or min(abs(r[0] - q) for q in pkf) >= 250e3)
    print(f"  clusters NOT within 250 kHz of a steady peak: {iso} of {len(rows)}")
""")
rep("""        d = np.load(sys.argv[2]); meta = json.loads(str(d["meta"])); print("replay:", meta)""",
    """        if len(sys.argv) > 3: THR = float(sys.argv[3])
        if len(sys.argv) > 4: WB = int(sys.argv[4])
        d = np.load(sys.argv[2]); meta = json.loads(str(d["meta"])); print("replay:", meta, "| THR", THR, "WB", WB)""")
rep("""       python3 scan.py --replay captures/scan_TAG_xxx.npz     (analysis only, no hardware)""",
    """       python3 scan.py --replay captures/scan_TAG_xxx.npz [THR_dB] [WB_kHz]   (analysis only, no hardware)""")
open("scan.py", "w").write(s)
print("patched scan.py")
