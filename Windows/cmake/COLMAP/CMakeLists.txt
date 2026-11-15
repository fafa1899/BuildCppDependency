cmake_minimum_required(VERSION 3.24)
project(COLMAPWindowsAdapter LANGUAGES C CXX)
find_package(CUDAToolkit 13 REQUIRED)
set(CMAKE_COMPILE_PDB_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/symbols")
set(CMAKE_PDB_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/symbols")
add_subdirectory("${CMAKE_CURRENT_SOURCE_DIR}/.." upstream)
if(MSVC)
    # Eigen 3.4 wraps cholmod.h in extern C; load it before that wrapper so
    # CUDA 13 C++ overloads keep their proper language linkage.
    find_path(COLMAP_CHOLMOD_HEADER_DIR cholmod.h PATHS "${CMAKE_INSTALL_PREFIX}/include/suitesparse" NO_DEFAULT_PATH REQUIRED)
    foreach(target colmap_optim colmap_estimators)
        target_compile_options(${target} PRIVATE
            "$<$<COMPILE_LANGUAGE:CXX>:/FI${COLMAP_CHOLMOD_HEADER_DIR}/cholmod.h>")
    endforeach()
    # SiftGPU's MSVC charizing macro requires the legacy preprocessor.
    set_property(SOURCE "${CMAKE_CURRENT_SOURCE_DIR}/../src/thirdparty/SiftGPU/SiftGPU.cpp"
        DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/../src/thirdparty/SiftGPU"
        APPEND PROPERTY COMPILE_OPTIONS /Zc:preprocessor-)
endif()
if(NOT TARGET colmap_main OR NOT CUDA_ENABLED)
    message(FATAL_ERROR "COLMAP executable with CUDA support is required")
endif()
install(DIRECTORY "${CMAKE_BINARY_DIR}/symbols/$<CONFIG>/"
    DESTINATION lib FILES_MATCHING PATTERN "*.pdb")
