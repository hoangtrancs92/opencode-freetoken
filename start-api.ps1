$ErrorActionPreference = 'Stop'
$tools = Join-Path $PSScriptRoot '.tools'
$runtime = Get-ChildItem $tools -Directory -Filter 'node-v24*-win-x64' | Select-Object -First 1
if (-not $runtime) { throw 'Run .\setup.ps1 first.' }
$env:HOST = '127.0.0.1'
$env:PORT = if ($env:NOVA_LOCAL_PORT) { $env:NOVA_LOCAL_PORT } else { '3002' }
$env:ALLOWED_HOSTS = 'localhost,127.0.0.1'
$env:FREEAPI_DB_PATH = Join-Path $tools 'data\nova.db'
$env:CLIENT_DIST = Join-Path $PSScriptRoot 'engine\client\dist'
$env:FREELLMAPI_UPDATE_CHECK = 'off'
$env:APP_VERSION = '1.0.0'
Set-Location -LiteralPath (Join-Path $PSScriptRoot 'engine\server')
& (Join-Path $runtime.FullName 'node.exe') 'dist/index.js'
exit $LASTEXITCODE
