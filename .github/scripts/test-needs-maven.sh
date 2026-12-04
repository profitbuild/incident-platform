#!/usr/bin/env bash
# ============================================================
# Tests for .github/scripts/needs-maven.sh (backlog #0-341): which changed paths run build-and-test's Maven steps.
# Also, read from ci.yml: every path of detect-changes' `infra` filter needs Maven (an example per wildcard), and so
# does every .github/scripts/ file a step gated on env.MAVEN runs.
# Run: .github/scripts/test-needs-maven.sh   (also run by ci.yml's detect-changes, before the script itself)
# ============================================================
set -uo pipefail

SCRIPT=$(cd "$(dirname "$0")" && pwd)/needs-maven.sh
failures=0

# expect <true|false> <description> <path>... — the paths, one per line, are the whole pull request.
expect() {
    local want=$1 what=$2 got
    shift 2
    got=$(printf '%s\n' "$@" | "$SCRIPT" 2>/dev/null)
    if [ "$got" = "$want" ]; then echo "  ok: $what"
    else echo "::error::needs-maven.sh: $what: expected $want, got '$got'"; failures=$((failures + 1)); fi
}

echo "needs-maven.sh"
# The factory's own files and Markdown: no Maven (PR #738's shape).
expect false "factory scripts, workflows and Markdown (PR #738)" \
    .github/scripts/run-parallel.sh .github/workflows/factory-guards.yml .ai/context/infrastructure.md BACKLOG.md README.md
expect false "the factory's other paths" \
    plugins/autopilot/hooks/x.sh .claude/settings.json plugins/autopilot/scripts/next-item.sh scripts/factory-admin/a.sh \
    .devcontainer/devcontainer.json .factory/adapter.json plugins/autopilot/schemas/autopilot.schema.json docs/x.json .github/keys/k.asc \
    .github/repository-settings/rulesets/main.json .github/CODEOWNERS .github/zizmor.yml .ruby-version .node-version LICENSE
expect false "a service's Markdown" auth-service/README.md

# What the build reads, alone or next to factory files: Maven.
for path in shared/src/main/java/A.java auth-service/src/test/java/ATest.java service-parent/pom.xml \
            oncall-service/src/main/resources/application.yml pom.xml .mvn/maven.config mvnw mvnw.cmd \
            .github/workflows/ci.yml .github/actions/restore-maven-caches/action.yml \
            .github/scripts/check-no-local-config-in-jars.sh .github/scripts/test-no-local-config-in-jars.sh \
            .github/scripts/check-maven-wrapper-sum.sh .github/scripts/test-maven-wrapper-sum.sh \
            .github/scripts/test-log-collection.sh docker/docker-compose.yml k8s/base/x.yml .dockerignore \
            incident-service/Dockerfile; do
    expect true "$path" .claude/x.md "$path"
done

# Fail closed: an unknown path, a near miss of a prefix, nothing at all.
expect true "a path it does not know (Makefile)" Makefile
expect true "a new top-level directory" tools/x.sh
expect true "a prefix's near miss (.claudex/)" .claudex/x.sh
expect true "a prefix's near miss (scripts/other/)" scripts/other/x.sh
expect true "an empty list"
out=$(printf '' | "$SCRIPT" 2>&1 >/dev/null)
if grep -q 'fail closed' <<<"$out"; then echo "  ok: an empty list says why"
else echo "::error::needs-maven.sh: an empty list gave no reason: $out"; failures=$((failures + 1)); fi
out=$(printf '%s\n' docs/a.txt Makefile | "$SCRIPT" 2>&1 >/dev/null)
if [ "$out" = "needs Maven: Makefile" ]; then echo "  ok: the reason names the path"
else echo "::error::needs-maven.sh: the reason: $out"; failures=$((failures + 1)); fi
# A last line without its newline still counts.
got=$(printf 'docs/a.txt\npom.xml' | "$SCRIPT" 2>/dev/null)
if [ "$got" = true ]; then echo "  ok: a last line without a newline"
else echo "::error::needs-maven.sh: a last line without a newline: $got"; failures=$((failures + 1)); fi

