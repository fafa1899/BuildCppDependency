cmake_minimum_required(VERSION 3.16)
project(LibXml2Adapter LANGUAGES C)

add_subdirectory(.. libxml2)

# libxml2 2.14.4 exports Iconv::Iconv as a public dependency of the shared library.
# Resolve it before loading the exported targets.
if(LIBXML2_WITH_ICONV AND BUILD_SHARED_LIBS)
    set(package_config "${CMAKE_CURRENT_BINARY_DIR}/libxml2/libxml2-config.cmake")
    file(READ "${package_config}" package_contents)
    file(WRITE "${package_config}"
        "include(CMakeFindDependencyMacro)\nfind_dependency(Iconv)\n${package_contents}")
endif()
