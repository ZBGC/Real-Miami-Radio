# Uninstall.ps1 - Removes Real Miami Radio from a VISE 0.9.5+ runner folder.
[CmdletBinding()]
param([string]$RunnerDir)
$ErrorActionPreference = 'Stop'

$target = $RunnerDir
if (-not $target) {
    $vodkaCfg = Join-Path $env:APPDATA 'app.skuza.vodka\launcher-config.json'
    if (Test-Path -LiteralPath $vodkaCfg) {
        try { $target = Split-Path -Parent (Get-Content -LiteralPath $vodkaCfg -Raw | ConvertFrom-Json).paths.larpExe } catch {}
    }
}
if (-not $target -or -not (Test-Path -LiteralPath $target)) {
    $target = Read-Host 'Enter your VISE / VODKA runner folder'
}

foreach ($rel in @('scripts\real_miami_radio.luau', 'scripts\lib\real_miami_radio_config.luau', 'scripts\lib\real_miami_radio_tracks.luau')) {
    $p = Join-Path $target $rel
    if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Force; Write-Host "Removed $p" }
}
$assets = Join-Path $target 'scripts\real_miami_radio'
if (Test-Path -LiteralPath $assets) {
    Remove-Item -LiteralPath $assets -Recurse -Force
    Write-Host "Removed $assets"
}
Write-Host 'Real Miami Radio uninstalled cleanly.' -ForegroundColor Green
