#!/usr/bin/env bash
# ============================================================
# secret-scan.sh before the push (backlog #0-156, ADR-0075): the same script, rules and betterleaks version as CI's
# Secret Scan job, run on a clone's own commits.
#
#   secret-scan-local.sh <from> <to>     scans <from>..<to> (secret-scan.sh's range and exit status)
#   secret-scan-local.sh --staged        scans what `git commit` would record now (the pre-commit hook's)
#   secret-scan-local.sh --text          scans the text on stdin: a pull request's title and body, before it is published
#                                        (backlog #0-436)
#   secret-scan-local.sh --check-pins    the devcontainer's pins name CI's version and CI's x64 asset
#
# Run by the pre-commit and pre-push hooks (.githooks/), and by the autopilot's test gate (run-tests.sh, through
# .factory/autopilot.json's secretScan.command) and push guard (guard-git-push.sh). CI's job (ci.yml, secret-scan) pins
# betterleaks by BETTERLEAKS_VERSION and BETTERLEAKS_SHA256; the devcontainer installs it from .devcontainer/betterleaks.pin
# (x64 and arm64, both checked by check-pinned-tools.sh); a host has whatever betterleaks it installed. So the binary is
# CI's own in a container on x64 only: what this holds everywhere is the version. The binary is $BETTERLEAKS, or
# `betterleaks` on PATH; one that is missing, or not at ci.yml's BETTERLEAKS_VERSION, exits 2 (secret-scan.sh's "could
# not scan") with how to get the right one: a scanner of another version reads other default rules, so a pass here
# would say nothing of CI's.
# --check-pins runs in Factory guards (no network): Renovate bumps the pins of ci.yml and of betterleaks.pin in one
# pull request, and this fails one that bumps only some of them. Tests: test-secret-scan-local.sh.
# ============================================================
set -uo pipefail

here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
ci="$root/.github/workflows/ci.yml"
pin="$root/.devcontainer/betterleaks.pin"

# value <file> <NAME> — the one `NAME: value` line of <file>, its value; none or several fail.
value() {
    local v
    v=$(sed -n "s/^ *$2: *\([^ ]*\) *\$/\1/p" "$1" 2>/dev/null) || return 1
    [ -n "$v" ] && [ "$(printf '%s\n' "$v" | wc -l | tr -d ' ')" = 1 ] || return 1
    printf '%s' "$v"
}

want=$(value "$ci" BETTERLEAKS_VERSION) || {
    echo "::error::cannot read the one BETTERLEAKS_VERSION of .github/workflows/ci.yml, so the scanner's version is unknown (backlog #0-156)"
    exit 2
}

if [ "${1:-}" = --check-pins ]; then
    [ $# -eq 1 ] || { echo "usage: $0 --check-pins" >&2; exit 2; }
    bad=0
    for name in BETTERLEAKS_LINUX_X64_VERSION BETTERLEAKS_LINUX_ARM64_VERSION; do
        got=$(value "$pin" "$name") || { echo "::error file=.devcontainer/betterleaks.pin::no single $name (backlog #0-156)"; bad=1; continue; }
        [ "$got" = "$want" ] || { echo "::error file=.devcontainer/betterleaks.pin::$name is $got, ci.yml's BETTERLEAKS_VERSION $want: bump both together (backlog #0-156)"; bad=1; }
    done
    ci_sha=$(value "$ci" BETTERLEAKS_SHA256) || { echo "::error file=.github/workflows/ci.yml::no single BETTERLEAKS_SHA256 (backlog #0-156)"; bad=1; }
    pin_sha=$(value "$pin" BETTERLEAKS_LINUX_X64_SHA256) || { echo "::error file=.devcontainer/betterleaks.pin::no single BETTERLEAKS_LINUX_X64_SHA256 (backlog #0-156)"; bad=1; }
    if [ -n "${ci_sha:-}" ] && [ -n "${pin_sha:-}" ] && [ "$ci_sha" != "$pin_sha" ]; then
        echo "::error file=.devcontainer/betterleaks.pin::BETTERLEAKS_LINUX_X64_SHA256 is not ci.yml's BETTERLEAKS_SHA256: one asset, two hashes (backlog #0-156)"
        bad=1
    fi
    [ "$bad" = 0 ] || exit 1
    echo "The devcontainer's betterleaks pins name ci.yml's $want."
    exit 0
fi

{ [ $# -eq 2 ] || { [ $# -eq 1 ] && { [ "$1" = --staged ] || [ "$1" = --text ]; }; }; } || { echo "usage: $0 <from> <to> | --staged | --text | --check-pins" >&2; exit 2; }
scanner=${BETTERLEAKS:-$(command -v betterleaks || true)}
if [ -z "$scanner" ] || [ ! -x "$scanner" ]; then
    echo "::error::no betterleaks to scan with: install betterleaks $want (the devcontainer has it; on a host, its release $want, or BETTERLEAKS=<path>) (backlog #0-156)"
    exit 2
fi
got=$("$scanner" version 2>/dev/null </dev/null | head -1 | tr -d '[:space:]')
if [ "v${got#v}" != "$want" ]; then
    echo "::error::$scanner is betterleaks ${got:-of no version}, not ci.yml's $want: another version reads other default rules, so its answer is not CI's (backlog #0-156)"
    exit 2
fi
# secret-scan.sh reads the repository it runs in, and the root files it refuses, from the working directory.
cd "$root" || exit 2
exec "$here/secret-scan.sh" "$scanner" "$@"
