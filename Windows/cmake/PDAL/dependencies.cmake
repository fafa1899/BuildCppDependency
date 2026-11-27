# PDAL 2.9.3 checks the legacy uppercase result from a lowercase config package.
find_package(zstd CONFIG REQUIRED)
if(zstd_FOUND AND TARGET zstd::libzstd)
    set(ZSTD_FOUND TRUE)
endif()
