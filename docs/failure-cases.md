# Failure and limitation log

Honest list; dates 2026-12-06 unless noted. Add yours by PR.

| # | What happened | Cause / evidence | Mitigation |
|---|---|---|---|
| 1 | Streams stalled or died mid-response; free workers were paused for a while | slow first byte from the primary provider, long timeouts | shorter timeouts, priority routing, compaction ([stability-tuning.md](stability-tuning.md)) |
| 2 | Large primary-model streams took 89-323 s on a 106K-token prompt | provider latency | changed primary to a faster verified model (9 s on the same prompt) |
| 3 | Mistral returned 402/403 | account needs payment | disabled |
| 4 | HuggingFace router and Ollama Cloud exposed no usable models | empty catalogs | disabled |
| 5 | Three larger Gemini Flash models timed out at 30 s | provider-side | disabled; kept only a lite model |
| 6 | One Groq model returned HTTP 413 on a large request | payload limit | avoid for large contexts |
| 7 | Gemini-lite wrote Luau with a parse error; GLM's Python file fails its tests | model quality, n=1 | grade outputs mechanically; never trust unreviewed output ([benchmarks](../benchmarks/README.md)) |
| 8 | Original benchmark grader marked every Luau file "unverified" | syntax checker unavailable at the time | re-graded with StyLua |
| 9 | Orca `worker-start --model` returned `capability_unsupported` for OpenCode | version-specific | omit `--model` |
| 10 | A multi-file visual-effects task ran without errors but implemented the wrong variables and missed the core feature | free model drifted from the checklist; review caught it | reassigned to a paid agent; rule: complex multi-system/visual work starts on a paid agent |
| 11 | Workers stop when the coordinator hits its usage cap | upstream behaviour | manual hand-off docs |
| 12 | (Precaution, not a measured incident) free models can produce plausible but non-existent asset IDs/APIs | known hallucination risk | forbid invention in prompts; verify every ID |

## Where the free lane did work (same session)
- 4-file Luau shop with localization table and an MCP read: 58 s, all files parse, no paid-agent edits needed.
- A combat-damage demo (3 Luau files + spec) completed in one free-worker run with no paid-agent edits; separately, two free workers ran in parallel (one wrote a file, one made an MCP call) and both reported success.
These are single successes on small, well-specified tasks.
