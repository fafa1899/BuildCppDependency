# lcms2 构建安装，使用统一依赖递归、标记、符号归档和清理流程
param(
    [string]$Name = 'Little-CMS-lcms2.20',
    [string]$SourceDir = '../Source',
    [string]$Generator,
    [string]$InstallDir,
    [string]$SymbolDir,
    [bool]$Force = $false,
    [bool]$Cleanup = $true
)
$Marker = Join-Path $InstallDir "installed/$Name.installed"
if ($Force -or -not (Test-Path -LiteralPath $Marker -PathType Leaf)) {
    $SourcePath = Join-Path $SourceDir $Name
    if (-not (Test-Path -LiteralPath $SourcePath -PathType Container)) {
        Expand-Archive -LiteralPath (Join-Path $SourceDir "$Name.zip") -DestinationPath $SourceDir -Force -ErrorAction Stop
    }
    $AdapterDir = Join-Path $SourcePath 'windows-cmake'
    New-Item -ItemType Directory -Path $AdapterDir -Force -ErrorAction Stop | Out-Null
    Copy-Item -LiteralPath "$PSScriptRoot/cmake/ImageCodecs/CMakeLists.txt" -Destination $AdapterDir -Force -ErrorAction Stop
}
$Librarys = @()
$CMakeCacheVariables = @{
    CMAKE_POLICY_VERSION_MINIMUM = '3.5'
    CMAKE_MSVC_RUNTIME_LIBRARY = 'MultiThreadedDLL'
    CMAKE_CXX_FLAGS = '/DWIN32 /D_WINDOWS /W3 /GR /EHsc /utf-8'
    BUILD_SHARED_LIBS = 'ON'
    BUILD_TESTING = 'OFF'
    DEPENDENCY_VERSION = '2.20.0'
    DEPENDENCY_SYMBOL_DIR = $(if ($SymbolDir) { [IO.Path]::GetFullPath($SymbolDir).Replace('\','/') } else { '' })
    CMAKE_FIND_USE_PACKAGE_REGISTRY = 'OFF'
    CMAKE_FIND_USE_SYSTEM_PACKAGE_REGISTRY = 'OFF'
    LCMS2_BUILD_SHARED = 'ON'
    LCMS2_BUILD_STATIC = 'OFF'
    LCMS2_BUILD_TESTS = 'OFF'
    LCMS2_BUILD_TOOLS = 'OFF'
}
& "$PSScriptRoot/build-common-ex.ps1" -Name $Name `
    -SourceDir $SourceDir -SourceSubDir 'windows-cmake' `
    -InstallDir $InstallDir -SymbolDir $SymbolDir -Generator $Generator `
    -CMakeCacheVariables $CMakeCacheVariables -MultiConfig $true `
    -PdbFiles @() -Librarys $Librarys -Force $Force -Cleanup $Cleanup