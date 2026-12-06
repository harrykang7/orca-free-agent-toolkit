# Changelog

All notable changes to this project. Format: [Keep a Changelog](https://keepachangelog.com/), versions follow [SemVer](https://semver.org/).

## [Unreleased]

### Added
- Initial public structure: scripts, configs, docs, benchmarks, examples.
- `scripts/ensure-freellmapi.ps1`: generalized launcher (no hard-coded paths), health check, restart, log rotation.
- `scripts/scan_secrets.py`, `scripts/validate_configs.py`, `scripts/check_endpoint.py`, `benchmarks/run_bench.py`.
- GitHub Actions workflow running the secret scan and config validation.

### Documented (from the author's 2026-12-06 session; single machine, see limits in each doc)
- Provider vetting, routing priority, timeout tuning, failover and mid-task model switch tests.
- OpenCode as an Orca worker, Roblox Studio MCP access, failure cases and rollback steps.
