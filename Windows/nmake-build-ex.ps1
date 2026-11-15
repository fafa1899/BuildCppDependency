# 原生 nmake 执行器：只负责选择 VS 并逐阶段检查退出码。
param(
    [Parameter(Mandatory=$true)][string]$BuildDir,
    [Parameter(Mandatory=$true)][string]$Generator,
    [Parameter(Mandatory=$true)][string]$InstallDir,
    [string]$Makefile = 'makefile64.vc'
)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/FindVcVarsPath.ps1"
$taskEnv = @{
    NMAKE_TASK_BUILD = (Resolve-Path -LiteralPath $BuildDir).Path
    NMAKE_TASK_INSTALL = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($InstallDir)
    NMAKE_TASK_VCVARS = FindVcVarsPath -vsVersion $Generator
    NMAKE_TASK_MAKEFILE = $Makefile
}
$savedEnv = @{}
$savedPreference = $ErrorActionPreference
try {
    foreach ($key in $taskEnv.Keys) {
        $savedEnv[$key] = [Environment]::GetEnvironmentVariable($key, 'Process')
        [Environment]::SetEnvironmentVariable($key, $taskEnv[$key], 'Process')
    }
    # PowerShell 5.1 下普通 stderr 警告不应中断构建；以退出码为准。
    $ErrorActionPreference = 'Continue'
    & $env:ComSpec /d /c "call `"$PSScriptRoot\nmake-build-ex.bat`""
    $code = $LASTEXITCODE
} finally {
    $ErrorActionPreference = $savedPreference
    foreach ($key in $savedEnv.Keys) { [Environment]::SetEnvironmentVariable($key, $savedEnv[$key], 'Process') }
}
if ($code -ne 0) { throw "nmake build/install failed (exit code $code); retained: $BuildDir" }
$global:LASTEXITCODE = 0
