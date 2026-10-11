"""Step 6d: cost of a gain change. One flowgraph keeps running at 98.0 MHz; the gain alternates G1 <-> G2.
The 98.3 MHz FM station (+300 kHz) steps in level by about the gain difference and marks old/new data.
usage: python3 gain_test.py [G1=8.7] [G2=19.7] [n_changes=20]"""
import sys, time
import numpy as np

SR, F = 2.4e6, 4096
FC = 98.0e6
G1 = float(sys.argv[1]) if len(sys.argv) > 1 else 8.7
G2 = float(sys.argv[2]) if len(sys.argv) > 2 else 19.7
N = int(sys.argv[3]) if len(sys.argv) > 3 else 20
KEEP = int(0.4 * SR)
BUF = (16384, 15)
FR_MS = F / SR * 1e3
MINC = 6.0                                             # minimum level contrast (dB) to trust the marker

def band_db(x):
    nf = len(x) // F; w = np.hanning(F)
    X = np.fft.fft(x[: nf * F].reshape(nf, F) * w, axis=1)
    m = np.abs(np.fft.fftfreq(F, 1 / SR) - 300e3) < 100e3
    return 10 * np.log10(np.mean(np.abs(X[:, m]) ** 2, axis=1) + 1e-20)

def settle(p, old_lvl):
    new = float(np.median(p[-40:])); d = new - old_lvl
    if abs(d) < MINC: return float("nan"), new, d, 0
    thr = (new + old_lvl) / 2; sgn = 1 if d > 0 else -1
    on = (p - thr) * sgn > 0
    idx = next((i for i in range(len(on) - 5) if on[i:i + 5].all()), None)
    mid = int(np.sum((p > min(old_lvl, new) + 2) & (p < max(old_lvl, new) - 2)))
    return (idx * FR_MS if idx is not None else float("nan")), new, d, mid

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
    print("args:", ARGS, "| centre", FC / 1e6, "MHz | gains", G1, "<->", G2, "| changes:", N)
    tb = gr.top_block()
    src = osmosdr.source(args=ARGS)
    src.set_sample_rate(SR); src.set_center_freq(FC); src.set_freq_corr(0)
    src.set_dc_offset_mode(0); src.set_iq_balance_mode(0)
    src.set_gain_mode(False); src.set_gain(G1); src.set_bandwidth(0)
    col = Collector(); tb.connect(src, col)
    tb.start(); time.sleep(1.5)
    def grab():
        col.parts = []; col.need = KEEP; t1 = time.time()
        while col.need > 0 and time.time() - t1 < 4: time.sleep(0.005)
        return np.concatenate(col.parts) if col.parts else np.zeros(0, np.complex64)
    x0 = grab(); old = float(np.median(band_db(x0)[-40:]))
    print(f"start level at {G1} dB: {old:.1f} dB  (actual gain {src.get_gain():.1f})")
    res = []
    for i in range(N):
        g = G2 if i % 2 == 0 else G1
        col.parts = []; col.need = 0
        t0 = time.time(); src.set_gain(g); call = (time.time() - t0) * 1e3
        col.need = KEEP; t1 = time.time()
        while col.need > 0 and time.time() - t1 < 4: time.sleep(0.005)
        x = np.concatenate(col.parts) if col.parts else np.zeros(0, np.complex64)
        if len(x) < KEEP: print(f"change {i}: only {len(x)} samples"); continue
        stale, new, d, mid = settle(band_db(x), old)
        clip = 100 * float(np.mean((np.abs(x.real) > .98) | (np.abs(x.imag) > .98)))
        print(f"{i:2d} -> {g:4.1f} dB (actual {src.get_gain():4.1f}) call {call:5.1f} ms | stale {stale:6.1f} ms | total {call + stale:6.1f} ms | step {d:+6.1f} dB | mid frames {mid} | clip {clip:.3f} %")
        res.append((call, stale)); old = new
    tb.stop(); tb.wait()
    c = np.array([a for a, _ in res]); s = np.array([b for _, b in res])
    print(f"gain change: call median {np.median(c):.1f} (max {c.max():.1f}) ms | stale median {np.nanmedian(s):.1f} (max {np.nanmax(s):.1f}) ms | total median {np.nanmedian(c + s):.1f} (max {np.nanmax(c + s):.1f}) ms | n/a {int(np.isnan(s).sum())}")

if __name__ == "__main__":
    run()
