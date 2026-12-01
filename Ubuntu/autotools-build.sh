#!/bin/bash

# 用法: ./autotools-build.sh -name <包名> -installdir <目录>
#       [-source-base <目录>] [-requiredlibs "lib1 lib2"] [-force] [-noclean]
#       [-cmake-package <目录>]
#       [-- <configure 参数>...]
set -euo pipefail

InstallDir=""
SourceBaseDir="../Source"
Name=""
RequiredLibs=""
CMakePackage=""
FORCE=false
NOClean=false

while [[ $# -gt 0 ]]; do
    case "$1" in
        -name|-installdir|-source-base|-requiredlibs|-cmake-package)
            if [[ -z "${2:-}" ]]; then
                echo "错误: $1 缺少参数" >&2
                exit 1
            fi
            case "$1" in
                -name) Name="$2" ;;
                -installdir) InstallDir="$2" ;;
                -source-base) SourceBaseDir="$2" ;;
                -requiredlibs) RequiredLibs="$2" ;;
                -cmake-package) CMakePackage="$2" ;;
            esac
            shift 2
            ;;
        -force) FORCE=true; shift ;;
        -noclean) NOClean=true; shift ;;
        --) shift; break ;;
        *)
            echo "未知参数: $1" >&2
            exit 1
            ;;
    esac
done

if [[ -z "$Name" || -z "$InstallDir" ]]; then
    echo "错误: 必须指定 -name 和 -installdir" >&2
    exit 1
fi

InstallDir=$(realpath -m -- "$InstallDir")
InstallMarker="${InstallDir%/}/installed/${Name}.installed"
if [[ "$FORCE" == false && -f "$InstallMarker" ]]; then
    echo "✅ 库已存在: $InstallMarker，跳过构建 (使用 -force 可强制重建)"
    exit 0
fi

rm -f -- "$InstallMarker"
if [[ -n "$CMakePackage" && ! -d "$CMakePackage" ]]; then
    echo "错误: 找不到 CMake 配置目录: $CMakePackage" >&2
    exit 1
fi
SourceArchive="$SourceBaseDir/$Name.tar.xz"
if [[ ! -f "$SourceArchive" ]]; then
    SourceArchive="$SourceBaseDir/$Name.zip"
fi
if [[ ! -f "$SourceArchive" ]]; then
    echo "错误: 找不到源码包: $SourceBaseDir/$Name.tar.xz 或 $SourceArchive" >&2
    exit 1
fi

if [[ -n "$RequiredLibs" ]]; then
    read -ra dependencies <<< "$RequiredLibs"
    ./build-required.sh -installdir "$InstallDir" "${dependencies[@]}"
fi

# 每次构建解压干净的源码，避免复用已配置的源码或旧安装前缀。
BuildDir=$(mktemp -d "./build-$Name.XXXXXX")
mkdir -p "$BuildDir/source" "$BuildDir/obj"
case "$SourceArchive" in
    *.zip) unzip -q "$SourceArchive" -d "$BuildDir/source" ;;
    *) tar -xf "$SourceArchive" -C "$BuildDir/source" ;;
esac
(
    cd "$BuildDir/obj"
    "../source/$Name/configure" --prefix="$InstallDir" "$@"
    make -j "$(nproc)"
    make install
)

if [[ -n "$CMakePackage" ]]; then
    mkdir -p -- "$InstallDir/lib/cmake"
    cp -a -- "$CMakePackage" "$InstallDir/lib/cmake/"
fi

source ./install-marker.sh
write_install_marker "$InstallMarker" "$Name" Autotools

if [[ "$NOClean" == false ]]; then
    rm -rf -- "$BuildDir"
else
    echo "已保留构建目录: $BuildDir"
fi
