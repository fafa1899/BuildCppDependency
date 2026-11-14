# oneTBB CPU 并行运行库；不需要 CUDA 或 GUI。
param(
    [string]$Name = "oneTBB-2022.2.0",
    [string]$SourceDir = (Join-Path $PSScriptRoot "../Source"),
    [string]$Generator = "Visual Studio 18 2026",
    [string]$InstallDir = "C:\Work\3rdparty\x64-v145",
    [string]$SymbolDir,
    [bool]$Force = $false,        # 强制重新构建，即使安装标记已经存在
    [bool]$Cleanup = $true        # 成功后清理本组件的源码和构建目录
)

# Windows PowerShell 5.1 将原生命令 stderr 包装为错误记录；退出码由通用脚本检查。
$ErrorActionPreference = 'Continue'
# 从任意工作目录调用时，仍以 Windows 目录作为独立构建目录。
$SourceDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($SourceDir)
$InstallDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($InstallDir)
if ($SymbolDir) {
    $SymbolDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($SymbolDir)
}
# 依赖库数组；由增强通用脚本统一调用依赖入口。
$Librarys = @()

# 符号库文件，相对于本组件的构建目录。
$PdbFiles = @(
    'tbb_relwithdebinfo/tbb12.pdb'
    'tbb_relwithdebinfo/tbbmalloc.pdb'
    'tbb_relwithdebinfo/tbbmalloc_proxy.pdb'
)

# 额外构建参数
$CMakeCacheVariables = @{
    BUILD_SHARED_LIBS = 'ON'
    TBB_TEST = 'OFF'
    TBB_EXAMPLES = 'OFF'
    TBB_STRICT = 'OFF' # 新工具集的警告不应阻断依赖安装，仍需检查构建日志。
    TBB_BUILD = 'ON'
    TBBMALLOC_BUILD = 'ON'
    TBBMALLOC_PROXY_BUILD = 'ON'
    TBB_DISABLE_HWLOC_AUTOMATIC_SEARCH = 'ON'
    CMAKE_MSVC_RUNTIME_LIBRARY = 'MultiThreadedDLL'
    CMAKE_INSTALL_LIBDIR = 'lib'
    CMAKE_INSTALL_BINDIR = 'bin'
    TBB_OUTPUT_DIR_BASE = 'tbb'
}
Push-Location $PSScriptRoot -ErrorAction Stop
try {
    & "$PSScriptRoot/build-common-ex.ps1" -Name $Name `
        -SourceDir $SourceDir `
        -InstallDir $InstallDir `
        -SymbolDir $SymbolDir `
        -Generator $Generator `
        -PdbFiles $PdbFiles `
        -CMakeCacheVariables $CMakeCacheVariables `
        -MultiConfig $true `
        -BuildType 'RelWithDebInfo' `
        -Force $Force `
        -Cleanup $Cleanup `
        -Librarys $Librarys
}
finally {
    Pop-Location
}
