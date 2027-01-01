#!/usr/bin/env bash
# ============================================================
# Tests .github/scripts/secret-scan-local.sh (backlog #0-156): which betterleaks it runs, that it refuses one of
# another version than ci.yml's, and --check-pins on the devcontainer's pin file. In a temporary repository with
# copies of both scripts, a ci.yml and a betterleaks.pin of the case's, and a stub betterleaks that answers `version`
# and finds nothing: what the real scanner finds is test-secret-scan.sh's. Needs no network and no betterleaks.
# Run: .github/scripts/test-secret-scan-local.sh   (also run by .github/workflows/factory-guards.yml)
# ============================================================
set -uo pipefail

SRC=$(cd "$(dirname "$0")/../.." && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
failures=0
passed=0
ok()   { echo "  ok: $1"; passed=$((passed+1)); }
fail() { echo "::error::$1"; failures=$((failures+1)); }

R="$WORK/repo"
mkdir -p "$R/.github/scripts" "$R/.github/workflows" "$R/.devcontainer" "$R/sub" "$WORK/bin" "$WORK/empty"
cp "$SRC/.github/scripts/secret-scan.sh" "$SRC/.github/scripts/secret-scan-local.sh" "$R/.github/scripts/"
X64=f8b185a39ffcece2a1ca82bf3a4e7435cd81963ffd16b7a9128daf75f35f6de7
ARM=1d39116e0a58dc94574715e2aa12a2dbd5062f193eee3fec011fef6ba06bd13b
# files <ci version> <ci sha> <x64 version> <x64 sha> <arm64 version> — writes ci.yml and betterleaks.pin as the case says
files() {
    printf 'jobs:\n  secret-scan:\n    env:\n      BETTERLEAKS_VERSION: %s\n      BETTERLEAKS_SHA256: %s\n' "$1" "$2" > "$R/.github/workflows/ci.yml"
    printf 'BETTERLEAKS_LINUX_X64_VERSION: %s\nBETTERLEAKS_LINUX_X64_SHA256: %s\nBETTERLEAKS_LINUX_ARM64_VERSION: %s\nBETTERLEAKS_LINUX_ARM64_SHA256: %s\n' \
        "$3" "$4" "$5" "$ARM" > "$R/.devcontainer/betterleaks.pin"
}
# stub <path> <version answer> — a betterleaks that prints the version and finds nothing
# shellcheck disable=SC2016 # $1 is the stub's own argument, written into it, not this shell's
stub() { printf '#!/bin/sh\n[ "$1" = version ] && { echo "%s"; exit 0; }\nexit 0\n' "$2" > "$1"; chmod +x "$1"; }
# The scripts are in the base commit, not in the range: secret-scan.sh's own lines name the marker it reads.
git -C "$R" init -q
git -C "$R" add -A
git -C "$R" -c user.email=t@t -c user.name=t commit -q -m base
BASE=$(git -C "$R" rev-parse HEAD)
echo x > "$R/sub/app.txt"; git -C "$R" add -A; git -C "$R" -c user.email=t@t -c user.name=t commit -q -m change

# run <name> <want exit> <text> <env...> -- <args...> — runs the wrapper from sub/ (not the root) with PATH limited
run() {
    local name=$1 want=$2 text=$3 out rc=0; shift 3
    local envs=()
    while [ "$1" != -- ]; do envs+=("$1"); shift; done; shift
    out=$(cd "$R/sub" && env -i HOME="$HOME" PATH="$WORK/empty:/usr/bin:/bin" "${envs[@]+"${envs[@]}"}" \
        "$R/.github/scripts/secret-scan-local.sh" "$@" 2>&1) || rc=$?
    if [ "$rc" != "$want" ]; then fail "$name: exit $rc, not $want: $out"; return; fi
    case "$out" in *"$text"*) ok "$name" ;; *) fail "$name: output does not contain '$text': $out" ;; esac
}

