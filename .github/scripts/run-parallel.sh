#!/usr/bin/env bash
# ============================================================
# Runs test scripts at once, at most PARALLEL_JOBS at a time, and reports them in the order given (backlog #0-339).
#
#   run-parallel.sh <script> [<script>…]       PARALLEL_JOBS=<n> to bound it (default: one per processor)
#
# Why: Factory guards ran its steps one after another on one of the runner's four cores: ~256 s of them, ten scripts
# of 6–33 s taking 173 s (run 47188374963, PR #737, after #0-338). Run here one per processor (four on GitHub's
# runner) they take about the longest of them. The structural checks stay steps of their own in factory-guards.yml, so
# a red step still names the check that failed; only test scripts, independent of each other, come here.
# Not shards (other jobs): repository-settings.rb refuses a job of a workflow running on every pull request that no
# ruleset requires, and a required job that `needs:` another (it reports "skipped" when that one fails, which
# passes), so shards would each be a new required check of main's ruleset, for the same time saved.
#
# Each script runs with the environment as it is (run-agent-command-tests.sh reads GITHUB_EVENT_*), its output to a
# file of its own; once all have ended, each is printed in the order given, in a `::group::` whose title says its time
# and result, then a table of them, then, for each script that failed, what it said went wrong: each of its own
# `::error` lines with the 3 lines after it (a test's message often goes on below it, with the reason), or its last 10
# lines when it printed none; 30 lines in all, shared equally by the scripts that failed, so one does not push another
# out. Each line is prefixed `    | `: GitHub's runner strips leading blanks before it looks for a workflow command, so
# an indented `::group::` would still open a group (and hide the lines after it) and an `::error` would be annotated a
# second time (the independent review of #0-390). Last, because a reader of a cut output sees its end:
# ci-local-steps.rb shows a failed step's last 40 lines, which held only the table, so the case of a test that failed
# there was never seen (backlog #0-390). The exit code is 1 when any of them failed (each named), 0 otherwise; a script
# that is missing or not executable fails the run before any starts (fail closed). Every script here works in a
# temporary directory of its own (mktemp), so none races another over the repository's tree.
# The slots are polled (bash 3.2, macOS, has no `wait -n`), as test-agent-commands.sh does (#0-207). Its own variable,
# not that script's JOBS (review round 1): every script inherits the environment, and a bound meant for this runner
# would set that script's own parallelism too.
#
# Run by .github/workflows/factory-guards.yml ("Factory script tests (parallel)") and ci.yml's Lint Workflows ("Lint
# script tests (parallel)", backlog #0-343); tested by test-run-parallel.sh.
# ============================================================
set -uo pipefail

[ "$#" -gt 0 ] || { echo "usage: run-parallel.sh <script> [<script>…]" >&2; exit 2; }
for script in "$@"; do
    [ -f "$script" ] && [ -x "$script" ] || { echo "run-parallel.sh: not an executable script: $script" >&2; exit 2; }
done
jobs_max=${PARALLEL_JOBS:-$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 4)}
[[ $jobs_max =~ ^[1-9][0-9]*$ ]] || { echo "run-parallel.sh: PARALLEL_JOBS must be a positive number, not: $jobs_max" >&2; exit 2; }

out=$(mktemp -d) || { echo "run-parallel.sh: no temporary directory" >&2; exit 2; }
trap 'rm -rf "$out"' EXIT

i=0
for script in "$@"; do
    while [ "$(jobs -rp | wc -l)" -ge "$jobs_max" ]; do sleep 0.2; done
    (
        start=$SECONDS
        "$script" >"$out/$i.log" 2>&1
        rc=$?
        echo "$rc $((SECONDS - start))" >"$out/$i.result"
    ) &
    i=$((i + 1))
done
wait

failed=()
table=""
i=0
for script in "$@"; do
    { read -r rc secs <"$out/$i.result"; } 2>/dev/null || { rc=missing; secs='?'; }
    if [ "$rc" = 0 ]; then status=ok; else status="FAIL (exit $rc)"; failed+=("$script"); fi
    echo "::group::$script — ${secs} s, $status"
    cat "$out/$i.log" 2>/dev/null
    echo "::endgroup::"
    table+=$(printf '%-52s %5s s  %s' "$script" "$secs" "$status")$'\n'
    i=$((i + 1))
done
printf '%s' "$table"
if [ "${#failed[@]}" -gt 0 ]; then
    share=$((30 / ${#failed[@]})); [ "$share" -ge 1 ] || share=1
    i=0
    for script in "$@"; do
        { read -r rc _ <"$out/$i.result"; } 2>/dev/null || rc=missing
        if [ "$rc" != 0 ]; then
            echo "--- $script failed: what it said ---"
            said=$(awk '/^::error/ { n = 4 } n > 0 { print; n-- }' "$out/$i.log" 2>/dev/null)
            if [ -n "$said" ]; then printf '%s\n' "$said"; else tail -n 10 "$out/$i.log" 2>/dev/null; fi \
                | head -n "$share" | sed 's/^/    | /'
        fi
        i=$((i + 1))
    done
    for script in "${failed[@]}"; do echo "::error::$script failed"; done
    echo "run-parallel.sh: ${#failed[@]} of $# failed"
    exit 1
fi
echo "run-parallel.sh: all $# passed"
