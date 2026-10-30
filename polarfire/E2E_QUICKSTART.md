# PolarFire End-to-End V1 — Quick Start

Unzip so the folder `polarfire/` contains `run_polarfire_end_to_end.m`,
`test_polarfire_e2e.m`, and the `integration/` directory.

In MATLAB:

```matlab
cd('/home/perlin/Documents/projects/ISAC/polarfire')
test_polarfire_e2e
result = run_polarfire_end_to_end('nSlots',120,'seed',20261024);
```

Alternatively run `run_e2e_smoke_and_demo.m` from the project root.

The root-level test launcher now adds the project's subfolders to MATLAB's
search path. The actual test body is in
`integration/pf_e2e_smoke_test_impl.m`.

If MATLAB still reports `Unrecognized function or variable`, verify extraction:

```matlab
which test_polarfire_e2e -all
which run_polarfire_end_to_end -all
```

Expected outputs are saved to `evaluation/e2e_outputs/`.
This is a first integrated demonstration, not an independently validated
spectrum sensing or scheduler performance claim.
