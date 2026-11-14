# libxml2 原生动态库；复用增强构建、安装标记和符号归档流程。
param(
    [string]$Name = 'libxml2-v2.14.4',
    [string]$SourceDir = (Join-Path $PSScriptRoot '../Source'),
    [string]$Generator = 'Visual Studio 18 2026',
    [string]$InstallDir = 'C:\Work\3rdparty\x64-v145',
    [string]$SymbolDir,
    [bool]$Force = $false,        # 强制重新构建，即使安装标记已经存在
    [bool]$Cleanup = $true        # 成功后清理本组件的源码和构建目录
)
# PowerShell 5.1 重定向原生命令 stderr 时不可将普通警告变为终止错误。
# 配置、编译和安装退出码由通用脚本逐项检查。
$ErrorActionPreference = 'Continue'
$SourceDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($SourceDir)
$InstallDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($InstallDir)
if ($SymbolDir) {
    $SymbolDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($SymbolDir)
}
# 依赖库数组；由增强通用脚本统一调用依赖入口。
$Librarys = @('zlib', 'iconv')

# 符号库文件，相对于本组件的构建目录。
$PdbFiles = @('RelWithDebInfo/libxml2.pdb')

# 额外构建参数
$CMakeCacheVariables = @{
    BUILD_SHARED_LIBS = 'ON'
    CMAKE_MSVC_RUNTIME_LIBRARY = 'MultiThreadedDLL'
    CMAKE_INSTALL_LIBDIR = 'lib'
    CMAKE_INSTALL_BINDIR = 'bin'
    LIBXML2_WITH_ZLIB = 'ON'
    LIBXML2_WITH_ICONV = 'ON'
    LIBXML2_WITH_ICU = 'OFF'
    LIBXML2_WITH_LZMA = 'OFF'
    LIBXML2_WITH_HTTP = 'OFF'
    LIBXML2_WITH_PYTHON = 'OFF'
    LIBXML2_WITH_TESTS = 'OFF'
    LIBXML2_WITH_PROGRAMS = 'ON'
    Iconv_INCLUDE_DIR = ('"{0}"' -f (Join-Path $InstallDir 'include'))
    Iconv_LIBRARY = ('"{0}"' -f (Join-Path $InstallDir 'lib/iconv.lib'))
    ZLIB_INCLUDE_DIR = ('"{0}"' -f (Join-Path $InstallDir 'include'))
    ZLIB_LIBRARY_RELEASE = ('"{0}"' -f (Join-Path $InstallDir 'lib/zlib.lib'))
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
