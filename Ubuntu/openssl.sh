#!/bin/bash

# 使用仓库内的源码构建 OpenSSL。
InstallDir=""
Force=false
NoClean=false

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
        -force) Force=true; shift ;;
        -noclean) NoClean=true; shift ;;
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

set -euo pipefail

Name="openssl-openssl-3.4.0"
InstallDir=$(realpath -m -- "$InstallDir")
source ./install-marker.sh
InstallMarker="$InstallDir/installed/$Name.installed"
if [[ "$Force" == false && -f "$InstallMarker" ]]; then
    echo "✅ 库已存在: $InstallMarker，跳过构建 (使用 -force 可强制重建)"
    exit 0
fi
rm -f -- "$InstallMarker"

BuildDir=$(mktemp -d "./build-$Name.XXXXXX")
unzip -q "../Source/$Name.zip" -d "$BuildDir"
mkdir "$BuildDir/obj"
(
    cd "$BuildDir/obj"
    "../$Name/Configure" --prefix="$InstallDir" --libdir=lib64 \
        --openssldir="$InstallDir/$Name" --release no-tests
    make -j "${CMAKE_BUILD_PARALLEL_LEVEL:-$(nproc)}"
    make install
)
write_install_marker "$InstallMarker" "$Name" Configure

if [[ "$NoClean" == true ]]; then
    echo "已保留构建目录: $BuildDir"
else
    rm -rf -- "$BuildDir"
fi
