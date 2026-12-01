#!/bin/bash

# 使用仓库内的源码构建 oneTBB。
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

Name="oneTBB-2022.2.0"
CMakeArgs="-DBUILD_SHARED_LIBS=ON -DTBB_TEST=OFF -DTBB_EXAMPLES=OFF -DTBB_STRICT=OFF"
CMakeArgs+=" -DTBB_BUILD=ON -DTBBMALLOC_BUILD=ON -DTBBMALLOC_PROXY_BUILD=ON"
CMakeArgs+=" -DTBB_DISABLE_HWLOC_AUTOMATIC_SEARCH=ON -DCMAKE_INSTALL_LIBDIR=lib -DCMAKE_INSTALL_BINDIR=bin"
exec ./build-common.sh -installdir "$InstallDir" "${common_args[@]}" -- \
    "$Name" "${Name}.zip" "../Source" "./${Name}" "$CMakeArgs"
