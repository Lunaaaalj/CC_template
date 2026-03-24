include(CTest)

# ── Helper macro to register a test executable ────────────────────────────────
# Usage: add_unit_test(NAME test_foo SOURCES test_foo.c)
macro(add_unit_test)
    cmake_parse_arguments(UT "" "NAME" "SOURCES" ${ARGN})

    add_executable(${UT_NAME} ${UT_SOURCES})

    target_include_directories(${UT_NAME}
        PRIVATE
            ${PROJECT_SOURCE_DIR}/include
    )

    target_link_libraries(${UT_NAME}
        PRIVATE
            mylib
            project_warnings
            project_sanitizers
    )

    set_target_properties(${UT_NAME} PROPERTIES
        RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin/tests
    )

    add_test(
        NAME    ${UT_NAME}
        COMMAND ${UT_NAME}
    )
endmacro()

# ── Register tests ────────────────────────────────────────────────────────────
add_unit_test(NAME test_mylib SOURCES test_mylib.c)
