# Fail configuration rather than silently installing a CPU-only OpenCV.
function(require_opencv_cuda)
  if(NOT HAVE_CUDA OR NOT HAVE_opencv_cudaarithm OR NOT HAVE_opencv_cudawarping)
    message(FATAL_ERROR "Requested CUDA OpenCV modules are unavailable; refusing CPU-only installation")
  endif()
  if(NOT HAVE_opencv_videoio OR NOT HAVE_FFMPEG)
    message(FATAL_ERROR "Requested OpenCV videoio/FFmpeg backend is unavailable; refusing installation")
  endif()
  install(FILES "${CMAKE_CURRENT_FUNCTION_LIST_DIR}/OpenCVWorldConfigurations.cmake"
          DESTINATION opencv4/lib/cmake/opencv4)
  # Register after upstream install rules, before the common script writes its marker.
  install(CODE [=[
    file(APPEND "${CMAKE_INSTALL_PREFIX}/opencv4/lib/cmake/opencv4/OpenCVConfig.cmake"
      "\ninclude(\"\${CMAKE_CURRENT_LIST_DIR}/OpenCVWorldConfigurations.cmake\")\n")
  ]=])
endfunction()
cmake_language(DEFER CALL require_opencv_cuda)
