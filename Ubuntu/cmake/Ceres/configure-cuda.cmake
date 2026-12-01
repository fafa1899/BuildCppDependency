# Ceres 2.2 normally falls back when optional dependencies are missing.
find_package(CUDAToolkit REQUIRED)
set(CMAKE_REQUIRE_FIND_PACKAGE_LAPACK ON)

function(configure_ceres_cuda)
    if(NOT TARGET ceres_cuda_kernels)
        message(FATAL_ERROR "Ceres CUDA kernels were not enabled")
    endif()
    if(NOT SUITESPARSE OR NOT LAPACK)
        message(FATAL_ERROR "Ceres requires SuiteSparse and LAPACK")
    endif()

    # Ceres 2.2 resets the architectures to a list that includes Maxwell.
    set_target_properties(ceres_cuda_kernels PROPERTIES
        CUDA_ARCHITECTURES "${CERES_CUDA_ARCHITECTURES}"
        CUDA_STANDARD 17
        CUDA_STANDARD_REQUIRED ON)
    message(STATUS "Ceres CUDA kernel architectures: ${CERES_CUDA_ARCHITECTURES}")
endfunction()

cmake_language(DEFER CALL configure_ceres_cuda)
