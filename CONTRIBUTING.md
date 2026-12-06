# Contributing

Thanks for helping. This is an independent community project; there is no company behind it.

Issues, pull requests and docs are in **English** (the canonical language). Translations are welcome as separate files; the English text wins on conflict.

## What helps most
1. **Reproduction reports**: your OS, tool versions, what worked, what did not (failures are as valuable as successes).
2. **Measurements** with environment, date, n, and limits (copy the style of `benchmarks/README.md`).
3. Ports of the scripts to macOS/Linux, fixes, clearer docs.
4. New entries in `docs/failure-cases.md`.

## Ground rules
- **Facts only.** No invented numbers, users or endorsements. State measurement conditions and limits.
- **No secrets or personal data**: no keys, tokens, e-mail addresses, home-directory paths with a real user name, private source code,
  private chat logs, or raw system logs. Use placeholders like `<YOUR_KEY>`.
- **No third-party code** unless its license allows it; add it to `THIRD_PARTY.md` with attribution.
- Don't imply official status for Orca, FreeLLMAPI, OpenCode or any provider.
- Respect provider terms. No contributions aimed at evading rate limits or pooling keys across people.

## Before opening a PR
```bash
python scripts/scan_secrets.py            # must print OK
python scripts/validate_configs.py        # must print OK
```
Add a line to `CHANGELOG.md` under `[Unreleased]`. By contributing you agree your contribution is licensed under the MIT license of this repo.
