# Architecture

```
You ──> Orca (worktrees, worker orchestration)
          ├── Claude Code / Codex / Antigravity   (paid subscriptions: coordination, hard work, review)
          └── OpenCode worker  ──HTTP──> FreeLLMAPI (127.0.0.1:31415, OpenAI-compatible)
                  │                          ├── free tier A (e.g. NVIDIA NIM)
                  │                          ├── free tier B (e.g. Groq)
                  │                          └── ... priority list + cooldowns + fallback
                  └── MCP servers (e.g. Roblox Studio)
```

- **Orca** gives each task its own Git worktree and lets one agent start others as workers. Treat it as the dispatcher.
- **OpenCode** is the worker that speaks to any OpenAI-compatible endpoint, so the "model" is whatever the router picks.
- **FreeLLMAPI** hides several free providers behind one `/v1` endpoint with ordered priority, per-provider rate-limit tracking,
  cooldowns on failure, and fallback to the next provider. It binds to loopback only in the author's install; verify yours (`netstat -an | findstr 31415`).
- **Division of labour used by the author**: paid agents coordinate, design and review; the free worker takes well-specified, independent units
  (a module, UI screen, tests, docs) whose pass/fail can be checked mechanically. See [orca-opencode-workers.md](orca-opencode-workers.md).

## Why a router instead of one free model?
Free tiers have small per-minute and per-day quotas and move around. Failover across providers turns many small quotas into one
usable lane, at the price of inconsistent quality between turns (see [failure-cases.md](failure-cases.md)).
