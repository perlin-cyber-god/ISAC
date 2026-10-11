"""Step 5a: how long does a retune really take? Alternate between two centres while the stream keeps running."""
import sys, time
import numpy as np

SR, GAIN, F = 2.4e6, 14.4, 4096
CENTRES = (98.0e6, 98.6e6)      # strong 98.3 MHz station sits at +300 kHz, then -300 kHz
N_RETUNES, CAP = 20, int(0.5 * SR)

def analyse(x, expect_neg):
    """Label each 4096-sample frame by which side of centre the station is on; find when it settles."""
    nf = len(x) // F
    X = np.fft.fftshift(np.fft.fft(x[: nf * F].reshape(nf, F) * np.hanning(F), axis=1), axes=1)
    P = np.abs(X) ** 2
    off = (np.arange(F) - F // 2) * SR / F
    pos = P[:, (off > 200e3) & (off < 400e3)].sum(1)
    neg = P[:, (off < -200e3) & (off > -400e3)].sum(1)
    r = 10 * np.log10((pos + 1e-12) / (neg + 1e-12))
    st = np.where(r > 10, "+", np.where(r < -10, "-", "?"))
    want, old = ("-", "+") if expect_neg else ("+", "-")
    bad = np.flatnonzero(st != want)
    settled = len(bad) == 0 or bad[-1] < nf - 1
    s = 0 if len(bad) == 0 else bad[-1] + 1
    lead = 0
    while lead < nf and st[lead] == old: lead += 1
    return dict(settle_ms=s * F / SR * 1e3, old_ms=lead * F / SR * 1e3,
                transient=int(np.sum(st[:s] == "?")), settled=bool(settled), states="".join(st[:40]))

def run():
    from gnuradio import gr
    import osmosdr

    class Collector(gr.sync_block):
        def __init__(self):
            gr.sync_block.__init__(self, name="collector", in_sig=[np.complex64], out_sig=None)
            self.need, self.parts, self.total = 0, [], 0
        def work(self, input_items, output_items):
            x = input_items[0]; self.total += len(x)
            if self.need > 0:
                t = x[: self.need]; self.parts.append(t.copy()); self.need -= len(t)
            return len(x)

    tb = gr.top_block()
    ARGS = "numchan=1 rtl=0" + (f",buflen={sys.argv[1]},buffers={sys.argv[2]}" if len(sys.argv) > 2 else "")
    print("args:", ARGS)
    src = osmosdr.source(args=ARGS)
    src.set_sample_rate(SR); src.set_center_freq(CENTRES[0]); src.set_freq_corr(0)
    src.set_dc_offset_mode(0); src.set_iq_balance_mode(0)
    src.set_gain_mode(False); src.set_gain(GAIN); src.set_bandwidth(0)
    col = Collector(); tb.connect(src, col)
    t_start = time.time(); tb.start(); time.sleep(1.5)
    rows = []
    for i in range(N_RETUNES):
        fc = CENTRES[(i + 1) % 2]
        col.parts = []; col.need = 0
        t0 = time.perf_counter(); src.set_center_freq(fc); call_ms = (time.perf_counter() - t0) * 1e3
        col.need = CAP
        t1 = time.time()
        while col.need > 0 and time.time() - t1 < 4: time.sleep(0.01)
        x = np.concatenate(col.parts) if col.parts else np.zeros(0, np.complex64)
        if len(x) < CAP: print(f"retune {i + 1}: only {len(x)} samples arrived"); continue
        a = analyse(x, expect_neg=(fc == CENTRES[1])); a["call_ms"] = call_ms; a["fc"] = src.get_center_freq()
        rows.append(a)
        print(f"{i + 1:2d} -> {fc / 1e6:.1f} MHz (actual {a['fc'] / 1e6:.3f}) | set_center_freq call {call_ms:6.1f} ms | "
              f"old data {a['old_ms']:6.1f} ms | settled after {a['settle_ms']:6.1f} ms | "
              f"{a['transient']} '?' frames{'' if a['settled'] else ' | NEVER SETTLED'}")
        time.sleep(0.3)
    elapsed = time.time() - t_start; tb.stop(); tb.wait()
    print(f"\nfirst retune, first 40 frames (1.71 ms each; + = station right of centre, - = left): {rows[0]['states']}")
    for k, lab in (("call_ms", "set_center_freq call"), ("old_ms", "old-frequency data"), ("settle_ms", "total settle")):
        v = np.array([r[k] for r in rows])
        print(f"{lab:22s}: median {np.median(v):6.1f} ms, max {v.max():6.1f} ms")
    print(f"delivered {col.total / 1e6:.2f} MS in {elapsed:.2f} s = {col.total / elapsed / 1e6:.3f} MS/s (expect ~2.400)")

if __name__ == "__main__":
    run()
