# Post-build (testing): copies all mod files into the game folder, the same files the release zip holds.
#   <GameDir>\RDR_bhaptics.red
#   <GameDir>\RDR_bhaptics\bhaptics_library.dll
#   <GameDir>\RDR_bhaptics\RDR_bhaptics.ini         the project's config\RDR_bhaptics.ini; the one it replaces is kept
#                                                   as RDR_bhaptics.ini.bak (local test settings such as DebugLog=1)
# All are replaced on each build. A copy that fails (the game still running and holding the files) is a warning, not
# a failed build.
param(
    [Parameter(Mandatory)] [string]$Red,
    [Parameter(Mandatory)] [string]$ProjectDir,
    [Parameter(Mandatory)] [string]$LibDir,
    [Parameter(Mandatory)] [string]$GameDir
)
$ErrorActionPreference = "Stop"

if (-not (Test-Path (Join-Path $GameDir "RDR.exe"))) {
    Write-Host "deploy_game: no RDR.exe in $GameDir, skipped"
    exit 0
}

$sub = Join-Path $GameDir "RDR_bhaptics"
New-Item -ItemType Directory -Path $sub -Force | Out-Null

$ini = Join-Path $sub "RDR_bhaptics.ini"
try {
    Copy-Item $Red $GameDir -Force
    Copy-Item (Join-Path $LibDir "bhaptics_library.dll") $sub -Force
    if (Test-Path $ini) { Copy-Item $ini "$ini.bak" -Force }
    Copy-Item (Join-Path $ProjectDir "config\RDR_bhaptics.ini") $ini -Force
} catch {
    Write-Host "deploy_game: warning: copy failed (is the game running?): $($_.Exception.Message)"
    exit 0
}
Write-Host "deploy_game: copied to $GameDir"
exit 0
