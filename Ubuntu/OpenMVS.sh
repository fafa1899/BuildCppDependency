#!/bin/bash

# 使用仓库内的源码构建 支持 CUDA 的 OpenMVS。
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

Name="openMVS-2.4.0"
InstallDir=$(realpath -m -- "$InstallDir") || exit $?
CudaToolkitRoot="${CUDA_PATH:-}"
if [[ -z "$CudaToolkitRoot" ]]; then
    Nvcc=$(command -v nvcc || true)
    Nvcc="${Nvcc:-/usr/local/cuda/bin/nvcc}"
    CudaToolkitRoot=$(dirname "$(dirname "$(realpath -m "$Nvcc")")")
fi

export PKG_CONFIG_PATH="$InstallDir/lib/pkgconfig:$InstallDir/share/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
CMakeArgs="-DOpenMVS_USE_CUDA=ON -DOpenMVS_MAX_CUDA_COMPATIBILITY=OFF -DOpenMVS_USE_OPENMP=ON"
CMakeArgs+=" -DOpenMVS_BUILD_TOOLS=ON -DOpenMVS_BUILD_VIEWER=OFF -DOpenMVS_USE_PYTHON=OFF"
CMakeArgs+=" -DOpenMVS_USE_BREAKPAD=OFF -DOpenMVS_USE_CERES=OFF -DOpenMVS_ENABLE_TESTS=OFF -DBUILD_SHARED_LIBS=OFF"
CMakeArgs+=" -DBoost_USE_STATIC_LIBS=OFF -DCGAL_Boost_USE_STATIC_LIBS=OFF -DCMAKE_FIND_USE_PACKAGE_REGISTRY=OFF -DCMAKE_FIND_USE_SYSTEM_PACKAGE_REGISTRY=OFF"
CMakeArgs+=" -DOpenCV_DIR=$(printf '%q' "$InstallDir/opencv4/lib/cmake/opencv4")"
CMakeArgs+=" -DCUDAToolkit_ROOT=$(printf '%q' "$CudaToolkitRoot") -DCMAKE_CUDA_COMPILER=$(printf '%q' "$CudaToolkitRoot/bin/nvcc")"
CMakeArgs+=" -DCMAKE_CUDA_ARCHITECTURES=$(printf '%q' "${OPENMVS_CUDA_ARCHITECTURES:-89}")"
CMakeArgs+=" -DCMAKE_CXX_FLAGS_RELWITHDEBINFO=$(printf '%q' '-O2 -g1 -DNDEBUG')"
CMakeArgs+=" -DCMAKE_INSTALL_RPATH_USE_LINK_PATH=ON"
PatchDir=$(realpath -- "../Source/patches/$Name") || exit $?
CMakeArgs+=" -DOPENMVS_PATCH_DIR=$(printf '%q' "$PatchDir")"

exec ./build-common.sh -installdir "$InstallDir" "${common_args[@]}" \
    -cmake-adapter ./cmake/OpenMVS/CMakeLists.txt \
    -requiredlibs "boost eigen opencv nanoflann libpng libjpeg libtiff libjxl cgal vcglib" -- \
    "$Name" "${Name}.zip" "../Source" "./${Name}" "$CMakeArgs"
