"""Step 6c: retune over a large jump. One flowgraph keeps running; the centre alternates 98.0 MHz <-> B MHz.
The 98.3 MHz FM station (offset +300 kHz when tuned to 98.0) marks old/new data: present = 98.0 data, absent = other band.
usage: python3 retune_jump.py [B_MHz=145] [n_retunes=20]"""
import sys, time
import numpy as np

SR, GAIN, F = 2.4e6, 14.4, 4096
A = 98.0e6
B = float(sys.argv[1]) * 1e6 if len(sys.argv) > 1 else 145e6
N = int(sys.argv[2]) if len(sys.argv) > 2 else 20
KEEP = int(0.4 * SR)
BUF = (16384, 15)
FR_MS = F / SR * 1e3                                   # one frame = 1.71 ms

def band_db(x):
    """Per-frame power (dB) in the +300 kHz +/-100 kHz band."""
    nf = len(x) // F; w = np.hanning(F)
    X = np.fft.fft(x[: nf * F].reshape(nf, F) * w, axis=1)
    m = np.abs(np.fft.fftfreq(F, 1 / SR) - 300e3) < 100e3
    return 10 * np.log10(np.mean(np.abs(X[:, m]) ** 2, axis=1) + 1e-20)

def settle(p, old_lvl):
    """Return (stale_ms, new_lvl, contrast_dB, n_mid_frames). Stale = frames before the level sustainably leaves the old state."""
    new = float(np.median(p[-40:])); d = new - old_lvl
    if abs(d) < 10: return float("nan"), new, d, 0
    thr = (new + old_lvl) / 2; sgn = 1 if d > 0 else -1
    on = (p - thr) * sgn > 0
    idx = next((i for i in range(len(on) - 5) if on[i:i + 5].all()), None)
    mid = int(np.sum((p > min(old_lvl, new) + 3) & (p < max(old_lvl, new) - 3)))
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
    print("args:", ARGS, "| A =", A / 1e6, "MHz, B =", B / 1e6, "MHz, retunes:", N)
    tb = gr.top_block()
    src = osmosdr.source(args=ARGS)
    src.set_sample_rate(SR); src.set_center_freq(A); src.set_freq_corr(0)
    src.set_dc_offset_mode(0); src.set_iq_balance_mode(0)
    src.set_gain_mode(False); src.set_gain(GAIN); src.set_bandwidth(0)
    col = Collector(); tb.connect(src, col)
    tb.start(); time.sleep(1.5)
    def grab():
        col.parts = []; col.need = KEEP
        t1 = time.time()
        while col.need > 0 and time.time() - t1 < 4: time.sleep(0.005)
        return np.concatenate(col.parts) if col.parts else np.zeros(0, np.complex64)
    old = float(np.median(band_db(grab())[-40:]))
    print(f"start level at A: {old:.1f} dB")
    res = {"A->B": [], "B->A": []}
    for i in range(N):
        tgt, key = (B, "A->B") if i % 2 == 0 else (A, "B->A")
        col.parts = []; col.need = 0
        t0 = time.time(); src.set_center_freq(tgt); call = (time.time() - t0) * 1e3
        col.need = KEEP; t1 = time.time()
        while col.need > 0 and time.time() - t1 < 4: time.sleep(0.005)
        x = np.concatenate(col.parts) if col.parts else np.zeros(0, np.complex64)
        if len(x) < KEEP: print(f"retune {i}: only {len(x)} samples"); continue
        stale, new, d, mid = settle(band_db(x), old)
        ok = abs(src.get_center_freq() - tgt) < 1
        print(f"{i:2d} {key} call {call:5.1f} ms | stale {stale:6.1f} ms | total {call + stale:6.1f} ms | contrast {d:+6.1f} dB | mid frames {mid} | centre {'ok' if ok else 'WRONG'}")
        res[key].append((call, stale)); old = new
    tb.stop(); tb.wait()
    for k, v in res.items():
        if not v: continue
        c = np.array([a for a, _ in v]); s = np.array([b for _, b in v])
        print(f"{k}: call median {np.median(c):.1f} (max {c.max():.1f}) ms | stale median {np.nanmedian(s):.1f} (max {np.nanmax(s):.1f}) ms | total median {np.nanmedian(c + s):.1f} (max {np.nanmax(c + s):.1f}) ms | n/a {int(np.isnan(s).sum())}")

if __name__ == "__main__":
    run()
