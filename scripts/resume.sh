#!/bin/sh
# Print how far an earlier run got: "none" or "plan".
# Usage: resume.sh <folder>
set -eu
dir="${1:?usage: resume.sh <folder>}/.skill-to-rein"
if [ -s "$dir/plan.md" ]; then echo "plan"; else echo "none"; fi
