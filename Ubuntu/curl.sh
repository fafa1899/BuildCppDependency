#!/bin/bash

# 使用仓库内的源码构建 curl。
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

Name="curl-curl-8_14_1"
InstallDir=$(realpath -m -- "$InstallDir") || exit $?
CMakeArgs="-DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=OFF -DBUILD_EXAMPLES=OFF"
CMakeArgs+=" -DBUILD_LIBCURL_DOCS=OFF -DBUILD_MISC_DOCS=OFF -DENABLE_CURL_MANUAL=OFF"
CMakeArgs+=" -DCURL_USE_OPENSSL=ON -DENABLE_ARES=ON -DCURL_ZLIB=ON"
CMakeArgs+=" -DCURL_USE_LIBPSL=OFF -DCURL_ZSTD=OFF -DCURL_USE_LIBSSH=OFF -DCURL_USE_LIBSSH2=OFF -DCURL_USE_WOLFSSH=OFF"
CMakeArgs+=" -DOPENSSL_ROOT_DIR=$(printf '%q' "$InstallDir")"
CMakeArgs+=" -DCMAKE_PROJECT_CURL_INCLUDE=$(printf '%q' "$PWD/cmake/CURL/configure-linkage.cmake")"
# curl 和 libcurl 优先加载同一安装前缀内的共享库。
InstallRpath='$ORIGIN/../lib;$ORIGIN/../lib64'
CMakeArgs+=" -DCMAKE_INSTALL_RPATH=$(printf '%q' "$InstallRpath")"

exec ./build-common.sh -installdir "$InstallDir" "${common_args[@]}" \
    -requiredlibs "zlib c-ares openssl" -- \
    "$Name" "${Name}.zip" "../Source" "./${Name}" "$CMakeArgs"
