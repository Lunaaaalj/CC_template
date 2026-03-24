# ── Library target ─────────────────────────────────────────────────────────────
add_library(mylib STATIC
    mylib.c
)

target_include_directories(mylib
    PUBLIC
        ${PROJECT_SOURCE_DIR}/include
)

target_link_libraries(mylib
    PRIVATE
        project_warnings
        project_sanitizers
)

# ── Executable target ─────────────────────────────────────────────────────────
add_executable(myapp
    main.c
)

target_include_directories(myapp
    PRIVATE
        ${PROJECT_SOURCE_DIR}/include
)

target_link_libraries(myapp
    PRIVATE
        mylib
        project_warnings
        project_sanitizers
)

# Place the binary in the build root for convenience
set_target_properties(myapp PROPERTIES
    RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin
)
