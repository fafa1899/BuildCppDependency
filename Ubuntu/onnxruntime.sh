#!/bin/bash
set -euo pipefail

# 安装仓库内的 ONNX Runtime 预编译包。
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

Name="onnxruntime-linux-x64-1.23.2"
InstallDir=$(realpath -m -- "$InstallDir")
InstallMarker="$InstallDir/installed/$Name.installed"
force=false
keep_temp=false
for arg in "${common_args[@]}"; do
    case "$arg" in
        -force) force=true ;;
        -noclean) keep_temp=true ;;
    esac
done

if [[ "$force" == false && -f "$InstallMarker" ]]; then
    echo "✅ 库已存在: $InstallMarker，跳过构建 (使用 -force 可强制重装)"
    exit 0
fi

Archive="../Source/$Name.tgz"
if [[ ! -f "$Archive" ]]; then
    echo "错误: 找不到预编译包: $Archive" >&2
    exit 1
fi

TempDir=$(mktemp -d "./build-$Name.XXXXXX")
if [[ "$keep_temp" == false ]]; then
    trap 'rm -rf -- "$TempDir"' EXIT
else
    echo "保留解压目录: $TempDir"
fi
tar -xzf "$Archive" -C "$TempDir"
Package="$TempDir/$Name"
test -f "$Package/include/onnxruntime_c_api.h"
test -f "$Package/lib/libonnxruntime.so"

# 上游的 pc 文件指向 /usr/local/lib64，预编译包实际安装在 lib。
sed -i 's|^prefix=.*|prefix=${pcfiledir}/../..|; s|^libdir=.*|libdir=${prefix}/lib|' \
    "$Package/lib/pkgconfig/libonnxruntime.pc"

rm -f -- "$InstallMarker"
mkdir -p -- "$InstallDir/include/onnxruntime" "$InstallDir/lib"
cp -a -- "$Package/include/." "$InstallDir/include/onnxruntime/"
cp -a -- "$Package/lib/." "$InstallDir/lib/"
source ./install-marker.sh
write_install_marker "$InstallMarker" "$Name" Prebuilt
