# Rollback

1. Stop FreeLLMAPI. Remove the autostart item: `.\scripts\install-autostart.ps1 -Remove`.
2. Delete your copy of `opencode.json` (or restore your backup) and OpenCode's stored credential.
3. Remove FreeLLMAPI's app-data folder in `%APPDATA%` and the install folder (this deletes stored provider keys: revoke them at each provider too if you won't reuse them).
4. Remove any policy snippet you added to `AGENTS.md`.
5. If you changed your user `PATH`, restore the value you backed up before installing.
Back up each file before you edit it; the toolkit never changes a file you did not point it at.
