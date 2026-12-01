#!/bin/bash

# 构建 libgeotiff。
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

Name="libgeotiff-1.7.4"
CMakeArgs="-DBUILD_SHARED_LIBS=ON -DWITH_TIFF=ON -DWITH_UTILITIES=ON -DWITH_ZLIB=OFF -DWITH_JPEG=OFF -DBUILD_DOC=OFF -DBUILD_MAN=OFF"
CMakeArgs+=" -DCMAKE_INSTALL_LIBDIR=lib -DCMAKE_INSTALL_RPATH=$(printf '%q' '$ORIGIN/../lib')"

exec ./build-common.sh -installdir "$InstallDir" "${common_args[@]}" -source-subdir libgeotiff \
    -requiredlibs "proj libtiff" -- "$Name" "${Name}.zip" "../Source" "./$Name" "$CMakeArgs"
