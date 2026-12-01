#!/bin/bash

# 使用仓库内的源码构建 Boost。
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

Name="boost-1.89.0"
CMakeArgs="-DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=OFF -DBOOST_ENABLE_MPI=OFF -DBOOST_ENABLE_PYTHON=OFF"
CMakeArgs+=" -DBOOST_IOSTREAMS_ENABLE_ZLIB=ON -DBOOST_IOSTREAMS_ENABLE_ZSTD=ON"
CMakeArgs+=" -DBOOST_IOSTREAMS_ZSTD_TARGET=zstd::libzstd_static"
CMakeArgs+=" -DCMAKE_SHARED_LINKER_FLAGS=-Wl,--exclude-libs,libzstd.a"

exec ./build-common.sh -installdir "$InstallDir" "${common_args[@]}" \
    -requiredlibs "zlib openssl zstd" -- \
    "$Name" "${Name}.7z" "../Source" "./${Name}" "$CMakeArgs"
