#!/usr/bin/env bash
# scripts/build.sh — configure and build the project
#
# Usage:
#   ./scripts/build.sh [options]
#
# Options:
#   -t, --type    <Debug|Release|RelWithDebInfo|MinSizeRel>  (default: Debug)
#   -b, --build   <path>       Build directory                (default: build)
#   -j, --jobs    <N>          Parallel jobs                  (default: nproc)
#   -T, --tests                Enable building tests           (default: ON)
#   --no-tests                 Disable building tests
#   --asan                     Enable AddressSanitizer
#   --ubsan                    Enable UBSanitizer
#   --clean                    Remove build directory first
#   --run                      Run myapp after successful build
#   -h, --help                 Show this help

set -euo pipefail

# ── Defaults ──────────────────────────────────────────────────────────────────
BUILD_TYPE="Debug"
BUILD_DIR="build"
JOBS=$(nproc 2>/dev/null || sysctl -n hw.logicalcpu 2>/dev/null || echo 4)
BUILD_TESTS="ON"
ENABLE_ASAN="OFF"
ENABLE_UBSAN="OFF"
CLEAN=0
RUN=0

# ── Colours ───────────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RESET='\033[0m'

info()    { printf "${CYAN}[build]${RESET}  %s\n" "$*"; }
success() { printf "${GREEN}[build]${RESET}  %s\n" "$*"; }
warn()    { printf "${YELLOW}[build]${RESET}  %s\n" "$*"; }
error()   { printf "${RED}[build]${RESET}  %s\n" "$*" >&2; }

# ── Argument parsing ─────────────────────────────────────────────────────────
while [[ $# -gt 0 ]]; do
    case "$1" in
        -t|--type)        BUILD_TYPE="$2";  shift 2 ;;
        -b|--build)       BUILD_DIR="$2";   shift 2 ;;
        -j|--jobs)        JOBS="$2";        shift 2 ;;
        -T|--tests)       BUILD_TESTS="ON"; shift   ;;
        --no-tests)       BUILD_TESTS="OFF"; shift  ;;
        --asan)           ENABLE_ASAN="ON"; shift   ;;
        --ubsan)          ENABLE_UBSAN="ON"; shift  ;;
        --clean)          CLEAN=1;          shift   ;;
        --run)            RUN=1;            shift   ;;
        -h|--help)
            sed -n '3,30p' "$0"
            exit 0
            ;;
        *)
            error "Unknown option: $1"
            exit 1
            ;;
    esac
done

# ── Locate project root (parent of scripts/) ─────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
BUILD_DIR="${PROJECT_ROOT}/${BUILD_DIR}"

# ── Clean ─────────────────────────────────────────────────────────────────────
if [[ ${CLEAN} -eq 1 ]]; then
    warn "Removing ${BUILD_DIR} ..."
    rm -rf "${BUILD_DIR}"
fi

# ── Detect generator ─────────────────────────────────────────────────────────
if command -v ninja &>/dev/null; then
    GENERATOR="Ninja"
else
    GENERATOR="Unix Makefiles"
fi

# ── Configure ─────────────────────────────────────────────────────────────────
info "Configuring (${BUILD_TYPE}) → ${BUILD_DIR}"
cmake -S "${PROJECT_ROOT}" \
      -B "${BUILD_DIR}"    \
      -G "${GENERATOR}"    \
      -DCMAKE_BUILD_TYPE="${BUILD_TYPE}"   \
      -DBUILD_TESTS="${BUILD_TESTS}"       \
      -DENABLE_ASAN="${ENABLE_ASAN}"       \
      -DENABLE_UBSAN="${ENABLE_UBSAN}"

# ── Build ─────────────────────────────────────────────────────────────────────
info "Building with ${JOBS} job(s) ..."
cmake --build "${BUILD_DIR}" --parallel "${JOBS}"

success "Build complete."

# ── Optional run ──────────────────────────────────────────────────────────────
if [[ ${RUN} -eq 1 ]]; then
    BINARY="${BUILD_DIR}/bin/myapp"
    if [[ -x "${BINARY}" ]]; then
        info "Running ${BINARY} ..."
        "${BINARY}"
    else
        error "Binary not found: ${BINARY}"
        exit 1
    fi
fi
