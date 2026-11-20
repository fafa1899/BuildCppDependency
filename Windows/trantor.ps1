# trantor: 使用统一构建流程和安装标记，依赖仅列举下一级。
param(
    [string]$Name = "trantor-1.5.29",
    [string]$SourceDir = "../Source",
    [string]$Generator,
    [string]$InstallDir,
    [string]$SymbolDir,
    [bool]$Force = $false,        # 是否强制重新构建
    [bool]$Cleanup = $true        # 成功后清理源码和构建目录
)
$ErrorActionPreference = 'Stop'
$Librarys = @("openssl", "c-ares")
$PdbFiles = @("RelWithDebInfo/trantor.pdb")

# 共享库、动态 MSVC 运行库；RelWithDebInfo 由通用子脚本统一指定。
$CMakeCacheVariables = @{
    CMAKE_POLICY_VERSION_MINIMUM = "3.5"
    CMAKE_CXX_STANDARD = "17"
    CMAKE_MSVC_RUNTIME_LIBRARY = "MultiThreadedDLL"
    BUILD_SHARED_LIBS = "ON"
    BUILD_TESTING = "OFF"
    BUILD_DOC = "OFF"
    "BUILD_C-ARES" = "ON"
    TRANTOR_USE_TLS = "openssl"
    USE_SPDLOG = "OFF"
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