# Every path of detect-changes' `infra` filter needs Maven (backlog #0-341, review round 1): the smoke test it runs
# packages build-and-test's jars and runs only with `maven` true, so a pattern the script would skip would lose the
# smoke test silently (as `**/Dockerfile` would have for .devcontainer/Dockerfile). Read from ci.yml itself: a literal
# pattern is its own example; one with a wildcard needs an example below, which must match it.
example_of() {
    case "$1" in
        'docker/**') echo docker/docker-compose.yml ;;
        '*-service/Dockerfile') echo auth-service/Dockerfile ;;
        'k8s/**') echo k8s/base/kustomization.yml ;;
        '**/src/main/resources/application*.yml') echo auth-service/src/main/resources/application.yml ;;
        '*/pom.xml') echo auth-service/pom.xml ;;
        *) return 1 ;;
    esac
}
CI=$(cd "$(dirname "$0")/../.." && pwd)/.github/workflows/ci.yml
patterns=$(awk '/^ +infra:$/ { on = 1; next } on && /^ +- / { sub(/^ +- /, ""); gsub(/\047/, ""); print; next } on && /^ +#/ { next } on { exit }' "$CI")
if [ -z "$patterns" ]; then echo "::error::needs-maven.sh: no infra filter found in $CI"; failures=$((failures + 1)); fi
while IFS= read -r pattern; do
    [ -n "$pattern" ] || continue
    case "$pattern" in
        *'*'*|*'?'*|*'['*)
            if ! path=$(example_of "$pattern"); then
                echo "::error::needs-maven.sh: infra pattern '$pattern' has no example path in test-needs-maven.sh"
                failures=$((failures + 1)); continue
            fi
            # shellcheck disable=SC2053 # the pattern is matched as a glob on purpose (** as *, which crosses /)
            if [[ $path != ${pattern//\*\*/*} ]]; then
                echo "::error::needs-maven.sh: example $path does not match infra pattern '$pattern'"
                failures=$((failures + 1)); continue
            fi ;;
        *) path=$pattern ;;
    esac
    expect true "infra pattern '$pattern' ($path) needs Maven" "$path"
done <<<"$patterns"
expect false "the devcontainer's Dockerfile (no image the smoke test builds)" .devcontainer/Dockerfile

# Every script a Maven step of build-and-test runs needs Maven too (review round 2): a step gated on env.MAVEN runs only
# when the script answers true, so a script of such a step that the script would skip, changed alone in a pull
# request, would go untested until the push to main. Read from ci.yml: each step (`      - name:`) whose `if:` names
# env.MAVEN, every .github/scripts/ name in it. No such step found means the reading broke: that fails too.
gated=$(awk '
    function flush() { if (block ~ /\n +if: [^\n]*env\.MAVEN == .true./) { steps++; while (match(block, /\.github\/scripts\/[A-Za-z0-9._-]+/)) { print substr(block, RSTART, RLENGTH); block = substr(block, RSTART + RLENGTH) } } block = "" }
    /^      - name:/ { flush() }
    { block = block "\n" $0 }
    END { flush(); if (steps == 0) print "NO-GATED-STEP" }' "$CI" | sort -u)
if [ -z "$gated" ] || grep -qx 'NO-GATED-STEP' <<<"$gated"; then
    echo "::error::needs-maven.sh: no step of $CI is gated on env.MAVEN"; failures=$((failures + 1))
fi
while IFS= read -r script; do
    case "$script" in ''|NO-GATED-STEP) continue ;; esac
    expect true "a Maven step's script ($script) needs Maven" "$script"
done <<<"$gated"

if [ "$failures" -gt 0 ]; then echo "$failures needs-maven test(s) failed."; exit 1; fi
echo "All needs-maven tests passed."
