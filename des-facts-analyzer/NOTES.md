# FACTS Analyzer — DES Models

Two Discrete Event Simulation models built in FACTS Analyzer.

## Files

| File | Description |
|---|---|
| `des-baseline.xml` | Baseline model — one part released per full conveyor lap. Throughput: ~16 units/hour (2,087 units/week). |
| `des-optimized.xml` | Optimized model — parts released as soon as previous part clears a safe distance; minimum-capacity buffers added. Throughput: ~66 units/hour (8,017 units/week). |

## Key results

| Metric | Baseline | Optimized | Improvement |
|---|---|---|---|
| Throughput | 16 units/hr | 66 units/hr | ~4x |
| Units/week | 2,087 | 8,017 | ~4x |
| WIP | 1.1 | 6.6 | Stable |

The optimized model cuts lead time significantly by eliminating the full-lap wait between parts and preventing inventory collapse with buffer constraints.