echo "secret-scan-local.sh: the scanner"
files v1.9.0 "$X64" v1.9.0 "$X64" v1.9.0
stub "$WORK/bin/betterleaks" 1.9.0
run "no betterleaks anywhere" 2 "no betterleaks to scan with: install betterleaks v1.9.0" -- "$BASE" HEAD
run "BETTERLEAKS at ci.yml's version scans the range from any directory" 0 "No secret in the 1 commit(s)" BETTERLEAKS="$WORK/bin/betterleaks" -- "$BASE" HEAD
run "betterleaks on PATH" 0 "No secret" PATH="$WORK/bin:/usr/bin:/bin" -- "$BASE" HEAD
stub "$WORK/bin/old" 1.8.2
run "another version is refused" 2 "is betterleaks 1.8.2, not ci.yml's v1.9.0" BETTERLEAKS="$WORK/bin/old" -- "$BASE" HEAD
stub "$WORK/bin/vprefixed" v1.9.0
run "a version printed with its v" 0 "No secret" BETTERLEAKS="$WORK/bin/vprefixed" -- "$BASE" HEAD
stub "$WORK/bin/silent" ""
run "a scanner that prints no version" 2 "of no version" BETTERLEAKS="$WORK/bin/silent" -- "$BASE" HEAD
run "BETTERLEAKS that is not executable" 2 "no betterleaks to scan with" BETTERLEAKS="$WORK/nothing" -- "$BASE" HEAD
run "one argument" 2 "usage:" BETTERLEAKS="$WORK/bin/betterleaks" -- "$BASE"
run "--staged scans the staged change" 0 "No secret in the staged change" BETTERLEAKS="$WORK/bin/betterleaks" -- --staged
run "--staged takes nothing more" 2 "usage:" BETTERLEAKS="$WORK/bin/betterleaks" -- --staged x
# Its stdin is the text's: the version question must not read it (backlog #0-436).
# shellcheck disable=SC2016 # $1 is the stub's own argument, written into it, not this shell's
printf '#!/bin/sh\n[ "$1" = version ] && { cat >/dev/null; echo 1.9.0; exit 0; }\nexit 0\n' > "$WORK/bin/reads"; chmod +x "$WORK/bin/reads"
echo "a title" > "$WORK/text"
run "--text scans the text on stdin" 0 "No secret in the text." BETTERLEAKS="$WORK/bin/reads" -- --text < "$WORK/text"
run "--text with nothing on stdin" 2 "no text to scan" BETTERLEAKS="$WORK/bin/betterleaks" -- --text < /dev/null
run "--text takes nothing more" 2 "usage:" BETTERLEAKS="$WORK/bin/betterleaks" -- --text x
run "--text with another version is refused too" 2 "not ci.yml's v1.9.0" BETTERLEAKS="$WORK/bin/old" -- --text < "$WORK/text"
run "--staged with another version is refused too" 2 "not ci.yml's v1.9.0" BETTERLEAKS="$WORK/bin/old" -- --staged
run "secret-scan.sh's own refusal comes through" 2 "is not a commit of this clone" BETTERLEAKS="$WORK/bin/betterleaks" -- deadbeefdeadbeefdeadbeefdeadbeefdeadbeef HEAD
printf 'jobs:\n  a:\n    env:\n      BETTERLEAKS_VERSION: v1.9.0\n  b:\n    env:\n      BETTERLEAKS_VERSION: v1.8.0\n' > "$R/.github/workflows/ci.yml"
run "two BETTERLEAKS_VERSION in ci.yml" 2 "cannot read the one BETTERLEAKS_VERSION" BETTERLEAKS="$WORK/bin/betterleaks" -- "$BASE" HEAD

echo "secret-scan-local.sh --check-pins"
files v1.9.0 "$X64" v1.9.0 "$X64" v1.9.0
run "the pins agree" 0 "name ci.yml's v1.9.0" -- --check-pins
files v1.9.1 "$X64" v1.9.0 "$X64" v1.9.0
run "ci.yml bumped alone" 1 "BETTERLEAKS_LINUX_X64_VERSION is v1.9.0, ci.yml's BETTERLEAKS_VERSION v1.9.1" -- --check-pins
files v1.9.0 "$X64" v1.9.0 "$X64" v1.8.0
run "the arm64 pin behind" 1 "BETTERLEAKS_LINUX_ARM64_VERSION is v1.8.0" -- --check-pins
files v1.9.0 "$ARM" v1.9.0 "$X64" v1.9.0
run "one asset, two hashes" 1 "is not ci.yml's BETTERLEAKS_SHA256" -- --check-pins
files v1.9.0 "$X64" v1.9.0 "$X64" v1.9.0
sed -i.bak '/ARM64_VERSION/d' "$R/.devcontainer/betterleaks.pin"
run "a pin line missing" 1 "no single BETTERLEAKS_LINUX_ARM64_VERSION" -- --check-pins
rm "$R/.devcontainer/betterleaks.pin"
run "no pin file" 1 "no single BETTERLEAKS_LINUX_X64_VERSION" -- --check-pins
run "--check-pins takes nothing more" 2 "usage:" -- --check-pins x

if [ "$failures" -gt 0 ]; then echo "$failures secret-scan-local case(s) failed"; exit 1; fi
echo "All $passed secret-scan-local cases passed."
