#!/usr/bin/env bash
set -euo pipefail
nasm -f elf64 xorcrypt.asm -o xorcrypt.o
ld xorcrypt.o -o xorcrypt
rm -f xorcrypt.o
echo "Built: ./xorcrypt"
