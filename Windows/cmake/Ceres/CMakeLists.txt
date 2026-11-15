cmake_minimum_required(VERSION 3.24)
project(CeresWindowsAdapter LANGUAGES C CXX)

find_package(CUDAToolkit 13 REQUIRED)
add_subdirectory("${CMAKE_CURRENT_SOURCE_DIR}/.." upstream)

if(NOT TARGET ceres_cuda_kernels)
    message(FATAL_ERROR "Ceres CUDA kernels were not enabled")
endif()
# Ceres 2.2 unconditionally resets CUDA architectures to pre-CUDA-13 defaults.
# Override target properties without modifying upstream source files.
set_target_properties(ceres_cuda_kernels PROPERTIES
    CUDA_ARCHITECTURES "${CERES_CUDA_ARCHITECTURES}"
    CUDA_STANDARD 17 CUDA_STANDARD_REQUIRED ON)
if(MSVC)
    target_compile_options(ceres_cuda_kernels PRIVATE
        "$<$<COMPILE_LANGUAGE:CUDA>:-Xcompiler=/Zc:preprocessor,/utf-8>")
endif()
foreach(target ceres ceres_internal ceres_cuda_kernels)
    set_target_properties(${target} PROPERTIES
        COMPILE_PDB_NAME ${target}
        COMPILE_PDB_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/symbols")
    install(FILES "${CMAKE_BINARY_DIR}/symbols/$<CONFIG>/${target}.pdb"
        DESTINATION lib CONFIGURATIONS RelWithDebInfo)
endforeach()
get_target_property(kernel_arch ceres_cuda_kernels CUDA_ARCHITECTURES)
message(STATUS "Ceres CUDA kernel architectures: ${kernel_arch}")

# Ceres 2.2's bundled finder drops GKlib from static METIS dependencies.
install(FILES "${CMAKE_CURRENT_SOURCE_DIR}/FindMETIS.cmake"
    DESTINATION lib/cmake/Ceres)
