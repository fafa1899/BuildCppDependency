# opencv.ps1
param(
    [string]$Name = "opencv-4.14.0",
    [string]$SourceDir = "../Source",
    [string]$Generator,
    [string]$InstallDir,
    [string]$SymbolDir,
    [bool]$Force = $false,        # 是否强制重新构建
    [bool]$Cleanup = $true,       # 是否在成功后清理源码和构建目录
    [string]$CudaArchitectures = "89",
    [string]$CudaToolkitRoot = $env:CUDA_PATH
)
$ErrorActionPreference = 'Stop'

# 一级依赖；图像编解码库优先从目标前缀查找，不强制重建共享依赖
$Librarys = @("eigen")
$PdbFiles = @("bin/RelWithDebInfo/opencv_world*.pdb")
$ContribName = $Name -replace '^opencv-', 'opencv_contrib-'
$ContribPath = Join-Path $SourceDir $ContribName
$Marker = Join-Path $InstallDir "installed/$Name.installed"
if (-not $Force -and (Test-Path -LiteralPath $Marker)) {
    # CMake 适配层可独立更新，不需要重编译 DLL；二进制仍按安装标记跳过
    $PackageDir = Join-Path $InstallDir 'opencv4/lib/cmake/opencv4'
    if (Test-Path -LiteralPath (Join-Path $PackageDir 'OpenCVWorldConfigurations.cmake')) {
        Copy-Item -LiteralPath "$PSScriptRoot/cmake/opencv/OpenCVWorldConfigurations.cmake" -Destination $PackageDir -Force -ErrorAction Stop
    }
    Write-Output "Library already installed: $Marker"
    $global:LASTEXITCODE = 0
    return
}
if (Test-Path -LiteralPath $Marker) {
    Remove-Item -LiteralPath $Marker -Force -ErrorAction Stop
}
if (-not $CudaToolkitRoot) { throw 'CUDA_PATH is empty; specify -CudaToolkitRoot.' }
$CudaToolkitRoot = (Resolve-Path -LiteralPath $CudaToolkitRoot -ErrorAction Stop).Path.Replace('\', '/')
# 使用随源码归档的 FFmpeg 后端，构建过程无需在线下载。
$FFmpegPath = Join-Path $SourceDir ($Name -replace '^opencv-', 'opencv-ffmpeg-')
$FFmpegHashes = @{
    'opencv_videoio_ffmpeg.dll' = '31968b434799d3dd56969b15aac3efa8'
    'opencv_videoio_ffmpeg_64.dll' = '84757ed0f16ddedce99227529d3165e9'
    'ffmpeg_version.cmake' = 'e09efc33312d1173be8a9446f3b088fe'
}
foreach ($File in $FFmpegHashes.Keys) {
    $FilePath = Join-Path $FFmpegPath $File
    if (-not (Test-Path -LiteralPath $FilePath -PathType Leaf)) {
        throw "Local FFmpeg file not found: $FilePath"
    }
    if ((Get-FileHash -LiteralPath $FilePath -Algorithm MD5).Hash -ne $FFmpegHashes[$File]) {
        throw "Local FFmpeg file hash mismatch: $FilePath"
    }
}
$FFmpegUri = ([Uri]((Resolve-Path -LiteralPath $FFmpegPath).Path.TrimEnd('\', '/') + '/')).AbsoluteUri
if (-not (Test-Path -LiteralPath $ContribPath)) {
    Expand-Archive -LiteralPath (Join-Path $SourceDir "$ContribName.zip") -DestinationPath $SourceDir -ErrorAction Stop
}
$ContribPath = (Resolve-Path -LiteralPath $ContribPath).Path.Replace('\', '/')

# 额外构建参数：共享 world、原生 CUDA、无 GUI 和 DNN
$CMakeCacheVariables = @{
    BUILD_SHARED_LIBS = "ON"
    BUILD_opencv_world = "ON"
    BUILD_LIST = "core,imgproc,imgcodecs,videoio,calib3d,features2d,flann,photo,video,stitching,cudev,cudaarithm,cudafilters,cudaimgproc,cudawarping,cudastereo,cudafeatures2d,world"
    OPENCV_EXTRA_MODULES_PATH = "`"$ContribPath/modules`""
    WITH_CUDA = "ON"
    ENABLE_CUDA_FIRST_CLASS_LANGUAGE = "ON"
    CUDAToolkit_ROOT = "`"$CudaToolkitRoot`""
    CMAKE_CUDA_COMPILER = "`"$CudaToolkitRoot/bin/nvcc.exe`""
    CMAKE_CUDA_ARCHITECTURES = $CudaArchitectures
    CMAKE_CUDA_STANDARD = "17"
    CMAKE_CXX_STANDARD = "17"
    CMAKE_MSVC_RUNTIME_LIBRARY = "MultiThreadedDLL"
    CMAKE_PROJECT_OpenCV_INCLUDE = "`"$($PSScriptRoot.Replace('\','/'))/cmake/opencv/require-cuda.cmake`""
    WITH_CUDNN = "OFF"
    OPENCV_DNN_CUDA = "OFF"
    BUILD_opencv_dnn = "OFF"
    BUILD_opencv_highgui = "OFF"
    BUILD_opencv_videoio = "ON"
    BUILD_opencv_gapi = "OFF"
    WITH_ADE = "OFF"
    WITH_VTK = "OFF"
    CMAKE_POLICY_DEFAULT_CMP0074 = "NEW"
    WITH_CUBLAS = "ON"
    WITH_CUFFT = "ON"
    WITH_NVCUVID = "OFF"
    WITH_NVCUVENC = "OFF"
    WITH_QT = "OFF"
    WITH_WIN32UI = "OFF"
    WITH_OPENGL = "OFF"
    WITH_FFMPEG = "ON"
    OPENCV_FFMPEG_URL = "`"$FFmpegUri`""
    WITH_GSTREAMER = "OFF"
    WITH_MSMF = "OFF"
    WITH_DSHOW = "OFF"
    WITH_GDAL = "OFF"
    WITH_IPP = "OFF"
    WITH_ITT = "OFF"
    WITH_OPENEXR = "OFF"
    WITH_OPENJPEG = "OFF"
    WITH_JASPER = "OFF"
    WITH_WEBP = "OFF"
    WITH_AVIF = "OFF"
    WITH_LAPACK = "OFF"
    WITH_TBB = "OFF"
    BUILD_ZLIB = "OFF"
    BUILD_JPEG = "OFF"
    BUILD_PNG = "OFF"
    BUILD_TIFF = "OFF"
    BUILD_TESTS = "OFF"
    BUILD_PERF_TESTS = "OFF"
    BUILD_EXAMPLES = "OFF"
    BUILD_DOCS = "OFF"
    BUILD_opencv_apps = "OFF"
    BUILD_opencv_python2 = "OFF"
    BUILD_opencv_python3 = "OFF"
    BUILD_JAVA = "OFF"
    BUILD_opencv_java = "OFF"
    OPENCV_PYTHON_SKIP_DETECTION = "ON"
    # OpenCV 3/4 头文件、导入库和 package 分开；版本化 DLL 直接装到公共 bin
    OPENCV_BIN_INSTALL_PATH = "bin"
    OPENCV_LIB_INSTALL_PATH = "opencv4/lib"
    OPENCV_LIB_ARCHIVE_INSTALL_PATH = "opencv4/lib"
    OPENCV_INCLUDE_INSTALL_PATH = "opencv4/include"
    OPENCV_CONFIG_INSTALL_PATH = "opencv4/lib/cmake/opencv4"
    OPENCV_SKIP_CMAKE_ROOT_CONFIG = "ON"
    OPENCV_OTHER_INSTALL_PATH = "opencv4/etc"
    OPENCV_LICENSES_INSTALL_PATH = "opencv4/licenses"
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
    -Librarys $Librarys

# contrib 同样遵循 Cleanup，仅清理本组件的配套源码
if ($Cleanup -and (Test-Path -LiteralPath $ContribPath)) {
    Remove-Item -LiteralPath $ContribPath -Recurse -Force -ErrorAction Stop
}
