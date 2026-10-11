"""Step 3a: capture 2 s of RAW IQ from one slice, save it with its settings."""
import json, os, time
import numpy as np
from rtlsdr import RtlSdr

FC, SR, GAIN, SECONDS = 98.0e6, 2.4e6, 28.0, 2
OUT = os.path.expanduser("~/rfsi/captures"); os.makedirs(OUT, exist_ok=True)
name = f"fm_{FC/1e6:.1f}MHz_g{GAIN:.0f}"

sdr = RtlSdr()
sdr.sample_rate = SR
sdr.center_freq = FC
sdr.gain = GAIN
print("requested:", SR, FC, GAIN)
print("actual   :", sdr.sample_rate, sdr.center_freq, sdr.gain)

sdr.read_samples(256 * 1024)                 # throw away the start-up transient
t0 = time.time()
n = int(SR * SECONDS) // 256 * 256           # read size must be a multiple of 256
x = sdr.read_samples(n).astype(np.complex64)
dt = time.time() - t0
sdr.close()

print(f"read {n} samples in {dt:.2f} s (expected {n/SR:.2f} s)")
np.save(f"{OUT}/{name}.npy", x)
json.dump({"sample_rate": SR, "center_hz": FC, "gain_db": GAIN, "n": n,
           "wall_time_s": dt, "start_unix": t0}, open(f"{OUT}/{name}.json", "w"), indent=2)
print("saved", f"{OUT}/{name}.npy")
