# tinyxml2 shared library: installation markers, Force and Cleanup follow build-common-ex.
param(
    [string]$Name = 'tinyxml2-10.0.0',
    [string]$SourceDir = '../Source',
    [string]$Generator,
    [string]$InstallDir,
    [string]$SymbolDir,
    [bool]$Force = $false,
    [bool]$Cleanup = $true
)
$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    $cache = @{
        BUILD_TESTING = 'OFF'
        tinyxml2_BUILD_TESTING = 'OFF'
        BUILD_SHARED_LIBS = 'ON'
        tinyxml2_SHARED_LIBS = 'ON'
        CMAKE_MSVC_RUNTIME_LIBRARY = 'MultiThreadedDLL'
    }
    & "$PSScriptRoot/build-common-ex.ps1" -Name $Name -SourceDir $SourceDir `
        -Generator $Generator -InstallDir $InstallDir -SymbolDir $SymbolDir `
        -CMakeCacheVariables $cache -PdbFiles @('RelWithDebInfo/tinyxml2.pdb') `
        -MultiConfig $true -Force $Force -Cleanup $Cleanup -Librarys @()
} finally { Pop-Location }
