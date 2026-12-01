#!/bin/bash

# 使用仓库内的源码构建 nanoflann。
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

Name="nanoflann-2.0.2"
CMakeArgs="-DBUILD_TESTING=OFF -DNANOFLANN_BUILD_TESTS=OFF -DNANOFLANN_BUILD_EXAMPLES=OFF -DCMAKE_EXPORT_NO_PACKAGE_REGISTRY=ON"

exec ./build-common.sh -installdir "$InstallDir" "${common_args[@]}" -- \
    "$Name" "${Name}.zip" "../Source" "./${Name}" "$CMakeArgs"
