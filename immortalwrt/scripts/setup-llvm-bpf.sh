#!/bin/bash
#
# Register the host clang 14 toolchain as OpenWrt's prebuilt LLVM-BPF toolchain,
# matching OPBuilder (needed by bpf-headers / daed eBPF build).
#
# Usage:
#   scripts/setup-llvm-bpf.sh [OPENWRT_DIR]
#
# Requires Ubuntu 22.04's clang/llvm 14 packages:
#   sudo apt-get install -y clang llvm
#
set -euo pipefail

SRC="${1:-$PWD}"
CLANG_BIN="${CLANG_BIN:-/usr/bin}"

for tool in clang llc llvm-dis llvm-strip opt; do
    [ -x "$CLANG_BIN/$tool" ] || { echo "error: $CLANG_BIN/$tool not found" >&2; exit 1; }
done

mkdir -p "$SRC/llvm-bpf/bin"
echo "14.0.0" > "$SRC/llvm-bpf/.llvm-version"
for tool in clang llc llvm-dis llvm-strip opt; do
    ln -sfn "$CLANG_BIN/$tool" "$SRC/llvm-bpf/bin/$tool"
done

"$SRC/llvm-bpf/bin/clang" --version | head -n 1
