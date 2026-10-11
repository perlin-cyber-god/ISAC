"""Step 6a: band-edge roll-off of one 2.4 MHz slice. A constant-envelope FM station is stepped across the slice by retuning."""
import time
import numpy as np

SR, GAIN, F = 2.4e6, 14.4, 4096
STATION = 98.3e6                                  # strong FM station (peak seen at 98.301 MHz)
HALF = 100e3                                      # integrate +/-100 kHz around the station
CENTRES = np.arange(97.2e6, 99.4001e6, 0.1e6)     # station offset runs from +1.1 MHz down to -1.1 MHz
DISCARD, KEEP = int(0.06 * SR), int(0.3 * SR)     # drop 60 ms after each retune, keep 0.3 s
BUF = (16384, 15)                                 # short USB buffers from Step 5b

def measure(x, off_hz):
    nf = len(x) // F; w = np.hanning(F)
    X = np.fft.fftshift(np.fft.fft(x[: nf * F].reshape(nf, F) * w, axis=1), axes=1)
    p = np.mean(np.abs(X) ** 2, axis=0) / np.sum(w ** 2)
    off = (np.arange(F) - F // 2) * SR / F
    sig = np.abs(off - off_hz) < HALF
    far = (np.abs(off - off_hz) > 500e3) & (np.abs(off) < 1.0e6)
    clip = 100 * float(np.mean((np.abs(x.real) > .98) | (np.abs(x.imag) > .98)))
    return 10 * np.log10(p[sig].sum() + 1e-20), 10 * np.log10(np.median(p[far]) + 1e-20), clip

def summarise(rows):
    offs = sorted({round(r[1] / 1e3) for r in rows})
    tab = {}
    for o in offs:
        v = [r[2] for r in rows if round(r[1] / 1e3) == o]
        tab[o] = (np.mean(v), max(v) - min(v), max(r[4] for r in rows if round(r[1] / 1e3) == o))
    ref = np.median([tab[o][0] for o in offs if abs(o) <= 400])
    print(f"\nreference level (median for |offset| <= 400 kHz): {ref:.1f} dB")
    print(f"{'offset kHz':>10} {'rel dB':>7} {'up/down diff dB':>16} {'clip %':>7}")
    for o in offs:
        print(f"{o:10d} {tab[o][0] - ref:7.2f} {tab[o][1]:16.2f} {tab[o][2]:7.3f}")
    for lim in (1.0, 3.0):
        side = {}
        for sgn, name in ((1, "station on + side"), (-1, "station on - side")):
            ok = [abs(o) for o in offs if o * sgn > 0 and tab[o][0] - ref >= -lim]
            bad = [abs(o) for o in offs if o * sgn > 0 and tab[o][0] - ref < -lim]
            side[name] = (min(bad) - 100 if bad else max(ok)) if (ok or bad) else float("nan")
        print(f"within -{lim:.0f} dB out to |offset| ~ " + ", ".join(f"{k}: {v:.0f} kHz" for k, v in side.items()))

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

    ARGS = f"numchan=1 rtl=0,buflen={BUF[0]},buffers={BUF[1]}"
    print("args:", ARGS)
    tb = gr.top_block()
    src = osmosdr.source(args=ARGS)
    src.set_sample_rate(SR); src.set_center_freq(CENTRES[0]); src.set_freq_corr(0)
    src.set_dc_offset_mode(0); src.set_iq_balance_mode(0)
    src.set_gain_mode(False); src.set_gain(GAIN); src.set_bandwidth(0)
    col = Collector(); tb.connect(src, col)
    tb.start(); time.sleep(1.5)
    rows = []
    for ps, seq in ((0, list(CENTRES)), (1, list(CENTRES[::-1]))):
        for fc in seq:
            col.parts = []; col.need = 0
            src.set_center_freq(fc)
            col.need = DISCARD + KEEP
            t1 = time.time()
            while col.need > 0 and time.time() - t1 < 4: time.sleep(0.01)
            x = np.concatenate(col.parts) if col.parts else np.zeros(0, np.complex64)
            if len(x) < DISCARD + KEEP: print(f"centre {fc / 1e6:.1f}: only {len(x)} samples"); continue
            off = STATION - src.get_center_freq()
            sdb, fdb, clip = measure(x[DISCARD:], off)
            rows.append((ps, off, sdb, fdb, clip))
            print(f"pass {ps} centre {fc / 1e6:.1f} MHz offset {off / 1e3:+7.0f} kHz | station {sdb:6.2f} dB | floor {fdb:6.2f} dB | clip {clip:.3f} %")
    tb.stop(); tb.wait()
    summarise(rows)

if __name__ == "__main__":
    run()
