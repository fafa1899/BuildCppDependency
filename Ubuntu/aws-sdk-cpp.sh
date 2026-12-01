#!/bin/bash

# 使用仓库内的源码构建 aws-sdk-cpp。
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

Name="aws-sdk-cpp"
Archive="${Name}.zip"
if [[ ! -f "../Source/$Archive" ]]; then
    Archive="${Name}.7z"
fi
CMakeArgs="-DBUILD_SHARED_LIBS=on -DBUILD_ONLY=s3 -DENABLE_TESTING=OFF -DENFORCE_SUBMODULE_VERSIONS=OFF -DOPENSSL_ROOT_DIR=$(printf '%q' "$(realpath -m -- "$InstallDir")") -DCMAKE_INSTALL_RPATH=$(printf '%q' '$ORIGIN/../lib;$ORIGIN/../lib64')"

exec ./build-common.sh -installdir "$InstallDir" "${common_args[@]}" -requiredlibs "zlib openssl curl" -- \
    "$Name" "$Archive" "../Source" "./$Name" "$CMakeArgs"
