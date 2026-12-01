# OpenCV can otherwise configure successfully with its FFmpeg backend disabled.
function(require_opencv_ffmpeg)
    if(NOT HAVE_opencv_videoio OR NOT HAVE_FFMPEG)
        message(FATAL_ERROR "OpenCV videoio requires the system FFmpeg development libraries")
    endif()
    install(FILES "${CMAKE_CURRENT_FUNCTION_LIST_DIR}/../../../Windows/cmake/opencv/OpenCVWorldConfigurations.cmake"
            DESTINATION "${OPENCV_CONFIG_INSTALL_PATH}")
    install(CODE [=[
        file(APPEND "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/opencv4/lib/cmake/opencv4/OpenCVConfig.cmake"
             "\ninclude(\"\${CMAKE_CURRENT_LIST_DIR}/OpenCVWorldConfigurations.cmake\")\n")
    ]=])
endfunction()
cmake_language(DEFER CALL require_opencv_ffmpeg)
