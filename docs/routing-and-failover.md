# Provider vetting, routing and failover

All numbers: author's account/IP, 2026-12-06. Free quotas are per account/IP and change; re-measure.

## How providers were vetted
A provider/model stayed enabled only if a real call (a) succeeded, (b) passed a **tool-calling** probe, and (c) was free. Result at the time:

| Provider (free tier) | Outcome | Notes |
|---|---|---|
| NVIDIA NIM | kept (4 models) | 0.5-4 s tool-call probes; ~40 requests/min shared; large contexts (262K-1M) |
| Groq | kept (2 models) | 0.3-0.5 s; per-day request caps; HTTP 413 on a large payload for one model |
| Google AI Studio | partial | 1 lite model kept; three larger models hit a 30 s timeout and were disabled |
| OpenRouter | kept `:free` only | tiny daily cap shared across all free models |
| Kilo / OVH keyless | kept | per-IP limits (200 req/h, 2 req/min) |
| Mistral | disabled | HTTP 402/403 |
| HuggingFace router, Ollama Cloud | disabled | zero usable catalog models |

Safety: disable "auto include new models" so a paid model cannot silently enter the chain, and audit the DB/dashboard after each change.

## Routing
Strategy `priority` (fixed ordered list; fastest verified model first) rather than a score that can shuffle the primary mid-session.
Gates still apply: context size, tool support, tokens-per-minute, cooldown, and demotion after failures.

## Failover tests (single runs)
| Test | Result |
|---|---|
| Tool-call turn 1 on provider A, forced cooldown, turn 2 on provider B with the `tool_result` | continued correctly (answer `0.4`, 0.26 s second turn) |
| 20K prompt; 4 consecutive upstream failures (3 empty completions + 1 context-too-large) | answered by a fifth model in 7.5 s, before stream commit |
| 106K-token (424 KB) Luau stream, extract a constant | primary model 9.1 s; an earlier primary needed 89-323 s |
| Long generation under the 90 s first-byte timeout | 145 chunks in 9.7 s, no spurious abort |

Limits: one run each; the failures were induced, not naturally occurring; mid-task switching can still change style/quality between turns.
