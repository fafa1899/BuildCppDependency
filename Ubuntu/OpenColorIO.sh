#!/bin/bash

# 使用仓库内的源码构建 OpenColorIO。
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

Name="OpenColorIO-2.6.0"
CMakeArgs="-DBUILD_SHARED_LIBS=ON -DOCIO_BUILD_APPS=OFF -DOCIO_BUILD_TESTS=OFF -DOCIO_BUILD_GPU_TESTS=OFF -DOCIO_BUILD_PYTHON=OFF -DOCIO_BUILD_DOCS=OFF"
CMakeArgs+=" -DOCIO_INSTALL_EXT_PACKAGES=NONE -DOCIO_DIRECTX_ENABLED=OFF -DOCIO_VULKAN_ENABLED=OFF"
InstallRpath='$ORIGIN/../lib'
CMakeArgs+=" -DCMAKE_INSTALL_LIBDIR=lib -DCMAKE_INSTALL_RPATH=$(printf '%q' "$InstallRpath")"

exec ./build-common.sh -installdir "$InstallDir" "${common_args[@]}" -requiredlibs "libexpat yaml-cpp pystring Imath minizip-ng zlib" -- \
    "$Name" "${Name}.zip" "../Source" "./${Name}" "$CMakeArgs"
