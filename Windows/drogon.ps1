# drogon: 使用统一构建流程和安装标记，依赖仅列举下一级。
param(
    [string]$Name = "drogon-1.9.14",
    [string]$SourceDir = "../Source",
    [string]$Generator,
    [string]$InstallDir,
    [string]$SymbolDir,
    [bool]$Force = $false,        # 是否强制重新构建
    [bool]$Cleanup = $true        # 成功后清理源码和构建目录
)
$ErrorActionPreference = 'Stop'
$Librarys = @("trantor", "jsoncpp", "zlib", "brotli", "yaml-cpp", "sqlite")
$PdbFiles = @("RelWithDebInfo/drogon.pdb", "drogon_ctl/RelWithDebInfo/drogon_ctl.pdb")

# 共享库、动态 MSVC 运行库；RelWithDebInfo 由通用子脚本统一指定。
$CMakeCacheVariables = @{
    CMAKE_PROJECT_drogon_INCLUDE = "`"$($PSScriptRoot.Replace('\', '/'))/cmake/Drogon/dependencies.cmake`""
    CMAKE_POLICY_VERSION_MINIMUM = "3.5"
    CMAKE_CXX_STANDARD = "17"
    CMAKE_MSVC_RUNTIME_LIBRARY = "MultiThreadedDLL"
    BUILD_SHARED_LIBS = "ON"
    BUILD_TESTING = "OFF"
    BUILD_DOC = "OFF"
    USE_SUBMODULE = "OFF"
    BUILD_CTL = "ON"
    BUILD_EXAMPLES = "OFF"
    BUILD_ORM = "ON"
    BUILD_POSTGRESQL = "OFF"
    BUILD_MYSQL = "OFF"
    BUILD_SQLITE = "ON"
    BUILD_REDIS = "OFF"
    BUILD_BROTLI = "ON"
    BUILD_YAML_CONFIG = "ON"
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
