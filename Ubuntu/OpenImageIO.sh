#!/bin/bash

# 使用仓库内的源码构建 OpenImageIO。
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

Name="OpenImageIO-3.2.2.0"
CMakeArgs="-DBUILD_SHARED_LIBS=ON -DCMAKE_CXX_STANDARD=17 -DOIIO_BUILD_TOOLS=OFF -DOIIO_BUILD_TESTS=OFF -DBUILD_DOCS=OFF -DINSTALL_DOCS=OFF -DINSTALL_FONTS=OFF"
CMakeArgs+=" -DUSE_PYTHON=OFF -DUSE_QT=OFF -DUSE_OpenCV=OFF -DUSE_OpenVDB=OFF -DUSE_FFmpeg=OFF -DUSE_LibRaw=OFF -DUSE_Libheif=OFF -DUSE_DCMTK=OFF -DUSE_Ptex=OFF"
CMakeArgs+=" -DUSE_OpenJPEG=OFF -DUSE_openjph=OFF -DUSE_JXL=OFF -DUSE_libuhdr=OFF -DUSE_libdeflate=OFF -DUSE_zstd=OFF -DUSE_TBB=OFF -DUSE_Freetype=OFF -DUSE_GIF=OFF -DUSE_WebP=OFF"
CMakeArgs+=" -DOpenImageIO_BUILD_MISSING_DEPS=none -DOpenImageIO_BUILD_LOCAL_DEPS=none"
InstallRpath='$ORIGIN/../lib'
CMakeArgs+=" -DCMAKE_INSTALL_LIBDIR=lib -DCMAKE_INSTALL_RPATH=$(printf '%q' "$InstallRpath")"

exec ./build-common.sh -installdir "$InstallDir" "${common_args[@]}" -requiredlibs "OpenColorIO OpenEXR Imath fmt robin-map zlib libjpeg libtiff libpng" -- \
    "$Name" "${Name}.zip" "../Source" "./${Name}" "$CMakeArgs"
