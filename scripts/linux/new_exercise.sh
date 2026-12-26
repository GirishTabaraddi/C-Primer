#!/usr/bin/env bash
# Usage: scripts/linux/new_exercise.sh <number 1-99>
# Creates source_code/Exercise_NN/{inc,src} with a starter src/main.cpp.
# Same rules and result as scripts\windows\new_exercise.cmd.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WS="$(cd "$SCRIPT_DIR/../.." && pwd)"
SRC_DIR="$WS/source_code"
TEMPLATE="$WS/scripts/templates/main.cpp"

num="${1:-}"
if [ -z "$num" ]; then
    read -r -p "Exercise number (1-99): " num
fi

if ! [[ "$num" =~ ^[0-9]{1,2}$ ]] || [ "$((10#$num))" -lt 1 ]; then
    echo "[ERROR] '$num' is not a number between 1 and 99" >&2
    exit 1
fi

name="$(printf 'Exercise_%02d' "$((10#$num))")"
dir="$SRC_DIR/$name"

if [ -e "$dir" ]; then
    echo "[ERROR] $dir already exists" >&2
    exit 1
fi

mkdir -p "$dir/inc" "$dir/src"
touch "$dir/inc/.gitkeep"
cp "$TEMPLATE" "$dir/src/main.cpp"

echo "Created $name:"
echo "  $dir/inc/"
echo "  $dir/src/main.cpp"
echo "Build it with: scripts/linux/build.sh $name Debug"
