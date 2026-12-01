#!/bin/bash

# 使用仓库内的源码构建 robin-map。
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

Name="robin-map-1.4.1"
CMakeArgs="-DTSL_ROBIN_MAP_ENABLE_INSTALL=ON"

exec ./build-common.sh -installdir "$InstallDir" "${common_args[@]}" -- \
    "$Name" "${Name}.zip" "../Source" "./${Name}" "$CMakeArgs"
