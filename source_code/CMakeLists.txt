cmake_minimum_required(VERSION 3.21)

# Compilers and PATH are provided by CMakePresets.json (build_tools submodule),
# never hard-coded here. Setting CMAKE_CXX_COMPILER after project() has no effect.
project(CPP_Primer LANGUAGES CXX)

# C++ Primer, 5th edition targets C++11.
set(CMAKE_CXX_STANDARD 11)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# Single-config generators (Ninja, Makefiles) need a build type.
if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
    message(STATUS "CMAKE_BUILD_TYPE not set, defaulting to Debug")
    set(CMAKE_BUILD_TYPE Debug CACHE STRING "Build type" FORCE)
endif()

message(STATUS "Compiler  : ${CMAKE_CXX_COMPILER} (${CMAKE_CXX_COMPILER_ID} ${CMAKE_CXX_COMPILER_VERSION})")
message(STATUS "Build type: ${CMAKE_BUILD_TYPE}")

# Binaries go into the build tree (build/<preset>/bin/<Exercise>/), not the source tree.
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")

# Layout expected for every exercise:
#   source_code/Exercise_NN/inc/*.h|*.hpp
#   source_code/Exercise_NN/src/*.cpp|*.cc|*.cxx
function(add_exercise name)
    set(ex_dir "${CMAKE_CURRENT_SOURCE_DIR}/${name}")

    file(GLOB_RECURSE ex_sources CONFIGURE_DEPENDS
        "${ex_dir}/src/*.cpp"
        "${ex_dir}/src/*.cc"
        "${ex_dir}/src/*.cxx"
    )
    if(NOT ex_sources)
        message(STATUS "Skipping ${name}: no C++ sources in ${ex_dir}/src")
        return()
    endif()

    add_executable(${name} ${ex_sources})
    target_include_directories(${name} PRIVATE "${ex_dir}/inc")

    if(CMAKE_CXX_COMPILER_ID MATCHES "GNU|Clang")
        target_compile_options(${name} PRIVATE -Wall -Wextra -Wpedantic)
    endif()

    set_target_properties(${name} PROPERTIES
        RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin/${name}")

    message(STATUS "Exercise registered: ${name}")
endfunction()

# Register every Exercise_* folder. Build one with:  cmake --build <dir> --target Exercise_02
file(GLOB exercise_dirs LIST_DIRECTORIES true
    RELATIVE "${CMAKE_CURRENT_SOURCE_DIR}"
    CONFIGURE_DEPENDS
    "${CMAKE_CURRENT_SOURCE_DIR}/Exercise_*")
list(SORT exercise_dirs)

foreach(dir IN LISTS exercise_dirs)
    if(IS_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/${dir}")
        add_exercise(${dir})
    endif()
endforeach()
