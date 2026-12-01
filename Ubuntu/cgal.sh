#!/bin/bash

# 使用仓库内的源码构建 CGAL。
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

Name="cgal-6.2.1"
CMakeArgs="-DWITH_CGAL_Qt6=OFF -DWITH_examples=OFF -DWITH_demos=OFF"
CMakeArgs+=" -DBUILD_TESTING=OFF -DCGAL_ENABLE_TESTING=OFF"
CMakeArgs+=" -DCMAKE_FIND_USE_PACKAGE_REGISTRY=OFF -DCMAKE_FIND_USE_SYSTEM_PACKAGE_REGISTRY=OFF"

exec ./build-common.sh -installdir "$InstallDir" "${common_args[@]}" \
    -requiredlibs "boost gmp mpfr" -- \
    "$Name" "${Name}.zip" "../Source" "./${Name}" "$CMakeArgs"
