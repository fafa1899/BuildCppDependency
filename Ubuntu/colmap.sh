#!/bin/bash

# 使用仓库内的源码构建 支持 CUDA 的 COLMAP。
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

Name="colmap-4.2.1"
CudaToolkitRoot="${CUDA_PATH:-}"
if [[ -z "$CudaToolkitRoot" ]]; then
    Nvcc=$(command -v nvcc || true)
    Nvcc="${Nvcc:-/usr/local/cuda/bin/nvcc}"
    CudaToolkitRoot=$(dirname "$(dirname "$(realpath -m "$Nvcc")")")
fi

CudaArchitectures="${COLMAP_CUDA_ARCHITECTURES:-89}"
CMakeArgs="-DCUDA_ENABLED=ON -DGUI_ENABLED=OFF -DOPENGL_ENABLED=OFF -DMVS_ENABLED=ON -DONNX_ENABLED=OFF"
CMakeArgs+=" -DFETCH_ONNX=OFF -DFETCH_POSELIB=OFF -DFETCH_FAISS=OFF -DTESTS_ENABLED=OFF -DBUILD_SHARED_LIBS=OFF"
CMakeArgs+=" -DCGAL_ENABLED=ON -DDOWNLOAD_ENABLED=ON -DBoost_USE_STATIC_LIBS=OFF -DCGAL_Boost_USE_STATIC_LIBS=OFF"
CMakeArgs+=" -DGFLAGS_USE_TARGET_NAMESPACE=OFF -DCMAKE_DISABLE_FIND_PACKAGE_TBB=ON"
CMakeArgs+=" -DCMAKE_FIND_USE_PACKAGE_REGISTRY=OFF -DCMAKE_FIND_USE_SYSTEM_PACKAGE_REGISTRY=OFF"
CMakeArgs+=" -DBLA_VENDOR=OpenBLAS -DBLA_SIZEOF_INTEGER=4"
CMakeArgs+=" -DCUDAToolkit_ROOT=$(printf '%q' "$CudaToolkitRoot")"
CMakeArgs+=" -DCMAKE_CUDA_COMPILER=$(printf '%q' "$CudaToolkitRoot/bin/nvcc")"
CMakeArgs+=" -DCMAKE_CUDA_ARCHITECTURES=$(printf '%q' "$CudaArchitectures")"
CMakeArgs+=" -DCMAKE_REQUIRE_FIND_PACKAGE_CUDAToolkit=ON -DCMAKE_REQUIRE_FIND_PACKAGE_CURL=ON -DCMAKE_REQUIRE_FIND_PACKAGE_OpenSSL=ON"
# 减少大型 C++ 翻译单元的调试信息开销，保留行号。
CMakeArgs+=" -DCMAKE_CXX_FLAGS_RELWITHDEBINFO=$(printf '%q' '-O2 -g1 -DNDEBUG')"
CMakeArgs+=" -DCMAKE_INSTALL_RPATH=$(printf '%q' '$ORIGIN/../lib;$ORIGIN/../lib64')"
CMakeArgs+=" -DCMAKE_INSTALL_RPATH_USE_LINK_PATH=ON"

exec ./build-common.sh -installdir "$InstallDir" "${common_args[@]}" \
    -requiredlibs "boost eigen OpenImageIO METIS sqlite glew SuiteSparse gflags ceres-solver glog cgal curl openssl PoseLib faiss" -- \
    "$Name" "${Name}.zip" "../Source" "./${Name}" "$CMakeArgs"
