#!/bin/bash

# 使用仓库内的源码构建 FAISS。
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

Name="faiss-1.14.3"
InstallDir=$(realpath -m -- "$InstallDir") || exit $?
OpenBLAS="$InstallDir/lib/libopenblas.so"
CMakeArgs="-DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=OFF -DFAISS_OPT_LEVEL=generic"
CMakeArgs+=" -DFAISS_ENABLE_GPU=OFF -DFAISS_ENABLE_CUVS=OFF -DFAISS_ENABLE_ROCM=OFF"
CMakeArgs+=" -DFAISS_ENABLE_METAL=OFF -DFAISS_ENABLE_SVS=OFF -DFAISS_ENABLE_MKL=OFF"
CMakeArgs+=" -DFAISS_ENABLE_PYTHON=OFF -DFAISS_ENABLE_C_API=OFF -DFAISS_ENABLE_EXTRAS=OFF"
CMakeArgs+=" -DBLAS_LIBRARIES=$(printf '%q' "$OpenBLAS") -DLAPACK_LIBRARIES=$(printf '%q' "$OpenBLAS")"
CMakeArgs+=" -DCMAKE_INSTALL_LIBDIR=lib -DCMAKE_INSTALL_RPATH=$(printf '%q' '$ORIGIN')"

exec ./build-common.sh -installdir "$InstallDir" "${common_args[@]}" \
    -requiredlibs "OpenBLAS" -- \
    "$Name" "${Name}.zip" "../Source" "./${Name}" "$CMakeArgs"
