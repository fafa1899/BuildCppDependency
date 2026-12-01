#!/bin/bash

# 使用仓库内的源码构建 SpatiaLite。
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
HttpCompatibilityHeader=$(realpath -- ../Windows/nmake/spatialite/http-disabled.h) || exit $?

# 与 Windows 配方共用 libxml2 的 HTTP 兼容头，Iconv 由 Ubuntu 的 glibc 提供。
export PKG_CONFIG_PATH="$InstallDir/lib/pkgconfig:$InstallDir/share/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
exec ./autotools-build.sh -name libspatialite-5.1.0 -installdir "$InstallDir" "${common_args[@]}" \
    -requiredlibs "sqlite zlib proj geos freexl librttopo libxml2 minizip" -- \
    --disable-examples "--with-geosconfig=$InstallDir/bin/geos-config" \
    "CPPFLAGS=-I$InstallDir/include -I$InstallDir/include/libxml2 -include $HttpCompatibilityHeader ${CPPFLAGS:-}" \
    "LDFLAGS=-L$InstallDir/lib -Wl,-rpath,$InstallDir/lib ${LDFLAGS:-}"
