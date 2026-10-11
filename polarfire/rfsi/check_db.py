"""Step 8b: compare the live DB with an offline replay of the SAME raw recording (no hardware).
usage: python3 check_db.py rfsi.db RUN_ID captures/scan_liveN_....npz
(A) replica = the live pipeline re-run offline with rolling baselines (must equal the DB); (B) whole-run median baseline for comparison."""
import sys, json, sqlite3
import numpy as np
dbp, rid, fn = sys.argv[1], int(sys.argv[2]), sys.argv[3]
d = np.load(fn); meta = json.loads(str(d["meta"])); P = d["P"].astype(float); C = d["centres"]
ns, nk, F = P.shape; lo, hi, SR, USE = meta["lo"], meta["hi"], meta["SR"], meta["USE"]
OFF = (np.arange(F) - F // 2) * SR / F; use = np.flatnonzero(np.abs(OFF) <= USE); x = OFF[use]
THR, WB, HIST, WARM, T = 3.0, 9, 60, 20, 64.0e3
V = np.vander(x / 9e5, 4); PV = np.linalg.pinv(V)
PB = np.linalg.pinv(np.stack([np.cos(2 * np.pi * x / T), np.sin(2 * np.pi * x / T)], axis=1))
Ba = np.stack([np.cos(2 * np.pi * OFF / T), np.sin(2 * np.pi * OFF / T)], axis=1)
g0 = lo - 200e3; ng = int((hi - lo + 400e3) / 1e3) + 1; i0, i1 = int((lo - g0) / 1e3), int((hi - g0) / 1e3)
ix = []
for fc in C:
    idx = np.round((fc + x - g0) / 1e3).astype(int); ok = (idx >= 0) & (idx < ng); ix.append((idx[ok], ok))
cnt = sum(np.bincount(i, minlength=ng)[:ng] for i, _ in ix); good = cnt > 0; kern = np.ones(WB) / WB
raw = 10 * np.log10(P + 1e-20)

def stitch(Dv):
    acc = np.zeros(ng)
    for k in range(nk):
        i, ok = ix[k]; acc += np.bincount(i, weights=(10 ** (Dv[k] / 10))[use][ok], minlength=ng)[:ng]
    spec = np.interp(np.arange(ng), np.flatnonzero(good), acc[good] / cnt[good])
    return 10 * np.log10(np.convolve(spec, kern, mode="same") + 1e-20)

def events(row):
    ii = np.flatnonzero(row[i0:i1 + 1] >= THR) + i0; out = []
    if len(ii):
        for g in np.split(ii, np.flatnonzero(np.diff(ii) > 5) + 1):
            j = g[np.argmax(row[g])]; out.append((int(j), float(row[j])))
    return out

# (A) replica of the live pipeline: rolling baselines
medD, sm_rep = None, np.zeros((ns, ng))
for s in range(ns):
    Dv = raw[s].copy()
    if medD is not None:
        for k in range(nk):
            R = (Dv[k] - medD[k])[use]; R = np.clip(R - V @ (PV @ R), -3, 6); Dv[k] = Dv[k] - Ba @ (PB @ R)
    sm_rep[s] = stitch(Dv)
    w = raw[max(0, s - HIST + 1):s + 1]
    if len(w) >= 5 and (medD is None or s % 5 == 0): medD = np.median(w, axis=0)
medS, ex_rep = None, np.full((ns, ng), np.nan)
for s in range(ns):
    h = sm_rep[max(0, s - HIST + 1):s + 1]
    if len(h) >= WARM and (medS is None or s % 5 == 0): medS = np.median(h, axis=0)
    if medS is not None: ex_rep[s] = sm_rep[s] - medS
# (B) whole-run median baseline (deripple.py maths)
med = np.median(raw, axis=0); D2 = raw.copy()
for k in range(nk):
    R = (raw[:, k, :] - med[k])[:, use]; R = np.clip(R - (R @ PV.T) @ V.T, -3, 6); D2[:, k, :] = raw[:, k, :] - (R @ PB.T) @ Ba.T
sm_off = np.array([stitch(D2[s]) for s in range(ns)]); ex_off = sm_off - np.median(sm_off, axis=0)

db = sqlite3.connect(dbp)
dbo = {}
for s, f, e in db.execute("SELECT sweep, f_hz, excess_db FROM observations WHERE run_id=?", (rid,)): dbo.setdefault(s, []).append((int(round((f - g0) / 1e3)), e))
rep = {s: events(ex_rep[s]) for s in range(ns) if not np.isnan(ex_rep[s][0])}
off = {s: events(ex_off[s]) for s in range(WARM - 1, ns)}

def compare(a, b, na, nb, sweeps):
    m = ao = bo = 0; lst = []
    for s in sweeps:
        A, B = a.get(s, []), b.get(s, []); usedB = set()
        for j, e in A:
            hit = next((i for i, (jb, _) in enumerate(B) if i not in usedB and abs(jb - j) <= 1), None)
            if hit is None: ao += 1; lst.append((s, f"{na}-only", g0 + j * 1e3, e))
            else: usedB.add(hit); m += 1
        for i, (jb, eb) in enumerate(B):
            if i not in usedB: bo += 1; lst.append((s, f"{nb}-only", g0 + jb * 1e3, eb))
    print(f"  matched {m} | {na}-only {ao} | {nb}-only {bo}")
    for s, w, f, e in lst[:12]: print(f"    sweep {s:3d} {w:11s} {f / 1e6:9.3f} MHz  excess {e:+.2f} dB")
    if len(lst) > 12: print(f"    ... {len(lst) - 12} more")
sw = range(WARM - 1, ns)
print(f"{ns} sweeps, DB observations {sum(len(v) for v in dbo.values())}, replica events {sum(len(v) for v in rep.values())}, whole-run events {sum(len(v) for v in off.values())}")
print("\n(A) DB vs replica of the live pipeline (must match, tolerance +/-1 kHz):"); compare(dbo, rep, "DB", "replica", sw)
print("\n(B) replica (rolling baseline) vs whole-run median baseline:"); compare(rep, off, "rolling", "whole", sw)
print("\nhit-sweeps per channel (+/-4 kHz around the centre) | DB / replica / whole-run:")
for fc in (125.897, 125.908, 126.655, 127.523, 132.356, 133.650, 131.725, 123.898):
    j = int(round((fc * 1e6 - g0) / 1e3))
    c = lambda E: sum(any(abs(jj - j) <= 4 for jj, _ in E.get(s, [])) for s in sw)
    print(f"  {fc:8.3f} MHz  {c(dbo):3d} / {c(rep):3d} / {c(off):3d}")
j1, j2 = int(round((132.356e6 - g0) / 1e3)), int(round((133.647e6 - g0) / 1e3))
both = [s for s in sw if any(abs(jj - j1) <= 4 and e >= 20 for jj, e in rep.get(s, [])) and any(abs(jj - j2) <= 4 and e >= 20 for jj, e in rep.get(s, []))]
a1 = sum(any(abs(jj - j1) <= 4 and e >= 20 for jj, e in rep.get(s, [])) for s in sw); a2 = sum(any(abs(jj - j2) <= 4 and e >= 20 for jj, e in rep.get(s, [])) for s in sw)
print(f"\nco-occurrence >= 20 dB: 132.356 in {a1} sweeps, 133.647 in {a2} sweeps, both in {len(both)}: sweeps {both}")
