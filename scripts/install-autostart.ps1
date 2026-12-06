<#
.SYNOPSIS
  Creates (or removes) a Startup-folder shortcut that runs ensure-freellmapi.ps1 at logon.
.EXAMPLE
  .\scripts\install-autostart.ps1            # install
  .\scripts\install-autostart.ps1 -Remove    # uninstall
#>
param([switch]$Remove)

$startup = [Environment]::GetFolderPath("Startup")
$lnk     = Join-Path $startup "FreeLLMAPI-AutoStart.lnk"

if ($Remove) {
    if (Test-Path $lnk) { Remove-Item $lnk -Force; Write-Host "Removed $lnk" }
    else { Write-Host "Nothing to remove." }
    exit 0
}

$script = Join-Path $PSScriptRoot "ensure-freellmapi.ps1"
$shell  = New-Object -ComObject WScript.Shell
$sc     = $shell.CreateShortcut($lnk)
$sc.TargetPath   = "powershell.exe"
$sc.Arguments    = "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$script`""
$sc.WorkingDirectory = $PSScriptRoot
$sc.Save()
Write-Host "Created $lnk"
