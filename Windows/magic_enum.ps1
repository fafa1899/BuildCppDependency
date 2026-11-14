# magic_enum 头文件库，使用增强通用脚本管理安装标记、Force 和 Cleanup。
param(
    [string]$Name = 'magic_enum-0.9.7',
    [string]$SourceDir = '../Source',
    [string]$Generator,
    [string]$MSBuild,
    [string]$InstallDir,
    [string]$SymbolDir,
    [bool]$Force = $false,        # 强制重新安装，即使安装标记已经存在
    [bool]$Cleanup = $true        # 成功后清理本组件的源码和构建目录
)

# PowerShell 5.1 重定向原生命令 stderr 时保留警告；退出码由通用脚本检查。
$ErrorActionPreference = 'Continue'
if ($MSBuild) {
    throw 'MSBuild is no longer supported: CMake selects MSBuild through Generator. Omit -MSBuild and specify -Generator.'
}

# 依赖库数组
$Librarys = @()

# 纯头文件库不生成 DLL、LIB 或 PDB，SymbolDir 保留为统一入口参数。
$PdbFiles = @()

# 额外构建参数；只安装头文件和 CMake package，不编译示例或上游测试。
$CMakeCacheVariables = @{
    MAGIC_ENUM_OPT_BUILD_EXAMPLES = 'OFF'
    MAGIC_ENUM_OPT_BUILD_TESTS = 'OFF'
    MAGIC_ENUM_OPT_INSTALL = 'ON'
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
