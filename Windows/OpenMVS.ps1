# OpenMVS CUDA 命令行组件：递归安装一级依赖，复用统一构建安装流程
param(
    [string]$Name = 'openMVS-2.4.0',
    [string]$SourceDir = '../Source',
    [string]$Generator,
    [string]$InstallDir,
    [string]$SymbolDir,
    [bool]$Force = $false,
    [bool]$Cleanup = $true,
    [string]$CudaArchitectures = '89',
    [string]$CudaToolkitRoot = $env:CUDA_PATH,
    [string]$PkgConfigExecutable = ''
)
$Marker = Join-Path $InstallDir "installed/$Name.installed"
if ($Force -or -not (Test-Path -LiteralPath $Marker -PathType Leaf)) {
    $SourcePath = Join-Path $SourceDir $Name
    if (-not (Test-Path -LiteralPath $SourcePath -PathType Container)) {
        Expand-Archive -LiteralPath (Join-Path $SourceDir "$Name.zip") -DestinationPath $SourceDir -Force -ErrorAction Stop
    }
    $AdapterDir = Join-Path $SourcePath 'windows-cmake'
    New-Item -ItemType Directory -Path $AdapterDir -Force -ErrorAction Stop | Out-Null
    Copy-Item -LiteralPath "$PSScriptRoot/cmake/OpenMVS/CMakeLists.txt" -Destination $AdapterDir -Force -ErrorAction Stop
}
if (-not $CudaToolkitRoot) { throw 'CUDA_PATH is empty; specify -CudaToolkitRoot.' }
$CudaToolkitRoot = (Resolve-Path -LiteralPath $CudaToolkitRoot -ErrorAction Stop).Path.Replace('\','/')
if (-not $PkgConfigExecutable) {
    $command = Get-Command pkg-config.exe,pkgconf.exe,pkg-config.bat -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $command) { throw 'pkg-config is required; specify -PkgConfigExecutable.' }
    $PkgConfigExecutable = $command.Source
}
$Librarys = @('boost', 'eigen', 'opencv', 'nanoflann', 'libpng', 'libjpeg', 'libtiff', 'libjxl', 'cgal', 'vcglib')
$CMakeCacheVariables = @{
    CMAKE_POLICY_VERSION_MINIMUM = '3.5'
    CMAKE_TRY_COMPILE_CONFIGURATION = 'RelWithDebInfo'
    CMAKE_MSVC_RUNTIME_LIBRARY = 'MultiThreadedDLL'
    CMAKE_CXX_FLAGS = '/DWIN32 /D_WINDOWS /W3 /GR /EHsc /utf-8 /Zc:preprocessor /bigobj'
    CMAKE_CUDA_FLAGS = '-Xcompiler=/Zc:preprocessor,/utf-8'
    CMAKE_CUDA_COMPILER = "$CudaToolkitRoot/bin/nvcc.exe"
    CUDAToolkit_ROOT = $CudaToolkitRoot
    CMAKE_CUDA_ARCHITECTURES = $CudaArchitectures
    OpenMVS_USE_CUDA = 'ON'
    OpenMVS_MAX_CUDA_COMPATIBILITY = 'OFF'
    OpenMVS_BUILD_TOOLS = 'ON'
    OpenMVS_BUILD_VIEWER = 'OFF'
    OpenMVS_USE_PYTHON = 'OFF'
    OpenMVS_USE_BREAKPAD = 'OFF'
    OpenMVS_USE_CERES = 'OFF'
    OpenMVS_ENABLE_TESTS = 'OFF'
    OpenMVS_USE_OPENMP = 'ON'
    BUILD_SHARED_LIBS = 'OFF'
    Boost_USE_STATIC_LIBS = 'OFF'
    CGAL_Boost_USE_STATIC_LIBS = 'OFF'
    CMAKE_EXPORT_NO_PACKAGE_REGISTRY = 'ON'
    CMAKE_FIND_USE_PACKAGE_REGISTRY = 'OFF'
    CMAKE_FIND_USE_SYSTEM_PACKAGE_REGISTRY = 'OFF'
    OpenCV_DIR = (Join-Path $InstallDir 'opencv4/lib/cmake/opencv4').Replace('\','/')
    PKG_CONFIG_EXECUTABLE = $PkgConfigExecutable.Replace('\','/')
    OPENMVS_SYMBOL_DIR = $(if ($SymbolDir) { [IO.Path]::GetFullPath($SymbolDir).Replace('\','/') } else { '' })
    OPENMVS_PATCH_DIR = (Resolve-Path -LiteralPath "$PSScriptRoot/../Source/patches/openMVS-2.4.0" -ErrorAction Stop).Path.Replace('\','/')
}
# 仅修改当前进程的工具环境，退出时恢复调用者的设置
$SavedPkgPath = $env:PKG_CONFIG_PATH
$SavedLocale = $env:LC_ALL
try {
    $env:PKG_CONFIG_PATH = (Join-Path $InstallDir 'lib/pkgconfig') + $(if ($SavedPkgPath) { ';' + $SavedPkgPath } else { '' })
    $env:LC_ALL = 'C'
    & "$PSScriptRoot/build-common-ex.ps1" -Name $Name `
        -SourceDir $SourceDir -SourceSubDir 'windows-cmake' `
        -InstallDir $InstallDir -SymbolDir $SymbolDir -Generator $Generator `
        -CMakeCacheVariables $CMakeCacheVariables -MultiConfig $true `
        -PdbFiles @() -Librarys $Librarys -Force $Force -Cleanup $Cleanup
}
finally {
    $env:PKG_CONFIG_PATH = $SavedPkgPath
    $env:LC_ALL = $SavedLocale
}
