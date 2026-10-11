"""Step 6e: first whole-band scan loop. FM band, slices stepped 1.6 MHz (200 kHz overlap), fixed gain.
usage: python3 scan_fm.py [n_sweeps=20] [lo_MHz=87.5] [hi_MHz=108.0]"""
import sys, time
import numpy as np

SR, GAIN, F = 2.4e6, 14.4, 4096
NSW = int(sys.argv[1]) if len(sys.argv) > 1 else 20
LO = float(sys.argv[2]) * 1e6 if len(sys.argv) > 2 else 87.5e6
HI = float(sys.argv[3]) * 1e6 if len(sys.argv) > 3 else 108.0e6
USE, STEP = 900e3, 1.6e6                              # trust +/-900 kHz of each slice; step 1.6 MHz
DISCARD, DWELL = int(0.06 * SR), int(0.1 * SR)
BUF = (16384, 15)
CENTRES = LO + USE + STEP * np.arange(int(np.ceil((HI - LO - 2 * USE) / STEP)) + 1)
OFF = (np.arange(F) - F // 2) * SR / F

def psd(x):
    """Average power spectrum (linear, relative), fftshifted; plus clip % and rms."""
    nf = len(x) // F; w = np.hanning(F)
    X = np.fft.fftshift(np.fft.fft(x[: nf * F].reshape(nf, F) * w, axis=1), axes=1)
    p = np.mean(np.abs(X) ** 2, axis=0) / np.sum(w ** 2)
    clip = 100 * float(np.mean((np.abs(x.real) > .98) | (np.abs(x.imag) > .98)))
    return p, clip, float(np.sqrt(np.mean(np.abs(x) ** 2)))

def analyse(visits, times, centres, lo, hi):
    """visits[s][k] = (psd, clip, rms); times[s] = sweep seconds. Prints timing, overlap check, DC check, stage-1 peak list."""
    from scipy.signal import find_peaks
    ns, nk = len(visits), len(centres)
    db = np.array([[10 * np.log10(visits[s][k][0] + 1e-20) for k in range(nk)] for s in range(ns)])   # sweeps x slices x bins
    med = np.median(db, axis=0)                                                                      # slices x bins
    print(f"\nslices {nk}, centres {centres[0] / 1e6:.1f} .. {centres[-1] / 1e6:.1f} MHz; sweep time median {np.median(times):.2f} s (max {np.max(times):.2f}) -> {(hi - lo) / 1e6 / np.median(times):.1f} MHz/s")
    print(f"max clip {max(v[1] for r in visits for v in r):.3f} %, rms range {min(v[2] for r in visits for v in r):.3f}-{max(v[2] for r in visits for v in r):.3f}")
    print("\noverlap check (median over sweeps, mean power in the 200 kHz overlap, slice k vs k+1):")
    print(f"{'join MHz':>9} {'k dB':>7} {'k+1 dB':>7} {'diff':>6}")
    diffs = []
    for k in range(nk - 1):
        a = med[k][(OFF >= USE - 200e3) & (OFF <= USE)]
        b = med[k + 1][(OFF <= -USE + 200e3) & (OFF >= -USE)]
        la, lb = 10 * np.log10(np.mean(10 ** (a / 10))), 10 * np.log10(np.mean(10 ** (b / 10)))
        diffs.append(la - lb)
        print(f"{(centres[k] + USE - 100e3) / 1e6:9.2f} {la:7.2f} {lb:7.2f} {la - lb:6.2f}")
    print(f"overlap diff: median {np.median(diffs):+.2f} dB, max |diff| {np.max(np.abs(diffs)):.2f} dB")
    print("\nDC bin check (slice centre, +/-2 kHz max vs median 5-30 kHz away):")
    near = np.abs(OFF) <= 2e3; ring = (np.abs(OFF) >= 5e3) & (np.abs(OFF) <= 30e3)
    ex = [float(np.max(med[k][near]) - np.median(med[k][ring])) for k in range(nk)]
    print("  excess dB per slice: " + " ".join(f"{e:+.1f}" for e in ex))
    # stitched spectrum on a 1 kHz grid, median over sweeps
    g0 = lo - 200e3; ng = int((hi - lo + 400e3) / 1e3) + 1
    spec = np.full((ns, ng), np.nan)
    for s in range(ns):
        acc = np.zeros(ng); cnt = np.zeros(ng)
        for k in range(nk):
            m = np.abs(OFF) <= USE
            idx = np.round((centres[k] + OFF[m] - g0) / 1e3).astype(int); ok = (idx >= 0) & (idx < ng)
            np.add.at(acc, idx[ok], visits[s][k][0][m][ok]); np.add.at(cnt, idx[ok], 1)
        spec[s] = np.where(cnt > 0, acc / np.maximum(cnt, 1), np.nan)
    import warnings
    with warnings.catch_warnings():
        warnings.simplefilter("ignore", RuntimeWarning)
        sdb = np.nanmedian(10 * np.log10(spec + 1e-20), axis=0)
    good = ~np.isnan(sdb); sdb = np.interp(np.arange(ng), np.arange(ng)[good], sdb[good])
    lin = 10 ** (sdb / 10); W = 61
    sm = 10 * np.log10(np.convolve(lin, np.ones(W) / W, mode="same"))
    floor = float(np.median(sm))
    pk, pr = find_peaks(sm, prominence=10, distance=150)
    print(f"\nstitched floor (median) {floor:.1f} dB; peaks with prominence >= 10 dB over a {W} kHz smoothing, >= 150 kHz apart: {len(pk)}")
    for i, p in enumerate(pk):
        c = float(p)
        for _ in range(4):                                                         # iterate: centre the +/-100 kHz window on its own centroid
            a, b = max(int(round(c)) - 100, 0), min(int(round(c)) + 101, ng)
            c = float(np.sum(np.arange(a, b) * lin[a:b]) / np.sum(lin[a:b]))
        f = g0 + c * 1e3                                                           # power-weighted channel centroid (an FM carrier has humps, not a line)
        if f < lo or f > hi: continue
        dc = any(abs(f - c0) < 5e3 for c0 in centres)
        print(f"  {f / 1e6:8.3f} MHz  {sm[p] - floor:5.1f} dB above floor  prominence {pr['prominences'][i]:5.1f}" + ("  [near slice centre / DC bin]" if dc else ""))
    cnt = [int(len(find_peaks(10 * np.log10(np.convolve(np.nan_to_num(spec[s], nan=1e-20), np.ones(W) / W, mode="same") + 1e-20), prominence=10, distance=150)[0])) for s in range(ns)]
    print(f"peaks per sweep (all sweeps, unfiltered): min {min(cnt)} max {max(cnt)}")

def run():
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

    ARGS = f"numchan=1 rtl=0,buflen={BUF[0]},buffers={BUF[1]}"
    print("args:", ARGS, "| band", LO / 1e6, "-", HI / 1e6, "MHz | slices", len(CENTRES), "| sweeps", NSW)
    tb = gr.top_block()
    src = osmosdr.source(args=ARGS)
    src.set_sample_rate(SR); src.set_center_freq(CENTRES[0]); src.set_freq_corr(0)
    src.set_dc_offset_mode(0); src.set_iq_balance_mode(0)
    src.set_gain_mode(False); src.set_gain(GAIN); src.set_bandwidth(0)
    col = Collector(); tb.connect(src, col)
    tb.start(); time.sleep(1.5)
    visits, times, vt = [], [], []
    for s in range(NSW):
        row = []; ts = time.time()
        for fc in CENTRES:
            col.parts = []; col.need = 0; t0 = time.time()
            src.set_center_freq(fc); col.need = DISCARD + DWELL
            while col.need > 0 and time.time() - t0 < 4: time.sleep(0.005)
            x = np.concatenate(col.parts) if col.parts else np.zeros(0, np.complex64)
            if len(x) < DISCARD + DWELL: print(f"sweep {s} centre {fc / 1e6:.1f}: only {len(x)} samples"); x = np.zeros(DISCARD + DWELL, np.complex64) + 1e-6
            row.append(psd(x[DISCARD:])); vt.append((time.time() - t0) * 1e3)
        visits.append(row); times.append(time.time() - ts)
        if s == 0: print(f"sweep 0: {times[0]:.2f} s")
    tb.stop(); tb.wait()
    print(f"visit time (retune + discard + dwell): median {np.median(vt):.0f} ms, max {np.max(vt):.0f} ms")
    analyse(visits, times, CENTRES, LO, HI)

if __name__ == "__main__":
    run()
