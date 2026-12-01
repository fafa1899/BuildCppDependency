#!/bin/bash

# 构建 经典 MiniZIP。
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

Name="minizip-1.3.1"
CMakeArgs="-DZLIB_ROOT=$(printf '%q' "$InstallDir")"

exec ./build-common.sh -installdir "$InstallDir" "${common_args[@]}" -requiredlibs zlib \
    -source-tree ./cmake/MiniZIP -- "$Name" "" "" "./$Name" "$CMakeArgs"
