cmake_minimum_required(VERSION 3.24)
project(SQLiteShell LANGUAGES C)

find_package(SQLite3 3.46.0 EXACT REQUIRED)
add_executable(sqlite3 ../shell.c)
target_compile_definitions(sqlite3 PRIVATE USE_SYSTEM_SQLITE)
target_link_libraries(sqlite3 PRIVATE SQLite::SQLite3 ${CMAKE_DL_LIBS} m)
set_target_properties(sqlite3 PROPERTIES INSTALL_RPATH "$ORIGIN/../lib")
install(TARGETS sqlite3 RUNTIME DESTINATION bin)
