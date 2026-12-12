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

# Backlog #0-390: after the table, what a failed script said went wrong, so a reader of the output's last 40 lines (all
# ci-local-steps.rb shows of a failed step) sees it: each ::error line with the 3 lines after it, or the last 10 lines
# when it printed none; 30 lines in all, shared by the failed scripts; each line prefixed `    | ` so that GitHub reads
# no workflow command in it. A passing script of 50 lines comes last, so without the summary no failed script's lines
# would be among the last 40 (review round 1: the first case passed without it).
# shellcheck disable=SC2016 # the stubs' own text: their $(seq) and $n run in the stubs, not here
printf '#!/usr/bin/env bash\nfor n in $(seq 1 25); do echo "::error::err $n"; done\nexit 1\n' > "$WORK/noisy"
# shellcheck disable=SC2016
printf '#!/usr/bin/env bash\nfor n in $(seq 1 14); do echo "q $n"; done\necho "::group::inner"\nexit 4\n' > "$WORK/quiet"
# shellcheck disable=SC2016
printf '#!/usr/bin/env bash\nfor n in $(seq 1 50); do echo "long $n"; done\n' > "$WORK/long"
printf '#!/usr/bin/env bash\necho "  ok: before"\necho "::error::case X: exit 1, not 0:"\necho "the reason: a lock held"\necho "  ok: after"\nexit 1\n' > "$WORK/multi"
chmod +x "$WORK/noisy" "$WORK/quiet" "$WORK/long" "$WORK/multi"
out=$("$RUN" "$WORK/noisy" "$WORK/quiet" "$WORK/long" 2>&1); rc=$?
tail40=$(tail -n 40 <<<"$out")
errs=$(grep -cE '^    \| ::error::err [0-9]+$' <<<"$tail40")
if [ "$rc" -eq 1 ] && [ "$errs" -eq 15 ] && grep -q '^    | ::error::err 15$' <<<"$tail40" && ! grep -q 'err 16$' <<<"$tail40"; then
    ok "the last 40 lines hold a failed script's ::error lines, its share of the 30 (two failed: 15)"
else fail "a failed script's ::error lines in the last 40: rc $rc, $errs of them ($tail40)"; fi
if grep -q '^    | q 6$' <<<"$tail40" && grep -q '^    | ::group::inner$' <<<"$tail40" && ! grep -q '^    | q 5$' <<<"$tail40"; then
    ok "... and the last 10 lines of one that printed no ::error"
else fail "the last 10 lines of a failed script without ::error: ($tail40)"; fi
if ! grep -qE '^[[:space:]]*::(error::err|group::inner)' <<<"$tail40"; then
    ok "... each prefixed, so that no repeated line is a workflow command (GitHub strips leading blanks)"
else fail "a repeated line reads as a workflow command: ($tail40)"; fi
out=$("$RUN" "$WORK/multi" "$WORK/long" 2>&1)
if grep -q '^    | the reason: a lock held$' <<<"$(tail -n 40 <<<"$out")"; then ok "... with the lines after an ::error line, where a test's reason goes"
else fail "the reason under an ::error line is not in the last 40: ($out)"; fi
cp "$WORK/noisy" "$WORK/noisy2"
out=$("$RUN" "$WORK/noisy" "$WORK/noisy2" "$WORK/multi" "$WORK/long" 2>&1)
tail40=$(tail -n 40 <<<"$out")
if grep -q '^--- .*/noisy failed' <<<"$tail40" && grep -q '^    | ::error::err 1$' <<<"$tail40" \
   && grep -q '^    | the reason: a lock held$' <<<"$tail40"; then
    ok "three failed: each keeps its share within the last 40 lines"
else fail "three failed: one pushed another out of the last 40: ($tail40)"; fi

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
