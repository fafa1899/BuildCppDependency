cmake_minimum_required(VERSION 3.24)
project(MVE LANGUAGES CXX)
include(GNUInstallDirs)
include(CMakePackageConfigHelpers)
find_package(OpenMP REQUIRED COMPONENTS CXX)
set(CMAKE_CXX_STANDARD 14)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
if(MSVC)
    add_compile_definitions(WIN32_LEAN_AND_MEAN VC_EXTRALEAN NOMINMAX
        _CRT_SECURE_NO_WARNINGS __SSE2__ __SSE3__)
endif()
set(MVE_SOURCE_ROOT "${CMAKE_CURRENT_SOURCE_DIR}/..")
include_directories("${MVE_SOURCE_ROOT}/libs")
# Reuse upstream library definitions without invoking GUI, downloads or DLL copying.
foreach(component IN ITEMS util math mve sfm dmrecon)
    add_subdirectory("${MVE_SOURCE_ROOT}/libs/${component}" "libs/${component}")
endforeach()
foreach(target IN ITEMS mve_util mve_math mve mve_sfm mve_dmrecon)
    target_include_directories(${target} PUBLIC
        $<BUILD_INTERFACE:${MVE_SOURCE_ROOT}/libs>
        $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}/MVE>)
    target_link_libraries(${target} PUBLIC OpenMP::OpenMP_CXX)
    set_target_properties(${target} PROPERTIES
        COMPILE_PDB_NAME ${target}
        COMPILE_PDB_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/symbols")
    install(TARGETS ${target} EXPORT MVETargets ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR})
endforeach()
foreach(component IN ITEMS util math mve sfm dmrecon)
    install(DIRECTORY "${MVE_SOURCE_ROOT}/libs/${component}/"
        DESTINATION "${CMAKE_INSTALL_INCLUDEDIR}/MVE/${component}"
        FILES_MATCHING PATTERN "*.h" PATTERN "*.hpp" PATTERN "*.inl")
endforeach()
configure_package_config_file("${CMAKE_CURRENT_SOURCE_DIR}/MVEConfig.cmake.in"
    "${CMAKE_CURRENT_BINARY_DIR}/MVEConfig.cmake"
    INSTALL_DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/MVE")
install(FILES "${CMAKE_CURRENT_BINARY_DIR}/MVEConfig.cmake"
    DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/MVE")
install(EXPORT MVETargets NAMESPACE MVE:: DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/MVE")
# MSVC resolves static-library compiler PDBs beside the installed .lib files.
# The PowerShell common script also archives these files in SymbolDir.
if(MSVC)
    install(DIRECTORY "${CMAKE_BINARY_DIR}/symbols/$<CONFIG>/"
        DESTINATION "${CMAKE_INSTALL_LIBDIR}" FILES_MATCHING PATTERN "*.pdb")
endif()
install(FILES "${MVE_SOURCE_ROOT}/LICENSE.txt" DESTINATION "${CMAKE_INSTALL_DATADIR}/MVE")
