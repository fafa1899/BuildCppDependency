#!/bin/bash

# 使用仓库内的源码构建 trantor。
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

Name="trantor-1.5.29"
InstallDir=$(realpath -m -- "$InstallDir") || exit $?
CMakeArgs="-DCMAKE_CXX_STANDARD=17 -DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=OFF -DBUILD_DOC=OFF"
CMakeArgs+=" -DBUILD_C-ARES=ON -DCMAKE_REQUIRE_FIND_PACKAGE_c-ares=ON -DTRANTOR_USE_TLS=openssl -DUSE_SPDLOG=OFF"
CMakeArgs+=" -DOPENSSL_ROOT_DIR=$(printf '%q' "$InstallDir") -DCMAKE_INSTALL_LIBDIR=lib"
CMakeArgs+=" -DCMAKE_INSTALL_RPATH=$(printf '%q' '$ORIGIN/../lib;$ORIGIN/../lib64')"

exec ./build-common.sh -installdir "$InstallDir" "${common_args[@]}" -requiredlibs "openssl c-ares" -- \
    "$Name" "${Name}.zip" "../Source" "./$Name" "$CMakeArgs"
