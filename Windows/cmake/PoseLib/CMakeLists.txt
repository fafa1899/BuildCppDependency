cmake_minimum_required(VERSION 3.18)
project(PoseLibWindowsAdapter LANGUAGES CXX)

add_subdirectory("${CMAKE_CURRENT_SOURCE_DIR}/.." upstream)
set_target_properties(PoseLib PROPERTIES
    COMPILE_PDB_NAME PoseLib
    COMPILE_PDB_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/symbols")

# Static consumers need the compiler PDB next to the installed .lib after cleanup.
if(MSVC)
    install(FILES "${CMAKE_BINARY_DIR}/symbols/$<CONFIG>/PoseLib.pdb"
        DESTINATION lib CONFIGURATIONS Debug RelWithDebInfo)
endif()
