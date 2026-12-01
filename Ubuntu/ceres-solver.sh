#!/bin/bash

# 使用仓库内的源码构建支持 CUDA 的 Ceres Solver。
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

Name="ceres-solver-2.2.0"
CudaToolkitRoot="${CUDA_PATH:-}"
if [[ -z "$CudaToolkitRoot" ]]; then
    Nvcc=$(command -v nvcc || true)
    Nvcc="${Nvcc:-/usr/local/cuda/bin/nvcc}"
    CudaToolkitRoot=$(dirname "$(dirname "$(realpath -m "$Nvcc")")")
fi

CudaArchitectures="${CERES_CUDA_ARCHITECTURES:-89}"
AdapterPath="$(pwd)/cmake/Ceres/configure-cuda.cmake"
CMakeArgs="-DBUILD_TESTING=OFF -DBUILD_EXAMPLES=OFF -DBUILD_BENCHMARKS=OFF -DBUILD_DOCUMENTATION=OFF"
CMakeArgs+=" -DBUILD_SHARED_LIBS=OFF -DUSE_CUDA=ON -DSUITESPARSE=ON -DLAPACK=ON"
CMakeArgs+=" -DGFLAGS_USE_TARGET_NAMESPACE=OFF -DCMAKE_DISABLE_FIND_PACKAGE_TBB=ON"
CMakeArgs+=" -DBLA_VENDOR=OpenBLAS -DBLA_SIZEOF_INTEGER=4"
CMakeArgs+=" -DCUDAToolkit_ROOT=$(printf '%q' "$CudaToolkitRoot")"
CMakeArgs+=" -DCMAKE_CUDA_COMPILER=$(printf '%q' "$CudaToolkitRoot/bin/nvcc")"
CMakeArgs+=" -DCMAKE_CUDA_ARCHITECTURES=$(printf '%q' "$CudaArchitectures")"
CMakeArgs+=" -DCERES_CUDA_ARCHITECTURES=$(printf '%q' "$CudaArchitectures")"
CMakeArgs+=" -DCMAKE_PROJECT_Ceres_INCLUDE=$(printf '%q' "$AdapterPath")"

exec ./build-common.sh -installdir "$InstallDir" "${common_args[@]}" \
    -requiredlibs "eigen gflags glog OpenBLAS SuiteSparse" -- \
    "$Name" "${Name}.zip" "../Source" "./${Name}" "$CMakeArgs"
