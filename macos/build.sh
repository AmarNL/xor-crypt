#!/usr/bin/env bash
set -euo pipefail
nasm -f macho64 xorcrypt.asm -o xorcrypt.o
clang xorcrypt.o -o xorcrypt
rm -f xorcrypt.o
echo "Built macOS binary: ./xorcrypt"
