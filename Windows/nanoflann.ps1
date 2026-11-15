# nanoflann 头文件库：安装头文件及 CMake 配置，不生成 DLL 或 PDB
param(
    [string]$Name = 'nanoflann-2.0.2',
    [string]$SourceDir = '../Source',
    [string]$Generator,
    [string]$InstallDir,
    [string]$SymbolDir,
    [bool]$Force = $false,
    [bool]$Cleanup = $true
)
$Librarys = @()
$CMakeCacheVariables = @{
    CMAKE_POLICY_VERSION_MINIMUM = '3.5'
    BUILD_TESTING = 'OFF'
    NANOFLANN_BUILD_TESTS = 'OFF'
    NANOFLANN_BUILD_EXAMPLES = 'OFF'
    CMAKE_EXPORT_NO_PACKAGE_REGISTRY = 'ON'
}
& "$PSScriptRoot/build-common-ex.ps1" -Name $Name `
    -SourceDir $SourceDir -InstallDir $InstallDir -SymbolDir $SymbolDir `
    -Generator $Generator -CMakeCacheVariables $CMakeCacheVariables `
    -MultiConfig $true -PdbFiles @() -Librarys $Librarys `
    -Force $Force -Cleanup $Cleanup
