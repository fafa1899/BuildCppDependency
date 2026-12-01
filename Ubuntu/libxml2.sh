#!/bin/bash

# 使用仓库内的源码构建 libxml2。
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

Name="libxml2-v2.14.4"
InstallDir=$(realpath -m -- "$InstallDir") || exit $?
InstallRpath='$ORIGIN/../lib'
CMakeArgs="-DBUILD_SHARED_LIBS=ON -DCMAKE_INSTALL_LIBDIR=lib -DCMAKE_INSTALL_BINDIR=bin"
# Ubuntu 的 Iconv 由 glibc 提供，CMake 会检测系统实现。
CMakeArgs+=" -DLIBXML2_WITH_ZLIB=ON -DLIBXML2_WITH_ICONV=ON"
CMakeArgs+=" -DLIBXML2_WITH_ICU=OFF -DLIBXML2_WITH_LZMA=OFF -DLIBXML2_WITH_HTTP=OFF"
CMakeArgs+=" -DLIBXML2_WITH_PYTHON=OFF -DLIBXML2_WITH_TESTS=OFF -DLIBXML2_WITH_PROGRAMS=ON"
CMakeArgs+=" -DZLIB_ROOT=$(printf '%q' "$InstallDir")"
CMakeArgs+=" -DCMAKE_INSTALL_RPATH=$(printf '%q' "$InstallRpath")"

exec ./build-common.sh -installdir "$InstallDir" "${common_args[@]}" -requiredlibs zlib \
    -cmake-adapter ./cmake/LibXml2/CMakeLists.txt -- \
    "$Name" "${Name}.zip" "../Source" "./${Name}" "$CMakeArgs"
