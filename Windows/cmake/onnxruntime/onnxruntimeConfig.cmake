get_filename_component(_ort_prefix "${CMAKE_CURRENT_LIST_DIR}/../../.." ABSOLUTE)
if(NOT EXISTS "${_ort_prefix}/bin/onnxruntime.dll" OR
   NOT EXISTS "${_ort_prefix}/lib/onnxruntime.lib" OR
   NOT EXISTS "${_ort_prefix}/include/onnxruntime/onnxruntime_cxx_api.h")
    set(onnxruntime_FOUND FALSE)
    set(onnxruntime_NOT_FOUND_MESSAGE "Incomplete ONNX Runtime installation")
    return()
endif()
file(STRINGS "${_ort_prefix}/share/onnxruntime/VERSION_NUMBER" onnxruntime_VERSION LIMIT_COUNT 1)
if(NOT TARGET onnxruntime::onnxruntime)
    add_library(onnxruntime::onnxruntime SHARED IMPORTED)
    set_target_properties(onnxruntime::onnxruntime PROPERTIES
        IMPORTED_LOCATION "${_ort_prefix}/bin/onnxruntime.dll"
        IMPORTED_IMPLIB "${_ort_prefix}/lib/onnxruntime.lib"
        INTERFACE_INCLUDE_DIRECTORIES "${_ort_prefix}/include/onnxruntime")
endif()
set(onnxruntime_INCLUDE_DIRS "${_ort_prefix}/include/onnxruntime")
set(onnxruntime_LIBRARIES onnxruntime::onnxruntime)
set(onnxruntime_FOUND TRUE)
unset(_ort_prefix)
