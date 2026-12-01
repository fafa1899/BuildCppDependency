#!/bin/bash

# 使用仓库内的源码构建 支持系统 FFmpeg 的 OpenCV。
InstallDir=""
common_args=()

while [[ $# -gt 0 ]]; do
    case "$1" in
        -installdir)
            if [[ -z "${2:-}" ]]; then
                echo "错误: -installdir 缺少参数" >&2
                exit 1
            fi
            InstallDir="$2"
            shift 2
            ;;
        -force|-noclean)
            common_args+=("$1")
            shift
            ;;
        *)
            echo "未知参数: $1" >&2
            exit 1
            ;;
    esac
done

if [[ -z "$InstallDir" ]]; then
    echo "错误: 必须指定 -installdir 参数" >&2
    exit 1
fi

Name="opencv-4.14.0"
if ! pkg-config --print-errors --exists libavcodec libavformat libavutil libswscale; then
    echo "错误: 缺少 OpenCV videoio 所需的 FFmpeg 开发库" >&2
    exit 1
fi

CMakeArgs="-DBUILD_SHARED_LIBS=ON -DBUILD_opencv_world=ON"
CMakeArgs+=" -DBUILD_LIST=core,imgproc,imgcodecs,videoio,calib3d,features2d,flann,photo,video,world"
CMakeArgs+=" -DBUILD_opencv_videoio=ON -DWITH_FFMPEG=ON -DOPENCV_FFMPEG_SKIP_DOWNLOAD=ON -DWITH_GSTREAMER=OFF"
CMakeArgs+=" -DWITH_CUDA=OFF -DWITH_IPP=OFF -DWITH_ITT=OFF -DWITH_EIGEN=ON -DWITH_LAPACK=OFF"
CMakeArgs+=" -DBUILD_opencv_highgui=OFF -DBUILD_opencv_gapi=OFF -DWITH_ADE=OFF -DWITH_VTK=OFF"
CMakeArgs+=" -DWITH_OPENEXR=OFF -DWITH_OPENJPEG=OFF -DWITH_WEBP=OFF -DWITH_AVIF=OFF -DWITH_JPEGXL=OFF"
CMakeArgs+=" -DBUILD_ZLIB=OFF -DBUILD_JPEG=OFF -DBUILD_PNG=OFF -DBUILD_TIFF=OFF"
CMakeArgs+=" -DBUILD_TESTS=OFF -DBUILD_PERF_TESTS=OFF -DBUILD_EXAMPLES=OFF -DBUILD_DOCS=OFF"
CMakeArgs+=" -DBUILD_opencv_apps=OFF -DBUILD_opencv_python3=OFF -DOPENCV_PYTHON_SKIP_DETECTION=ON -DBUILD_JAVA=OFF"
CMakeArgs+=" -DCMAKE_PROJECT_OpenCV_INCLUDE=$(printf '%q' "$PWD/cmake/OpenCV/require-ffmpeg.cmake")"
CMakeArgs+=" -DCMAKE_CXX_FLAGS_RELWITHDEBINFO=$(printf '%q' '-O2 -g1 -DNDEBUG')"
CMakeArgs+=" -DOPENCV_LIB_INSTALL_PATH=opencv4/lib -DOPENCV_INCLUDE_INSTALL_PATH=opencv4/include/opencv4"
CMakeArgs+=" -DOPENCV_CONFIG_INSTALL_PATH=opencv4/lib/cmake/opencv4 -DOPENCV_OTHER_INSTALL_PATH=opencv4/share"
CMakeArgs+=" -DCMAKE_INSTALL_RPATH=$(printf '%q' '$ORIGIN;$ORIGIN/../../lib')"

exec ./build-common.sh -installdir "$InstallDir" "${common_args[@]}" \
    -requiredlibs "eigen zlib libjpeg libpng libtiff" -- \
    "$Name" "${Name}.zip" "../Source" "./${Name}" "$CMakeArgs"
