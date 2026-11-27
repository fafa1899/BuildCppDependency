# pdal：递归安装一级依赖，复用通用 CMake 构建、符号归档和安装标记。
param(
    [string]$Name = "PDAL-2.9.3",
    [string]$SourceDir = "../Source",
    [string]$Generator,
    [string]$InstallDir,
    [string]$SymbolDir,
    [bool]$Force = $false,
    [bool]$Cleanup = $true
)
$ErrorActionPreference = 'Stop'
$Librarys = @("libgeotiff", "gdal", "proj", "curl", "zlib", "zstd", "libxml2")
$PdbFiles = @("bin/RelWithDebInfo/*.pdb")
$CMakeCacheVariables = @{
    CMAKE_PROJECT_PDAL_INCLUDE = "`"$($PSScriptRoot.Replace('\', '/'))/cmake/PDAL/dependencies.cmake`""
    CMAKE_POLICY_VERSION_MINIMUM = "3.5"
    CMAKE_MSVC_RUNTIME_LIBRARY = "MultiThreadedDLL"
    CMAKE_C_FLAGS = "/utf-8"
    CMAKE_CXX_FLAGS = "/EHsc /utf-8 /Zc:__cplusplus /Zc:preprocessor /bigobj"
    BUILD_SHARED_LIBS = "ON"
    WITH_TESTS = "OFF"
    BUILD_DOCS = "OFF"
    WITH_GCS = "OFF"
    WITH_BACKTRACE = "OFF"
    WITH_LZMA = "OFF"
    WITH_ZLIB = "ON"
    WITH_ZSTD = "ON"
    BUILD_PLUGIN_PGPOINTCLOUD = "OFF"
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
