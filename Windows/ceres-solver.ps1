# Ceres CUDA 静态库：统一标记、符号和失败处理，使用指定 CUDA Toolkit
param(
    [string]$Name = "ceres-solver-2.2.0",
    [string]$SourceDir = "../Source",
    [string]$Generator,
    [string]$InstallDir,
    [string]$SymbolDir,
    [bool]$Force = $false,
    [bool]$Cleanup = $true,
    [string]$CudaArchitectures = "89",
    [string]$CudaToolkitRoot = $env:CUDA_PATH
)

$Marker = Join-Path $InstallDir "installed/$Name.installed"
if ($Force -or -not (Test-Path -LiteralPath $Marker -PathType Leaf)) {
    $SourcePath = Join-Path $SourceDir $Name
    if (-not (Test-Path -LiteralPath $SourcePath -PathType Container)) {
        Expand-Archive -LiteralPath (Join-Path $SourceDir "$Name.zip") -DestinationPath $SourceDir -Force -ErrorAction Stop
    }
    $AdapterDir = Join-Path $SourcePath 'windows-cmake'
    New-Item -ItemType Directory -Path $AdapterDir -Force -ErrorAction Stop | Out-Null
    Copy-Item -LiteralPath "$PSScriptRoot/cmake/Ceres/CMakeLists.txt" -Destination $AdapterDir -Force -ErrorAction Stop
    Copy-Item -LiteralPath "$PSScriptRoot/cmake/Ceres/FindMETIS.cmake" -Destination $AdapterDir -Force -ErrorAction Stop
}
if (-not $CudaToolkitRoot) { throw 'CUDA_PATH is empty; specify -CudaToolkitRoot.' }
$CudaToolkitRoot = (Resolve-Path -LiteralPath $CudaToolkitRoot -ErrorAction Stop).Path.Replace('\','/')
$CMakeCacheVariables = @{
    CMAKE_POLICY_VERSION_MINIMUM = "3.5"
    BUILD_TESTING = "OFF"
    BUILD_EXAMPLES = "OFF"
    BUILD_BENCHMARKS = "OFF"
    BUILD_DOCUMENTATION = "OFF"
    BUILD_SHARED_LIBS = "OFF"
    USE_CUDA = "ON"
    SUITESPARSE = "ON"
    LAPACK = "ON"
    GFLAGS_USE_TARGET_NAMESPACE = "OFF"
    CMAKE_DISABLE_FIND_PACKAGE_TBB = "ON"
    CUDAToolkit_ROOT = $CudaToolkitRoot
    CMAKE_CUDA_COMPILER = "$CudaToolkitRoot/bin/nvcc.exe"
    CMAKE_CUDA_ARCHITECTURES = $CudaArchitectures
    CERES_CUDA_ARCHITECTURES = $CudaArchitectures
    BLA_VENDOR = "OpenBLAS"
    BLA_SIZEOF_INTEGER = "4"
    CMAKE_MSVC_RUNTIME_LIBRARY = "MultiThreadedDLL"
    CMAKE_CXX_FLAGS = "/DWIN32 /D_WINDOWS /W3 /GR /EHsc /utf-8"
}

& "$PSScriptRoot/build-common-ex.ps1" -Name $Name `
    -SourceDir $SourceDir `
    -SourceSubDir 'windows-cmake' `
    -InstallDir $InstallDir `
    -SymbolDir $SymbolDir `
    -Generator $Generator `
    -PdbFiles @('symbols/RelWithDebInfo/ceres.pdb', 'symbols/RelWithDebInfo/ceres_internal.pdb', 'symbols/RelWithDebInfo/ceres_cuda_kernels.pdb') `
    -CMakeCacheVariables $CMakeCacheVariables `
    -MultiConfig $true `
    -Force $Force `
    -Cleanup $Cleanup `
    -Librarys @('eigen', 'gflags', 'glog', 'OpenBLAS', 'SuiteSparse')
