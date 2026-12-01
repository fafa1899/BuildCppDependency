#!/bin/bash

# 构建 librttopo。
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

exec ./autotools-build.sh -name librttopo-1.1.0 -installdir "$InstallDir" "${common_args[@]}" \
    -requiredlibs geos -- "--with-geosconfig=$InstallDir/bin/geos-config" \
    "CPPFLAGS=-I$InstallDir/include ${CPPFLAGS:-}" \
    "LDFLAGS=-Wl,-rpath,$InstallDir/lib ${LDFLAGS:-}"
