#!/usr/bin/env bash
set -euo pipefail

INPUT_DIR="/presentations"
OUTPUT_DIR="/pdfs"

mkdir -p "$OUTPUT_DIR"

BUILD_DIR="$(mktemp -d)"
trap 'rm -rf "$BUILD_DIR"' EXIT

failed=0

shopt -s nullglob

for presentation in "$INPUT_DIR"/*/; do
    [ -f "$presentation/main.tex" ] || continue

    name="$(basename "$presentation")"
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
