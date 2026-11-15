get_filename_component(_FreeXL_prefix "${CMAKE_CURRENT_LIST_DIR}/../../.." ABSOLUTE)
if(NOT TARGET FreeXL::FreeXL)
  add_library(FreeXL::FreeXL SHARED IMPORTED)
  set_target_properties(FreeXL::FreeXL PROPERTIES
    IMPORTED_LOCATION "${_FreeXL_prefix}/bin/freexl.dll"
    IMPORTED_IMPLIB "${_FreeXL_prefix}/lib/freexl_i.lib"
    INTERFACE_INCLUDE_DIRECTORIES "${_FreeXL_prefix}/include")
endif()
set(FreeXL_VERSION "2.0.0")
unset(_FreeXL_prefix)
