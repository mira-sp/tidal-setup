# Wires this repo into SuperCollider on this machine. Safe to re-run.
# - Writes a 1-line loader to %LOCALAPPDATA%\SuperCollider\startup.scd that loads
#   supercollider/startup.scd from this repo (existing file is backed up once).
# - Checks that SuperDirt and sc3-plugins are installed.

$ErrorActionPreference = 'Stop'
$repo    = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$scDir   = Join-Path $env:LOCALAPPDATA 'SuperCollider'
$target  = Join-Path $scDir 'startup.scd'
$repoScd = (Join-Path $repo 'supercollider\startup.scd') -replace '\\', '/'
$marker  = '// music-setup loader'
$loader  = "$marker (written by scripts/install.ps1, edit the repo file instead)`r`n`"$repoScd`".load;`r`n"

New-Item -ItemType Directory -Force $scDir | Out-Null
if ((Test-Path $target) -and -not ((Get-Content $target -Raw) -like "$marker*")) {
    $backup = "$target.bak-$(Get-Date -Format yyyyMMdd-HHmmss)"
    Copy-Item $target $backup
    Write-Host "Backed up existing startup.scd -> $backup"
}
[IO.File]::WriteAllText($target, $loader, (New-Object Text.UTF8Encoding($false)))   # UTF-8 without BOM
Write-Host "Loader written: $target -> $repoScd"

$checks = @{
    'SuperDirt quark' = Join-Path $scDir 'downloaded-quarks\SuperDirt'
    'sc3-plugins'     = Join-Path $scDir 'Extensions\SC3plugins'
}
foreach ($k in $checks.Keys) {
    if (Test-Path $checks[$k]) { Write-Host "[ok]      $k" } else { Write-Host "[missing] $k  (see README: Fresh machine)" }
}
