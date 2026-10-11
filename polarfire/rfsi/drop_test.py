"""Step 6b: drop test. Stream at 2.4 MS/s with short buffers for N seconds, with an FFT in the sink and optional CPU load.
usage: python3 drop_test.py [seconds=300] [n_busy_processes=0]"""
import sys, time, os, multiprocessing as mp
import numpy as np

SR, GAIN, F = 2.4e6, 14.4, 4096
BUF = (16384, 15)
SECS = float(sys.argv[1]) if len(sys.argv) > 1 else 300
NLOAD = int(sys.argv[2]) if len(sys.argv) > 2 else 0

def burn():
    x = 0
    while True:
        x += 1

def run():
    from gnuradio import gr
    import osmosdr

    class Collector(gr.sync_block):
        def __init__(self):
            gr.sync_block.__init__(self, name="collector", in_sig=[np.complex64], out_sig=None)
            self.t0 = self.tl = None; self.counts = {}; self.total = 0
            self.w = np.hanning(F); self.acc = 0.0
        def work(self, input_items, output_items):
            x = input_items[0]; now = time.time()
            if self.t0 is None: self.t0 = now
            self.tl = now
            b = int(now - self.t0); self.counts[b] = self.counts.get(b, 0) + len(x); self.total += len(x)
            nf = len(x) // F
            if nf:   # scanner-like work: FFT of everything
                X = np.fft.fft(x[: nf * F].reshape(nf, F) * self.w, axis=1)
                self.acc += float(np.mean(np.abs(X) ** 2))
            return len(x)

    ARGS = f"numchan=1 rtl=0,buflen={BUF[0]},buffers={BUF[1]}"
    print("args:", ARGS, "| seconds:", SECS, "| busy procs:", NLOAD, "| cpus:", os.cpu_count())
    procs = [mp.Process(target=burn, daemon=True) for _ in range(NLOAD)]
    for p in procs: p.start()
    tb = gr.top_block()
    src = osmosdr.source(args=ARGS)
    src.set_sample_rate(SR); src.set_center_freq(98.0e6); src.set_freq_corr(0)
    src.set_dc_offset_mode(0); src.set_iq_balance_mode(0)
    src.set_gain_mode(False); src.set_gain(GAIN); src.set_bandwidth(0)
    col = Collector(); tb.connect(src, col)
    tb.start(); time.sleep(SECS); tb.stop(); tb.wait()
    for p in procs: p.terminate()
    el = col.tl - col.t0
    print(f"\ntotal {col.total / 1e6:.2f} MS in {el:.2f} s = {col.total / el / 1e6:.4f} MS/s (nominal 2.4000)")
    ks = sorted(col.counts)[1:-1]                      # drop first and last partial second
    v = np.array([col.counts[k] for k in ks], float)
    print(f"per-second samples: min {v.min()/1e6:.4f} median {np.median(v)/1e6:.4f} max {v.max()/1e6:.4f} MS")
    bad = [(k, col.counts[k]) for k in ks if col.counts[k] < 2.3e6]
    print(f"seconds below 2.30 MS: {len(bad)}", bad[:10])
    print("count 'O' characters printed above = buffer overruns reported by gr-osmosdr")

if __name__ == "__main__":
    run()
