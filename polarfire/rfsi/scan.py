"""Step 7a: record + replay a band scan. Slices stepped 1.6 MHz (200 kHz overlap), fixed gain, PSD of every visit saved.
usage: python3 scan.py LO_MHz HI_MHz GAIN_DB N_SWEEPS TAG    (capture, save captures/scan_TAG_*.npz, then analyse)
       python3 scan.py --replay captures/scan_TAG_xxx.npz [THR_dB] [WB_kHz]   (analysis only, no hardware)"""
import sys, time, json, os
import numpy as np

SR, F = 2.4e6, 4096
USE, STEP = 900e3, 1.6e6                              # trust +/-900 kHz of each slice; step 1.6 MHz
DISCARD, DWELL = int(0.06 * SR), int(0.1 * SR)
BUF = (16384, 15)
OFF = (np.arange(F) - F // 2) * SR / F
THR, WB = 6.0, 9                                      # burst threshold (dB over per-bin median) and burst smoothing (kHz)

def make_centres(lo, hi):
    return lo + USE + STEP * np.arange(int(np.ceil((hi - lo - 2 * USE) / STEP)) + 1)

def psd(x):
    """Average power spectrum (linear, relative), fftshifted; plus clip % and rms."""
    nf = len(x) // F; w = np.hanning(F)
    X = np.fft.fftshift(np.fft.fft(x[: nf * F].reshape(nf, F) * w, axis=1), axes=1)
    p = np.mean(np.abs(X) ** 2, axis=0) / np.sum(w ** 2)
    clip = 100 * float(np.mean((np.abs(x.real) > .98) | (np.abs(x.imag) > .98)))
    return p, clip, float(np.sqrt(np.mean(np.abs(x) ** 2)))

def analyse(P, clip, rms, times, centres, lo, hi):
    """P: (sweeps, slices, F) linear PSD. Prints timing, overlap check, DC check, stage-1 peak list, activity (burst) list."""
    from scipy.signal import find_peaks
    import warnings
    ns, nk = P.shape[:2]
    db = 10 * np.log10(P + 1e-20); med = np.median(db, axis=0)
    print(f"\nslices {nk}, centres {centres[0] / 1e6:.1f} .. {centres[-1] / 1e6:.1f} MHz, sweeps {ns}; sweep time median {np.median(times):.2f} s (max {np.max(times):.2f}) -> {(hi - lo) / 1e6 / np.median(times):.1f} MHz/s")
    print(f"clip per slice, max over sweeps (%): " + " ".join(f"{c:.3f}" for c in clip.max(axis=0)))
    print(f"rms range {rms.min():.3f}-{rms.max():.3f}")
    print("\noverlap check (median over sweeps, mean power in the 200 kHz overlap, slice k vs k+1):")
    print(f"{'join MHz':>9} {'k dB':>7} {'k+1 dB':>7} {'diff':>6}")
    diffs = []
    for k in range(nk - 1):
        a = med[k][(OFF >= USE - 200e3) & (OFF <= USE)]; b = med[k + 1][(OFF <= -USE + 200e3) & (OFF >= -USE)]
        la, lb = 10 * np.log10(np.mean(10 ** (a / 10))), 10 * np.log10(np.mean(10 ** (b / 10)))
        diffs.append(la - lb); print(f"{(centres[k] + USE - 100e3) / 1e6:9.2f} {la:7.2f} {lb:7.2f} {la - lb:6.2f}")
    print(f"overlap diff: median {np.median(diffs):+.2f} dB, max |diff| {np.max(np.abs(diffs)):.2f} dB")
    near = np.abs(OFF) <= 2e3; ring = (np.abs(OFF) >= 5e3) & (np.abs(OFF) <= 30e3)
    print("DC excess dB per slice: " + " ".join(f"{float(np.max(med[k][near]) - np.median(med[k][ring])):+.1f}" for k in range(nk)))
    # stitched spectra on a 1 kHz grid, one per sweep
    g0 = lo - 200e3; ng = int((hi - lo + 400e3) / 1e3) + 1; m = np.abs(OFF) <= USE
    spec = np.full((ns, ng), np.nan)
    for s in range(ns):
        acc = np.zeros(ng); cnt = np.zeros(ng)
        for k in range(nk):
            idx = np.round((centres[k] + OFF[m] - g0) / 1e3).astype(int); ok = (idx >= 0) & (idx < ng)
            np.add.at(acc, idx[ok], P[s, k][m][ok]); np.add.at(cnt, idx[ok], 1)
        spec[s] = np.where(cnt > 0, acc / np.maximum(cnt, 1), np.nan)
        good = ~np.isnan(spec[s]); spec[s] = np.interp(np.arange(ng), np.arange(ng)[good], spec[s][good])
    sdb = np.median(10 * np.log10(spec + 1e-20), axis=0)
    lin = 10 ** (sdb / 10); W = 61
    sm = 10 * np.log10(np.convolve(lin, np.ones(W) / W, mode="same")); floor = float(np.median(sm))
    pk, pr = find_peaks(sm, prominence=10, distance=150)
    print(f"\nSTAGE-1 PEAKS (median over sweeps = steady signals): floor {floor:.1f} dB; prominence >= 10 dB, {W} kHz smoothing, >= 150 kHz apart")
    pkf = []
    for i, p in enumerate(pk):
        c = float(p)
        for _ in range(4):
            a, b = max(int(round(c)) - 100, 0), min(int(round(c)) + 101, ng)
            c = float(np.sum(np.arange(a, b) * lin[a:b]) / np.sum(lin[a:b]))
        f = g0 + c * 1e3
        if f < lo or f > hi: continue
        pkf.append(f)
        print(f"  {f / 1e6:8.3f} MHz  {sm[p] - floor:5.1f} dB above floor" + ("  [near slice centre / DC bin]" if any(abs(f - c0) < 5e3 for c0 in centres) else ""))
    # activity: per-sweep excess over the per-bin median across sweeps
    sw = np.array([10 * np.log10(np.convolve(spec[s], np.ones(WB) / WB, mode="same") + 1e-20) for s in range(ns)])
    ex = sw - np.median(sw, axis=0); hit = ex >= THR
    ii = np.where(hit.any(axis=0))[0]
    groups = np.split(ii, np.where(np.diff(ii) > 10)[0] + 1) if len(ii) else []
    rows = []
    for g in groups:
        f = g0 + g[np.argmax(ex[:, g].max(axis=0))] * 1e3
        if f < lo or f > hi: continue
        rows.append((f, float(ex[:, g].max()), int(hit[:, g].any(axis=1).sum()), np.where(hit[:, g].any(axis=1))[0]))
    print(f"\nACTIVITY (a bin is 'hit' in a sweep if it is >= {THR:.0f} dB above its own median over sweeps, {WB} kHz smoothing): {len(rows)} clusters")
    def runs(ix):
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
    if len(rows) > 40: print(f"  ... {len(rows) - 40} weaker clusters not shown")
    cnt = [len(find_peaks(10 * np.log10(np.convolve(spec[s], np.ones(W) / W, mode="same") + 1e-20), prominence=10, distance=150)[0]) for s in range(ns)]
    print(f"stage-1 peaks per sweep: min {min(cnt)} max {max(cnt)}")

def capture(lo, hi, gain, nsw, tag):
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

    centres = make_centres(lo, hi)
    ARGS = f"numchan=1 rtl=0,buflen={BUF[0]},buffers={BUF[1]}"
    print("args:", ARGS, "| band", lo / 1e6, "-", hi / 1e6, "MHz | gain", gain, "| slices", len(centres), "| sweeps", nsw)
    tb = gr.top_block(); src = osmosdr.source(args=ARGS)
    src.set_sample_rate(SR); src.set_center_freq(centres[0]); src.set_freq_corr(0)
    src.set_dc_offset_mode(0); src.set_iq_balance_mode(0)
    src.set_gain_mode(False); src.set_gain(gain); src.set_bandwidth(0)
    print("actual gain:", src.get_gain())
    col = Collector(); tb.connect(src, col); tb.start(); time.sleep(1.5)
    P = np.zeros((nsw, len(centres), F), np.float32); clip = np.zeros((nsw, len(centres))); rms = np.zeros_like(clip)
    times, vt, short = [], [], 0
    for s in range(nsw):
        ts = time.time()
        for k, fc in enumerate(centres):
            col.parts = []; col.need = 0; t0 = time.time()
            src.set_center_freq(fc); col.need = DISCARD + DWELL
            while col.need > 0 and time.time() - t0 < 4: time.sleep(0.005)
            x = np.concatenate(col.parts) if col.parts else np.zeros(0, np.complex64)
            if len(x) < DISCARD + DWELL: short += 1; print(f"sweep {s} centre {fc / 1e6:.1f}: only {len(x)} samples"); x = np.zeros(DISCARD + DWELL, np.complex64) + 1e-6
            P[s, k], clip[s, k], rms[s, k] = psd(x[DISCARD:]); vt.append((time.time() - t0) * 1e3)
        times.append(time.time() - ts)
    tb.stop(); tb.wait()
    print(f"visit time: median {np.median(vt):.0f} ms, max {np.max(vt):.0f} ms; short visits {short}")
    os.makedirs("captures", exist_ok=True)
    fn = f"captures/scan_{tag}_{lo / 1e6:.0f}-{hi / 1e6:.0f}MHz_g{gain}.npz"
    meta = dict(lo=lo, hi=hi, gain=gain, sweeps=nsw, SR=SR, F=F, USE=USE, STEP=STEP, DISCARD=DISCARD, DWELL=DWELL, buf=BUF,
                gnuradio=gr.version(), time=time.strftime("%Y-%m-%d %H:%M:%S"), tag=tag)
    np.savez_compressed(fn, P=P, clip=clip, rms=rms, times=np.array(times), centres=centres, meta=json.dumps(meta))
    print("saved", fn, f"({os.path.getsize(fn) / 1e6:.1f} MB)")
    return P, clip, rms, np.array(times), centres, lo, hi

if __name__ == "__main__":
    if sys.argv[1] == "--replay":
        if len(sys.argv) > 3: THR = float(sys.argv[3])
        if len(sys.argv) > 4: WB = int(sys.argv[4])
        d = np.load(sys.argv[2]); meta = json.loads(str(d["meta"])); print("replay:", meta, "| THR", THR, "WB", WB)
        analyse(d["P"].astype(float), d["clip"], d["rms"], d["times"], d["centres"], meta["lo"], meta["hi"])
    else:
        lo, hi, gain, nsw, tag = float(sys.argv[1]) * 1e6, float(sys.argv[2]) * 1e6, float(sys.argv[3]), int(sys.argv[4]), sys.argv[5]
        analyse(*capture(lo, hi, gain, nsw, tag))
