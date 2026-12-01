#!/bin/bash

# 构建 FreeXL。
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

# Ubuntu 的 iconv 和 nl_langinfo 由 glibc 提供。
# 经典 MiniZIP 为静态库，configure 检查其符号时需要显式链接 zlib。
# 隐藏静态 MiniZIP 的符号，避免下游把 FreeXL 误判为 MiniZIP 的提供者。
exec ./autotools-build.sh -name freexl-2.0.0 -installdir "$InstallDir" "${common_args[@]}" \
    -requiredlibs "minizip libexpat" -- --enable-xmldocs \
    "CPPFLAGS=-I$InstallDir/include ${CPPFLAGS:-}" \
    "LDFLAGS=-L$InstallDir/lib -Wl,-rpath,$InstallDir/lib -Wl,--exclude-libs,libminizip.a ${LDFLAGS:-}" \
    "LIBS=-lz ${LIBS:-}"
