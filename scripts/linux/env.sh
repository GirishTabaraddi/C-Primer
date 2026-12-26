#!/usr/bin/env bash
# Usage:  source scripts/linux/env.sh
# Puts the CMake / Ninja from the build_tools submodule on PATH.
# Do NOT add 'set -e' here: this file is sourced into your interactive shell.

_script="${BASH_SOURCE[0]:-$0}"
CPP_PRIMER_WS_PATH="$(cd "$(dirname "$_script")/../.." && pwd)"
unset _script
export CPP_PRIMER_WS_PATH

BUILD_TOOLS="$CPP_PRIMER_WS_PATH/build_tools"

if [ ! -x "$BUILD_TOOLS/CMake-linux/bin/cmake" ]; then
    echo "[ERROR] $BUILD_TOOLS/CMake-linux/bin/cmake not found." >&2
    echo "        Run: git submodule update --init build_tools   (git-lfs must be installed)" >&2
    return 1 2>/dev/null || exit 1
fi

for d in "$BUILD_TOOLS/CMake-linux/bin" "$BUILD_TOOLS/ninja-linux"; do
    case ":$PATH:" in
        *":$d:"*) ;;
        *) export PATH="$d:$PATH" ;;
    esac
done

# build_tools only ships a MinGW (Windows) compiler, so Linux uses the system g++.
if ! command -v g++ >/dev/null 2>&1; then
    echo "[ERROR] g++ not found. Install it with: sudo apt install build-essential" >&2
    return 1 2>/dev/null || exit 1
fi

echo "Workspace : $CPP_PRIMER_WS_PATH"
echo "CMake     : $(command -v cmake)  ($(cmake --version | head -n1))"
echo "Ninja     : $(command -v ninja)  ($(ninja --version))"
echo "g++       : $(command -v g++)  ($(g++ -dumpfullversion))"
