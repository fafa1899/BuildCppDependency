cmake_minimum_required(VERSION 3.24)
project(OpenMVSAdapter LANGUAGES CXX CUDA)

find_package(CUDAToolkit REQUIRED)
find_package(CGAL 6 CONFIG REQUIRED)
include("${OPENMVS_PATCH_DIR}/ApplyPatches.cmake")
add_subdirectory(".." upstream)

# OpenMVS resolves JPEG XL archives but leaves shared libraries as bare names.
find_package(PkgConfig REQUIRED)
pkg_check_modules(JXL REQUIRED libjxl)
foreach(property LINK_LIBRARIES INTERFACE_LINK_LIBRARIES)
    get_target_property(io_libraries IO ${property})
    list(TRANSFORM io_libraries REPLACE "^jxl$" "${JXL_LINK_LIBRARIES}")
    set_property(TARGET IO PROPERTY ${property} "${io_libraries}")
endforeach()

get_target_property(mvs_sources MVS SOURCES)
if(NOT mvs_sources MATCHES "\\.cu")
    message(FATAL_ERROR "OpenMVS CUDA sources were not enabled")
endif()

install(DIRECTORY "../libs/MVS/CUDA" DESTINATION include/OpenMVS/MVS
        FILES_MATCHING PATTERN "*.h" PATTERN "*.hpp" PATTERN "*.inl")
