#!/bin/bash

# 使用仓库内的源码构建 PROJ。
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

Name="proj-9.4.1"
InstallDir=$(realpath -m -- "$InstallDir") || exit $?
CMakeArgs="-DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=OFF -DENABLE_CURL=OFF -DBUILD_PROJSYNC=OFF"
CMakeArgs+=" -DENABLE_TIFF=ON -DNLOHMANN_JSON_ORIGIN=external"
CMakeArgs+=" -DEXE_SQLITE3=$(printf '%q' "$InstallDir/bin/sqlite3")"
CMakeArgs+=" -DCMAKE_INSTALL_LIBDIR=lib -DCMAKE_INSTALL_RPATH=$(printf '%q' '$ORIGIN/../lib')"

exec ./build-common.sh -installdir "$InstallDir" "${common_args[@]}" -requiredlibs "nlohmann-json sqlite-tools libtiff" -- \
    "$Name" "${Name}.zip" "../Source" "./${Name}" "$CMakeArgs"
