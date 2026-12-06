# Setup on Windows 10/11

Versions the author used (2026-12-06): Orca 1.4.278, FreeLLMAPI v0.16.65 (portable Windows build), OpenCode 2.4.5 (native Windows x64).
Newer versions may differ. No Docker or WSL was needed.

## 1. Download and verify
Download from each project's official releases page. For FreeLLMAPI the release publishes a `SHA256SUMS` file:
```powershell
(Get-FileHash .\FreeLLMAPI-0.16.65-win.zip -Algorithm SHA256).Hash   # compare with SHA256SUMS
Expand-Archive .\FreeLLMAPI-0.16.65-win.zip -DestinationPath $HOME\freellmapi
```

## 2. Add provider keys (in the FreeLLMAPI dashboard, not in files you commit)
Create free-tier accounts yourself, **without attaching a payment method** if you want a hard guarantee against charges.
In the dashboard keep only models you have tested (see [routing-and-failover.md](routing-and-failover.md)) and disable anything paid or untested.

## 3. Configure OpenCode
Copy `configs/opencode.example.json` to `%USERPROFILE%\.config\opencode\opencode.json`. Provide the router's unified key through OpenCode's
own credential store (`opencode auth` / its `auth.json`), never in the JSON committed to Git.

## 4. Start and auto-start the router
```powershell
$env:FREELLMAPI_DIR = "$HOME\freellmapi"
powershell -ExecutionPolicy Bypass -File .\scripts\ensure-freellmapi.ps1
.\scripts\install-autostart.ps1           # optional; -Remove to undo
```
`.ps1` files may be blocked by the default execution policy; `-ExecutionPolicy Bypass` for a single run avoids changing it system-wide.

## 5. Verify
```powershell
$env:FREELLMAPI_KEY = "<your unified key>"
python scripts/check_endpoint.py                   # plain completion
python scripts/check_endpoint.py --tool-call       # tool calling (agents need it)
opencode run --auto --model freellmapi/auto "Reply with OK"
```

## Windows pitfalls the author hit
- Packaged (MSIX) desktop apps may see a private copy of `AppData`; installing a CLI from inside such an app can put it where your normal terminal cannot see it. Install from a normal terminal.
- A non-ASCII user-folder name broke a vendor `.bat` launcher (Roblox's MCP script); the fix was a small ASCII-only wrapper (see [roblox-studio-mcp.md](roblox-studio-mcp.md)).
