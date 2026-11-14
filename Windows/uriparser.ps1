# uriparser 原生动态库：统一安装标记、Force、Cleanup 和 PDB 归档行为。
param(
    [string]$Name = 'uriparser-0.9.8',
    [string]$SourceDir = (Join-Path $PSScriptRoot '../Source'),
    [string]$Generator = 'Visual Studio 18 2026',
    [string]$MSBuild,
    [string]$InstallDir = 'C:\Work\3rdparty\x64-v145',
    [string]$SymbolDir,
    [bool]$Force = $false,        # 强制重新构建，即使安装标记已经存在
    [bool]$Cleanup = $true        # 成功后清理本组件的源码和构建目录
)
# PowerShell 5.1 重定向原生命令 stderr 时保留警告；退出码由通用脚本检查。
$ErrorActionPreference = 'Continue'
if ($MSBuild) {
    throw 'MSBuild is no longer supported: CMake selects MSBuild through Generator. Omit -MSBuild and specify -Generator.'
}
if ($Name -notmatch '^[A-Za-z0-9][A-Za-z0-9._-]*$' -or $Name -eq '.' -or $Name -eq '..') {
    throw 'Name must be a single archive base name.'
}
$SourceDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($SourceDir)
$InstallDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($InstallDir)
if ($SymbolDir) {
    $SymbolDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($SymbolDir)
}
# 依赖库数组；由增强通用脚本统一调用依赖入口。
$Librarys = @()

# 符号库文件，相对于本组件的构建目录。
$PdbFiles = @('RelWithDebInfo/uriparser.pdb')

# 额外构建参数
$CMakeCacheVariables = @{
    URIPARSER_SHARED_LIBS = 'ON'
    URIPARSER_ENABLE_INSTALL = 'ON'
    URIPARSER_BUILD_TESTS = 'OFF'
    URIPARSER_BUILD_DOCS = 'OFF'
    URIPARSER_BUILD_TOOLS = 'OFF'
    URIPARSER_BUILD_CHAR = 'ON'
    URIPARSER_BUILD_WCHAR_T = 'ON'
    CMAKE_POLICY_DEFAULT_CMP0091 = 'NEW'
    CMAKE_MSVC_RUNTIME_LIBRARY = 'MultiThreadedDLL'
    CMAKE_INSTALL_LIBDIR = 'lib'
    CMAKE_INSTALL_BINDIR = 'bin'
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
