# libjxl 构建安装，使用统一依赖递归、标记、符号归档和清理流程
param(
    [string]$Name = 'libjxl-0.13.0',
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
$Librarys = @('highway', 'brotli', 'lcms2')
$CMakeCacheVariables = @{
    CMAKE_POLICY_VERSION_MINIMUM = '3.5'
    CMAKE_MSVC_RUNTIME_LIBRARY = 'MultiThreadedDLL'
    CMAKE_CXX_FLAGS = '/DWIN32 /D_WINDOWS /W3 /GR /EHsc /utf-8'
    BUILD_SHARED_LIBS = 'ON'
    BUILD_TESTING = 'OFF'
    DEPENDENCY_VERSION = '0.13.0'
    DEPENDENCY_SYMBOL_DIR = $(if ($SymbolDir) { [IO.Path]::GetFullPath($SymbolDir).Replace('\','/') } else { '' })
    CMAKE_FIND_USE_PACKAGE_REGISTRY = 'OFF'
    CMAKE_FIND_USE_SYSTEM_PACKAGE_REGISTRY = 'OFF'
    JPEGXL_ENABLE_SKCMS = 'OFF'
    JPEGXL_FORCE_SYSTEM_LCMS2 = 'ON'
    JPEGXL_FORCE_SYSTEM_HWY = 'ON'
    JPEGXL_FORCE_SYSTEM_BROTLI = 'ON'
    JPEGXL_ENABLE_SJPEG = 'OFF'
    JPEGXL_ENABLE_TOOLS = 'OFF'
    JPEGXL_ENABLE_DEVTOOLS = 'OFF'
    JPEGXL_ENABLE_BENCHMARK = 'OFF'
    JPEGXL_ENABLE_EXAMPLES = 'OFF'
    JPEGXL_ENABLE_DOXYGEN = 'OFF'
    JPEGXL_ENABLE_MANPAGES = 'OFF'
    JPEGXL_ENABLE_JNI = 'OFF'
    JPEGXL_ENABLE_VIEWERS = 'OFF'
    JPEGXL_ENABLE_PLUGINS = 'OFF'
    JPEGXL_ENABLE_FUZZERS = 'OFF'
    JPEGXL_ENABLE_OPENEXR = 'OFF'
}
& "$PSScriptRoot/build-common-ex.ps1" -Name $Name `
    -SourceDir $SourceDir -SourceSubDir 'windows-cmake' `
    -InstallDir $InstallDir -SymbolDir $SymbolDir -Generator $Generator `
    -CMakeCacheVariables $CMakeCacheVariables -MultiConfig $true `
    -PdbFiles @() -Librarys $Librarys -Force $Force -Cleanup $Cleanup