#!/bin/sh
# Check the new program with `rein check`. The last line is "clean",
# "problems" or "no rein". Exit 0 only on "clean".
# Usage: check.sh <folder>
set -u
folder="${1:?usage: check.sh <folder>}"
command -v rein >/dev/null || { echo "no rein"; exit 2; }
if [ ! -f "$folder/main.rein" ]; then
  echo "$folder/main.rein: missing"; echo "problems"; exit 1
fi
out=$(rein check "$folder" 2>&1); code=$?
printf '%s\n' "$out"
if [ "$code" -eq 0 ] && printf '%s\n' "$out" | tail -n 1 |
  grep -q '^0 errors, 0 warnings$'; then
  echo "clean"; exit 0
fi
echo "problems"; exit 1
