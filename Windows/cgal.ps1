# CGAL 6：从完整 ZIP 或字节分卷还原临时 ZIP，复用统一构建安装流程
param(
    [ValidatePattern('^[A-Za-z0-9][A-Za-z0-9._-]*$')]
    [string]$Name = 'cgal-6.2.1',
    [string]$SourceDir = '../Source',
    [string]$Generator,
    [string]$InstallDir,
    [string]$SymbolDir,
    [bool]$Force = $false,
    [bool]$Cleanup = $true
)
$Librarys = @('boost', 'gmp', 'mpfr')
$CMakeCacheVariables = @{
    CMAKE_POLICY_VERSION_MINIMUM = '3.5'
    WITH_CGAL_Qt6 = 'OFF'
    WITH_examples = 'OFF'
    WITH_demos = 'OFF'
    BUILD_TESTING = 'OFF'
    CGAL_ENABLE_TESTING = 'OFF'
    CMAKE_FIND_USE_PACKAGE_REGISTRY = 'OFF'
    CMAKE_FIND_USE_SYSTEM_PACKAGE_REGISTRY = 'OFF'
}
$Marker = Join-Path $InstallDir "installed/$Name.installed"
$StageDir = Join-Path $PSScriptRoot "$Name-package"
$CacheDir = Join-Path $StageDir 'cache'
if ($Force -or -not (Test-Path -LiteralPath $Marker -PathType Leaf)) {
    New-Item -ItemType Directory -Path $CacheDir -Force -ErrorAction Stop | Out-Null
    $Manifest = Join-Path $SourceDir "$Name.zip.parts.json"
    if (Test-Path -LiteralPath $Manifest -PathType Leaf) {
        & "$PSScriptRoot/file-volumes.ps1" -Mode Join -InputPath $Manifest -OutputDir $CacheDir -Force $true
    }
    else {
        $Archive = Join-Path $SourceDir "$Name.zip"
        if (-not (Test-Path -LiteralPath $Archive -PathType Leaf)) { throw "Archive or volume manifest not found: $Archive" }
        Copy-Item -LiteralPath $Archive -Destination $CacheDir -Force -ErrorAction Stop
    }
}
& "$PSScriptRoot/build-common-ex.ps1" -Name $Name `
    -SourceDir $CacheDir -InstallDir $InstallDir -SymbolDir $SymbolDir `
    -Generator $Generator -PdbFiles @() -CMakeCacheVariables $CMakeCacheVariables `
    -MultiConfig $true -Force $Force -Cleanup $Cleanup -Librarys $Librarys
if ($Cleanup -and (Test-Path -LiteralPath $StageDir)) {
    Remove-Item -LiteralPath $StageDir -Recurse -Force -ErrorAction Stop
}
