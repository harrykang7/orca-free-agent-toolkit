# Benchmarks

A **small, informal** comparison. It is useful for seeing the shape of the problem, not for ranking models.

## Setup
- 6 free models reached through one local FreeLLMAPI v0.16.65 endpoint, 2026-12-06, Windows 10, one run per cell.
- 3 small tasks: `t1` Luau `InventoryManager`, `t2` Luau `LevelSystem.addXP`, `t3` Python `CooldownTracker` with a unittest suite.
- `qwen3.8-27b` has no `t3`: the provider returned HTTP 413 (payload too large) for that request.
- **The original prompts were not preserved.** `run_bench.py` contains reconstructed prompts that match the saved outputs' intent, so new runs are
  comparable in spirit only.
- Latencies in `results-recorded-2026-12-06.json` include network, queueing and router fail-over; they are single samples.

## Two gradings

1. **Recorded** (`results-recorded-2026-12-06.json`): the original run's grader. Its Luau syntax flag was `False` for every file, so it
   verified nothing for `t1`/`t2` (its label was `PARTIAL`). Its Python result was `PASS`/`FAIL`.
2. **Re-graded** by `python benchmarks/run_bench.py grade` (objective; `stylua --check` parse test for Luau, executing the file's own tests for Python):

| Model | t1 (Luau parse) | t2 (Luau parse) | t3 (Python tests) | Recorded latency t1 / t2 / t3 (s) |
|---|---|---|---|---|
| poolside/laguna-xs-2.1 | OK | OK | pass | 4.9 / 1.2 / 4.2 |
| gpt-oss-120b | OK | OK | pass | 2.0 / 1.3 / 2.4 |
| nemotron-3-ultra-550b | OK | OK | pass | 32.1 / 10.6 / 13.7 |
| gemini-3.5-flash-lite | **parse error** | OK | pass | 1.8 / 0.7 / 1.7 |
| glm-5.3-flash | OK | OK | **fail** | 22.9 / 16.1 / 31.9 |
| qwen3.8-27b | OK | OK | n/a (HTTP 413) | 1.0 / 0.5 / - |

Totals: Luau 11/12 parse, Python 4/5 pass.

## Limits you should keep in mind
- Parse success is not correctness. The Luau was never executed or unit-tested.
- n = 1 per cell; free-tier latency swings with load. Model names are the catalog IDs seen that day and may be gone.
- Tasks are tiny and single-file. They say little about multi-file agent work (see [`../docs/failure-cases.md`](../docs/failure-cases.md)).
- The re-grade runs each Python file with `python -I` (isolated mode); the original harness is not documented.

## Reproduce
```powershell
python benchmarks/run_bench.py grade                       # needs stylua on PATH for Luau
$env:FREELLMAPI_KEY = "<your key>"
python benchmarks/run_bench.py generate --model gpt-oss-120b --outdir benchmarks/my-run
```
Please open a PR adding your own `results-<date>-<os>.json` with environment notes.
