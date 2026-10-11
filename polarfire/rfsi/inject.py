"""Step 7c: detector characterisation by signal injection into a recorded scan (replay, no hardware).
usage: python3 inject.py captures/scan_TAG.npz [THR=6] [WB=9] [trials=30]
A CW carrier of known level is added (in the power-spectrum domain: scan.psd of a synthetic tone) to 3 consecutive sweeps of the real
recording at a random free frequency; we count how often the activity detector finds it (cluster within 10 kHz, hit in >= 2 of the 3
sweeps) and how many unrelated clusters appear. Level = carrier peak above the local noise per FFT bin (0.586 kHz bin)."""
import sys, json
import numpy as np
import scan

def stitch(P, centres, lo, hi):
    ns, nk = P.shape[:2]
    g0 = lo - 200e3; ng = int((hi - lo + 400e3) / 1e3) + 1; m = np.abs(scan.OFF) <= scan.USE
    spec = np.zeros((ns, ng))
    for s in range(ns):
        acc = np.zeros(ng); cnt = np.zeros(ng)
        for k in range(nk):
            idx = np.round((centres[k] + scan.OFF[m] - g0) / 1e3).astype(int); ok = (idx >= 0) & (idx < ng)
            np.add.at(acc, idx[ok], P[s, k][m][ok]); np.add.at(cnt, idx[ok], 1)
        sp = np.where(cnt > 0, acc / np.maximum(cnt, 1), np.nan)
        good = ~np.isnan(sp); spec[s] = np.interp(np.arange(ng), np.arange(ng)[good], sp[good])
    return spec, g0

def detect(spec, g0, lo, hi, thr, wb):
    """Same logic as the ACTIVITY part of scan.analyse: (freq, max excess dB, sweeps hit) per cluster."""
    ns = spec.shape[0]
    sw = np.array([10 * np.log10(np.convolve(spec[s], np.ones(wb) / wb, mode="same") + 1e-20) for s in range(ns)])
    ex = sw - np.median(sw, axis=0); hit = ex >= thr
    ii = np.where(hit.any(axis=0))[0]
    groups = np.split(ii, np.where(np.diff(ii) > 10)[0] + 1) if len(ii) else []
    rows = []
    for g in groups:
        f = g0 + g[np.argmax(ex[:, g].max(axis=0))] * 1e3
        if lo <= f <= hi: rows.append((f, float(ex[:, g].max()), np.where(hit[:, g].any(axis=1))[0]))
    return rows

if __name__ == "__main__":
    fn = sys.argv[1]
    thr = float(sys.argv[2]) if len(sys.argv) > 2 else 6.0
    wb = int(sys.argv[3]) if len(sys.argv) > 3 else 9
    ntr = int(sys.argv[4]) if len(sys.argv) > 4 else 30
    d = np.load(fn); meta = json.loads(str(d["meta"])); P = d["P"].astype(float); C = d["centres"]; lo, hi = meta["lo"], meta["hi"]
    ns, nk = P.shape[:2]
    print("file:", fn, "| THR", thr, "WB", wb, "| trials per level", ntr, "| sweeps", ns, "slices", nk)
    spec, g0 = stitch(P, C, lo, hi)
    base = detect(spec, g0, lo, hi, thr, wb)
    print(f"baseline clusters in the recording (no injection): {len(base)}")
    mdb = 10 * np.log10(np.median(spec, axis=0) + 1e-20)
    sm = 10 * np.log10(np.convolve(10 ** (mdb / 10), np.ones(61) / 61, mode="same"))
    w = np.hanning(scan.F); G = w.sum() ** 2 / (w ** 2).sum()                      # tone peak power = A^2 * G
    t = np.arange(scan.DWELL) / scan.SR
    rng = np.random.default_rng(1)
    print(f"\n{'level dB':>8} {'detected':>9} {'rate':>6} {'all 3 sweeps':>13} {'mean max excess dB':>19} {'extra clusters':>15}")
    for L in (6, 9, 12, 15, 18, 21, 24):
        det = full = extra = 0; exs = []; done = 0
        while done < ntr:
            k = int(rng.integers(nk)); j = int(rng.integers(scan.F // 2 - 1400, scan.F // 2 + 1400))   # |offset| < 820 kHz? (checked below)
            o = scan.OFF[j]
            if abs(o) > 650e3: continue                                            # only one slice covers this frequency
            f = C[k] + o; gi = int(round((f - g0) / 1e3))
            if f < lo + 50e3 or f > hi - 50e3: continue
            if abs(o) < 20e3: continue                                             # keep away from the DC bin
            loc = sm[max(gi - 500, 0): gi + 501]
            if sm[max(gi - 100, 0): gi + 101].max() - np.median(loc) > 4: continue   # not on top of a steady signal
            if any(abs(r[0] - f) < 150e3 for r in base): continue                  # not next to a known cluster
            N = 10 ** (np.median(loc) / 10)                                        # noise power per bin (linear)
            A = np.sqrt(N * 10 ** (L / 10) / G)
            ptone = scan.psd((A * np.exp(2j * np.pi * o * t)).astype(np.complex64))[0]
            s0 = int(rng.integers(0, ns - 3)); tgt = {s0, s0 + 1, s0 + 2}
            P2 = P.copy()
            for s in tgt: P2[s, k] += ptone
            sp2, _ = stitch(P2, C, lo, hi)
            rows = detect(sp2, g0, lo, hi, thr, wb)
            near = [r for r in rows if abs(r[0] - f) <= 10e3 and len(tgt & set(r[2].tolist())) >= 2]
            if near:
                det += 1; exs.append(max(r[1] for r in near)); full += int(any(tgt <= set(r[2].tolist()) for r in near))
            extra += sum(1 for r in rows if abs(r[0] - f) > 10e3 and not any(abs(r[0] - b[0]) < 5e3 for b in base))
            done += 1
        print(f"{L:8d} {det:5d}/{ntr:<3d} {100 * det / ntr:5.0f}% {full:7d}/{ntr:<5d} {np.mean(exs) if exs else float('nan'):19.1f} {extra:15d}")
