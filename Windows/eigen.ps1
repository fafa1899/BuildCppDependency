# Eigen 头文件库，使用增强构建脚本和安装标记
param(
    [string]$Name = "eigen-3.4.0",
    [string]$SourceDir = "../Source",
    [string]$Generator,
    [string]$InstallDir,
    [string]$SymbolDir,
    [bool]$Force = $false,
    [bool]$Cleanup = $true
)

$CMakeCacheVariables = @{
    BUILD_TESTING = "OFF"
    EIGEN_BUILD_DOC = "OFF"
    EIGEN_BUILD_BTL = "OFF"
}

& "$PSScriptRoot/build-common-ex.ps1" -Name $Name `
    -SourceDir $SourceDir `
    -InstallDir $InstallDir `
    -SymbolDir $SymbolDir `
    -Generator $Generator `
    -PdbFiles @() `
    -CMakeCacheVariables $CMakeCacheVariables `
    -MultiConfig $true `
    -Force $Force `
    -Cleanup $Cleanup `
    -Librarys @()
