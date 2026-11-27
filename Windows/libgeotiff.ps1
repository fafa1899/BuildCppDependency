# libgeotiff：递归安装一级依赖，复用通用 CMake 构建、符号归档和安装标记。
param(
    [string]$Name = "libgeotiff-1.7.4",
    [string]$SourceDir = "../Source",
    [string]$Generator,
    [string]$InstallDir,
    [string]$SymbolDir,
    [bool]$Force = $false,
    [bool]$Cleanup = $true
)
$ErrorActionPreference = 'Stop'
$Librarys = @("proj", "libtiff")
$PdbFiles = @("bin/RelWithDebInfo/geotiff.pdb", "bin/RelWithDebInfo/listgeo.pdb", "bin/RelWithDebInfo/geotifcp.pdb", "bin/RelWithDebInfo/makegeo.pdb", "bin/RelWithDebInfo/applygeo.pdb")
$CMakeCacheVariables = @{
    CMAKE_POLICY_VERSION_MINIMUM = "3.5"
    CMAKE_MSVC_RUNTIME_LIBRARY = "MultiThreadedDLL"
    CMAKE_C_FLAGS = "/utf-8"
    CMAKE_CXX_FLAGS = "/EHsc /utf-8 /Zc:__cplusplus /Zc:preprocessor /bigobj"
    BUILD_SHARED_LIBS = "ON"
    CMAKE_BUILD_TYPE = "RelWithDebInfo"
    WITH_TIFF = "ON"
    WITH_UTILITIES = "ON"
    WITH_ZLIB = "OFF"
    WITH_JPEG = "OFF"
    BUILD_DOC = "OFF"
    BUILD_MAN = "OFF"
}

& "$PSScriptRoot/build-common-ex.ps1" -Name $Name `
    -SourceSubDir "libgeotiff" `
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
