#!/usr/bin/env bash
# ============================================================
# Tests for .github/scripts/check-test-scripts.rb (backlog #0-340): on a repository built in a temporary directory,
# each case with its workflows, composite actions, test scripts and exemptions, the check passes or names what is
# wrong. Run: .github/scripts/test-check-test-scripts.sh   (also run by .github/workflows/factory-guards.yml)
# ============================================================
set -uo pipefail

SRC=$(cd "$(dirname "$0")/../.." && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
failures=0

# repo <name> — a fresh repository with the check and its helper, two test scripts and an empty exemption file.
repo() {
    R="$WORK/$1"
    mkdir -p "$R/.github/scripts" "$R/.github/workflows" "$R/.github/actions"
    cp "$SRC/.github/scripts/check-test-scripts.rb" "$SRC/.github/scripts/run-blocks.rb" "$R/.github/scripts/"
    : > "$R/.github/scripts/test-a.sh"
    : > "$R/.github/scripts/test-z.sh"
    printf '# none\n' > "$R/.github/scripts/test-scripts-exempt.txt"
}

# workflow <file> <run text> — a workflow with one job and one step whose `run:` is the text, as a literal block.
workflow() {
    { printf 'on: pull_request\njobs:\n  j:\n    runs-on: ubuntu-latest\n    steps:\n      - name: S\n        run: |\n'
      printf '%s\n' "$2" | sed 's/^/          /'; } > "$R/.github/workflows/$1"
}

# expect <pass|fail> <description> [text the output must hold]
expect() {
    local want=$1 what=$2 grep_for=${3:-} out rc
    out=$(ruby "$R/.github/scripts/check-test-scripts.rb" "$R" 2>&1); rc=$?
    if { [ "$want" = pass ] && [ "$rc" -eq 0 ]; } || { [ "$want" = fail ] && [ "$rc" -ne 0 ]; }; then
        if [ -z "$grep_for" ] || grep -qF -- "$grep_for" <<<"$out"; then echo "  ok: $what"; return; fi
    fi
    local naming=''
    [ -z "$grep_for" ] || naming=" naming \"$grep_for\""
    echo "::error::check-test-scripts: $what: wanted $want$naming, got rc $rc: $out"
    failures=$((failures + 1))
}

echo "check-test-scripts.rb"
repo all-run; workflow ci.yml $'.github/scripts/test-a.sh\n.github/scripts/test-z.sh'
expect pass "every test script is run by a step"

repo not-run; workflow ci.yml '.github/scripts/test-z.sh'
expect fail "a test script no step runs is named" ".github/scripts/test-a.sh is run by no step"

repo comment; workflow ci.yml $'# .github/scripts/test-a.sh\n.github/scripts/test-z.sh'
expect fail "a name in a comment does not run it" "test-a.sh is run by no step"
repo echo; workflow ci.yml $'echo .github/scripts/test-a.sh\n.github/scripts/test-z.sh'
expect fail "a name echoed does not run it" "test-a.sh is run by no step"
repo or-true; workflow ci.yml $'.github/scripts/test-a.sh || true\n.github/scripts/test-z.sh'
expect fail "a run turned green by || true does not count" "test-a.sh is run by no step"

repo action; workflow ci.yml '.github/scripts/test-z.sh'
mkdir -p "$R/.github/actions/x"
printf 'runs:\n  using: composite\n  steps:\n    - name: T\n      shell: bash\n      run: .github/scripts/test-a.sh\n' \
    > "$R/.github/actions/x/action.yml"
expect pass "a composite action's step counts"

repo folded
printf 'on: pull_request\njobs:\n  j:\n    runs-on: ubuntu-latest\n    steps:\n      - name: P\n        run: >-\n          .github/scripts/run-parallel.sh\n          .github/scripts/test-a.sh\n          .github/scripts/test-z.sh\n' \
    > "$R/.github/workflows/fg.yml"
expect pass "a script on a folded step's list (the parallel step) counts"

repo exempt-ok; workflow ci.yml $'.github/scripts/test-z.sh\n.github/scripts/run-a.sh'
# shellcheck disable=SC2016 # $here is the stub runner's own text, expanded when it runs, not here
printf '#!/usr/bin/env bash\n# picks its cases\nexec "$here/test-a.sh"\n' > "$R/.github/scripts/run-a.sh"
printf 'test-a.sh  run by run-a.sh, which picks its cases\n' > "$R/.github/scripts/test-scripts-exempt.txt"
expect pass "an exemption whose runner exists and runs the script"
repo exempt-runner-unrun; workflow ci.yml '.github/scripts/test-z.sh'
# shellcheck disable=SC2016 # $here is the stub runner's own text, expanded when it runs, not here
printf 'exec "$here/test-a.sh"\n' > "$R/.github/scripts/run-a.sh"
printf 'test-a.sh  run by run-a.sh, which picks its cases\n' > "$R/.github/scripts/test-scripts-exempt.txt"
expect fail "an exemption whose runner no step runs" "but no step of a workflow or composite action runs run-a.sh"
repo exempt-no-runner; workflow ci.yml '.github/scripts/test-z.sh'
printf 'test-a.sh  another script picks its cases\n' > "$R/.github/scripts/test-scripts-exempt.txt"
expect fail "an exemption whose reason names no runner" "names no \`run by <script>\`"
repo exempt-runner-gone; workflow ci.yml '.github/scripts/test-z.sh'
printf 'test-a.sh  run by run-gone.sh, which picks its cases\n' > "$R/.github/scripts/test-scripts-exempt.txt"
expect fail "an exemption whose runner does not exist" "run-gone.sh, which does not exist"
repo exempt-runner-comment; workflow ci.yml '.github/scripts/test-z.sh'
printf '#!/usr/bin/env bash\n# used to run test-a.sh\nexit 0\n' > "$R/.github/scripts/run-a.sh"
printf 'test-a.sh  run by run-a.sh, which picks its cases\n' > "$R/.github/scripts/test-scripts-exempt.txt"
expect fail "an exemption whose runner names it only in a comment" "run-a.sh does not run test-a.sh"
repo exempt-no-reason; workflow ci.yml '.github/scripts/test-z.sh'
printf '# a comment\n\ntest-a.sh\n' > "$R/.github/scripts/test-scripts-exempt.txt"
expect fail "an exemption without a reason" "the exemption of test-a.sh gives no reason"
repo exempt-missing; workflow ci.yml $'.github/scripts/test-a.sh\n.github/scripts/test-z.sh'
printf 'test-gone.sh  it used to be run by another\n' > "$R/.github/scripts/test-scripts-exempt.txt"
expect fail "an exemption of a script that does not exist" "test-gone.sh is exempted but no such test script exists"
repo exempt-stale; workflow ci.yml $'.github/scripts/test-a.sh\n.github/scripts/test-z.sh\n.github/scripts/run-a.sh'
# shellcheck disable=SC2016 # $here is the stub runner's own text, expanded when it runs, not here
printf 'exec "$here/test-a.sh"\n' > "$R/.github/scripts/run-a.sh"
printf 'test-a.sh  run by run-a.sh\n' > "$R/.github/scripts/test-scripts-exempt.txt"
expect fail "an exemption of a script a step runs anyway (stale)" "drop the exemption"
repo exempt-file-gone; workflow ci.yml $'.github/scripts/test-a.sh\n.github/scripts/test-z.sh'
rm "$R/.github/scripts/test-scripts-exempt.txt"
expect fail "no exemption file at all (fail closed)" "test-scripts-exempt.txt cannot be read"

repo named-missing; workflow ci.yml $'.github/scripts/test-a.sh\n.github/scripts/test-z.sh\n.github/scripts/test-renamed.sh'
expect fail "a step that names a test script that does not exist" "names .github/scripts/test-renamed.sh, which does not exist"

repo bad-yaml; workflow ci.yml $'.github/scripts/test-a.sh\n.github/scripts/test-z.sh'
printf 'on: [\n' > "$R/.github/workflows/broken.yml"
expect fail "a workflow it cannot read (fail closed)" "broken.yml cannot be read as YAML"

repo other-kinds; workflow ci.yml $'.github/scripts/test-a.sh\n.github/scripts/test-z.sh'
: > "$R/.github/scripts/test-b.rb"; : > "$R/.github/scripts/test-c.mjs"
expect fail "a .rb or .mjs test script counts as a test script too" "test-c.mjs is run by no step"

# The plugin's tests are profitbuild/factory's to run (backlog #0-393); a step that runs one must name one that is there.
repo plugin; workflow ci.yml $'.github/scripts/test-a.sh\n.github/scripts/test-z.sh'
mkdir -p "$R/plugins/autopilot/tests" "$R/plugins/autopilot/hooks"
: > "$R/plugins/autopilot/tests/test-p.sh"; : > "$R/plugins/autopilot/hooks/test-hooks.sh"
expect pass "a test of the plugin that no step runs"
workflow ci.yml $'.github/scripts/test-a.sh\n.github/scripts/test-z.sh\nX=1 plugins/autopilot/tests/test-p.sh'
expect pass "... and one a step runs"
workflow ci.yml $'.github/scripts/test-a.sh\n.github/scripts/test-z.sh\nplugins/autopilot/tests/test-gone.sh'
expect fail "a step that names a test of the plugin that does not exist" "names plugins/autopilot/tests/test-gone.sh, which does not exist"
# A test script here with the name of the plugin's: the step that runs the plugin's would count as running it.
workflow ci.yml $'.github/scripts/test-a.sh\n.github/scripts/test-z.sh\nplugins/autopilot/tests/test-p.sh'
: > "$R/.github/scripts/test-p.sh"
expect fail "a test script with the name of a plugin's test a step runs" \
    ".github/scripts/test-p.sh and plugins/autopilot/tests/test-p.sh share the name test-p.sh"
rm "$R/.github/scripts/test-p.sh"; : > "$R/.github/scripts/test-hooks.sh"
expect fail "... and with the name of one in the plugin's hooks/" "share the name test-hooks.sh"
rm "$R/.github/scripts/test-hooks.sh"; mkdir "$R/plugins/autopilot/checks"
: > "$R/plugins/autopilot/checks/test-c.sh"; : > "$R/.github/scripts/test-c.sh"
expect fail "... and of one in its checks/" "share the name test-c.sh"

repo no-scripts; workflow ci.yml 'true'
rm "$R/.github/scripts/test-a.sh" "$R/.github/scripts/test-z.sh"
expect fail "no test script at all (the patterns or the root are wrong)" "no test script found"
repo no-blocks; rm -rf "$R/.github/workflows"/*
printf 'on: pull_request\njobs:\n  j:\n    runs-on: ubuntu-latest\n    steps:\n      - uses: actions/checkout@v4\n' > "$R/.github/workflows/uses.yml"
expect fail "no run: block at all" "no run: block found"

if [ "$failures" -gt 0 ]; then echo "$failures check-test-scripts case(s) failed."; exit 1; fi
echo "All check-test-scripts cases passed."
