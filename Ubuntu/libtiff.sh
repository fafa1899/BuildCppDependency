#!/bin/bash

# 使用仓库内的源码构建 libtiff。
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

Name="tiff-4.6.0t"
CMakeArgs="-DBUILD_SHARED_LIBS=ON -Dzlib=ON -Djpeg=ON"
CMakeArgs+=" -DCMAKE_REQUIRE_FIND_PACKAGE_ZLIB=ON -DCMAKE_REQUIRE_FIND_PACKAGE_JPEG=ON"
CMakeArgs+=" -Dlibdeflate=OFF -Djbig=OFF -Dlzma=OFF -Dlerc=OFF -Dzstd=OFF -Dwebp=OFF"
CMakeArgs+=" -Dtiff-opengl=OFF -Dtiff-docs=OFF -Dtiff-tests=OFF -Dtiff-contrib=OFF"
# 工具和共享库都从安装前缀的 lib 目录加载依赖。
InstallRpath='$ORIGIN/../lib'
CMakeArgs+=" -DCMAKE_INSTALL_LIBDIR=lib -DCMAKE_INSTALL_RPATH=$(printf '%q' "$InstallRpath")"

exec ./build-common.sh -installdir "$InstallDir" "${common_args[@]}" \
    -requiredlibs "zlib libjpeg" -- \
    "$Name" "${Name}.zip" "../Source" "./${Name}" "$CMakeArgs"
