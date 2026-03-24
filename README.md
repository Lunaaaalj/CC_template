# C/C++ Project Template

A minimal, batteries-included CMake template for C11/C++17 projects. Clone it, rename the targets, and start writing code.

## Features

- CMake 3.20+ build system with Debug/Release configurations
- Convenience `Makefile` wrapper for day-to-day commands
- Static analysis via `clang-tidy` (bugprone, cert, modernize, readability)
- Auto-formatting via `clang-format` (LLVM style, 4-space indent, Allman braces, 100-col)
- AddressSanitizer and UndefinedBehaviorSanitizer support
- Self-contained test runner (no external framework required)
- `compile_commands.json` export for clangd/LSP integration

## Requirements

- CMake >= 3.20
- C11-capable compiler (GCC, Clang, MSVC)
- `clang-format` and `clang-tidy` (optional, for formatting/linting)

## Quick start

```bash
git clone <repo-url> myproject
cd myproject
make          # configure + debug build
make run      # run the executable
make test     # run the test suite
```

## Build commands

| Command | Description |
|---------|-------------|
| `make` | Configure + build (Debug) |
| `make build` | Build only (after configure) |
| `make release` | Release build |
| `make run` | Run the executable |
| `make test` | Run tests via CTest |
| `make asan` | Build with AddressSanitizer |
| `make clean` | Remove the build directory |
| `make format` | Auto-format all sources |
| `make tidy` | Run clang-tidy |

Using the build script directly:

```bash
./scripts/build.sh                        # Debug build
./scripts/build.sh --type Release         # Release build
./scripts/build.sh --asan --run           # ASAN build + run
./scripts/build.sh --clean --type Debug   # Clean rebuild
```

## CMake options

| Option | Default | Description |
|--------|---------|-------------|
| `BUILD_TESTS` | `ON` | Build the test suite |
| `BUILD_EXAMPLES` | `OFF` | Build example programs |
| `ENABLE_ASAN` | `OFF` | AddressSanitizer |
| `ENABLE_UBSAN` | `OFF` | UndefinedBehaviorSanitizer |

Pass options at configure time:

```bash
cmake -S . -B build -DENABLE_ASAN=ON -DBUILD_TESTS=ON
cmake --build build --parallel
```

## Project layout

```
.
├── CMakeLists.txt       # Root CMake config
├── Makefile             # Convenience wrapper
├── src/
│   ├── CMakeLists.txt   # Library (mylib) + executable (myapp) targets
│   ├── main.c           # Entry point
│   └── mylib.c          # Library implementation
├── include/
│   └── mylib.h          # Public API (C/C++ compatible)
├── tests/
│   ├── CMakeLists.txt   # CTest targets
│   └── test_mylib.c     # Test runner
├── lib/                 # Third-party libraries
├── docs/                # Documentation
├── scripts/
│   └── build.sh         # Full configure + build script
├── .clang-format        # Formatting rules
└── .clang-tidy          # Static analysis rules
```

## Customizing the template

### Rename the targets

1. Replace `mylib` / `myapp` with your project name in `src/CMakeLists.txt`.
2. Update the `project()` call in the root `CMakeLists.txt`.

### Add source files

1. Add `.c`/`.cpp` files to `src/`.
2. Register them in `src/CMakeLists.txt`.
3. Add public headers to `include/`.

### Add tests

1. Create `tests/test_<name>.c`.
2. Add to `tests/CMakeLists.txt`:
   ```cmake
   add_unit_test(NAME test_<name> SOURCES test_<name>.c)
   ```
3. Run `make test`.

### Add a third-party library

- **Header-only**: copy to `lib/<name>/`, add an `INTERFACE` target in root `CMakeLists.txt`.
- **Source library**: `git submodule add <url> lib/<name>`, then `add_subdirectory(lib/<name>)`.
- **System library**: use `find_package(...)` and `target_link_libraries(...)`.

## LSP / clangd integration

```bash
ln -sf build/compile_commands.json compile_commands.json
```

## Code style

- C11 / C++17, no GNU extensions
- `snake_case` for functions, variables, parameters
- `PascalCase` for structs and classes
- `UPPER_CASE` for constants and macros
- Include guards on all headers; `extern "C"` for C/C++ shared headers
- All warnings (`-Wall -Wextra -Wpedantic -Wconversion -Wshadow`) treated as errors to fix before merging
