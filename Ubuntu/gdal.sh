#!/bin/bash

# 构建 gdal。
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

Name="gdal-3.10.3"
CMakeArgs="-DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=OFF -DBUILD_PYTHON_BINDINGS=OFF -DBUILD_JAVA_BINDINGS=OFF -DBUILD_CSHARP_BINDINGS=OFF"
CMakeArgs+=" -DGDAL_USE_EXTERNAL_LIBS=OFF -DCMAKE_INSTALL_LIBDIR=lib"
CMakeArgs+=" -DGDAL_USE_CURL=ON -DGDAL_USE_OPENSSL=ON -DGDAL_USE_SPATIALITE=ON -DGDAL_USE_ICONV=ON"
CMakeArgs+=" -DGDAL_USE_ZLIB=ON -DGDAL_USE_JPEG=ON -DGDAL_USE_PNG=ON -DGDAL_USE_GIF=ON -DGDAL_USE_TIFF=ON"
CMakeArgs+=" -DGDAL_USE_GEOTIFF=ON -DGDAL_USE_WEBP=ON -DGDAL_USE_GEOS=ON -DGDAL_USE_SQLITE3=ON"
CMakeArgs+=" -DGDAL_USE_EXPAT=ON -DGDAL_USE_LIBXML2=ON -DGDAL_USE_LERC=OFF -DGDAL_USE_LERC_INTERNAL=OFF"
CMakeArgs+=" -DSPATIALITE_LIBRARY=$(printf '%q' "$InstallDir/lib/libspatialite.so")"
CMakeArgs+=" -DSPATIALITE_INCLUDE_DIR=$(printf '%q' "$InstallDir/include")"
CMakeArgs+=" -DGIF_LIBRARY=$(printf '%q' "$InstallDir/lib/libgiflib.so") -DGIF_INCLUDE_DIR=$(printf '%q' "$InstallDir/include")"
CMakeArgs+=" -DOPENSSL_ROOT_DIR=$(printf '%q' "$InstallDir")"
CMakeArgs+=" -DCMAKE_INSTALL_RPATH=$(printf '%q' '$ORIGIN/../lib;$ORIGIN/../lib64')"

exec ./build-common.sh -installdir "$InstallDir" "${common_args[@]}" \
    -requiredlibs "libgeotiff libwebp spatialite curl" -- "$Name" "${Name}.zip" "../Source" "./$Name" "$CMakeArgs"
