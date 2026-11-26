param([string]$Godot = "$env:USERPROFILE\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe")
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
Set-Location -LiteralPath $projectRoot
if (-not (Test-Path '.tools/templates/windows_release_x86_64.exe')) {
    throw 'Falta la plantilla oficial 4.7.2.stable en .tools/templates. Consulta docs/REPORTE-0.3.4.md.'
}
$previousAppData = $env:APPDATA
$previousLocalAppData = $env:LOCALAPPDATA
try {
    $env:APPDATA = Join-Path $projectRoot '.runtime'
    $env:LOCALAPPDATA = Join-Path $projectRoot '.runtime/local'
    New-Item -ItemType Directory -Force 'build/windows-v0.3.4','docs/v0.3.4' | Out-Null
    $log = Join-Path $projectRoot 'docs/v0.3.4/export.log'
    $ErrorActionPreference = 'Continue'
    & $Godot --headless --path $projectRoot --export-release 'Windows Desktop' 'build/windows-v0.3.4/BlockyHeroes.exe' --log-file $log
    $result = $LASTEXITCODE
    $ErrorActionPreference = 'Stop'
    if ($result -ne 0 -or [IO.File]::ReadAllText($log) -match 'SCRIPT ERROR|ERROR: (?!Failed to read the root certificate store)') { throw 'La exportación falló. Revisa docs/v0.3.4/export.log.' }
    Write-Output 'PASS Windows release export'
} finally {
    $env:APPDATA = $previousAppData
    $env:LOCALAPPDATA = $previousLocalAppData
}
