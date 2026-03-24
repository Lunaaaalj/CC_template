# Makefile — convenience wrapper around CMake
# Usage:
#   make                   configure (Debug) + build
#   make release           configure (Release) + build
#   make test              run CTest
#   make clean             remove build/
#   make format            run clang-format on all sources
#   make tidy              run clang-tidy on all sources
#   make asan              build with AddressSanitizer
#   make run               build and run the main executable

BUILD_DIR   := build
BUILD_TYPE  ?= Debug
GENERATOR   ?= $(shell command -v ninja >/dev/null 2>&1 && echo "Ninja" || echo "Unix Makefiles")
CMAKE       := cmake
CLANG_FORMAT := clang-format
CLANG_TIDY   := clang-tidy

# Source globs for formatting / tidy
C_SOURCES   := $(shell find src include tests -name '*.c' -o -name '*.h' 2>/dev/null)
CXX_SOURCES := $(shell find src include tests -name '*.cpp' -o -name '*.hpp' 2>/dev/null)
ALL_SOURCES := $(C_SOURCES) $(CXX_SOURCES)

.PHONY: all configure build release test clean format tidy asan run help

all: build

## Configure + build (Debug)
configure:
	@mkdir -p $(BUILD_DIR)
	$(CMAKE) -S . -B $(BUILD_DIR) \
	    -DCMAKE_BUILD_TYPE=$(BUILD_TYPE) \
	    -DBUILD_TESTS=ON \
	    -G "$(GENERATOR)"

build: configure
	$(CMAKE) --build $(BUILD_DIR) --parallel

## Release build
release:
	@$(MAKE) configure BUILD_TYPE=Release
	$(CMAKE) --build $(BUILD_DIR) --parallel

## Run CTest
test: build
	cd $(BUILD_DIR) && ctest --output-on-failure --parallel 4

## ASAN build
asan:
	@mkdir -p $(BUILD_DIR)
	$(CMAKE) -S . -B $(BUILD_DIR) \
	    -DCMAKE_BUILD_TYPE=Debug \
	    -DBUILD_TESTS=ON \
	    -DENABLE_ASAN=ON \
	    -G "$(GENERATOR)"
	$(CMAKE) --build $(BUILD_DIR) --parallel

## Run the main executable
run: build
	@$(BUILD_DIR)/bin/myapp

## Remove build directory
clean:
	$(CMAKE) --build $(BUILD_DIR) --target clean 2>/dev/null || true
	rm -rf $(BUILD_DIR)

## clang-format (in-place)
format:
	@if [ -z "$(ALL_SOURCES)" ]; then \
	    echo "No source files found."; \
	else \
	    echo "Formatting $(words $(ALL_SOURCES)) file(s)..."; \
	    $(CLANG_FORMAT) -i $(ALL_SOURCES); \
	    echo "Done."; \
	fi

## clang-tidy (requires compile_commands.json — run 'make' first)
tidy: build
	@if [ -z "$(ALL_SOURCES)" ]; then \
	    echo "No source files found."; \
	else \
	    echo "Running clang-tidy on $(words $(ALL_SOURCES)) file(s)..."; \
	    $(CLANG_TIDY) -p $(BUILD_DIR) $(ALL_SOURCES); \
	fi

help:
	@echo ""
	@echo "Available targets:"
	@echo "  all        (default) configure + build in Debug mode"
	@echo "  configure  run cmake configure step"
	@echo "  build      compile the project"
	@echo "  release    configure + build in Release mode"
	@echo "  test       run CTest suite"
	@echo "  asan       build with AddressSanitizer"
	@echo "  run        build and execute myapp"
	@echo "  clean      remove build directory"
	@echo "  format     run clang-format on all sources"
	@echo "  tidy       run clang-tidy on all sources"
	@echo ""
	@echo "Variables:"
	@echo "  BUILD_TYPE  (default: Debug)       e.g. make BUILD_TYPE=Release"
	@echo "  GENERATOR   (auto-detected ninja or make)"
	@echo ""
