# COLMAP 云端建模组件：CUDA、无 GUI，复用已安装依赖和统一安装流程
param(
    [string]$Name = 'colmap-4.2.1',
    [string]$SourceDir = '../Source',
    [string]$Generator,
    [string]$InstallDir,
    [string]$SymbolDir,
    [bool]$Force = $false,
    [bool]$Cleanup = $true,
    [string]$CudaArchitectures = '89',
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
    Copy-Item -LiteralPath "$PSScriptRoot/cmake/COLMAP/CMakeLists.txt" -Destination $AdapterDir -Force -ErrorAction Stop
}
if (-not $CudaToolkitRoot) { throw 'CUDA_PATH is empty; specify -CudaToolkitRoot.' }
$CudaToolkitRoot = (Resolve-Path -LiteralPath $CudaToolkitRoot -ErrorAction Stop).Path.Replace('\','/')
$Cache = @{
    CMAKE_POLICY_VERSION_MINIMUM = '3.5'
    CMAKE_TRY_COMPILE_CONFIGURATION = 'RelWithDebInfo'
    CMAKE_MAP_IMPORTED_CONFIG_DEBUG = 'RelWithDebInfo'
    CMAKE_MAP_IMPORTED_CONFIG_RELEASE = 'RelWithDebInfo'
    CMAKE_MAP_IMPORTED_CONFIG_MINSIZEREL = 'RelWithDebInfo'
    CMAKE_BUILD_TYPE = 'RelWithDebInfo'
    CMAKE_MSVC_RUNTIME_LIBRARY = 'MultiThreadedDLL'
    CMAKE_CXX_FLAGS = '/DWIN32 /D_WINDOWS /W3 /GR /EHsc /utf-8 /Zc:preprocessor'
    CMAKE_CUDA_FLAGS = '-Xcompiler=/Zc:preprocessor,/utf-8'
    CMAKE_CUDA_COMPILER = "$CudaToolkitRoot/bin/nvcc.exe"
    CUDAToolkit_ROOT = $CudaToolkitRoot
    CMAKE_CUDA_ARCHITECTURES = $CudaArchitectures
    CUDA_ENABLED = 'ON'
    GUI_ENABLED = 'OFF'
    OPENGL_ENABLED = 'OFF'
    MVS_ENABLED = 'ON'
    ONNX_ENABLED = 'ON'
    FETCH_ONNX = 'OFF'
    FETCH_POSELIB = 'OFF'
    FETCH_FAISS = 'OFF'
    TESTS_ENABLED = 'OFF'
    BUILD_SHARED_LIBS = 'OFF'
    Boost_USE_STATIC_LIBS = 'OFF'
    CGAL_Boost_USE_STATIC_LIBS = 'OFF'
    GFLAGS_USE_TARGET_NAMESPACE = 'OFF'
    CMAKE_DISABLE_FIND_PACKAGE_TBB = 'ON'
    CMAKE_FIND_USE_PACKAGE_REGISTRY = 'OFF'
    CMAKE_FIND_USE_SYSTEM_PACKAGE_REGISTRY = 'OFF'
    BLA_VENDOR = 'OpenBLAS'
    BLA_SIZEOF_INTEGER = '4'
}
# 仅列出当前功能配置的直接依赖，下级依赖由对应脚本递归安装
$Librarys = @(
    'boost',
    'eigen',
    'OpenImageIO',
    'METIS',
    'sqlite',
    'glew',
    'SuiteSparse',
    'gflags',
    'ceres-solver',
    'glog',
    'cgal',
    'curl',
    'openssl',
    'PoseLib',
    'faiss',
    'onnxruntime'
)
& "$PSScriptRoot/build-common-ex.ps1" -Name $Name -SourceDir $SourceDir `
    -SourceSubDir 'windows-cmake' -Generator $Generator `
    -InstallDir $InstallDir -SymbolDir $SymbolDir `
    -CMakeCacheVariables $Cache -MultiConfig $true `
    -PdbFiles @('symbols/RelWithDebInfo/colmap.pdb') `
    -Force $Force -Cleanup $Cleanup -Librarys $Librarys
