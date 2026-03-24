# CLAUDE.md — Instructions for Claude Code

This file tells Claude how to work effectively in this C/C++ project.

---

## Project layout

```
.
├── CMakeLists.txt          # Root CMake (project settings, options, subdirs)
├── Makefile                # Convenience wrapper — use this for day-to-day work
├── src/
│   ├── CMakeLists.txt      # Library (mylib) + executable (myapp) targets
│   ├── main.c              # Entry point
│   └── mylib.c             # Library implementation
├── include/
│   └── mylib.h             # Public API (extern "C" guarded, C/C++ compatible)
├── tests/
│   ├── CMakeLists.txt      # CTest targets (add_unit_test macro)
│   └── test_mylib.c        # Self-contained test runner (no external framework)
├── lib/                    # Third-party libraries (add as subdirs or copy here)
├── docs/                   # Documentation
├── scripts/
│   └── build.sh            # Full configure + build script with flags
├── .clang-format           # LLVM-based, 4-space indent, Allman braces, 100 col
└── .clang-tidy             # bugprone + cert + modernize + readability checks
```

---

## Build commands

| Task | Command |
|------|---------|
| Configure + build (Debug) | `make` |
| Build only (after configure) | `make build` |
| Release build | `make release` |
| Run executable | `make run` |
| Run tests | `make test` |
| Build with ASAN | `make asan` |
| Remove build dir | `make clean` |
| Format sources | `make format` |
| Run clang-tidy | `make tidy` |

Using the build script directly:

```bash
./scripts/build.sh                        # Debug build
./scripts/build.sh --type Release         # Release build
./scripts/build.sh --asan --run           # ASAN + run myapp
./scripts/build.sh --clean --type Debug   # Clean + Debug rebuild
```

CMake directly:

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Debug -DBUILD_TESTS=ON
cmake --build build --parallel
cd build && ctest --output-on-failure
```

---

## CMake options

| Option | Default | Description |
|--------|---------|-------------|
| `BUILD_TESTS` | `ON` | Build the test suite |
| `BUILD_EXAMPLES` | `OFF` | Build example programs |
| `ENABLE_ASAN` | `OFF` | AddressSanitizer |
| `ENABLE_UBSAN` | `OFF` | UndefinedBehaviorSanitizer |

---

## Adding new source files

1. Add the `.c`/`.cpp` file to `src/`.
2. Add it to the appropriate target in `src/CMakeLists.txt`.
3. Add a corresponding header to `include/` if it is part of the public API.

## Adding new tests

1. Create `tests/test_<name>.c`.
2. Add a line to `tests/CMakeLists.txt`:
   ```cmake
   add_unit_test(NAME test_<name> SOURCES test_<name>.c)
   ```
3. Run `make test`.

## Adding a third-party library

- **Header-only**: copy to `lib/<libname>/` and add an `INTERFACE` target in the root `CMakeLists.txt`.
- **Source library**: add as a git submodule under `lib/<libname>/` and use `add_subdirectory(lib/<libname>)`.
- **System library**: use `find_package(...)` and link with `target_link_libraries`.

---

## Code style

- **C standard**: C11 (`-std=c11`). No GNU extensions (`-std=gnu11`).
- **C++ standard**: C++17 (`-std=c++17`). No GNU extensions.
- **Formatting**: LLVM-based, 4-space indent, Allman braces, 100-column limit.
  Run `make format` before committing.
- **Naming** (enforced by clang-tidy):
  - Functions, variables, parameters: `snake_case`
  - Structs, classes: `PascalCase`
  - Constants, macros: `UPPER_CASE`
  - Namespaces: `lower_case`
- **Headers**: Always use include guards (`#ifndef FOO_H / #define FOO_H / #endif`).
  Use `extern "C"` guards for headers shared between C and C++.
- **No magic numbers**: define named constants.
- **No global variables** unless truly necessary.

---

## Warnings treated as guidelines

The project enables `-Wall -Wextra -Wpedantic -Wconversion -Wshadow`.
Fix all warnings before merging. Suppress only with a comment explaining why.

---

## Sanitizers

For memory and UB checks during development:

```bash
make asan
make test   # tests run under ASAN automatically via CTest
```

---

## compile_commands.json

CMake emits `build/compile_commands.json` (via `CMAKE_EXPORT_COMPILE_COMMANDS=ON`).
Symlink it to the project root for clangd / LSP integration:

```bash
ln -sf build/compile_commands.json compile_commands.json
```
