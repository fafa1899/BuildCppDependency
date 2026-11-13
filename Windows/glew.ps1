# GLEW 使用源码自带的 build/cmake 入口构建动态库
param(
    [string]$Name = "glew-2.3.1",
    [string]$SourceDir = "../Source",
    [string]$Generator,
    [string]$InstallDir,
    [string]$SymbolDir,
    [bool]$Force = $false,
    [bool]$Cleanup = $true
)

$CMakeCacheVariables = @{
    BUILD_SHARED_LIBS = "ON"
    BUILD_UTILS = "OFF"
    GLEW_REGAL = "OFF"
    GLEW_OSMESA = "OFF"
    GLEW_EGL = "OFF"
    CMAKE_MSVC_RUNTIME_LIBRARY = "MultiThreadedDLL"
    CMAKE_C_FLAGS = "/DWIN32 /D_WINDOWS /W3 /utf-8"
}

& "$PSScriptRoot/build-common-ex.ps1" -Name $Name `
    -SourceDir $SourceDir `
    -SourceSubDir 'build/cmake' `
    -InstallDir $InstallDir `
    -SymbolDir $SymbolDir `
    -Generator $Generator `
    -PdbFiles @('bin/RelWithDebInfo/glew32.pdb') `
    -CMakeCacheVariables $CMakeCacheVariables `
    -MultiConfig $true `
    -Force $Force `
    -Cleanup $Cleanup `
    -Librarys @()

# 上游额外将链接 PDB 安装到 lib；验证归档后移除重复文件
if ($SymbolDir) {
    $InstalledPdb = Join-Path $InstallDir 'lib/glew32.pdb'
    $ArchivedPdb = Join-Path $SymbolDir 'glew32.pdb'
    if ((Test-Path -LiteralPath $InstalledPdb -PathType Leaf) -and
        [System.IO.Path]::GetFullPath($InstalledPdb) -ne [System.IO.Path]::GetFullPath($ArchivedPdb)) {
        New-Item -ItemType Directory -Path $SymbolDir -Force -ErrorAction Stop | Out-Null
        Copy-Item -LiteralPath $InstalledPdb -Destination $ArchivedPdb -Force -ErrorAction Stop
        if ((Get-FileHash -LiteralPath $InstalledPdb).Hash -ne (Get-FileHash -LiteralPath $ArchivedPdb).Hash) {
            throw "PDB verification failed: $ArchivedPdb"
        }
        Remove-Item -LiteralPath $InstalledPdb -Force -ErrorAction Stop
    }
}
