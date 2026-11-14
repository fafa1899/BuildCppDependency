# gflags 动态库，使用增强构建流程并兼容 CMake 4.x
param(
    [string]$Name = "gflags-2.2.2",
    [string]$SourceDir = "../Source",
    [string]$Generator,
    [string]$InstallDir,
    [string]$SymbolDir,
    [bool]$Force = $false,
    [bool]$Cleanup = $true
)

$CMakeCacheVariables = @{
    CMAKE_POLICY_VERSION_MINIMUM = "3.5"
    BUILD_SHARED_LIBS = "ON"
    BUILD_STATIC_LIBS = "OFF"
    BUILD_TESTING = "OFF"
    REGISTER_BUILD_DIR = "OFF"
    REGISTER_INSTALL_PREFIX = "OFF"
    CMAKE_CXX_FLAGS = "/DWIN32 /D_WINDOWS /W3 /GR /EHsc /utf-8"
}

& "$PSScriptRoot/build-common-ex.ps1" -Name $Name `
    -SourceDir $SourceDir `
    -InstallDir $InstallDir `
    -SymbolDir $SymbolDir `
    -Generator $Generator `
    -PdbFiles @('bin/RelWithDebInfo/gflags.pdb', 'bin/RelWithDebInfo/gflags_nothreads.pdb') `
    -CMakeCacheVariables $CMakeCacheVariables `
    -MultiConfig $true `
    -Force $Force `
    -Cleanup $Cleanup `
    -Librarys @()
