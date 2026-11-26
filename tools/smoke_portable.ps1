param([string]$Archive = '')
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
if (-not $Archive) { $Archive = Join-Path $projectRoot 'dist/BlockyHeroes-v0.3.4-Windows.zip' }
$destination = Join-Path $projectRoot '.runtime/portable-v0.3.4'
New-Item -ItemType Directory -Force $destination | Out-Null
Expand-Archive -LiteralPath $Archive -DestinationPath $destination -Force
$gameFolder = Join-Path $destination 'BlockyHeroes-v0.3.4'
$exe = Join-Path $gameFolder 'BlockyHeroes.exe'
$manifest = Get-Content -LiteralPath (Join-Path $gameFolder 'manifest.json') -Raw | ConvertFrom-Json
if ((Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash.ToLowerInvariant() -ne $manifest.exe_sha256) { throw 'Executable hash mismatch after extraction' }
$previousAppData = $env:APPDATA
$previousLocalAppData = $env:LOCALAPPDATA
$previousCaptureDir = $env:BLOCKY_CAPTURE_DIR
try {
    $env:APPDATA = Join-Path $destination 'userdata'
    $env:LOCALAPPDATA = Join-Path $destination 'local'
    $env:BLOCKY_CAPTURE_DIR = Join-Path $projectRoot 'captures/v0.3.4/portable'
    New-Item -ItemType Directory -Force $env:APPDATA,$env:LOCALAPPDATA,$env:BLOCKY_CAPTURE_DIR | Out-Null
    $log = Join-Path $projectRoot 'docs/v0.3.4/zip-smoke.log'
    $process = Start-Process -FilePath $exe -WorkingDirectory $gameFolder -ArgumentList @('--log-file',('"'+$log+'"'),'--','--capture=menu') -WindowStyle Hidden -PassThru -Wait
    $text = [IO.File]::ReadAllText($log)
    if ($process.ExitCode -ne 0 -or $text -match 'SCRIPT ERROR|ERROR: (?!Failed to read the root certificate store)' -or $text -notmatch 'CAPTURE menu 0') { throw 'Portable release smoke test failed' }
    Add-Content -LiteralPath $log -Value 'PASS ZIP_SMOKE: native release extracted from ZIP, isolated working directory, matching SHA-256, rendered menu, exit 0'
    Write-Output 'PASS ZIP_SMOKE'
} finally {
    $env:APPDATA = $previousAppData
    $env:LOCALAPPDATA = $previousLocalAppData
    $env:BLOCKY_CAPTURE_DIR = $previousCaptureDir
}
