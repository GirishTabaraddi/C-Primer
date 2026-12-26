#!/usr/bin/env bash
# Usage: scripts/linux/build.sh [Exercise_NN] [Debug|Release]
# Run without arguments for an interactive menu.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=env.sh
source "$SCRIPT_DIR/env.sh"

SRC_DIR="$CPP_PRIMER_WS_PATH/source_code"
exercise="${1:-}"
build_type="${2:-}"

# --- Exercise: argument or menu built from the Exercise_* folders ---
if [ -z "$exercise" ]; then
    mapfile -t exercises < <(cd "$SRC_DIR" && find . -maxdepth 1 -type d -name 'Exercise_*' -printf '%f\n' | sort)
    if [ "${#exercises[@]}" -eq 0 ]; then
        echo "[ERROR] No Exercise_* folders in $SRC_DIR (create one with scripts/linux/new_exercise.sh)" >&2
        exit 1
    fi
    echo "Select an exercise to build:"
    select exercise in "${exercises[@]}"; do
        [ -n "$exercise" ] && break
        echo "Invalid choice" >&2
    done
fi

if [ ! -d "$SRC_DIR/$exercise" ]; then
    echo "[ERROR] $SRC_DIR/$exercise does not exist" >&2
    exit 1
fi

# --- Build type: argument or menu ---
if [ -z "$build_type" ]; then
    echo "Select build type:"
    select build_type in Debug Release; do
        [ -n "$build_type" ] && break
        echo "Invalid choice" >&2
    done
fi

case "${build_type,,}" in
    debug)   preset="linux-debug" ;;
    release) preset="linux-release" ;;
    *) echo "[ERROR] Invalid build type '$build_type' (use Debug or Release)" >&2; exit 1 ;;
esac

# --- Configure + build (presets live next to source_code/CMakeLists.txt) ---
cd "$SRC_DIR"
echo "Configuring ($preset)..."
cmake --preset "$preset"

echo "Building $exercise..."
cmake --build --preset "$preset" --target "$exercise"

echo
echo "Build completed. Run it with:"
echo "  $SRC_DIR/build/$preset/bin/$exercise/$exercise"
