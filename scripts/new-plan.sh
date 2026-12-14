#!/bin/sh
# Write the empty plan that the agent fills in.
# Usage: new-plan.sh <folder>
set -eu
dir="${1:?usage: new-plan.sh <folder>}/.skill-to-rein"
mkdir -p "$dir"
cat > "$dir/plan.md" <<'PLAN'
# Plan

## Inputs

One line per input of `main`: name, type, what it is.

## Functions

One line per function: file, job, the typed question it asks, and the
function or instruction that each answer leads to.

## Scripts

One line per shell step that becomes a script in `scripts/`.

## Stays in the skill

The knowledge that the program does not hold: conventions, tool usage,
facts. A step that needs it names the skill.
PLAN
echo "$dir/plan.md"
