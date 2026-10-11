"""Step 3a (gr-osmosdr version): capture 2 s of RAW IQ from one slice, headless GNU Radio."""
import json, os, sys, time
import numpy as np
from gnuradio import gr, blocks
import osmosdr

FC = float(sys.argv[1]) if len(sys.argv) > 1 else 98.0e6      # Hz
GAIN = float(sys.argv[2]) if len(sys.argv) > 2 else 28.0      # dB
SR, SECONDS = 2.4e6, 2
SKIP = int(0.5 * SR)                      # discard first 0.5 s (start-up transient)
N = int(SR * SECONDS)
OUT = os.path.expanduser("~/rfsi/captures"); os.makedirs(OUT, exist_ok=True)
name = f"fm_{FC/1e6:.1f}MHz_g{GAIN:g}"

tb = gr.top_block()
src = osmosdr.source(args="numchan=1 rtl=0")
src.set_sample_rate(SR)
src.set_center_freq(FC)
src.set_freq_corr(0)
src.set_dc_offset_mode(0)                 # no software DC removal: we want RAW data
src.set_iq_balance_mode(0)                # no software IQ correction
src.set_gain_mode(False)                  # manual gain (no AGC)
src.set_gain(GAIN)
src.set_bandwidth(0)                      # 0 = driver default
print("requested: sr", SR, "fc", FC, "gain", GAIN)
print("actual   : sr", src.get_sample_rate(), "fc", src.get_center_freq(),
      "gain", src.get_gain(), "bw", src.get_bandwidth())

skip = blocks.skiphead(gr.sizeof_gr_complex, SKIP)
head = blocks.head(gr.sizeof_gr_complex, N)
sink = blocks.vector_sink_c()
tb.connect(src, skip, head, sink)

t0 = time.time()
tb.run()                                  # returns when `head` has passed N samples
dt = time.time() - t0
x = np.array(sink.data(), dtype=np.complex64)
print(f"got {len(x)} samples; total run {dt:.2f} s (ideal {(SKIP + N) / SR:.2f} s + start-up)")

np.save(f"{OUT}/{name}.npy", x)
json.dump({"frontend": "gr-osmosdr", "sample_rate": SR, "center_hz": FC, "gain_db": GAIN,
           "n": int(len(x)), "wall_time_s": dt, "start_unix": t0},
          open(f"{OUT}/{name}.json", "w"), indent=2)
print("saved", f"{OUT}/{name}.npy")
