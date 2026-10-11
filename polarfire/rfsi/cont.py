"""Step 7p: continuous recording of ONE slice with short frames = ground truth for burst durations and coverage schedules.
usage: python3 cont.py CENTRE_MHZ GAIN_DB MINUTES TAG        (record, save captures/cont_TAG_*.npz, analyse)
       python3 cont.py --replay captures/cont_TAG_*.npz      (analysis only, no hardware)"""
import sys, time, json, os
import numpy as np

SR, F, NF = 2.4e6, 4096, 12                        # frame = 12 FFTs of 4096 = 49152 samples = 20.48 ms
FR = F * NF; DT = FR / SR
BUF = (16384, 15)
NB = np.arange(-1536, 1536)                        # FFT bins inside +/-900 kHz (3072 bins)
BLK = 8                                            # 8 bins = 4.69 kHz per block -> 384 blocks
BOFF = NB.reshape(-1, BLK).mean(axis=1) * SR / F   # block centre offsets, Hz
NBLK = len(BOFF)
W = np.hanning(F)
THR, GAP = 3.0, 3                                  # hit threshold (dB over the 3-block median), frames of gap tolerated inside one burst

def frame_psd(x):
    """x: FR complex samples -> mean power per 4.69 kHz block (linear, relative), +/-900 kHz."""
    X = np.fft.fftshift(np.fft.fft(x.reshape(NF, F) * W, axis=1), axes=1)
    p = np.mean(np.abs(X) ** 2, axis=0) / np.sum(W ** 2)
    return p[NB + F // 2].reshape(-1, BLK).mean(axis=1)

def record(fc, gain, minutes, tag):
    from gnuradio import gr
    import osmosdr

    class Sink(gr.sync_block):
        def __init__(self, skip):
            gr.sync_block.__init__(self, name="sink", in_sig=[np.complex64], out_sig=None)
            self.skip, self.buf, self.total, self.t0 = skip, np.zeros(0, np.complex64), 0, None
            self.B, self.clip, self.rms = [], [], []
        def work(self, input_items, output_items):
            x = input_items[0]; n = len(x); self.total += n
            if self.t0 is None: self.t0 = time.time()
            if self.skip > 0:
                d = min(self.skip, len(x)); self.skip -= d; x = x[d:]
            if len(x):
                self.buf = np.concatenate([self.buf, x])
                while len(self.buf) >= FR:
                    f = self.buf[:FR]; self.buf = self.buf[FR:]
                    self.B.append(frame_psd(f).astype(np.float32))
                    self.clip.append(100 * float(np.mean((np.abs(f.real) > .98) | (np.abs(f.imag) > .98))))
                    self.rms.append(float(np.sqrt(np.mean(np.abs(f) ** 2))))
            return n

    ARGS = f"numchan=1 rtl=0,buflen={BUF[0]},buffers={BUF[1]}"
    tb = gr.top_block(); src = osmosdr.source(args=ARGS)
    src.set_sample_rate(SR); src.set_center_freq(fc); src.set_freq_corr(0)
    src.set_dc_offset_mode(0); src.set_iq_balance_mode(0); src.set_gain_mode(False); src.set_gain(gain); src.set_bandwidth(0)
    print("args:", ARGS, "| centre", fc / 1e6, "MHz | actual gain", src.get_gain(), "| minutes", minutes, flush=True)
    snk = Sink(int(0.5 * SR)); tb.connect(src, snk)
    tb.start(); time.sleep(minutes * 60); tb.stop(); tb.wait()
    el = time.time() - snk.t0
    print(f"delivered {snk.total / 1e6:.2f} MS in {el:.1f} s = {snk.total / el / 1e6:.4f} MS/s (nominal 2.4000); frames {len(snk.B)}")
    B, clip, rms = np.array(snk.B), np.array(snk.clip), np.array(snk.rms)
    os.makedirs("captures", exist_ok=True)
    fn = f"captures/cont_{tag}_{fc / 1e6:.1f}MHz_g{gain}.npz"
    meta = dict(fc=fc, gain=gain, SR=SR, F=F, NF=NF, DT=DT, BUF=BUF, time=time.strftime("%Y-%m-%d %H:%M:%S"), start_unix=snk.t0, samples=snk.total, wall_s=el, gnuradio=gr.version())
    np.savez_compressed(fn, B=B, clip=clip, rms=rms, meta=json.dumps(meta))
    print("saved", fn, f"({os.path.getsize(fn) / 1e6:.1f} MB)")
    return B, clip, rms, fc, gain

def analyse(B, clip, rms, fc, gain):
    nf = len(B); T = nf * DT
    print(f"\n{nf} frames x {DT * 1e3:.2f} ms = {T:.1f} s, centre {fc / 1e6:.3f} MHz, gain {gain}")
    print(f"clip: max {clip.max():.3f} % per frame, frames with clip > 0.01 %: {int((clip > 0.01).sum())} | rms median {np.median(rms):.3f}, max {rms.max():.3f}")
    P3 = B.astype(float).copy(); P3[:, 1:] += B[:, :-1]; P3[:, :-1] += B[:, 1:]          # 3-block (~14 kHz) channel power
    ex = 10 * np.log10(P3 + 1e-20); ex -= np.median(ex, axis=0)
    H = ex >= THR
    open_, bursts = [], []
    for f in range(nf):
        pk = [b for b in np.flatnonzero(H[f]) if ex[f, b] >= ex[f, max(b - 2, 0):b + 3].max()]
        used = set()
        for b in pk:
            o = next((o for o in open_ if id(o) not in used and abs(o["b"] - b) <= 2), None)
            if o:
                o["last"] = f; o["b"] = b; o["n"] += 1; o["sx"] += float(ex[f, b]); o["mx"] = max(o["mx"], float(ex[f, b]))
            else:
                o = dict(b=int(b), first=f, last=f, n=1, sx=float(ex[f, b]), mx=float(ex[f, b])); open_.append(o)
            used.add(id(o))
        bursts += [o for o in open_ if f - o["last"] > GAP]; open_ = [o for o in open_ if f - o["last"] <= GAP]
    bursts += open_
    print(f"\nbursts found: {len(bursts)} (hit = >= {THR:.0f} dB over the 3-block median, gap tolerance {GAP} frames = {GAP * DT * 1e3:.0f} ms)")
    if not bursts: return
    rem, chans = list(bursts), []
    while rem:
        cnt = np.bincount([o["b"] for o in rem], minlength=NBLK); b0 = int(np.argmax(np.convolve(cnt, np.ones(5), "same")))
        mine = [o for o in rem if abs(o["b"] - b0) <= 2]; rem = [o for o in rem if abs(o["b"] - b0) > 2]
        if mine: chans.append(mine)
    chans.sort(key=lambda m: -sum(o["n"] for o in m))
    print(f"\n{'channel MHz':>11} {'bursts':>6} {'per min':>7} {'on-time %':>9} {'dur median s':>12} {'p90 s':>6} {'max s':>6} {'mean ex':>8} {'max ex':>7}")
    for m in chans[:15]:
        du = np.array([(o["last"] - o["first"] + 1) * DT for o in m]); fq = fc + np.average([BOFF[o["b"]] for o in m], weights=[o["n"] for o in m])
        on = sum(o["last"] - o["first"] + 1 for o in m) * DT / T * 100
        print(f"{fq / 1e6:11.3f} {len(m):6d} {len(m) / (T / 60):7.1f} {on:9.1f} {np.median(du):12.2f} {np.percentile(du, 90):6.2f} {du.max():6.2f} {np.mean([o['sx'] / o['n'] for o in m]):8.1f} {max(o['mx'] for o in m):7.1f}")
    ts = np.array([o["first"] * DT for o in bursts]); te = np.array([(o["last"] + 1) * DT for o in bursts]); X = np.array([o["sx"] / o["n"] for o in bursts])
    du = te - ts

    def seen(Tp, d, phases=40):
        out = np.zeros(len(bursts))
        for ph in np.arange(phases) * Tp / phases:
            for i in range(len(bursts)):
                for n in range(int(np.ceil((ts[i] - d - ph) / Tp)), int(np.floor((te[i] - ph) / Tp)) + 1):
                    w0 = ph + n * Tp; a = max(0.0, min(te[i], w0 + d) - max(ts[i], w0)) / d
                    if a > 0 and 10 * np.log10(1 + a * (10 ** (X[i] / 10) - 1)) >= THR: out[i] += 1; break
        return out / phases

    print("\nP(burst seen) = chance that at least one dwell window catches it with a dwell-averaged excess >= 3 dB (random phase), and the band one sweep covers")
    print("with that dwell (1.6 MHz per slice, 72 ms retune+discard overhead per visit). Current scanner: revisit 2.02 s, dwell 0.1 s (12 slices = 19 MHz).")
    D, TP = (0.05, 0.1, 0.2), (0.5, 1.0, 2.02, 4.04)
    print(f"{'revisit s':>10} " + " ".join(f"dwell {d * 1e3:3.0f} ms".rjust(18) for d in D))
    cur = None
    for tp in TP:
        cells = []
        for d in D:
            s = seen(tp, d); cells.append(f"{100 * s.mean():3.0f}% / {int(tp / (0.072 + d)) * 1.6:5.1f} MHz")
            if tp == 2.02 and d == 0.1: cur = s
        print(f"{tp:10.2f} " + " ".join(c.rjust(18) for c in cells))
    print("\nbursts by duration and P(seen) at the CURRENT schedule (2.02 s revisit, 0.1 s dwell):")
    edges = [0, 0.1, 0.5, 1, 2, 5, 1e9]; names = ["<0.1 s", "0.1-0.5 s", "0.5-1 s", "1-2 s", "2-5 s", ">5 s"]
    for a, b, nm in zip(edges[:-1], edges[1:], names):
        sel = (du > a) & (du <= b) if a > 0 else (du <= b)
        if sel.any(): print(f"  {nm:>10}: {int(sel.sum()):4d} bursts, P(seen) {100 * cur[sel].mean():3.0f} %")
    print(f"  all: {len(bursts)} bursts, P(seen) {100 * cur.mean():.0f} %; time-weighted (share of on-air time that falls in a dwell): {100 * 0.1 / 2.02:.1f} %")

if __name__ == "__main__":
    if sys.argv[1] == "--replay":
        d = np.load(sys.argv[2]); meta = json.loads(str(d["meta"])); analyse(d["B"], d["clip"], d["rms"], meta["fc"], meta["gain"])
    else:
        analyse(*record(float(sys.argv[1]) * 1e6, float(sys.argv[2]), float(sys.argv[3]), sys.argv[4]))
