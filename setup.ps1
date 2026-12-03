$ErrorActionPreference = 'Stop'
$tools = Join-Path $PSScriptRoot '.tools'
New-Item -ItemType Directory -Path $tools -Force | Out-Null
$nodeVersion = 'v24.23.0'
$runtime = Join-Path $tools "node-$nodeVersion-win-x64"
if (-not (Test-Path (Join-Path $runtime 'node.exe'))) {
    Write-Host 'Downloading Node.js 24...'
    $archive = "node-$nodeVersion-win-x64.zip"
    $archivePath = Join-Path $tools $archive
    Invoke-WebRequest "https://nodejs.org/dist/$nodeVersion/$archive" -OutFile $archivePath -UseBasicParsing
    $checksums = (Invoke-WebRequest "https://nodejs.org/dist/$nodeVersion/SHASUMS256.txt" -UseBasicParsing).Content
    $expected = (($checksums -split "`n" | Where-Object { $_.TrimEnd().EndsWith("  $archive") }) -split '\s+')[0]
    if (-not $expected -or (Get-FileHash -LiteralPath $archivePath -Algorithm SHA256).Hash -ne $expected) { throw 'Node.js checksum verification failed.' }
    Expand-Archive -LiteralPath $archivePath -DestinationPath $tools -Force
}
$node = Join-Path $runtime 'node.exe'
$npm = Join-Path $runtime 'npm.cmd'
$originalPath = $env:PATH
$originalUserConfig = $env:npm_config_userconfig
try {
    $env:PATH = "$runtime;$env:PATH"
    $env:npm_config_userconfig = Join-Path $tools 'npmrc'
    Set-Content -LiteralPath $env:npm_config_userconfig -Value '' -Encoding ascii
    Push-Location (Join-Path $PSScriptRoot 'engine')
    try {
        & $npm ci --prefer-offline --no-audit --no-fund --registry=https://registry.npmjs.org
        if ($LASTEXITCODE -ne 0) { throw 'Dependency installation failed.' }
        & $npm run build -w server
        if ($LASTEXITCODE -ne 0) { throw 'Server build failed.' }
        & $npm run build -w client
        if ($LASTEXITCODE -ne 0) { throw 'Dashboard build failed.' }
    } finally { Pop-Location }
    $openCodeDir = Join-Path $tools 'opencode'
    New-Item -ItemType Directory -Path $openCodeDir -Force | Out-Null
    if (-not (Test-Path (Join-Path $openCodeDir 'opencode.exe'))) {
        Write-Host 'Downloading official OpenCode CLI for Windows...'
        $openCodeArchive = Join-Path $tools 'opencode-windows-x64.zip'
        Invoke-WebRequest 'https://opencode.ai/update/api/latest/cli/opencode/opencode-windows-x64.zip' -OutFile $openCodeArchive -UseBasicParsing
        Expand-Archive -LiteralPath $openCodeArchive -DestinationPath $openCodeDir -Force
    }
    & (Join-Path $openCodeDir 'opencode.exe') --version
    if ($LASTEXITCODE -ne 0) { throw 'OpenCode CLI verification failed.' }
    Write-Host 'Setup complete. Run .\start.ps1 to open OpenCode with Nova AI.'
} finally {
    $env:PATH = $originalPath
    $env:npm_config_userconfig = $originalUserConfig
}
