# yaml-cpp 0.8 exports a namespaced target but keeps a legacy bare library
# variable. Bridge that name so Drogon receives include paths and link metadata.
find_package(yaml-cpp CONFIG REQUIRED)
if(TARGET yaml-cpp::yaml-cpp AND NOT TARGET yaml-cpp)
    add_library(yaml-cpp ALIAS yaml-cpp::yaml-cpp)
endif()
