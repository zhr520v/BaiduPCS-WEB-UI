#!/usr/bin/env bash

set -euo pipefail

show_help() {
  cat <<'EOF'
Usage: build-docker-image.sh [image-name] [tag]

Build a Docker image for the Baidu Netdisk web client project.

Positional arguments:
  image-name  Optional. Name of the Docker image to build. Defaults to "baidupcs-web".
  tag         Optional. Tag for the Docker image. Defaults to "latest".

Environment variables:
  BUILD_CONTEXT  Override the Docker build context. Defaults to the project root.

Examples:
  ./build-docker-image.sh
  ./build-docker-image.sh my-user/baidupcs-web v1.0.0

EOF
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  show_help
  exit 0
fi

if ! command -v docker >/dev/null 2>&1; then
  echo "Error: docker command not found. Please install Docker first." >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
DOCKERFILE_PATH="$PROJECT_ROOT/Dockerfile"

if [[ ! -f "$DOCKERFILE_PATH" ]]; then
  echo "Error: Dockerfile not found at $DOCKERFILE_PATH" >&2
  exit 1
fi

IMAGE_NAME="${1:-baidupcs-web}"
IMAGE_TAG="${2:-latest}"
BUILD_CONTEXT="${BUILD_CONTEXT:-$PROJECT_ROOT}"

FULL_IMAGE_NAME="${IMAGE_NAME}:${IMAGE_TAG}"

echo "Building Docker image: $FULL_IMAGE_NAME"
docker build --pull -f "$DOCKERFILE_PATH" -t "$FULL_IMAGE_NAME" "$BUILD_CONTEXT"

cat <<EOF

Docker image '$FULL_IMAGE_NAME' built successfully.
You can run it with:
  docker run --rm -p 3000:80 "$FULL_IMAGE_NAME"
EOF
