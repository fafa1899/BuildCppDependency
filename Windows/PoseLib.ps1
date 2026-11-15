# 构建 COLMAP 指定快照的 PoseLib，保留通用参数和安装标记机制
param(
    [string]$Name = "PoseLib-fa7280fee27f97aff31ae7f98bab7f583fac7d08",
    [string]$SourceDir = "../Source",
    [string]$Generator,
    [string]$InstallDir,
    [string]$SymbolDir,
    [bool]$Force = $false,
    [bool]$Cleanup = $true
)

$Marker = Join-Path $InstallDir "installed/$Name.installed"
if ($Force -or -not (Test-Path -LiteralPath $Marker -PathType Leaf)) {
    $SourcePath = Join-Path $SourceDir $Name
    # 每次实际构建前从原包恢复源码，避免复用此前打过补丁的解压目录
    Expand-Archive -LiteralPath (Join-Path $SourceDir "$Name.zip") -DestinationPath $SourceDir -Force -ErrorAction Stop
    # 适配入口统一 PDB 名称和目录
    $AdapterDir = Join-Path $SourcePath 'windows-cmake'
    New-Item -ItemType Directory -Path $AdapterDir -Force -ErrorAction Stop | Out-Null
    Copy-Item -LiteralPath "$PSScriptRoot/cmake/PoseLib/CMakeLists.txt" -Destination $AdapterDir -Force -ErrorAction Stop
}

$CMakeCacheVariables = @{
    BUILD_SHARED_LIBS = "OFF"
    WITH_BENCHMARK = "OFF"
    BUILD_TESTS = "OFF"
    PYTHON_PACKAGE = "OFF"
    ENABLE_ASAN = "OFF"
    MARCH_NATIVE = "OFF"
    CMAKE_REGISTRY_FOLDER = "OFF"
    CMAKE_MSVC_RUNTIME_LIBRARY = "MultiThreadedDLL"
    CMAKE_CXX_FLAGS = "/DWIN32 /D_WINDOWS /W3 /GR /EHsc /utf-8"
}

& "$PSScriptRoot/build-common-ex.ps1" -Name $Name `
    -SourceDir $SourceDir `
    -SourceSubDir 'windows-cmake' `
    -InstallDir $InstallDir `
    -SymbolDir $SymbolDir `
    -Generator $Generator `
    -PdbFiles @('symbols/RelWithDebInfo/PoseLib.pdb') `
    -CMakeCacheVariables $CMakeCacheVariables `
    -MultiConfig $true `
    -Force $Force `
    -Cleanup $Cleanup `
    -Librarys @('eigen')
