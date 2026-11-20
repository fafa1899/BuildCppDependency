# jsoncpp: 使用统一构建流程和安装标记，依赖仅列举下一级。
param(
    [string]$Name = "jsoncpp-1.9.8",
    [string]$SourceDir = "../Source",
    [string]$Generator,
    [string]$InstallDir,
    [string]$SymbolDir,
    [bool]$Force = $false,        # 是否强制重新构建
    [bool]$Cleanup = $true        # 成功后清理源码和构建目录
)
$ErrorActionPreference = 'Stop'
$Librarys = @()
$PdbFiles = @("bin/RelWithDebInfo/jsoncpp.pdb")

# 共享库、动态 MSVC 运行库；RelWithDebInfo 由通用子脚本统一指定。
$CMakeCacheVariables = @{
    CMAKE_POLICY_VERSION_MINIMUM = "3.5"
    CMAKE_CXX_STANDARD = "17"
    CMAKE_MSVC_RUNTIME_LIBRARY = "MultiThreadedDLL"
    BUILD_SHARED_LIBS = "ON"
    BUILD_STATIC_LIBS = "OFF"
    BUILD_OBJECT_LIBS = "OFF"
    JSONCPP_WITH_TESTS = "OFF"
    JSONCPP_WITH_POST_BUILD_UNITTEST = "OFF"
    JSONCPP_WITH_EXAMPLE = "OFF"
    JSONCPP_STATIC_WINDOWS_RUNTIME = "OFF"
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
