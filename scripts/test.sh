#!/bin/sh
# Self-test for the scripts: resume, the plan template, and the check
# gate on a clean, a broken and a missing program, and on its Rust scripts.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

last() { tail -n 1 "$tmp/out.log"; }
# Say what failed and what to do next, with a run code. Then stop.
fail() {
  echo "scripts/test.sh: $1. Fix it, then run scripts/test.sh again." \
    "Run code: $(date -u +%Y%m%dT%H%M%SZ)" >&2
  exit 1
}
# Fail when file $2 does not hold text $1.
holds() { grep -qF "$1" "$2" || fail "the text \"$1\" is missing in $2"; }
# Run check.sh on the test program. Its last line must be $1.
expect() {
  "$here/check.sh" "$tmp/p" > "$tmp/out.log" 2>&1 || true
  [ "$(last)" = "$1" ] && return
  cat "$tmp/out.log" >&2
  fail "check.sh ended with \"$(last)\", not \"$1\", for $2"
}

test "$("$here/resume.sh" "$tmp/p")" = "none"
"$here/new-plan.sh" "$tmp/p" > /dev/null
grep -q "^## Stays in the skill$" "$tmp/p/.skill-to-rein/plan.md"
holds "becomes a Rust binary in" "$here/new-plan.sh"
holds "never a Shell or" "$here/../write_program.rein"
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

mkdir -p "$tmp/p/scripts/src" "$tmp/bin"
printf '[package]\nname = "steps"\nversion = "0.1.0"\nedition = "2021"\n' \
  > "$tmp/p/scripts/Cargo.toml"
echo 'fn main() {}' > "$tmp/p/scripts/src/main.rs"
expect "clean" "Rust scripts that build"
[ ! -e "$tmp/p/scripts/target" ] || fail "check.sh left build files in scripts/"
echo 'fn main() { missing() }' > "$tmp/p/scripts/src/main.rs"
expect "build failed" "Rust scripts that do not build"
printf '#!/bin/sh\necho "0 errors, 0 warnings"\n' > "$tmp/bin/rein"
chmod +x "$tmp/bin/rein"
for tool in cat date grep tail; do
  ln -s "$(command -v "$tool")" "$tmp/bin/$tool"
done
(PATH="$tmp/bin"; expect "no cargo" "Rust scripts and no cargo")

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
