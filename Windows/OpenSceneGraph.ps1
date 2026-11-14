# OpenSceneGraph.ps1
param(
    [string]$Name = "OpenSceneGraph-3.6.5",
    [string]$SourceDir = "../Source",
    [string]$Generator,
    [string]$InstallDir,
    [string]$SymbolDir,
    [bool]$Force = $false,        # 是否强制重新构建
    [bool]$Cleanup = $true        # 是否在构建完成后删除构建目录（保留补丁源码）
)
$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    $SourceDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($SourceDir)
    $InstallDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($InstallDir)
    if ($SymbolDir) { $SymbolDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($SymbolDir) }

    # 一级依赖库，交由通用流程按顺序递归安装
    $Librarys = @("zlib", "libpng", "libjpeg", "libtiff", "giflib", "freetype", "curl")

    # 符号库文件
    $PdbFiles = @(
        'bin/*.pdb'
        "bin/osgPlugins-$($Name -replace '^OpenSceneGraph-', '')/*.pdb"
    )

    $sourcePath = Join-Path $SourceDir $Name
    if (-not (Test-Path -LiteralPath $sourcePath)) {
        Expand-Archive -LiteralPath (Join-Path $SourceDir "$Name.zip") -DestinationPath $SourceDir -ErrorAction Stop
    }
    # 仅修补解压后的源码，并保留编译时路径供 PDB 查找源码
    $archiveCpp = Join-Path $sourcePath 'src/osgPlugins/osga/OSGA_Archive.cpp'
    $text = [IO.File]::ReadAllText($archiveCpp)
    if (-not $text.Contains('// BuildCppDependency: use standard 64-bit stream positions on modern MSVC.')) {
        $needle = '#if ((defined(_YVALS) && !defined(__IBMCPP__)) || defined(_CPPLIB_VER)) &&'
        if (($text.Split(@($needle), [StringSplitOptions]::None).Count - 1) -ne 1) {
            throw "Unexpected OSGA source layout: $archiveCpp"
        }
        $patch = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'cmake/OpenSceneGraph/osga-modern-msvc.txt')).TrimEnd()
        $text = $text.Replace($needle, $patch + ' ' + $needle.Substring(4))
        $text = $text -replace '\r?\n', "`r`n"
        [IO.File]::WriteAllText($archiveCpp, $text, (New-Object Text.UTF8Encoding $false))
        # 旧安装可能未包含 osga，首次应用补丁时使旧标记失效
        $marker = Join-Path $InstallDir "installed/$Name.installed"
        if (Test-Path -LiteralPath $marker) { Remove-Item -LiteralPath $marker -Force }
    }

    # 额外构建参数
    $CMakeCacheVariables = @{
        CMAKE_POLICY_VERSION_MINIMUM = '3.5'
        CMAKE_MSVC_RUNTIME_LIBRARY = 'MultiThreadedDLL'
        CMAKE_RELWITHDEBINFO_POSTFIX = ''
        CMAKE_FIND_USE_PACKAGE_REGISTRY = 'OFF'
        CMAKE_FIND_USE_SYSTEM_PACKAGE_REGISTRY = 'OFF'
        DYNAMIC_OPENSCENEGRAPH = 'ON'
        DYNAMIC_OPENTHREADS = 'ON'
        BUILD_OSG_APPLICATIONS = 'OFF'
        BUILD_OSG_EXAMPLES = 'OFF'
        BUILD_DOCUMENTATION = 'OFF'
        BUILD_OSG_PLUGIN_OSGA = 'ON'
        CURL_LIBRARY = "$InstallDir/lib/libcurl_imp.lib"
        CURL_INCLUDE_DIR = "$InstallDir/include"
        CURL_IS_STATIC = 'OFF'
        # 旧版 OSG 使用单数 TIFF 变量，兼容新版 CMake package
        TIFF_LIBRARY = "$InstallDir/lib/tiff.lib"
        TIFF_INCLUDE_DIR = "$InstallDir/include"
        GIFLIB_LIBRARY = "$InstallDir/lib/giflib.lib"
        GIFLIB_INCLUDE_DIR = "$InstallDir/include"
    }
    # 关闭不需要的可选 SDK 探测，包括不兼容的旧 OpenEXR 接口
    foreach ($package in @('ilmbase','OpenEXR','Inventor','Jasper','OpenCascade','COLLADA','FBX','GDAL','GTA','LibVNCServer','DCMTK','FFmpeg','GStreamer','GLIB','DirectShow','SDL2','SDL','Poppler-glib','RSVG','GtkGl','DirectInput','NVTT','Asio','ZeroConf','LIBLAS','Lua52','Lua51','FLTK','FOX','wxWidgets')) {
        $CMakeCacheVariables["CMAKE_DISABLE_FIND_PACKAGE_$package"] = 'ON'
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
        -PreserveSource $true `
        -Librarys $Librarys
} finally { Pop-Location }