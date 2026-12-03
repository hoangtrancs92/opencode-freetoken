$ErrorActionPreference = 'Stop'
$pidFile = Join-Path $PSScriptRoot '.tools\server.pid'
if (-not (Test-Path $pidFile)) { Write-Host 'No API process was started by this package.'; exit 0 }
$serverId = [int](Get-Content -LiteralPath $pidFile -Raw)
$process = Get-CimInstance Win32_Process -Filter "ProcessId=$serverId"
$expectedScript = Join-Path $PSScriptRoot 'start-api.ps1'
if ($process -and $process.CommandLine -like "*$expectedScript*") {
    & taskkill.exe /PID $serverId /T /F
    if ($LASTEXITCODE -ne 0) { throw 'Failed to stop the API process.' }
} elseif ($process) { throw 'PID belongs to another process; refusing to stop it.' }
Remove-Item -LiteralPath $pidFile
Write-Host 'Local API stopped.'
