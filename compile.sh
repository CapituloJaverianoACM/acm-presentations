#!/usr/bin/env bash
set -euo pipefail

INPUT_DIR="/presentations"
OUTPUT_DIR="/pdfs"

mkdir -p "$OUTPUT_DIR"

BUILD_DIR="$(mktemp -d)"
trap 'rm -rf "$BUILD_DIR"' EXIT

failed=0

shopt -s nullglob

# Presentations to compile: the names given as arguments, or all of them
if [ "$#" -gt 0 ]; then
    names=("$@")
else
    names=()
    for dir in "$INPUT_DIR"/*/; do
        [ -f "$dir/main.tex" ] && names+=("$(basename "$dir")")
    done
fi

for name in "${names[@]}"; do
    name="${name%/}"
    name="${name##*/}"
    presentation="$INPUT_DIR/$name"

    if [ ! -f "$presentation/main.tex" ]; then
        echo "Error: presentation '$name' not found (missing $name/main.tex)" >&2
        failed=1
        continue
    fi

    build="$BUILD_DIR/$name"

    mkdir -p "$build"

    echo "==> Compiling $name"

    if (
        cd "$presentation"

        latexmk -lualatex \
            -interaction=nonstopmode \
            -halt-on-error \
            -outdir="$build" \
            main.tex
    ); then
        cp "$build/main.pdf" "$OUTPUT_DIR/$name.pdf"
        echo "==> Generated $name.pdf"
    else
        echo "Error: failed to compile $name" >&2
        failed=1
    fi
done

exit "$failed"
