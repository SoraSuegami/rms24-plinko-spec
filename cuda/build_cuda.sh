#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CUDA_DIR="$ROOT_DIR/cuda"
BUILD_DIR="$CUDA_DIR/build"
SRC="$CUDA_DIR/pir_cuda.cu"
OUT="$BUILD_DIR/libpir_cuda.so"

mkdir -p "$BUILD_DIR"

nvcc \
  -std=c++17 \
  -O2 \
  -arch=native \
  -shared \
  -Xcompiler -fPIC \
  "$SRC" \
  -o "$OUT"

echo "Built $OUT"
