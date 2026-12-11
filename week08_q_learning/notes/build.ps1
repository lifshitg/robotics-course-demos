param([string]$Compiler = 'tectonic')
$ErrorActionPreference = 'Stop'
$source = Join-Path $PSScriptRoot 'model_free_notes.tex'
$buildDir = Join-Path $PSScriptRoot 'build'
$destination = Join-Path (Split-Path $PSScriptRoot -Parent) 'MODEL_FREE_PREDICTION_AND_CONTROL_NOTES.pdf'
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not $env:TECTONIC_CACHE_DIR) {
    $env:TECTONIC_CACHE_DIR = Join-Path $repoRoot '.cache\week06-tex\bundle'
}
if ($Compiler -eq 'tectonic' -and -not (Get-Command tectonic -ErrorAction SilentlyContinue)) {
    $cachedCompiler = Join-Path $repoRoot '.cache\week06-tex\tectonic.exe'
    if (Test-Path -LiteralPath $cachedCompiler) { $Compiler = $cachedCompiler }
    else { throw 'Install Tectonic or pass -Compiler with its executable path. See README.md.' }
}
New-Item -ItemType Directory -Force -Path $buildDir | Out-Null
Push-Location $PSScriptRoot
try {
    & $Compiler --keep-logs --outdir $buildDir $source
    if ($LASTEXITCODE -ne 0) { throw "Tectonic failed with exit code $LASTEXITCODE." }
} finally { Pop-Location }
$logText = Get-Content -LiteralPath (Join-Path $buildDir 'model_free_notes.log') -Raw
if ($logText -match 'Overfull \\[hv]box|Missing character:') {
    throw 'LaTeX reports an overfull box or missing character; inspect the build log.'
}
if ($logText -notmatch 'Output written on .*\(12 pages,') {
    throw 'Expected exactly 12 pages; inspect the build log before publishing the PDF.'
}
Copy-Item -LiteralPath (Join-Path $buildDir 'model_free_notes.pdf') -Destination $destination -Force
Write-Output "Built $destination (12 pages, including two comparison pages)."
