#!/bin/bash

# 构建 libwebp。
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

InstallDir=$(realpath -m -- "$InstallDir") || exit $?

Name="libwebp-1.3.2"
CMakeArgs="-DBUILD_SHARED_LIBS=ON -DWEBP_LINK_STATIC=OFF -DWEBP_BUILD_VWEBP=OFF"
CMakeArgs+=" -DCMAKE_INSTALL_LIBDIR=lib -DCMAKE_INSTALL_RPATH=$(printf '%q' '$ORIGIN/../lib')"
CMakeArgs+=" -DGIF_LIBRARY=$(printf '%q' "$InstallDir/lib/libgiflib.so")"
CMakeArgs+=" -DGIF_INCLUDE_DIR=$(printf '%q' "$InstallDir/include")"

exec ./build-common.sh -installdir "$InstallDir" "${common_args[@]}" \
    -requiredlibs "zlib libpng libjpeg libtiff giflib" -- "$Name" "${Name}.zip" "../Source" "./$Name" "$CMakeArgs"
