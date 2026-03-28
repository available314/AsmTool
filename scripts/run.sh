#!/bin/bash
set -e

GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}=== Running Program ===${NC}"

docker run --rm \
    -v $(pwd):/workspace \
    -w /workspace \
    cpp-x86-dev:latest \
    ./build/program "$@"
