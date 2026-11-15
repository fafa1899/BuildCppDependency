# VCGlib 头文件库：补充上游缺少的安装规则，使用公共 Eigen
param(
    [string]$Name = 'vcglib-2025.07',
    [string]$SourceDir = '../Source',
    [string]$Generator,
    [string]$InstallDir,
    [string]$SymbolDir,
    [bool]$Force = $false,
    [bool]$Cleanup = $true
)
$Marker = Join-Path $InstallDir "installed/$Name.installed"
if ($Force -or -not (Test-Path -LiteralPath $Marker -PathType Leaf)) {
    $SourcePath = Join-Path $SourceDir $Name
    if (-not (Test-Path -LiteralPath $SourcePath -PathType Container)) {
        Expand-Archive -LiteralPath (Join-Path $SourceDir "$Name.zip") -DestinationPath $SourceDir -Force -ErrorAction Stop
    }
    $AdapterDir = Join-Path $SourcePath 'windows-cmake'
    New-Item -ItemType Directory -Path $AdapterDir -Force -ErrorAction Stop | Out-Null
    Copy-Item -Path "$PSScriptRoot/cmake/VCGlib/*" -Destination $AdapterDir -Force -ErrorAction Stop
}
$Librarys = @('eigen')
$CMakeCacheVariables = @{
    CMAKE_POLICY_VERSION_MINIMUM = '3.5'
    CMAKE_FIND_USE_PACKAGE_REGISTRY = 'OFF'
    CMAKE_FIND_USE_SYSTEM_PACKAGE_REGISTRY = 'OFF'
}
& "$PSScriptRoot/build-common-ex.ps1" -Name $Name `
    -SourceDir $SourceDir -SourceSubDir 'windows-cmake' `
    -InstallDir $InstallDir -SymbolDir $SymbolDir -Generator $Generator `
    -CMakeCacheVariables $CMakeCacheVariables -MultiConfig $true `
    -PdbFiles @() -Librarys $Librarys -Force $Force -Cleanup $Cleanup
