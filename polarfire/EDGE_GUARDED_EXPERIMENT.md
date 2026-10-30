# Experimental edge-guarded source association

The existing conditional-outlier splitter over-segments isolated WiFi-like signals. This experiment tests a conservative alternative that requires a persistent narrowband component to lie **outside** the robust frequency envelope of the remaining time-frequency cells. It preserves time-only groups unless that condition is met. This is a new heuristic, not a claim of source separation or research-paper reproduction.

From the polarfire directory:
```matlab
test_edge_guarded_split
run('evaluation/run_edge_guarded_benchmark.m')
```

The benchmark reuses the existing scene generator, seeds, oracle-based purity metrics, and paired bootstrap comparisons. The new method is evaluated against raw, time-only, 75 kHz, 150 kHz, earlier hybrid, and conditional-outlier baselines, all on matched scenes. Outputs to evaluation/edge_guarded_benchmark_results.mat.

**Interpretation**: require *both* isolated and adjacent scene retention and improved separated simultaneous recovery. The heuristic cannot resolve co-channel overlap. The 60 trials/condition are exploratory. Because these conditions have already guided algorithm development, this is NOT an untouched final holdout; final validation needs new seeds and predeclared thresholds. MATLAB execution has not been performed in this packaging environment.
