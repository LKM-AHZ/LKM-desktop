# Build LKM-desktop on Windows. Flutter's CMake toolchain can fail to read its
# generated app.dill when the project path contains non-ASCII characters (for
# example a Chinese desktop folder). Stage a clean copy under an ASCII path and
# build there without modifying the source tree.
param(
    [string]$BuildRoot = 'C:\lkm-windows-build'
)

$ErrorActionPreference = 'Stop'
$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$asciiPath = ($projectRoot -notmatch '[^\x00-\x7F]')

if ($asciiPath) {
    $workDir = $projectRoot
} else {
    $workDir = Join-Path $BuildRoot 'source'
    New-Item -ItemType Directory -Force -Path $BuildRoot | Out-Null
    if (Test-Path -LiteralPath $workDir) {
        Remove-Item -LiteralPath $workDir -Recurse -Force
    }
    # robocopy exit codes 0-7 are non-error (files copied / already present).
    robocopy $projectRoot $workDir /E /XD build .dart_tool .idea ephemeral .git ohos /NFL /NDL /NJH /NJS /NP | Out-Null
    if ($LASTEXITCODE -gt 7) { throw "Could not stage the project (robocopy exit $LASTEXITCODE)." }
    Write-Output "Project path contains non-ASCII characters. Building staged copy at $workDir"
}

Push-Location $workDir
try {
    if (-not (Test-Path -LiteralPath (Join-Path $workDir 'assets\webf\manifest.json'))) {
        & pnpm --dir webf install --frozen-lockfile --ignore-scripts
        if ($LASTEXITCODE -ne 0) { throw 'pnpm install (webf) failed.' }
        & pnpm --dir webf build
        if ($LASTEXITCODE -ne 0) { throw 'pnpm build (webf) failed.' }
    }
    & flutter pub get
    if ($LASTEXITCODE -ne 0) { throw 'flutter pub get failed.' }
    & flutter build windows --release
    if ($LASTEXITCODE -ne 0) { throw 'flutter build windows failed.' }
    Write-Output ''
    Write-Output "Executable: $workDir\build\windows\x64\runner\Release\Phientist.exe"
} finally {
    Pop-Location
}
