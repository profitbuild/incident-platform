#!/usr/bin/env bash
# ============================================================
# Tests for .github/scripts/run-parallel.sh (backlog #0-339), on stub scripts in a temporary directory: all pass,
# the report follows the order given and not the order of ending, a failure fails the run and the others still run,
# a missing or non-executable script or no argument fails before anything starts, PARALLEL_JOBS=1 runs one at a time
# and a bad one is refused, the scripts' own JOBS does not bound it, and each script sees the environment.
# Run: .github/scripts/test-run-parallel.sh   (also run by .github/workflows/factory-guards.yml)
# ============================================================
set -uo pipefail

SRC=$(cd "$(dirname "$0")/../.." && pwd)
RUN=$SRC/.github/scripts/run-parallel.sh
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
failures=0
ok()   { echo "  ok: $1"; }
fail() { echo "::error::$1"; failures=$((failures+1)); }

# stub <name> <seconds> <exit> — a script that marks its start and end, sleeps, prints its name and exits so.
stub() {
    # shellcheck disable=SC2016 # ${PARALLEL_PROBE:-} is the stub's own text, expanded when the stub runs, not here
    printf '#!/usr/bin/env bash\necho start >> "%s/%s.marks"\nsleep %s\necho "ran %s ${PARALLEL_PROBE:-}"\necho end >> "%s/%s.marks"\nexit %s\n' \
        "$WORK" "$1" "$2" "$1" "$WORK" "$1" "$3" > "$WORK/$1"
    chmod +x "$WORK/$1"
}
stub slow 1 0; stub fast 0 0; stub bad 0 3; stub mid 0.5 0
printf 'echo not executable\n' > "$WORK/plain"

echo "run-parallel.sh"
out=$("$RUN" "$WORK/slow" "$WORK/fast" "$WORK/mid" 2>&1); rc=$?
order=$(grep -o '^::group::[^ ]*' <<<"$out" | sed "s|^::group::$WORK/||" | tr '\n' ' ')
if [ "$rc" -eq 0 ] && [ "$order" = "slow fast mid " ] && grep -q 'all 3 passed' <<<"$out"; then
    ok "all pass: exit 0, the report in the order given though slow ended last"
else fail "all pass: rc $rc, order '$order' ($out)"; fi

rm -f "$WORK"/*.marks
out=$("$RUN" "$WORK/bad" "$WORK/slow" 2>&1); rc=$?
if [ "$rc" -eq 1 ] && grep -q "::group::$WORK/bad — .* FAIL (exit 3)" <<<"$out" && grep -q "::error::$WORK/bad failed" <<<"$out" \
   && grep -q '^ran slow' <<<"$out" && [ -s "$WORK/slow.marks" ]; then
    ok "a failure fails the run, named, and the others still run"
else fail "a failure: rc $rc ($out)"; fi

rm -f "$WORK"/*.marks
for args in "$WORK/fast $WORK/missing" "$WORK/fast $WORK/plain" ""; do
    # shellcheck disable=SC2086 # the words of $args are the arguments, split on purpose
    out=$("$RUN" $args 2>&1); rc=$?
    if [ "$rc" -eq 2 ] && [ ! -e "$WORK/fast.marks" ]; then ok "refused before anything starts: '${args//$WORK\//}'"
    else fail "refused: '${args//$WORK\//}': rc $rc, fast ran: $([ -e "$WORK/fast.marks" ] && echo yes || echo no) ($out)"; fi
done
out=$(PARALLEL_JOBS=0 "$RUN" "$WORK/fast" 2>&1); rc=$?
if [ "$rc" -eq 2 ] && grep -q 'PARALLEL_JOBS must be a positive number' <<<"$out"; then ok "a bad PARALLEL_JOBS is refused"
else fail "a bad PARALLEL_JOBS: rc $rc ($out)"; fi

# PARALLEL_JOBS=1: one at a time, so the marks of the two never interleave (start, end, then start, end).
rm -f "$WORK"/*.marks
: > "$WORK/all.marks"
printf '#!/usr/bin/env bash\necho a-start >> "%s/all.marks"; sleep 1; echo a-end >> "%s/all.marks"\n' "$WORK" "$WORK" > "$WORK/a"
printf '#!/usr/bin/env bash\necho b-start >> "%s/all.marks"; sleep 1; echo b-end >> "%s/all.marks"\n' "$WORK" "$WORK" > "$WORK/b"
chmod +x "$WORK/a" "$WORK/b"
PARALLEL_JOBS=1 "$RUN" "$WORK/a" "$WORK/b" >/dev/null 2>&1
if [ "$(tr '\n' ' ' < "$WORK/all.marks")" = "a-start a-end b-start b-end " ]; then ok "PARALLEL_JOBS=1 runs one at a time"
else fail "PARALLEL_JOBS=1: marks '$(tr '\n' ' ' < "$WORK/all.marks")'"; fi
: > "$WORK/all.marks"
PARALLEL_JOBS=2 "$RUN" "$WORK/a" "$WORK/b" >/dev/null 2>&1
if [ "$(head -2 "$WORK/all.marks" | sort | tr '\n' ' ')" = "a-start b-start " ]; then ok "PARALLEL_JOBS=2 runs them at once"
else fail "PARALLEL_JOBS=2: marks '$(tr '\n' ' ' < "$WORK/all.marks")'"; fi

out=$(PARALLEL_JOBS=abc "$RUN" "$WORK/fast" 2>&1); rc=$?
if [ "$rc" -eq 2 ] && grep -q 'PARALLEL_JOBS must be a positive number, not: abc' <<<"$out"; then ok "a PARALLEL_JOBS that is no number is refused"
else fail "PARALLEL_JOBS=abc: rc $rc ($out)"; fi
# Its own variable (review round 1): a JOBS in the environment bounds nothing here and reaches the scripts as it is.
: > "$WORK/all.marks"
JOBS=1 "$RUN" "$WORK/a" "$WORK/b" >/dev/null 2>&1
if [ "$(head -2 "$WORK/all.marks" | sort | tr '\n' ' ')" = "a-start b-start " ]; then ok "JOBS (the scripts' own) does not bound the runner"
else fail "JOBS=1 bounded the runner: marks '$(tr '\n' ' ' < "$WORK/all.marks")'"; fi

out=$(PARALLEL_PROBE=seen "$RUN" "$WORK/fast" 2>&1)
if grep -q '^ran fast seen$' <<<"$out"; then ok "a script sees the environment"
else fail "the environment: $out"; fi

if [ "$failures" -gt 0 ]; then echo "$failures run-parallel test(s) failed."; exit 1; fi
echo "All run-parallel tests passed."
