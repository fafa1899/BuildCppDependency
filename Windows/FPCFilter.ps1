# FPCFilter 点云过滤工具：依赖头文件由源码内置，OpenMP 使用编译器提供的实现。
param(
    [string]$Name = "FPCFilter-331",
    [string]$SourceDir = "../Source",
    [string]$Generator,
    [string]$InstallDir,
    [string]$SymbolDir,
    [bool]$Force = $false,        # 是否强制重新构建
    [bool]$Cleanup = $true        # 成功后清理源码和构建目录
)
$ErrorActionPreference = 'Stop'
$Librarys = @()
$PdbFiles = @("RelWithDebInfo/FPCFilter.pdb")

$CMakeCacheVariables = @{
    CMAKE_POLICY_VERSION_MINIMUM = "3.5"
    CMAKE_CXX_STANDARD = "17"
    CMAKE_MSVC_RUNTIME_LIBRARY = "MultiThreadedDLL"
    CMAKE_CXX_FLAGS = "/EHsc /utf-8 /Zc:__cplusplus /Zc:preprocessor /bigobj"
    # 上游测试会在线下载 GoogleTest；安装工具时关闭。
    BUILD_TESTING = "OFF"
}

& "$PSScriptRoot/build-common-ex.ps1" -Name $Name `
    -SourceDir $SourceDir `
    -InstallDir $InstallDir `
    -SymbolDir $SymbolDir `
    -Generator $Generator `
    -PdbFiles $PdbFiles `
    -CMakeCacheVariables $CMakeCacheVariables `
    -MultiConfig $true `
    -Force $Force `
    -Cleanup $Cleanup `
    -Librarys $Librarys
