cmake_minimum_required(VERSION 3.10)
project(SQLiteLibrary LANGUAGES C CXX)

add_subdirectory(.. sqlite)

file(STRINGS "${CMAKE_CURRENT_SOURCE_DIR}/../include/sqlite3.h" sqlite_version_define
    REGEX "^#define[ \t]+SQLITE_VERSION[ \t]+")
if(NOT sqlite_version_define MATCHES "\"([0-9]+\\.[0-9]+\\.[0-9]+)\"")
    message(FATAL_ERROR "Could not determine the SQLite version from sqlite3.h")
endif()
set(SQLITE_VERSION "${CMAKE_MATCH_1}")

configure_file(sqlite3.pc.cmake.in sqlite3.pc @ONLY)
install(FILES "${CMAKE_CURRENT_BINARY_DIR}/sqlite3.pc" DESTINATION lib/pkgconfig)
