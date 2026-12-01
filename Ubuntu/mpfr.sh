#!/bin/bash

# 使用仓库内的源码构建 MPFR。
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
exec ./autotools-build.sh -name "mpfr-4.2.2" -installdir "$InstallDir" "${common_args[@]}" \
    -requiredlibs "gmp" -- "--with-gmp=$InstallDir" --enable-thread-safe
