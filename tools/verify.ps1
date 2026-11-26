param([string]$Godot = "$env:USERPROFILE\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe", [switch]$Graphics, [switch]$SkipRoutes, [switch]$FullMusic)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
$previousAppData = $env:APPDATA
$previousLocalAppData = $env:LOCALAPPDATA
try {
    Set-Location -LiteralPath $projectRoot
    $env:APPDATA = Join-Path $projectRoot '.runtime'
    $env:LOCALAPPDATA = Join-Path $projectRoot '.runtime\local'
    New-Item -ItemType Directory -Force $env:APPDATA | Out-Null
    $suites = @('tools/smoke_test.gd','tests/systems_test.gd','tests/ui_test.gd','tests/powers_test.gd','tests/adventure_test.gd','tests/movement_test.gd','tests/progress_v03_test.gd','tests/polish_test.gd','tests/ending_test.gd','tests/hearts_test.gd')
    if (-not $SkipRoutes) { $suites += 'tests/routes_test.gd' }
    if ($Graphics) { $suites += @('tests/graphical_test.gd','tests/graphical_powers.gd','tests/polish_graphics.gd','tests/goal_graphics.gd','tests/music_test.gd','tests/audio_graphics.gd','tests/hearts_graphics.gd') }
    if ($FullMusic) { $suites += 'tests/music_full_loops.gd' }
    $markers = @{'music_test'='MUSIC:';'music_full_loops'='FULL MUSIC:';'hearts_test'='HEARTS:';'hearts_graphics'='HEART GRAPHICS:';'audio_graphics'='AUDIO GRAPHICS:';'goal_graphics'='GOAL GRAPHICS:';'polish_graphics'='POLISH GRAPHICS:';'ending_test'='ENDING:';'polish_test'='POLISH:';'smoke_test'='SMOKE TEST COMPLETADO';'systems_test'='SYSTEMS:';'ui_test'='UI:';'powers_test'='POWERS:';'adventure_test'='ADVENTURE:';'movement_test'='MOVEMENT:';'progress_v03_test'='SAVE V03:';'routes_test'='ROUTES: 12/12';'graphical_test'='GRAPHICS:';'graphical_powers'='GRAPHICAL POWERS:'}
    New-Item -ItemType Directory -Force 'docs/v0.3.4' | Out-Null
    foreach ($suite in $suites) {
        $name = [IO.Path]::GetFileNameWithoutExtension($suite)
        $logName = if ($name -eq "routes_test") { "routes-final" } else { $name }
        $log = Join-Path $projectRoot "docs/v0.3.4/$logName.log"
        $arguments = @('--path',$projectRoot,'--script',$suite,'--log-file',$log)
        if ($suite -ne 'tests/graphical_test.gd') { $arguments += @('--headless','--fixed-fps','60') }
        if ($suite -in @('tests/graphical_powers.gd','tests/polish_graphics.gd','tests/goal_graphics.gd','tests/music_test.gd','tests/music_full_loops.gd','tests/audio_graphics.gd','tests/hearts_graphics.gd')) { $arguments = @('--path',$projectRoot,'--script',$suite,'--log-file',$log) }
        $arguments += @('--quit-after', $(if ($suite -eq 'tests/routes_test.gd') { '520000' } elseif ($suite -eq 'tests/music_full_loops.gd') { '60000' } else { '12000' }))
        $ErrorActionPreference = 'Continue'
        $output = & $Godot @arguments 2>&1
        $result = $LASTEXITCODE
        $ErrorActionPreference = 'Stop'
        $text = [IO.File]::ReadAllText($log)
        if ($result -ne 0 -or $text -match 'SCRIPT ERROR|FAIL[: ]|ERROR: (?!Failed to read the root certificate store)' -or $text -notmatch [regex]::Escape($markers[$name])) { throw "$suite failed or incomplete ($result):`n$text" }
        Write-Output "PASS $suite"
    }
} finally {
    $env:APPDATA = $previousAppData
    $env:LOCALAPPDATA = $previousLocalAppData
}
