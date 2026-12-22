# Install.ps1 - Installs Real Miami Radio v1.0.0 (5 Native Miami Radio Wheel Stations + Custom .wav Player).
[CmdletBinding()]
param([string]$RunnerDir)
$ErrorActionPreference = 'Stop'

function Find-ViseDir([string]$hint) {
    $candidates = @()
    if ($hint) { $candidates += $hint }
    $vodkaCfg = Join-Path $env:APPDATA 'app.skuza.vodka\launcher-config.json'
    if (Test-Path -LiteralPath $vodkaCfg) {
        try {
            $exe = (Get-Content -LiteralPath $vodkaCfg -Raw | ConvertFrom-Json).paths.larpExe
            if ($exe) { $candidates += (Split-Path -Parent $exe) }
        } catch {}
    }
    $candidates += (Join-Path $env:LOCALAPPDATA 'VODKA')
    foreach ($c in $candidates) {
        if (-not $c) { continue }
        foreach ($d in @($c, (Join-Path $c 'bin'))) {
            if ((Test-Path -LiteralPath (Join-Path $d 'vise_core.dll')) -and (Test-Path -LiteralPath (Join-Path $d 'plugins\vise-luau.asi'))) {
                return (Resolve-Path -LiteralPath $d).Path
            }
        }
    }
    return $null
}

$target = Find-ViseDir $RunnerDir
if (-not $target) {
    $inputDir = Read-Host 'Enter your VISE / VODKA runner folder (the folder with vodka.exe and vise_core.dll)'
    $target = Find-ViseDir $inputDir
    if (-not $target) { throw 'Could not find vise_core.dll and plugins\vise-luau.asi in that folder. Install VISE 0.9.5+ first.' }
}

Write-Host "Installing Real Miami Radio v1.0.0 (5 Native Radio Stations) into: $target" -ForegroundColor Cyan

$scriptsDir = Join-Path $target 'scripts'
$libDir     = Join-Path $scriptsDir 'lib'
$assetsDir  = Join-Path $scriptsDir 'real_miami_radio'
New-Item -ItemType Directory -Force -Path $scriptsDir, $libDir, $assetsDir | Out-Null

Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'bin\scripts\real_miami_radio.luau') -Destination (Join-Path $scriptsDir 'real_miami_radio.luau') -Force
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'bin\scripts\lib\real_miami_radio_config.luau') -Destination (Join-Path $libDir 'real_miami_radio_config.luau') -Force

# Copy station tiles & default station_id.wav bumpers without deleting user-added music tracks!
$srcTiles = Join-Path $PSScriptRoot 'bin\scripts\real_miami_radio\tiles'
$dstTiles = Join-Path $assetsDir 'tiles'
New-Item -ItemType Directory -Force -Path $dstTiles | Out-Null
Copy-Item -Path (Join-Path $srcTiles '*') -Destination $dstTiles -Force

$srcStations = Join-Path $PSScriptRoot 'bin\scripts\real_miami_radio\stations'
foreach ($st in (Get-ChildItem -LiteralPath $srcStations -Directory)) {
    $dstSt = Join-Path $assetsDir ("stations\" + $st.Name)
    New-Item -ItemType Directory -Force -Path $dstSt | Out-Null
    Copy-Item -Path (Join-Path $st.FullName '*') -Destination $dstSt -Force
}

# Sync track manifest (preserves any existing user .wav songs already in the folders!)
& (Join-Path $PSScriptRoot 'Sync-Tracks.ps1') -RunnerDir $target

Write-Host ''
Write-Host 'Real Miami Radio v1.0.0 installed cleanly!' -ForegroundColor Green
Write-Host "  Drop custom .wav tracks into: $assetsDir\stations\<station>\" -ForegroundColor Yellow
Write-Host '  Then run Sync-Tracks.bat to refresh your playlists.' -ForegroundColor Yellow
