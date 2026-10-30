# Physical IQ audit: pixel-conservation correction

The raw CFAR mask includes disconnected clusters below `minCells=6`.
`tf_band_merge_cfar_regions` intentionally removes these clusters **before** association.
Therefore the correct conservation invariant is the equality between the pixel sets of the retained baseline grouping and the IQ-based grouping. Comparing to `find(mask)` incorrectly raises `Lost detected pixels` whenever a small discarded cluster exists.

The audit now checks this invariant on **all** trials (including trials with no attempted tone fit) and records `pixelAuditPA` with raw/retained/reconstructed counts. Console summaries give the percentage retained. The underlying detector and IQ estimation algorithm are unchanged.

From project root, run:

```matlab
test_iq_physical_audit_conservation
run('evaluation/run_iq_physical_recovery_audit.m')
```

The audit still is not an independent proof of physical demixing: oracle source waveforms are used for scoring only.
