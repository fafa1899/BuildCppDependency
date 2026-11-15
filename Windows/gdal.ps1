# GDAL 原生共享库，关闭托管探测，不修改代理环境。
param(    
    [string]$Name = "gdal-3.10.3",
    [string]$SourceDir = "../Source",
    [string]$Generator,
    [string]$InstallDir,  
    [string]$SymbolDir,  
    [bool]$Force = $false,        # 是否强制重新构建
    [bool]$Cleanup = $true        # 是否在构建完成后删除源码和构建目录
)



# 依赖库数组：保留原项，增加 SpatiaLite 及其新增的 Iconv/FreeXL/RTTOPO
$Librarys = @("zlib", "libjpeg", "libpng", "giflib", "libtiff", "libwebp", "geos", "sqlite", "proj", "curl", "openssl", "libexpat","libxml2", "iconv", "freexl", "librttopo", "spatialite")

# 旧依赖脚本含 exit，已有文件优先复用，缺失时隔离调用。
$ErrorActionPreference = 'Stop'
$InstallDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($InstallDir)
$DependencyLibs = @{
    zlib='zlib'; libjpeg='jpeg'; libpng='libpng16'; giflib='giflib'; libtiff='tiff'; libwebp='libwebp'
    geos='geos_c'; sqlite='sqlite3'; proj='proj'; curl='libcurl_imp'; openssl='libssl'; libexpat='libexpat'; libxml2='libxml2'; iconv='iconv'; freexl='freexl_i'; librttopo='librttopo_i'; spatialite='spatialite_i'
}
$Marker = Join-Path $InstallDir "installed/$Name.installed"
if (-not $Force -and (Test-Path -LiteralPath $Marker)) {
    Write-Output "Library already installed: $Marker"
    $global:LASTEXITCODE = 0
    return
}
foreach ($library in $Librarys) {
    $file = Join-Path $InstallDir "lib/$($DependencyLibs[$library]).lib"
    if (-not (Test-Path -LiteralPath $file)) {
        $ErrorActionPreference = 'Continue'
        $dependencyArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "$PSScriptRoot/$library.ps1", '-Generator', $Generator, '-InstallDir', $InstallDir)
        if ($SymbolDir) { $dependencyArgs += @('-SymbolDir', $SymbolDir) }
        & powershell.exe @dependencyArgs
        $code = $LASTEXITCODE
        $ErrorActionPreference = 'Stop'
        if ($code -ne 0) { throw "Dependency failed: $library (exit $code)" }
    }
    if (-not (Test-Path -LiteralPath $file)) { throw "Missing dependency: $file" }
    Write-Output "Dependency verified: $library"
}

# 符号库文件
$PdbFiles = @(  
    "RelWithDebInfo/gdal.pdb"
) 

# 额外构建参数
$CMakeCacheVariables = @{
    CMAKE_MSVC_RUNTIME_LIBRARY = "MultiThreadedDLL"
    CMAKE_DISABLE_FIND_PACKAGE_CSharp = "ON"
    GDAL_USE_POSTGRESQL = "OFF"
    OGR_ENABLE_DRIVER_PG = "OFF"
    GDAL_ENABLE_DRIVER_POSTGISRASTER = "OFF"
    SPATIALITE_LIBRARY = ('"{0}/lib/spatialite_i.lib"' -f $InstallDir)
    SPATIALITE_INCLUDE_DIR = ('"{0}/include"' -f $InstallDir)
    GDAL_USE_CURL         = "ON"
    BUILD_TESTING         = "OFF"
    GDAL_USE_OPENSSL      = "ON"
    GDAL_USE_SPATIALITE   = "ON"
    GDAL_USE_MSSQL_NCLI   = "OFF"
    GDAL_USE_DEFLATE      = "OFF"
    GDAL_USE_LERC         = "OFF"
    GDAL_USE_PCRE2        = "OFF" 
    GDAL_USE_OPENCL       = "OFF"
    GDAL_USE_LIBLZMA      = "OFF"
    GDAL_USE_LZ4          = "OFF"
    GDAL_USE_BLOSC        = "OFF"
    GDAL_USE_OPENJPEG     = "OFF"
    GDAL_USE_ZSTD         = "OFF"
    GDAL_USE_HDF5         = "OFF"
    GDAL_USE_ARCHIVE      = "OFF"
    BUILD_JAVA_BINDINGS   = "OFF"
    BUILD_CSHARP_BINDINGS = "OFF"    
    BUILD_PYTHON_BINDINGS = "OFF"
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
    -Librarys @()
