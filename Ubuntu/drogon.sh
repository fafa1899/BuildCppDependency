#!/bin/bash

# 使用仓库内的源码构建 drogon。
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

Name="drogon-1.9.14"
CMakeArgs="-DCMAKE_CXX_STANDARD=17 -DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=OFF -DBUILD_DOC=OFF"
CMakeArgs+=" -DUSE_SUBMODULE=OFF -DBUILD_CTL=ON -DBUILD_EXAMPLES=OFF -DUSE_SPDLOG=OFF"
CMakeArgs+=" -DBUILD_ORM=ON -DBUILD_SQLITE=ON -DBUILD_POSTGRESQL=OFF -DBUILD_MYSQL=OFF -DBUILD_REDIS=OFF"
CMakeArgs+=" -DBUILD_BROTLI=ON -DBUILD_YAML_CONFIG=ON -DDROGON_USE_BOOST_UUID=OFF"
CMakeArgs+=" -DCMAKE_REQUIRE_FIND_PACKAGE_Brotli=ON -DCMAKE_REQUIRE_FIND_PACKAGE_SQLite3=ON"
CMakeArgs+=" -DCMAKE_PROJECT_drogon_INCLUDE=$(printf '%q' "$PWD/../Windows/cmake/Drogon/dependencies.cmake")"
CMakeArgs+=" -DCMAKE_INSTALL_LIBDIR=lib -DCMAKE_INSTALL_RPATH=$(printf '%q' '$ORIGIN/../lib')"

exec ./build-common.sh -installdir "$InstallDir" "${common_args[@]}" \
    -requiredlibs "trantor jsoncpp zlib brotli yaml-cpp sqlite" -- \
    "$Name" "${Name}.zip" "../Source" "./$Name" "$CMakeArgs"
