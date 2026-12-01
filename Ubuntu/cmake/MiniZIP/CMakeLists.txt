cmake_minimum_required(VERSION 3.16)
project(MiniZIP VERSION 1.3.1 LANGUAGES C)

find_package(ZLIB REQUIRED)

set(source_dir "${CMAKE_CURRENT_LIST_DIR}/../../../Source/minizip-1.3.1")
add_library(minizip STATIC
    "${source_dir}/ioapi.c"
    "${source_dir}/mztools.c"
    "${source_dir}/unzip.c"
    "${source_dir}/zip.c")
set_target_properties(minizip PROPERTIES POSITION_INDEPENDENT_CODE ON)
target_link_libraries(minizip PUBLIC ZLIB::ZLIB)

install(TARGETS minizip ARCHIVE DESTINATION lib)
install(FILES
    "${source_dir}/crypt.h"
    "${source_dir}/ioapi.h"
    "${source_dir}/mztools.h"
    "${source_dir}/unzip.h"
    "${source_dir}/zip.h"
    DESTINATION include/minizip)
configure_file(minizip.pc.in minizip.pc @ONLY)
install(FILES "${CMAKE_CURRENT_BINARY_DIR}/minizip.pc" DESTINATION lib/pkgconfig)
