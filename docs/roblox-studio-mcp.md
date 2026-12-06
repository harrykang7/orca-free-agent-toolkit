# Roblox Studio MCP from OpenCode

Roblox Studio ships an MCP server executable. OpenCode connects to it as a local MCP server (see the `mcp` block in `configs/opencode.example.json`).
In the author's test, 41 tools were listed and `list_roblox_studios()` was called successfully twice from an OpenCode worker.

## ASCII-only wrapper (fixes a non-ASCII user-folder problem)
Save as `roblox-mcp.cmd` and point the config at it:
```bat
@echo off
rem Runs StudioMCP.exe from the newest Roblox version folder.
for /f "delims=" %%D in ('dir /b /ad /o-d "%LOCALAPPDATA%\Roblox\Versions"') do (
  if exist "%LOCALAPPDATA%\Roblox\Versions\%%D\StudioMCP.exe" (
    "%LOCALAPPDATA%\Roblox\Versions\%%D\StudioMCP.exe" %*
    goto :eof
  )
)
echo StudioMCP.exe not found 1>&2
exit /b 1
```
Only one agent should drive Studio at a time; give the lock to a single coordinator. Do not point free workers at a place file containing private assets or keys.
This toolkit contains no Roblox proprietary code or assets; the `examples/` Luau was produced by AI models for generic demos.
