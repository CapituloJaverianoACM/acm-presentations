#!/usr/bin/env bash
# Build the Docker image and compile the presentations.
#
# Usage:
#   ./run.sh                      Compile all presentations (builds the image if missing)
#   ./run.sh compile [NAME...]    Compile only the given presentations, e.g. ./run.sh compile graph1 graph2
#   ./run.sh build                (Re)build the Docker image
#   ./run.sh clean                Remove the Docker image
#
# Configuration is read from .env (see .env.example).
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

if [ -f .env ]; then
    set -a
    # shellcheck disable=SC1091
    source .env
    set +a
fi

IMAGE_NAME="${IMAGE_NAME:-acm-presentations}"
PRESENTATIONS_DIR="${PRESENTATIONS_DIR:-./presentations}"
SHARED_DIR="${SHARED_DIR:-./shared}"
PDFS_DIR="${PDFS_DIR:-./pdfs}"

abs_path() {
    mkdir -p "$1"
    (cd "$1" && pwd)
}

build() {
    echo "==> Building image $IMAGE_NAME"
    docker build -t "$IMAGE_NAME" "$ROOT_DIR"
}

compile() {
    if ! docker image inspect "$IMAGE_NAME" >/dev/null 2>&1; then
        build
    fi

    local presentations shared pdfs
    presentations="$(abs_path "$PRESENTATIONS_DIR")"
    shared="$(abs_path "$SHARED_DIR")"
    pdfs="$(abs_path "$PDFS_DIR")"

    docker run --rm \
        --user "$(id -u):$(id -g)" \
        -e HOME=/tmp \
        -v "$presentations:/presentations:ro" \
        -v "$shared:/shared:ro" \
        -v "$pdfs:/pdfs" \
        "$IMAGE_NAME" "$@"
}

cmd="${1:-compile}"
[ "$#" -gt 0 ] && shift

case "$cmd" in
    compile) compile "$@" ;;
    build)   build ;;
    clean)   docker rmi "$IMAGE_NAME" ;;
    -h|--help|help) sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//' ;;
    *) echo "Unknown command: $1 (use: compile | build | clean)" >&2; exit 1 ;;
esac
