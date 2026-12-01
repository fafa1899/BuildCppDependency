#!/bin/bash

# 构建 pdal。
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

Name="PDAL-2.9.3"
CMakeArgs="-DBUILD_SHARED_LIBS=ON -DWITH_TESTS=OFF -DBUILD_DOCS=OFF -DWITH_GCS=OFF -DWITH_BACKTRACE=OFF"
CMakeArgs+=" -DWITH_LZMA=OFF -DWITH_ZLIB=ON -DWITH_ZSTD=ON -DBUILD_PLUGIN_PGPOINTCLOUD=OFF"
CMakeArgs+=" -DCMAKE_REQUIRE_FIND_PACKAGE_LibXml2=ON -DCMAKE_INSTALL_LIBDIR=lib"
CMakeArgs+=" -DCMAKE_PROJECT_PDAL_INCLUDE=$(printf '%q' "$PWD/../Windows/cmake/PDAL/dependencies.cmake")"

exec ./build-common.sh -installdir "$InstallDir" "${common_args[@]}" \
    -requiredlibs "libgeotiff gdal proj curl zlib zstd libxml2" -- "$Name" "${Name}.zip" "../Source" "./$Name" "$CMakeArgs"
