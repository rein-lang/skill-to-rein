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

One line per script step that becomes a Rust binary in `scripts/`. Never
Shell or Python. A step that is one command needs no script.

## Stays in the skill

The knowledge that the program does not hold: conventions, tool usage,
facts. A step that needs it names the skill.
PLAN
echo "$dir/plan.md"
