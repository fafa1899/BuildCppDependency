find_package(Git REQUIRED)
get_filename_component(openmvs_source_dir "${CMAKE_CURRENT_SOURCE_DIR}/.." ABSOLUTE)
get_filename_component(openmvs_source_parent "${openmvs_source_dir}" DIRECTORY)

# Treat the extracted source as a standalone tree even inside this repository.
set(openmvs_apply "${CMAKE_COMMAND}" -E env
    "GIT_CEILING_DIRECTORIES=${openmvs_source_parent}" "${GIT_EXECUTABLE}" apply)
foreach(openmvs_patch_name IN ITEMS
    depth-map-cache-keep-requested.patch
    texture-sampling-pixel-type.patch)
    set(openmvs_patch "${CMAKE_CURRENT_LIST_DIR}/${openmvs_patch_name}")
    if(NOT EXISTS "${openmvs_patch}")
        message(FATAL_ERROR "Missing OpenMVS patch: ${openmvs_patch}")
    endif()
    execute_process(
        COMMAND ${openmvs_apply} --reverse --check "${openmvs_patch}"
        WORKING_DIRECTORY "${openmvs_source_dir}"
        RESULT_VARIABLE openmvs_patch_check
        OUTPUT_QUIET ERROR_QUIET)
    if(openmvs_patch_check STREQUAL "0")
        continue()
    endif()
    execute_process(
        COMMAND ${openmvs_apply} --check "${openmvs_patch}"
        WORKING_DIRECTORY "${openmvs_source_dir}"
        COMMAND_ERROR_IS_FATAL ANY)
    execute_process(
        COMMAND ${openmvs_apply} "${openmvs_patch}"
        WORKING_DIRECTORY "${openmvs_source_dir}"
        COMMAND_ERROR_IS_FATAL ANY)
    message(STATUS "Applied OpenMVS patch: ${openmvs_patch_name}")
endforeach()
