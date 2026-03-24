cmake_minimum_required(VERSION 3.20)

project(
    MyProject
    VERSION 0.1.0
    DESCRIPTION "A C/C++ project template"
    LANGUAGES C CXX
)

# ── Standard settings ──────────────────────────────────────────────────────────
set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# Default to Debug if no build type is specified
if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
    message(STATUS "Setting build type to 'Debug' as none was specified.")
    set(CMAKE_BUILD_TYPE Debug CACHE STRING "Choose the type of build." FORCE)
    set_property(CACHE CMAKE_BUILD_TYPE PROPERTY STRINGS "Debug" "Release" "MinSizeRel" "RelWithDebInfo")
endif()

# ── Options ────────────────────────────────────────────────────────────────────
option(BUILD_TESTS    "Build the test suite"    ON)
option(BUILD_EXAMPLES "Build example programs"  OFF)
option(ENABLE_ASAN    "Enable AddressSanitizer"  OFF)
option(ENABLE_UBSAN   "Enable UBSanitizer"       OFF)

# ── Compile options (shared interface) ────────────────────────────────────────
add_library(project_warnings INTERFACE)
target_compile_options(project_warnings INTERFACE
    $<$<C_COMPILER_ID:GNU,Clang,AppleClang>:
        -Wall
        -Wextra
        -Wpedantic
        -Wconversion
        -Wshadow
        -Wno-unused-parameter
    >
    $<$<CXX_COMPILER_ID:GNU,Clang,AppleClang>:
        -Wall
        -Wextra
        -Wpedantic
        -Wconversion
        -Wshadow
        -Wno-unused-parameter
    >
    $<$<C_COMPILER_ID:MSVC>:/W4 /WX>
    $<$<CXX_COMPILER_ID:MSVC>:/W4 /WX>
)

# ── Sanitizer support ─────────────────────────────────────────────────────────
add_library(project_sanitizers INTERFACE)
if(ENABLE_ASAN)
    message(STATUS "AddressSanitizer enabled")
    target_compile_options(project_sanitizers INTERFACE -fsanitize=address -fno-omit-frame-pointer)
    target_link_options(project_sanitizers INTERFACE -fsanitize=address)
endif()
if(ENABLE_UBSAN)
    message(STATUS "UBSanitizer enabled")
    target_compile_options(project_sanitizers INTERFACE -fsanitize=undefined)
    target_link_options(project_sanitizers INTERFACE -fsanitize=undefined)
endif()

# ── Export compile commands (for clangd / clang-tidy) ─────────────────────────
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# ── Subdirectories ────────────────────────────────────────────────────────────
add_subdirectory(src)

if(BUILD_TESTS)
    enable_testing()
    add_subdirectory(tests)
endif()

# ── Summary ───────────────────────────────────────────────────────────────────
message(STATUS "")
message(STATUS "──────────────────────────────────────────")
message(STATUS "  ${PROJECT_NAME} ${PROJECT_VERSION}")
message(STATUS "  Build type   : ${CMAKE_BUILD_TYPE}")
message(STATUS "  C standard   : ${CMAKE_C_STANDARD}")
message(STATUS "  C++ standard : ${CMAKE_CXX_STANDARD}")
message(STATUS "  Build tests  : ${BUILD_TESTS}")
message(STATUS "  ASAN         : ${ENABLE_ASAN}")
message(STATUS "  UBSAN        : ${ENABLE_UBSAN}")
message(STATUS "──────────────────────────────────────────")
message(STATUS "")
