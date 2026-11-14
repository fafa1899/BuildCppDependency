# OpenSSL 使用原生 Perl/nmake，统一安装标记、失败处理和符号归档
param(
    [ValidatePattern('^[A-Za-z0-9][A-Za-z0-9._-]*$')]
    [string]$Name = "openssl-openssl-3.4.0",
    [string]$SourceDir = "../Source",
    [string]$Generator,
    [Parameter(Mandatory=$true)][string]$InstallDir,
    [string]$SymbolDir,
    [bool]$Force = $false,
    [bool]$Cleanup = $true
)

$ErrorActionPreference = 'Stop'
$InstallDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($InstallDir)
$SourceDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($SourceDir)
$SourcePath = Join-Path $SourceDir $Name
$BuildDir = Join-Path $PSScriptRoot $Name
$Marker = Join-Path $InstallDir "installed/$Name.installed"
if (-not $Force -and (Test-Path -LiteralPath $Marker -PathType Leaf)) {
    Write-Output "Library already installed: $Marker"
    $global:LASTEXITCODE = 0
    return
}
. "$PSScriptRoot/FindVcVarsPath.ps1"
$Vcvarsall = FindVcVarsPath -vsVersion $Generator
foreach ($tool in @('perl.exe', 'nasm.exe')) { Get-Command $tool -ErrorAction Stop | Out-Null }
if (-not (Test-Path -LiteralPath $SourcePath -PathType Container)) {
    Expand-Archive -LiteralPath (Join-Path $SourceDir "$Name.zip") -DestinationPath $SourceDir -Force
}
# 强制重建只清理本脚本目录下的独立构建目录
if ($Force -and (Test-Path -LiteralPath $BuildDir)) {
    if ((Split-Path -Parent $BuildDir) -ne $PSScriptRoot) { throw "Unexpected build directory: $BuildDir" }
    Remove-Item -LiteralPath $BuildDir -Recurse -Force
}
if (Test-Path -LiteralPath $Marker) { Remove-Item -LiteralPath $Marker -Force }
New-Item -ItemType Directory -Path $BuildDir -Force | Out-Null
$Settings = "$Generator`n$InstallDir"
$SettingsFile = Join-Path $BuildDir 'build-settings.txt'
if ((Test-Path -LiteralPath $SettingsFile) -and ((Get-Content -LiteralPath $SettingsFile -Raw).Trim() -ne $Settings)) {
    throw 'Build directory belongs to another toolchain or prefix; use -Force 1.'
}
Set-Content -LiteralPath $SettingsFile -Value $Settings -Encoding UTF8

# 路径经子进程环境传递，避免多层命令行拆分
$TaskEnvironment = @{
    OPENSSL_TASK_SOURCE = $SourcePath
    OPENSSL_TASK_BUILD = $BuildDir
    OPENSSL_TASK_INSTALL = $InstallDir
    OPENSSL_TASK_VCVARS = $Vcvarsall
}
$SavedEnvironment = @{}
$SavedPreference = $ErrorActionPreference
try {
    foreach ($key in $TaskEnvironment.Keys) {
        $SavedEnvironment[$key] = [Environment]::GetEnvironmentVariable($key, 'Process')
        [Environment]::SetEnvironmentVariable($key, $TaskEnvironment[$key], 'Process')
    }
    # BAT 逐阶段检查退出码，普通 stderr 提示不升级为异常
    $ErrorActionPreference = 'Continue'
    & $env:ComSpec /d /c "call `"$PSScriptRoot\openssl.bat`""
    $BuildExitCode = $LASTEXITCODE
}
finally {
    $ErrorActionPreference = $SavedPreference
    foreach ($key in $SavedEnvironment.Keys) { [Environment]::SetEnvironmentVariable($key, $SavedEnvironment[$key], 'Process') }
}
if ($BuildExitCode -ne 0) { throw "OpenSSL build/test/install failed (exit code $BuildExitCode); retained: $BuildDir" }
foreach ($file in @('bin/libssl-3-x64.dll','bin/libcrypto-3-x64.dll','bin/openssl.exe','lib/libssl.lib','lib/libcrypto.lib','include/openssl/ssl.h')) {
    if (-not (Test-Path -LiteralPath (Join-Path $InstallDir $file) -PathType Leaf)) { throw "Installed file missing: $file" }
}
if ($SymbolDir) {
    $SymbolDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($SymbolDir)
    New-Item -ItemType Directory -Path $SymbolDir -Force | Out-Null
    # 收集编译和链接符号；归档后才能清理 build
    $TestDir = (Join-Path $BuildDir 'test') + '\'
    foreach ($pdb in Get-ChildItem -LiteralPath $BuildDir -Filter '*.pdb' -Recurse -File | Where-Object { -not $_.FullName.StartsWith($TestDir, [System.StringComparison]::OrdinalIgnoreCase) }) {
        $destination = Join-Path $SymbolDir $pdb.Name
        if ($destination -ne $pdb.FullName) { Copy-Item -LiteralPath $pdb.FullName -Destination $destination -Force }
        if ((Get-FileHash -LiteralPath $pdb.FullName).Hash -ne (Get-FileHash -LiteralPath $destination).Hash) { throw "PDB verification failed: $destination" }
    }
    foreach ($pdb in Get-ChildItem -LiteralPath (Join-Path $InstallDir 'bin') -Filter '*.pdb' -File | Where-Object { $_.Name -match '^(libssl|libcrypto|openssl)' }) {
        $destination = Join-Path $SymbolDir $pdb.Name
        if ($destination -ne $pdb.FullName) {
            Copy-Item -LiteralPath $pdb.FullName -Destination $destination -Force
            if ((Get-FileHash -LiteralPath $pdb.FullName).Hash -ne (Get-FileHash -LiteralPath $destination).Hash) { throw "PDB verification failed: $destination" }
            Remove-Item -LiteralPath $pdb.FullName -Force
        }
    }
}
New-Item -ItemType Directory -Path (Split-Path -Parent $Marker) -Force | Out-Null
Set-Content -LiteralPath $Marker -Encoding UTF8 -Value "Installed on $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss'); BuildType=ReleaseWithSymbols; Generator=$Generator"
if ($Cleanup) {
    foreach ($path in @($BuildDir, $SourcePath)) { if (Test-Path -LiteralPath $path) { Remove-Item -LiteralPath $path -Recurse -Force } }
}
$global:LASTEXITCODE = 0
Write-Output "Build completed for $Name. Installation marker: $Marker"
