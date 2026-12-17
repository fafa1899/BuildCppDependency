cmake_minimum_required(VERSION 3.24)
project(OpenMVSWindowsAdapter LANGUAGES CXX)
find_package(CUDAToolkit 13 REQUIRED)
# OpenMVS 2.4 includes the native CGAL 6 AABB headers.
find_package(CGAL 6 CONFIG REQUIRED)
message(STATUS "OpenMVS native CGAL: ${CGAL_VERSION} (${CGAL_DIR})")
include("${OPENMVS_PATCH_DIR}/ApplyPatches.cmake")
add_subdirectory("${CMAKE_CURRENT_SOURCE_DIR}/.." upstream)
get_target_property(mvs_sources MVS SOURCES)
if(NOT mvs_sources MATCHES "\\.cu" OR NOT CMAKE_CUDA_COMPILER)
    message(FATAL_ERROR "OpenMVS CUDA sources must be enabled")
endif()
function(archive_symbols directory)
    get_property(targets DIRECTORY "${directory}" PROPERTY BUILDSYSTEM_TARGETS)
    foreach(target IN LISTS targets)
        get_target_property(type ${target} TYPE)
        if(type MATCHES "^(STATIC_LIBRARY|SHARED_LIBRARY|EXECUTABLE)$")
            set_target_properties(${target} PROPERTIES
                COMPILE_PDB_NAME "OpenMVS_${target}_compile"
                COMPILE_PDB_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/symbols"
                PDB_NAME "OpenMVS_${target}"
                PDB_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/symbols")
        endif()
    endforeach()
    get_property(children DIRECTORY "${directory}" PROPERTY SUBDIRECTORIES)
    foreach(child IN LISTS children)
        archive_symbols("${child}")
    endforeach()
endfunction()
archive_symbols("${CMAKE_CURRENT_SOURCE_DIR}/..")
# Upstream installs root public headers but omits CUDA helper headers needed
# when an application includes the installed PatchMatchCUDA interface.
install(DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/../libs/MVS/CUDA"
    DESTINATION include/OpenMVS/MVS
    FILES_MATCHING PATTERN "*.h" PATTERN "*.hpp" PATTERN "*.inl")
install(DIRECTORY "${CMAKE_BINARY_DIR}/symbols/$<CONFIG>/"
    DESTINATION lib/OpenMVS FILES_MATCHING PATTERN "*.pdb")
if(OPENMVS_SYMBOL_DIR)
    install(DIRECTORY "${CMAKE_BINARY_DIR}/symbols/$<CONFIG>/"
        DESTINATION "${OPENMVS_SYMBOL_DIR}" FILES_MATCHING PATTERN "*.pdb")
endif()
