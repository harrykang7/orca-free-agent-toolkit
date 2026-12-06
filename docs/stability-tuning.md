# Stability tuning

Symptoms seen: streams that stalled or were cut mid-response, 100K+-token contexts after repeated file reads, long waits before failover.
Mitigations (official settings/env vars only; no patches to any tool):

| Setting | Value | Why |
|---|---|---|
| `PROVIDER_TIMEOUT_NVIDIA` | 90000 ms (was 180000) | give up on a silent first byte sooner, so failover happens before the stream commits |
| `PROVIDER_STREAM_STALL_TIMEOUT_MS` | 60000 (was 90000) | detect mid-stream stalls earlier |
| `STREAM_KEEPALIVE_MS` | 0 | don't send HTTP 200 early; an early 200 prevents clean failover |
| `FALLBACK_ATTEMPT_SILENT_MS` | 45000 | cap a silent fallback attempt |
| `MAX_CONSECUTIVE_UPSTREAM_FAILS` | 3 | no endless retry loops |
| OpenCode `compaction.auto` / `prune` | true | limit context growth from repeated reads/tool output |
| Concurrency | max 2 free workers, ~50K context each | provider quotas are shared |

Variable names are from FreeLLMAPI v0.16.65; check your version. These values are what worked for one machine, not tuned optima.
`scripts/ensure-freellmapi.ps1` applies them to the process it launches. Roll back by editing the script or unsetting the variables.
