#!/bin/sh
# Check the new program with `rein check`, then build its Rust scripts. The
# last line is "clean", "problems", "build failed", "no rein" or "no cargo".
# Exit 0 only on "clean".
# Usage: check.sh <folder>
set -u
folder="${1:?usage: check.sh <folder>}"
command -v rein >/dev/null || { echo "no rein"; exit 2; }
if [ ! -f "$folder/main.rein" ]; then
  echo "$folder/main.rein: missing"; echo "problems"; exit 1
fi
out=$(rein check "$folder" 2>&1); code=$?
printf '%s\n' "$out"
if [ "$code" -ne 0 ] || ! printf '%s\n' "$out" | tail -n 1 |
  grep -q '^0 errors, 0 warnings$'; then
  echo "problems"; exit 1
fi

manifest="$folder/scripts/Cargo.toml"
[ -f "$manifest" ] || { echo "clean"; exit 0; }
if ! command -v cargo >/dev/null; then
  echo "The Rust scripts need cargo, and it is not installed." \
    "Install Rust, then run this check again." \
    "Run code: $(date -u +%Y%m%dT%H%M%SZ)"
  echo "no cargo"; exit 2
fi
# The program deletes .skill-to-rein at the end, so no build files stay.
if ! cargo build --manifest-path "$manifest" \
  --target-dir "$folder/.skill-to-rein/target" 2>&1; then
  echo "The Rust scripts in $folder/scripts do not build." \
    "Fix the cargo errors above, then run this check again." \
    "Run code: $(date -u +%Y%m%dT%H%M%SZ)"
  echo "build failed"; exit 1
fi
echo "clean"
