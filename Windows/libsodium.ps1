# libsodium 预编译包安装
param(
    [ValidatePattern('^[A-Za-z0-9][A-Za-z0-9._-]*$')]
    [string]$Name = 'libsodium-1.0.20-msvc',
    [string]$SourceDir = '../Source',
    [string]$Generator,
    [Parameter(Mandatory=$true)]
    [ValidateNotNullOrEmpty()]
    [string]$InstallDir,
    [string]$SymbolDir,
    [bool]$Force = $false,
    [bool]$Cleanup = $true
)
$ErrorActionPreference = 'Stop'

$InstallDir = [IO.Path]::GetFullPath($InstallDir)
$Prefix = $InstallDir
$InstallRoot = $InstallDir
if (-not [IO.Path]::IsPathRooted($SourceDir)) { $SourceDir = Join-Path $PSScriptRoot $SourceDir }
$SourceDir = [IO.Path]::GetFullPath($SourceDir)
$ArchivePath = Join-Path $SourceDir "$Name.zip"
$WorkDir = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot "$Name-build"))
$PackageRoot = Join-Path $WorkDir 'libsodium'
$Marker = Join-Path $InstallDir "installed/$Name.installed"

if (-not $Force -and (Test-Path -LiteralPath $Marker -PathType Leaf)) {
    Write-Output "Library already installed: $Marker"
    $global:LASTEXITCODE = 0
    return
}
if (-not (Test-Path -LiteralPath $ArchivePath -PathType Leaf)) {
    throw "Archive not found: $ArchivePath"
}
if (Test-Path -LiteralPath $Marker) { Remove-Item -LiteralPath $Marker -Force }
if (Test-Path -LiteralPath $WorkDir) { Remove-Item -LiteralPath $WorkDir -Recurse -Force }

Write-Output "Extracting $ArchivePath to $WorkDir..."
Expand-Archive -LiteralPath $ArchivePath -DestinationPath $WorkDir -Force
$RelativeRoot = 'x64/Release/v143/dynamic'
$Required = @(
    'include/sodium.h',
    "$RelativeRoot/libsodium.dll",
    "$RelativeRoot/libsodium.lib",
    "$RelativeRoot/libsodium.pdb"
)
foreach ($relative in $Required) {
    if (-not (Test-Path -LiteralPath (Join-Path $PackageRoot $relative) -PathType Leaf)) {
        throw "Invalid libsodium package, missing: $relative"
    }
}

# Prepare the CMake package before copying files.
$ConfigDir = $InstallDir + '\lib\cmake\libsodium'
New-Item -ItemType Directory -Path $ConfigDir -Force | Out-Null

function Copy-Verified([string]$Source, [string]$Destination) {
    if ([string]::IsNullOrWhiteSpace($Source) -or [string]::IsNullOrWhiteSpace($Destination)) {
        throw "Invalid copy path: Source='$Source'; Destination='$Destination'"
    }
    $parent = [IO.Path]::GetDirectoryName($Destination)
    if ($parent) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
    Copy-Item -LiteralPath $Source -Destination $Destination -Force
    if ((Get-FileHash -LiteralPath $Source).Hash -ne (Get-FileHash -LiteralPath $Destination).Hash) {
        throw "Installed file verification failed: $Destination"
    }
}

$IncludeRoot = Join-Path $PackageRoot 'include'
foreach ($file in Get-ChildItem -LiteralPath $IncludeRoot -Recurse -File) {
    $relative = $file.FullName.Substring($IncludeRoot.Length + 1)
    Copy-Verified $file.FullName (Join-Path $InstallRoot "include/$relative")
}
$BinaryRoot = Join-Path $PackageRoot $RelativeRoot
Copy-Verified (Join-Path $BinaryRoot 'libsodium.dll') (Join-Path $InstallRoot 'bin/libsodium.dll')
Copy-Verified (Join-Path $BinaryRoot 'libsodium.lib') (Join-Path $InstallRoot 'lib/libsodium.lib')
if ($SymbolDir) {
    Copy-Verified (Join-Path $BinaryRoot 'libsodium.pdb') (Join-Path $SymbolDir 'libsodium.pdb')
}

# 为预编译动态库提供可重定位的 CMake 配置和 libsodium::libsodium 目标。
$ConfigDir = $InstallRoot + '\lib\cmake\libsodium'
New-Item -ItemType Directory -Path $ConfigDir -Force | Out-Null
$Config = @'
get_filename_component(_libsodium_prefix "${CMAKE_CURRENT_LIST_DIR}/../../.." ABSOLUTE)
if(NOT EXISTS "${_libsodium_prefix}/bin/libsodium.dll" OR
   NOT EXISTS "${_libsodium_prefix}/lib/libsodium.lib" OR
   NOT EXISTS "${_libsodium_prefix}/include/sodium.h")
  set(libsodium_FOUND FALSE)
  set(libsodium_NOT_FOUND_MESSAGE "Incomplete libsodium installation")
  return()
endif()
if(NOT TARGET libsodium::libsodium)
  add_library(libsodium::libsodium SHARED IMPORTED)
  set_target_properties(libsodium::libsodium PROPERTIES
    IMPORTED_IMPLIB "${_libsodium_prefix}/lib/libsodium.lib"
    IMPORTED_LOCATION "${_libsodium_prefix}/bin/libsodium.dll"
    INTERFACE_INCLUDE_DIRECTORIES "${_libsodium_prefix}/include")
endif()
set(libsodium_INCLUDE_DIRS "${_libsodium_prefix}/include")
set(libsodium_LIBRARIES libsodium::libsodium)
set(libsodium_FOUND TRUE)
unset(_libsodium_prefix)
'@
[IO.File]::WriteAllText((Join-Path $ConfigDir 'libsodium-config.cmake'), $Config, [Text.UTF8Encoding]::new($false))
$VersionConfig = "set(PACKAGE_VERSION 1.0.20)`nset(PACKAGE_VERSION_EXACT TRUE)`nset(PACKAGE_VERSION_COMPATIBLE TRUE)`n"
[IO.File]::WriteAllText((Join-Path $ConfigDir 'libsodium-config-version.cmake'), $VersionConfig, [Text.UTF8Encoding]::new($false))

if ($Cleanup) { Remove-Item -LiteralPath $WorkDir -Recurse -Force }
$MarkerParent = [IO.Path]::GetDirectoryName($Marker)
New-Item -ItemType Directory -Path $MarkerParent -Force | Out-Null
Set-Content -LiteralPath $Marker -Encoding UTF8 -Value "Installed on $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss'); Package=$Name; Version=1.0.20; Method=prebuilt; Variant=x64/Release/v143/dynamic"
$global:LASTEXITCODE = 0
Write-Output "Installation completed for $Name. CMake target: libsodium::libsodium; Marker: $Marker"
