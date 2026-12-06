<#
.SYNOPSIS
  Idempotent launcher for a locally installed FreeLLMAPI (Windows portable build).
  Starts it if needed, applies stability env vars, guards against duplicate
  instances, health-checks the local port, optionally restarts an unresponsive
  process, and rotates its own log.

.PARAMETER InstallDir
  Folder that contains FreeLLMAPI.exe. Defaults to $env:FREELLMAPI_DIR, or
  "$HOME\freellmapi" if that is not set.

.PARAMETER Port
  Local port FreeLLMAPI listens on (default 31415, check your install).

.PARAMETER RestartIfUnhealthy
  Restart immediately when the process exists but the port is closed
  (otherwise waits 5 s first).

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\scripts\ensure-freellmapi.ps1
#>
param(
    [string]$InstallDir = $(if ($env:FREELLMAPI_DIR) { $env:FREELLMAPI_DIR } else { Join-Path $HOME "freellmapi" }),
    [int]$Port = 31415,
    [switch]$RestartIfUnhealthy
)

$ErrorActionPreference = "SilentlyContinue"
$exe        = Join-Path $InstallDir "FreeLLMAPI.exe"
$logDir     = Join-Path $InstallDir "launcher-logs"
$logFile    = Join-Path $logDir "launcher.log"
$maxLogBytes = 524288  # rotate at 512 KB

# Stability settings read by FreeLLMAPI (names taken from its docs/config at v0.16.65;
# re-check them against your version before relying on them -- see docs/stability-tuning.md).
$env:PROVIDER_TIMEOUT_NVIDIA          = "90000"  # first-byte timeout (ms): fail over before the stream commits
$env:PROVIDER_STREAM_STALL_TIMEOUT_MS = "60000"  # mid-stream stall cutoff (ms)
$env:STREAM_KEEPALIVE_MS              = "0"      # do not send HTTP 200 before the first real byte
$env:FALLBACK_ATTEMPT_SILENT_MS       = "45000"  # give up on a silent fallback attempt
$env:MAX_CONSECUTIVE_UPSTREAM_FAILS   = "3"      # stop endless upstream retry loops

New-Item -ItemType Directory -Force -Path $logDir | Out-Null
if ((Test-Path $logFile) -and ((Get-Item $logFile).Length -gt $maxLogBytes)) {
    Move-Item -Path $logFile -Destination "$logFile.old" -Force
}

function Write-Log([string]$msg) {
    "{0} | {1}" -f (Get-Date).ToString("yyyy-MM-dd HH:mm:ss"), $msg |
        Out-File -FilePath $logFile -Append -Encoding utf8
}

function Test-LocalPort([int]$p) {
    try {
        $client = New-Object System.Net.Sockets.TcpClient
        $iar = $client.BeginConnect("127.0.0.1", $p, $null, $null)
        $ok = $iar.AsyncWaitHandle.WaitOne(1000, $false)
        if ($ok) { $client.EndConnect($iar) }
        $client.Close()
        return [bool]$ok
    } catch { return $false }
}

$createdNew = $false
$mutex = New-Object System.Threading.Mutex($true, "Global\FreeLLMAPI_Launcher_Mutex", [ref]$createdNew)
if (-not $createdNew) {
    Write-Log "SKIP: another launcher instance is running."
    exit 0
}

try {
    if (-not (Test-Path $exe)) {
        Write-Log "ERROR: FreeLLMAPI.exe not found at $exe"
        Write-Host "FreeLLMAPI.exe not found. Set -InstallDir or `$env:FREELLMAPI_DIR."
        exit 1
    }

    $listening = Test-LocalPort $Port
    $procs = Get-Process -Name "FreeLLMAPI" -ErrorAction SilentlyContinue

    if ($listening -and $procs) {
        Write-Log "OK: healthy on 127.0.0.1:$Port"
        exit 0
    }

    if ($procs -and -not $listening) {
        if (-not $RestartIfUnhealthy) {
            Write-Log "WAIT: process exists but port $Port is closed; waiting 5 s"
            Start-Sleep -Seconds 5
            if (Test-LocalPort $Port) { Write-Log "OK: port became ready"; exit 0 }
        }
        Write-Log "WARN: restarting unresponsive FreeLLMAPI"
        $procs | Stop-Process -Force
        Start-Sleep -Seconds 2
    }

    Write-Log "START: launching FreeLLMAPI"
    Start-Process -FilePath $exe -WorkingDirectory (Split-Path $exe)

    for ($i = 1; $i -le 20; $i++) {
        Start-Sleep -Seconds 1
        if (Test-LocalPort $Port) {
            Write-Log "READY: listening on 127.0.0.1:$Port after ${i}s"
            exit 0
        }
    }
    Write-Log "ERROR: port $Port not open within 20 s"
    exit 1
} finally {
    $mutex.ReleaseMutex() | Out-Null
    $mutex.Dispose()
}
