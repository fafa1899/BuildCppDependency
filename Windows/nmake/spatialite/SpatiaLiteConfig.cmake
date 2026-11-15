include(CMakeFindDependencyMacro)
find_dependency(SQLite3)
get_filename_component(_SpatiaLite_prefix "${CMAKE_CURRENT_LIST_DIR}/../../.." ABSOLUTE)
if(NOT TARGET SpatiaLite::SpatiaLite)
  add_library(SpatiaLite::SpatiaLite SHARED IMPORTED)
  set_target_properties(SpatiaLite::SpatiaLite PROPERTIES
    IMPORTED_LOCATION "${_SpatiaLite_prefix}/bin/spatialite.dll"
    IMPORTED_IMPLIB "${_SpatiaLite_prefix}/lib/spatialite_i.lib"
    INTERFACE_INCLUDE_DIRECTORIES "${_SpatiaLite_prefix}/include"
    INTERFACE_LINK_LIBRARIES SQLite::SQLite3)
endif()
set(SpatiaLite_VERSION "5.1.0")
unset(_SpatiaLite_prefix)
