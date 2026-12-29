#!/bin/sh
# Self-test for the scripts: resume, the plan template, and the check
# gate on a clean, a broken and a missing program.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

last() { tail -n 1 "$tmp/out.log"; }

test "$("$here/resume.sh" "$tmp/p")" = "none"
"$here/new-plan.sh" "$tmp/p" > /dev/null
grep -q "^## Stays in the skill$" "$tmp/p/.skill-to-rein/plan.md"
grep -q "becomes a Rust binary in" "$tmp/p/.skill-to-rein/plan.md"
grep -q "never a Shell or" "$here/../write_program.rein"
test "$("$here/resume.sh" "$tmp/p")" = "plan"

if "$here/check.sh" "$tmp/p" > "$tmp/out.log"; then
  echo "check.sh passed a folder with no main.rein"; exit 1
fi
test "$(last)" = "problems"

cat > "$tmp/p/main.rein" <<'REIN'
interface Input {
  /** Is CI green? */
  green: boolean;
}

/**
 * Decide the next step.
 */
@timeout(0)
export default function main({ green }: Input) {
  if (green) {
    return `Merge the PR.`;
  }

  return `Fix CI.`;
}
REIN
echo '{ "entry": "main.rein" }' > "$tmp/p/rein.json"
"$here/check.sh" "$tmp/p" > "$tmp/out.log"
test "$(last)" = "clean"

printf 'export default function main() {}\n' > "$tmp/p/main.rein"
if "$here/check.sh" "$tmp/p" > "$tmp/out.log"; then
  echo "check.sh passed a broken program"; cat "$tmp/out.log"; exit 1
fi
test "$(last)" = "problems"

if PATH=/nonexistent "$here/check.sh" "$tmp/p" > "$tmp/out.log"; then
  echo "check.sh passed without rein"; exit 1
fi
test "$(last)" = "no rein"

echo "scripts ok"
