cmake_minimum_required(VERSION 3.24)
project(VCGlibWindowsInstall VERSION 2025.7 LANGUAGES CXX)
include(GNUInstallDirs)
include(CMakePackageConfigHelpers)
find_package(Eigen3 3.4 CONFIG REQUIRED)

# Upstream's CMake project has no install rules. Export the header-only
# library with its external Eigen dependency, without bundling another Eigen.
set(vcg_source "${CMAKE_CURRENT_SOURCE_DIR}/..")
if(NOT EXISTS "${vcg_source}/vcg/complex/complex.h")
    message(FATAL_ERROR "VCGlib source headers are missing")
endif()
add_library(vcglib INTERFACE)
add_library(vcglib::vcglib ALIAS vcglib)
target_include_directories(vcglib INTERFACE
    "$<BUILD_INTERFACE:${vcg_source}>"
    "$<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>")
target_link_libraries(vcglib INTERFACE Eigen3::Eigen)
target_compile_features(vcglib INTERFACE cxx_std_11)
install(DIRECTORY "${vcg_source}/vcg" "${vcg_source}/wrap"
    DESTINATION "${CMAKE_INSTALL_INCLUDEDIR}")
install(FILES "${vcg_source}/LICENSE.txt" DESTINATION "${CMAKE_INSTALL_DATADIR}/vcglib")
install(TARGETS vcglib EXPORT vcglibTargets)
install(EXPORT vcglibTargets NAMESPACE vcglib:: DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/vcglib")
configure_package_config_file("${CMAKE_CURRENT_SOURCE_DIR}/vcglibConfig.cmake.in"
    "${CMAKE_CURRENT_BINARY_DIR}/vcglibConfig.cmake"
    INSTALL_DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/vcglib")
write_basic_package_version_file("${CMAKE_CURRENT_BINARY_DIR}/vcglibConfigVersion.cmake"
    VERSION ${PROJECT_VERSION} COMPATIBILITY ExactVersion ARCH_INDEPENDENT)
install(FILES "${CMAKE_CURRENT_BINARY_DIR}/vcglibConfig.cmake"
    "${CMAKE_CURRENT_BINARY_DIR}/vcglibConfigVersion.cmake"
    DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/vcglib")
