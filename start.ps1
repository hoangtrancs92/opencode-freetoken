param([Parameter(ValueFromRemainingArguments = $true)][string[]]$OpenCodeArgs)
$ErrorActionPreference = 'Stop'
$tools = Join-Path $PSScriptRoot '.tools'
$runtime = Get-ChildItem $tools -Directory -Filter 'node-v24*-win-x64' | Select-Object -First 1
$binary = Join-Path $tools 'opencode\opencode.exe'
if (-not $runtime -or -not (Test-Path $binary)) { throw 'Run .\setup.ps1 first.' }
$expectedDb = Join-Path $tools 'data\nova.db'
$port = if ($env:NOVA_LOCAL_PORT) { [int]$env:NOVA_LOCAL_PORT } else { 3002 }
$apiUrl = "http://127.0.0.1:$port"
function Test-NovaApi {
    try { return (Invoke-RestMethod "$apiUrl/livez" -TimeoutSec 2).status -eq 'ok' }
    catch { return $false }
}
if (Test-NovaApi) {
    if (-not (Test-Path $expectedDb)) { throw "Port $port is in use by another installation. Stop that installation before starting this copy." }
} else {
    $shell = (Get-Process -Id $PID).Path
    $script = Join-Path $PSScriptRoot 'start-api.ps1'
    $server = Start-Process -FilePath $shell -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ('"' + $script + '"')) -WindowStyle Hidden -RedirectStandardOutput (Join-Path $tools 'server.stdout.log') -RedirectStandardError (Join-Path $tools 'server.stderr.log') -PassThru
    Set-Content -LiteralPath (Join-Path $tools 'server.pid') -Value $server.Id
    $ready = $false
    for ($attempt = 0; $attempt -lt 60; $attempt++) {
        if ($server.HasExited) { throw 'Local API failed to start. Check .tools\server.stderr.log.' }
        if (Test-NovaApi) { $ready = $true; break }
        Start-Sleep -Milliseconds 500
    }
    if (-not $ready) { throw 'Local API did not become ready. Check .tools\server.stdout.log.' }
}
$previousKey = $env:NOVA_LOCAL_API_KEY
$previousBaseUrl = $env:NOVA_LOCAL_BASE_URL
try {
    $env:NOVA_LOCAL_BASE_URL = "$apiUrl/v1"
    $env:NOVA_LOCAL_API_KEY = & (Join-Path $runtime.FullName 'node.exe') --no-warnings (Join-Path $PSScriptRoot 'scripts\local-key.mjs')
    if ($LASTEXITCODE -ne 0 -or -not $env:NOVA_LOCAL_API_KEY) { throw 'Failed to load local API key.' }
    $catalogReady = $false
    for ($attempt = 0; $attempt -lt 60; $attempt++) {
        & (Join-Path $runtime.FullName 'node.exe') --no-warnings (Join-Path $PSScriptRoot 'scripts\local-key.mjs') --ready
        if ($LASTEXITCODE -eq 0) { $catalogReady = $true; break }
        if ($LASTEXITCODE -ne 2) { throw 'Unable to check the local model catalog.' }
        if ($attempt -eq 0) { Write-Host 'Waiting for the first model catalog sync...' }
        Start-Sleep -Milliseconds 500
    }
    if (-not $catalogReady) { throw "Model catalog is not ready. Check the Internet connection or configure provider keys at $apiUrl." }
    Push-Location $PSScriptRoot
    try { & $binary @OpenCodeArgs; $code = $LASTEXITCODE }
    finally { Pop-Location }
} finally {
    $env:NOVA_LOCAL_API_KEY = $previousKey
    $env:NOVA_LOCAL_BASE_URL = $previousBaseUrl
}
exit $code
