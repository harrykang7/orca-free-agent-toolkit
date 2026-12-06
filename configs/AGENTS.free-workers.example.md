# Example policy snippet: free workers in a multi-agent repo

Paste into your repository's `AGENTS.md` (read by Claude Code, Codex, OpenCode and others) and adapt.

## Free workers (OpenCode via a local FreeLLMAPI endpoint)

- Prefer a free worker for: well-specified module/UI implementation, 3-5 file edits,
  bug fixes with a failing test, unit tests, docs/specs, read-only tool queries.
- Keep with paid agents: anything touching `.env`, credentials, personal data or private
  business logic (free tiers may use prompts for model improvement -- check each provider's
  current terms); large architecture changes (10+ files); multi-system visual/state design.
- Launch without `--model` (Orca 1.4.278 + OpenCode 2.4.5 returned `capability_unsupported`
  when a model flag was passed); the default model comes from `opencode.json`.
- At most 2 concurrent free workers (shared per-provider rate limits). Aim for <= 50K context
  per worker; split work instead of letting context grow.
- Escalate to a paid agent after 2 failed attempts or when the result misses the checklist.
  Keep the diff and notes so nothing is lost. Do not rewrite a result that already passed
  its tests.
- Give each worker a completion checklist and compare the result against it. Never let a
  worker invent asset IDs, APIs or resources that were not provided.
