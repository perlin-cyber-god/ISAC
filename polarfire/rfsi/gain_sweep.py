"""Step 4: gain sweep on one slice. Where does the receiver overload (ADC clipping)?"""
import csv, gc, os, time
import numpy as np
from gnuradio import gr, blocks
import osmosdr
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt

FC, SR = 98.0e6, 2.4e6
GAINS = [0.9, 8.7, 14.4, 19.7, 25.4, 28.0]          # values from the R820T gain table
SKIP, N = int(0.5 * SR), int(1.0 * SR)               # drop 0.5 s start-up, keep 1 s
OUT = os.path.expanduser("~/rfsi/captures"); os.makedirs(OUT, exist_ok=True)

def avg_psd(x, n):
    w = np.hanning(n); m = len(x) // n
    X = np.fft.fftshift(np.fft.fft(x[: m * n].reshape(m, n) * w, axis=1), axes=1)
    return 10 * np.log10(np.mean(np.abs(X) ** 2, axis=0) / np.sum(w ** 2) + 1e-20)

def measure(x, sr, n=4096):
    p = avg_psd(x, n); c = n // 2
    ring = np.r_[p[c - 40:c - 6], p[c + 7:c + 41]]
    return dict(
        clip_pct=100 * float(np.mean((np.abs(x.real) > .98) | (np.abs(x.imag) > .98))),
        levels=int(len(np.unique(np.round(x.real * 127.5)))),
        rms=float(np.sqrt(np.mean(np.abs(x) ** 2))),
        floor_db=float(np.median(p)), peak_db=float(p.max()),
        dc_excess_db=float(p[c] - np.median(ring)), psd=p)

def capture(gain):
    tb = gr.top_block()
    src = osmosdr.source(args="numchan=1 rtl=0")
    src.set_sample_rate(SR); src.set_center_freq(FC); src.set_freq_corr(0)
    src.set_dc_offset_mode(0); src.set_iq_balance_mode(0)
    src.set_gain_mode(False); src.set_gain(gain); src.set_bandwidth(0)
    sink = blocks.vector_sink_c()
    tb.connect(src, blocks.skiphead(gr.sizeof_gr_complex, SKIP),
               blocks.head(gr.sizeof_gr_complex, N), sink)
    tb.run()
    actual = src.get_gain()
    x = np.array(sink.data(), dtype=np.complex64)
    del tb, src, sink; gc.collect(); time.sleep(1.0)   # let the dongle close before reopening
    return x, actual

if __name__ == "__main__":
    rows, psds = [], []
    print(f"{'gain':>5} {'clip %':>8} {'levels':>6} {'rms':>6} {'floor dB':>9} {'peak dB':>8} {'peak-floor':>10} {'DC dB':>6}")
    for g in GAINS:
        x, actual = capture(g)
        m = measure(x, SR); psds.append((actual, m.pop("psd")))
        rows.append(dict(gain=actual, **m))
        print(f"{actual:5.1f} {m['clip_pct']:8.3f} {m['levels']:6d} {m['rms']:6.3f} {m['floor_db']:9.2f} "
              f"{m['peak_db']:8.2f} {m['peak_db'] - m['floor_db']:10.2f} {m['dc_excess_db']:6.2f}")
    with open(f"{OUT}/gain_sweep.csv", "w", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=list(rows[0])); w.writeheader(); w.writerows(rows)
    f = (FC + np.fft.fftshift(np.fft.fftfreq(4096, 1 / SR))) / 1e6
    plt.figure(figsize=(11, 6))
    for g, p in psds: plt.plot(f, p, lw=.6, label=f"{g:.1f} dB")
    plt.legend(); plt.grid(alpha=.3); plt.xlabel("MHz"); plt.ylabel("relative dB per bin")
    plt.title("Gain sweep, centre 98.0 MHz (uncalibrated)"); plt.tight_layout()
    plt.savefig(f"{OUT}/gain_sweep.png", dpi=110); print("saved", f"{OUT}/gain_sweep.csv and gain_sweep.png")
