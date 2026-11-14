# SuiteSparse.ps1
param(
    [string]$Name = "SuiteSparse-7.11.0",
    [string]$SourceDir = "../Source",
    [string]$Generator,
    [string]$InstallDir,
    [string]$SymbolDir,
    [bool]$Force = $false,        # 是否强制重新构建
    [bool]$Cleanup = $true,       # 是否在构建完成后删除源码和构建目录
    [string]$CudaArchitectures = "89", # 当前 RTX 4060；部署到其他 GPU 时显式指定
    [string]$CudaToolkitRoot = $env:CUDA_PATH
)

# CUDA 13 不再支持默认架构列表中的 sm_52，两个架构变量必须同时设置
if (-not $CudaToolkitRoot) { throw "CUDA_PATH is empty; specify -CudaToolkitRoot." }
$CudaToolkitRoot = (Resolve-Path -LiteralPath $CudaToolkitRoot -ErrorAction Stop).Path.Replace("\", "/")

# 依赖库数组
$Librarys = @("OpenBLAS", "gmp", "mpfr")

# 符号库文件
$PdbFiles = @(
    "SuiteSparse_config/RelWithDebInfo/suitesparseconfig.pdb"
    "Mongoose/RelWithDebInfo/suitesparse_mongoose.pdb"
    "AMD/RelWithDebInfo/amd.pdb"
    "BTF/RelWithDebInfo/btf.pdb"
    "CAMD/RelWithDebInfo/camd.pdb"
    "CCOLAMD/RelWithDebInfo/ccolamd.pdb"
    "CHOLMOD/RelWithDebInfo/cholmod.pdb"
    "COLAMD/RelWithDebInfo/colamd.pdb"
    "CXSparse/RelWithDebInfo/cxsparse.pdb"
    "GraphBLAS/RelWithDebInfo/graphblas.pdb"
    "KLU/RelWithDebInfo/klu.pdb"
    "LAGraph/dlls/RelWithDebInfo/lagraph.pdb"
    "LAGraph/dlls/RelWithDebInfo/lagraphx.pdb"
    "LDL/RelWithDebInfo/ldl.pdb"
    "ParU/RelWithDebInfo/paru.pdb"
    "RBio/RelWithDebInfo/rbio.pdb"
    "SPEX/RelWithDebInfo/spex.pdb"
    "SPEX/RelWithDebInfo/spexpython.pdb"
    "SPQR/RelWithDebInfo/spqr.pdb"
    "SPQR/GPUQREngine/RelWithDebInfo/gpuqrengine.pdb"
    "SPQR/GPURuntime/RelWithDebInfo/suitesparse_gpuruntime.pdb"
    "UMFPACK/RelWithDebInfo/umfpack.pdb"
)

# 额外构建参数
$CMakeCacheVariables = @{
    CMAKE_POLICY_VERSION_MINIMUM = "3.5"
    SUITESPARSE_USE_CUDA = "ON"
    CHOLMOD_USE_CUDA = "ON"
    SPQR_USE_CUDA = "ON"
    CUDAToolkit_ROOT = $CudaToolkitRoot
    CMAKE_CUDA_COMPILER = "$CudaToolkitRoot/bin/nvcc.exe"
    SUITESPARSE_CUDA_ARCHITECTURES = $CudaArchitectures
    CMAKE_CUDA_ARCHITECTURES = $CudaArchitectures
    BLA_VENDOR = "OpenBLAS"
    SUITESPARSE_DEMOS = "OFF"
    SUITESPARSE_REQUIRE_BLAS = "ON"
    SUITESPARSE_USE_64BIT_BLAS = "OFF"
    BUILD_TESTING = "OFF"
    BUILD_STATIC_LIBS = "OFF"
    BUILD_SHARED_LIBS = "ON"
    SUITESPARSE_USE_FORTRAN = "OFF"
    SUITESPARSE_C_TO_FORTRAN = "(name,NAME) name##_"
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
