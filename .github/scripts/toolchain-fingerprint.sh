#!/usr/bin/env bash
# Compute a stable toolchain cache fingerprint from ZWRT source and build config.
set -euo pipefail

SRC="${1:-/workdir/openwrt}"
OUT="${GITHUB_OUTPUT:-/dev/null}"

{
  git -C "$SRC" rev-parse HEAD 2>/dev/null || echo "unknown-src"
  cat "$SRC/include/kernel-version.mk" 2>/dev/null || true
  cat "$SRC/.config" 2>/dev/null | grep -E '^CONFIG_(GCC_VERSION|TARGET_|LINUX_|TOOLCHAIN|BUILD_DEVICES)' | sort || true
  gcc --version | head -1
} | sha256sum | awk '{print "fingerprint=" substr($1, 1, 24)}' >> "$OUT"

cat "$OUT"
