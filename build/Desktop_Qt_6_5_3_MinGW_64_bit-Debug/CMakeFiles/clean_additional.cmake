# Additional clean files
cmake_minimum_required(VERSION 3.16)

if("${CONFIG}" STREQUAL "" OR "${CONFIG}" STREQUAL "Debug")
  file(REMOVE_RECURSE
  "CMakeFiles\\appdmi_autogen.dir\\AutogenUsed.txt"
  "CMakeFiles\\appdmi_autogen.dir\\ParseCache.txt"
  "appdmi_autogen"
  )
endif()
