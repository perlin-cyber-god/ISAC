# PolarFire end-to-end memory safety revision

## Why the desktop froze
A screenshot showed MATLAB at ~25 GiB RSS, 97% of 30.1 GiB RAM used, and 100% of 8 GiB swap occupied. This is genuine memory pressure. The original 120 x 8 x 1536 complex IQ bank is only about 22.5 MiB excluding cell overhead and therefore cannot alone explain the observed 25 GiB. The source of the unexplained growth has **not** been proven. Existing MATLAB workspace, other arrays, a library allocation or a runtime issue could contribute. The simulator now logs memory stages so the actual growth can be located.

## Changes
- `run_e2e_smoke_and_demo` only launches 18-slot smoke test, no automatic 120-slot full run.
- `pf_e2e_memcheck` reads Linux `/proc/meminfo` and `/proc/self/status` before training, after feature extraction, after classifier fit, after IQ generation, and every five scheduler slots; throws `PolarFire:LowMemory` if available memory falls under 4 GiB (5 GiB at launcher start).
- Classified training arrays are cleared immediately after fitting.
- Result MAT uses `-v7`, removing HDF5 overhead for the small results struct.
- Progress lines identify the phase that precedes memory growth.

## First safe test in a new MATLAB session
```matlab
cd('/home/perlin/Documents/projects/ISAC/polarfire')
clearvars; close all; clc
run_e2e_smoke_and_demo
```
Do **not** execute the 120-slot run until the smoke test finishes and memory traces are checked. If usage increases dramatically, interrupt with Ctrl+C, save the console output, and report the last `[MEM]` line.

## Limits
A memory guard samples periodically; it cannot stop a sudden, large allocation between checks. Memory RSS via `/proc/self/status` is a platform-specific indicator. MATLAB has not been run by the assistant; validation is static only.
