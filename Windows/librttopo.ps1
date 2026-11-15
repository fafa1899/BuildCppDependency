# RTTOPO 原生 nmake 构建安装。
param(
    [ValidatePattern('^[A-Za-z0-9][A-Za-z0-9._-]*$')][string]$Name = 'librttopo-1.1.0',
    [string]$SourceDir = '../Source',
    [string]$Generator,
    [Parameter(Mandatory=$true)][string]$InstallDir,
    [string]$SymbolDir,
    [bool]$Force = $false,
    [bool]$Cleanup = $true
)
$ErrorActionPreference = 'Stop'
$SourceDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($SourceDir)
$InstallDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($InstallDir)
if ($SymbolDir) { $SymbolDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($SymbolDir) }
$SourcePath = Join-Path $SourceDir $Name
$BuildDir = Join-Path $PSScriptRoot $Name
$Marker = Join-Path $InstallDir "installed/$Name.installed"
if (-not $Force -and (Test-Path -LiteralPath $Marker -PathType Leaf)) {
    Write-Output "Library already installed: $Marker"
    $global:LASTEXITCODE = 0
    return
}
if (Test-Path -LiteralPath $Marker) { Remove-Item -LiteralPath $Marker -Force }

# 一级依赖；旧脚本存在 exit，缺失时用子进程调用，已有依赖不重建。
$Librarys = @('geos')
$DependencyFiles = @{
    geos = @('include/geos_c.h', 'lib/geos_c.lib', 'bin/geos_c.dll')
}
foreach ($library in $Librarys) {
    $missing = @($DependencyFiles[$library] | Where-Object { -not (Test-Path -LiteralPath (Join-Path $InstallDir $_) -PathType Leaf) })
    if ($missing.Count) {
        $ErrorActionPreference = 'Continue'
        $dependencyArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "$PSScriptRoot/$library.ps1", '-Generator', $Generator, '-InstallDir', $InstallDir)
        if ($SymbolDir) { $dependencyArgs += @('-SymbolDir', $SymbolDir) }
        & powershell.exe @dependencyArgs
        $dependencyExit = $LASTEXITCODE
        $ErrorActionPreference = 'Stop'
        if ($dependencyExit -ne 0) { throw "Dependency failed: $library (exit $dependencyExit)" }
    }
    foreach ($relative in $DependencyFiles[$library]) {
        if (-not (Test-Path -LiteralPath (Join-Path $InstallDir $relative) -PathType Leaf)) { throw "Missing dependency: $library/$relative" }
    }
}
if (-not (Test-Path -LiteralPath $SourcePath -PathType Container)) {
    Expand-Archive -LiteralPath (Join-Path $SourceDir "$Name.zip") -DestinationPath $SourceDir -ErrorAction Stop
}
if ($Force -and (Test-Path -LiteralPath $BuildDir)) {
    if ([IO.Path]::GetDirectoryName([IO.Path]::GetFullPath($BuildDir)) -ne [IO.Path]::GetFullPath($PSScriptRoot)) { throw 'Invalid build directory' }
    Remove-Item -LiteralPath $BuildDir -Recurse -Force
}
$Settings = "$Generator`n$InstallDir"
$SettingsFile = Join-Path $BuildDir 'build-settings.txt'
if ((Test-Path -LiteralPath $SettingsFile) -and ([IO.File]::ReadAllText($SettingsFile)).Trim() -ne $Settings) { throw 'Different toolchain or prefix; use -Force 1.' }
if (-not (Test-Path -LiteralPath $BuildDir)) {
    New-Item -ItemType Directory -Path $BuildDir -Force | Out-Null
    Get-ChildItem -LiteralPath $SourcePath | ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination $BuildDir -Recurse -Force }
}
[IO.File]::WriteAllText($SettingsFile, $Settings, (New-Object Text.UTF8Encoding $false))
foreach ($file in @('makefile64.vc', 'nmake64.opt', 'generate-exports.ps1')) {
    Copy-Item -LiteralPath "$PSScriptRoot/nmake/librttopo/$file" -Destination $BuildDir -Force
}

# 根据实际 GEOS 版本生成 Windows 配置，替换源码包中的 Linux 配置快照。
$geosHeader = [IO.File]::ReadAllText((Join-Path $InstallDir 'include/geos_c.h'))
$major = [regex]::Match($geosHeader, '#define GEOS_VERSION_MAJOR\s+(\d+)').Groups[1].Value
$minor = [regex]::Match($geosHeader, '#define GEOS_VERSION_MINOR\s+(\d+)').Groups[1].Value
if (-not $major -or -not $minor) { throw 'Cannot read GEOS version' }
$config = [IO.File]::ReadAllText("$PSScriptRoot/nmake/librttopo/rttopo_config.h.in").Replace('@GEOS_VERSION@', "$major$minor")
[IO.File]::WriteAllText((Join-Path $BuildDir 'src/rttopo_config.h'), $config, (New-Object Text.UTF8Encoding $false))

# 编译 PDB 和链接 PDB 分开，避免互相覆盖。
$PdbFiles = @('librttopo.pdb', 'librttopo-compile.pdb')
& "$PSScriptRoot/nmake-build-ex.ps1" -BuildDir $BuildDir -Generator $Generator -InstallDir $InstallDir
foreach ($relative in @('bin/librttopo.dll', 'lib/librttopo_i.lib', 'lib/librttopo.lib', 'include/librttopo.h', 'include/librttopo_geom.h')) {
    if (-not (Test-Path -LiteralPath (Join-Path $InstallDir $relative) -PathType Leaf)) { throw "Installed file missing: $relative" }
}
foreach ($file in $PdbFiles) {
    $source = Join-Path $BuildDir $file
    if (-not (Test-Path -LiteralPath $source -PathType Leaf)) { throw "PDB missing: $source" }
    if ($SymbolDir) {
        New-Item -ItemType Directory -Path $SymbolDir -Force | Out-Null
        Copy-Item -LiteralPath $source -Destination $SymbolDir -Force
        if ((Get-FileHash -LiteralPath $source).Hash -ne (Get-FileHash -LiteralPath (Join-Path $SymbolDir $file)).Hash) { throw "PDB mismatch: $file" }
    }
}
$PackageDir = Join-Path $InstallDir 'lib/cmake/RTTOPO'
New-Item -ItemType Directory -Path $PackageDir -Force | Out-Null
Copy-Item -LiteralPath "$PSScriptRoot/nmake/librttopo/RTTOPOConfig.cmake" -Destination $PackageDir -Force
New-Item -ItemType Directory -Path (Split-Path -Parent $Marker) -Force | Out-Null
Set-Content -LiteralPath $Marker -Encoding UTF8 -Value "Installed on $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss'); BuildType=RelWithDebInfo; Generator=$Generator; Tool=nmake; Runtime=MD"
if ($Cleanup) {
    foreach ($path in @($BuildDir, $SourcePath)) {
        $parent = [IO.Path]::GetDirectoryName([IO.Path]::GetFullPath($path))
        if ($parent -ne [IO.Path]::GetFullPath($PSScriptRoot) -and $parent -ne [IO.Path]::GetFullPath($SourceDir)) { throw 'Invalid cleanup path' }
        if (Test-Path -LiteralPath $path) { Remove-Item -LiteralPath $path -Recurse -Force }
    }
}
$global:LASTEXITCODE = 0
Write-Output "Build completed for $Name. Installation marker: $Marker"
