# Security policy

- Do not open public issues containing API keys, tokens, prompts with private data, or logs with personal paths. Redact first.
- If you find a leaked secret in this repository's history, open a minimal issue saying "secret exposed in <file>" without pasting it, so it can be rotated and purged.
- This project ships scripts that start a local process and edit user-level Startup items. Review them before running; every change is reversible with `docs/rollback.md`.
- Vulnerabilities in Orca, OpenCode or FreeLLMAPI themselves belong in those projects' trackers.
