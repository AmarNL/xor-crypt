# xor-crypt (x86-64 NASM)

> **Guide & Preview:** [amarnl.github.io/guides/nasm-tools.html](https://amarnl.github.io/guides/nasm-tools.html) · **Hub:** [amarnl.github.io](https://amarnl.github.io/)

Tiny, dependency-free x86-64 NASM repeating-key XOR file encryptor/decryptor (`xorcrypt <in> <out> <key>`).

## Targets

- **`linux/`** — Pure Linux syscalls (`nasm -f elf64` + `ld`, no `libc`)
- **`windows/`** — Windows x64 (`nasm -f win64` + MSVC `link.exe` + `kernel32.lib`)
- **`macos/`** — macOS Intel x86-64 (`nasm -f macho64` + `clang` + `libSystem`)

## Building & Usage

```bash
# Linux (WSL2 / Ubuntu)
cd linux && ./build.sh && ./xorcrypt <in> <out> <key>

# Windows (x64)
cd windows && build.bat && xorcrypt.exe <in> <out> <key>

# macOS (Intel x86-64)
cd macos && ./build.sh && ./xorcrypt <in> <out> <key>
```
