#!/bin/bash

# 使用仓库内的源码构建 OpenEXR。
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

Name="openexr-3.5.3"
CMakeArgs="-DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=OFF -DOPENEXR_INSTALL=ON -DOPENEXR_BUILD_LIBS=ON -DOPENEXR_BUILD_TOOLS=OFF -DOPENEXR_INSTALL_TOOLS=OFF"
CMakeArgs+=" -DOPENEXR_BUILD_EXAMPLES=OFF -DOPENEXR_BUILD_PYTHON=OFF -DOPENEXR_USE_TBB=OFF -DOPENEXR_FORCE_INTERNAL_DEFLATE=ON -DOPENEXR_FORCE_INTERNAL_OPENJPH=ON"
InstallRpath='$ORIGIN/../lib'
CMakeArgs+=" -DCMAKE_INSTALL_LIBDIR=lib -DCMAKE_INSTALL_RPATH=$(printf '%q' "$InstallRpath")"

exec ./build-common.sh -installdir "$InstallDir" "${common_args[@]}" -requiredlibs "Imath" -- \
    "$Name" "${Name}.zip" "../Source" "./${Name}" "$CMakeArgs"
