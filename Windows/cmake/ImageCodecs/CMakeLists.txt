cmake_minimum_required(VERSION 3.24)
project(ImageCodecWindowsAdapter VERSION ${DEPENDENCY_VERSION} LANGUAGES C CXX)
add_subdirectory("${CMAKE_CURRENT_SOURCE_DIR}/.." upstream)

# Give each compiler/linker PDB a distinct name and preserve it on install.
function(archive_target_symbols directory)
    get_property(targets DIRECTORY "${directory}" PROPERTY BUILDSYSTEM_TARGETS)
    foreach(target IN LISTS targets)
        get_target_property(type ${target} TYPE)
        if(type MATCHES "^(STATIC_LIBRARY|SHARED_LIBRARY|EXECUTABLE)$")
            set_target_properties(${target} PROPERTIES
                COMPILE_PDB_NAME "${target}_compile"
                COMPILE_PDB_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/symbols"
                PDB_NAME "${target}"
                PDB_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/symbols")
        endif()
    endforeach()
    get_property(children DIRECTORY "${directory}" PROPERTY SUBDIRECTORIES)
    foreach(child IN LISTS children)
        archive_target_symbols("${child}")
    endforeach()
endfunction()
archive_target_symbols("${CMAKE_CURRENT_SOURCE_DIR}/..")
install(DIRECTORY "${CMAKE_BINARY_DIR}/symbols/$<CONFIG>/"
    DESTINATION lib FILES_MATCHING PATTERN "*.pdb")
if(DEPENDENCY_SYMBOL_DIR)
    install(DIRECTORY "${CMAKE_BINARY_DIR}/symbols/$<CONFIG>/"
        DESTINATION "${DEPENDENCY_SYMBOL_DIR}" FILES_MATCHING PATTERN "*.pdb")
endif()
