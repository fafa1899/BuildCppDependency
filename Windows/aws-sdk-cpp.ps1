# AWS SDK for C++ 1.11.956，使用源码内置 AWS CRT
param(
    [string]$Name = 'aws-sdk-cpp-1.11.956',
    [string]$SourceDir = '../Source',
    [string]$Generator,
    [string]$InstallDir,
    [string]$SymbolDir,
    [bool]$Force = $false,
    [bool]$Cleanup = $true
)
$ErrorActionPreference = 'Stop'

$Librarys = @()
$PdbFiles = @('bin/RelWithDebInfo/*.pdb')
$CMakeCacheVariables = @{
    BUILD_ONLY = 's3'
    USE_CRT_HTTP_CLIENT = 'ON'
    USE_CRT_HTTP_CLIENT_ASYNC_IO = 'OFF'
    BUILD_DEPS = 'ON'
    BUILD_SHARED_LIBS = 'ON'
    ENABLE_TESTING = 'OFF'
    AUTORUN_UNIT_TESTS = 'OFF'
    BUILD_TESTING = 'OFF'
    AWS_SDK_WARNINGS_ARE_ERRORS = 'OFF'
    CPP_STANDARD = '17'
    ENABLE_ZLIB_REQUEST_COMPRESSION = 'OFF'
    FORCE_CURL = 'OFF'
    ENFORCE_SUBMODULE_VERSIONS = 'OFF'
    CMAKE_DISABLE_FIND_PACKAGE_Git = 'ON'
    CMAKE_POLICY_VERSION_MINIMUM = '3.5'
    CMAKE_MSVC_RUNTIME_LIBRARY = 'MultiThreadedDLL'
}

$Marker = Join-Path $InstallDir "installed/$Name.installed"
if (-not $Force -and (Test-Path -LiteralPath $Marker -PathType Leaf)) {
    Write-Output "Library already installed: $Marker"
    $global:LASTEXITCODE = 0
    return
}

# The ZIP has no top-level folder. Extract into a dedicated version directory.
$SourceDir = (Resolve-Path -LiteralPath $SourceDir).Path
$Archive = Join-Path $SourceDir "$Name.zip"
$WorkDir = Join-Path $PSScriptRoot "$Name-archive"
$SourcePath = Join-Path $WorkDir $Name
if (Test-Path -LiteralPath "$Archive.parts.json") {
    & "$PSScriptRoot/file-volumes.ps1" -Mode Join -InputPath "$Archive.parts.json" -OutputDir $WorkDir
    $Archive = Join-Path $WorkDir "$Name.zip"
}
$SevenZip = (Get-Command 7z.exe -ErrorAction SilentlyContinue).Source
if (-not $SevenZip) { $SevenZip = "$env:ProgramFiles/7-Zip/7z.exe" }
& $SevenZip x $Archive "-o$SourcePath" -y | Out-Null
if ($LASTEXITCODE -ne 0) { throw "AWS SDK extraction failed (exit code $LASTEXITCODE)" }

& "$PSScriptRoot/build-common-ex.ps1" -Name $Name `
    -SourceDir $WorkDir -InstallDir $InstallDir -SymbolDir $SymbolDir `
    -Generator $Generator -PdbFiles $PdbFiles `
    -CMakeCacheVariables $CMakeCacheVariables -MultiConfig $true `
    -Force $Force -Cleanup $Cleanup -Librarys $Librarys

if ($Cleanup) {
    $Merged = Join-Path $WorkDir "$Name.zip"
    if (Test-Path -LiteralPath $Merged) { Remove-Item -LiteralPath $Merged -Force }
    if (-not (Get-ChildItem -LiteralPath $WorkDir -Force)) { Remove-Item -LiteralPath $WorkDir }
}