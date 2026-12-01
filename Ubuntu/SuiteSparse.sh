#!/bin/bash

# 使用仓库内的源码构建 SuiteSparse。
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

Name="SuiteSparse-7.11.0"
CMakeArgs='-DSUITESPARSE_REQUIRE_BLAS=ON -DSUITESPARSE_USE_64BIT_BLAS=OFF -DBUILD_TESTING=OFF -DBUILD_STATIC_LIBS=OFF -DBUILD_SHARED_LIBS=ON -DSUITESPARSE_USE_FORTRAN=ON -DSUITESPARSE_C_TO_FORTRAN="(name,NAME) name##_"'
CMakeArgs+=" -DBLA_VENDOR=OpenBLAS"
# CUDA 13 不再支持 SuiteSparse 默认架构中的 sm_52。
CMakeArgs+=" -DSUITESPARSE_CUDA_ARCHITECTURES=$(printf '%q' "${CERES_CUDA_ARCHITECTURES:-89}")"
exec ./build-common.sh -installdir "$InstallDir" "${common_args[@]}" -requiredlibs "OpenBLAS gmp mpfr" -- \
    "$Name" "${Name}.zip" "../Source" "./${Name}" "$CMakeArgs"
