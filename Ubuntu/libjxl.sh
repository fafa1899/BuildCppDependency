#!/bin/bash

# 使用仓库内的源码构建 libjxl。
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

Name="libjxl-0.13.0"
export PKG_CONFIG_PATH="${InstallDir%/}/lib/pkgconfig:${InstallDir%/}/share/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
CMakeArgs="-DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=OFF -DJPEGXL_ENABLE_SKCMS=OFF -DJPEGXL_FORCE_SYSTEM_LCMS2=ON -DJPEGXL_FORCE_SYSTEM_HWY=ON -DJPEGXL_FORCE_SYSTEM_BROTLI=ON"
CMakeArgs+=" -DJPEGXL_ENABLE_SJPEG=OFF -DJPEGXL_ENABLE_TOOLS=OFF -DJPEGXL_ENABLE_DEVTOOLS=OFF -DJPEGXL_ENABLE_BENCHMARK=OFF -DJPEGXL_ENABLE_EXAMPLES=OFF"
CMakeArgs+=" -DJPEGXL_ENABLE_DOXYGEN=OFF -DJPEGXL_ENABLE_MANPAGES=OFF -DJPEGXL_ENABLE_JNI=OFF -DJPEGXL_ENABLE_VIEWERS=OFF -DJPEGXL_ENABLE_PLUGINS=OFF -DJPEGXL_ENABLE_FUZZERS=OFF -DJPEGXL_ENABLE_OPENEXR=OFF"
CMakeArgs+=" -DCMAKE_INSTALL_LIBDIR=lib -DCMAKE_INSTALL_RPATH=$(printf '%q' '$ORIGIN')"

exec ./build-common.sh -installdir "$InstallDir" "${common_args[@]}" -requiredlibs "highway brotli lcms2" -- \
    "$Name" "${Name}.zip" "../Source" "./${Name}" "$CMakeArgs"
