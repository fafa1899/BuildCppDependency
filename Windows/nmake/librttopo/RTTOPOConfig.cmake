include(CMakeFindDependencyMacro)
find_dependency(GEOS CONFIG)
get_filename_component(_RTTOPO_prefix "${CMAKE_CURRENT_LIST_DIR}/../../.." ABSOLUTE)
if(NOT TARGET RTTOPO::RTTOPO)
  add_library(RTTOPO::RTTOPO SHARED IMPORTED)
  set_target_properties(RTTOPO::RTTOPO PROPERTIES
    IMPORTED_LOCATION "${_RTTOPO_prefix}/bin/librttopo.dll"
    IMPORTED_IMPLIB "${_RTTOPO_prefix}/lib/librttopo_i.lib"
    INTERFACE_INCLUDE_DIRECTORIES "${_RTTOPO_prefix}/include"
    INTERFACE_LINK_LIBRARIES GEOS::geos_c)
endif()
set(RTTOPO_VERSION "1.1.0")
unset(_RTTOPO_prefix)
