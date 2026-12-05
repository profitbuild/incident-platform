#!/usr/bin/env bash
# ============================================================
# Tests .githooks/pre-commit (backlog #0-156): every commit has its staged change scanned, and a finding or a scan that
# cannot run refuses the commit, leaving HEAD and the index as they were. A temporary clone with core.hooksPath at its
# .githooks and a stub secret-scan-local.sh that records its arguments and answers as SCAN_MODE says (what the real
# scan finds in a staged change is test-secret-scan.sh's). Needs no network and no betterleaks.
# Run: .github/scripts/test-pre-commit.sh   (also run by .github/workflows/factory-guards.yml)
# ============================================================
set -uo pipefail

SRC=$(cd "$(dirname "$0")/../.." && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
failures=0
passed=0
ok()   { echo "  ok: $1"; passed=$((passed+1)); }
fail() { echo "::error::$1"; failures=$((failures+1)); }
g() { git -c user.email=t@t -c user.name=t "$@"; }

C="$WORK/clone" ARGS="$WORK/args"
mkdir -p "$C/.githooks" "$C/.github/scripts"
cp "$SRC/.githooks/pre-commit" "$C/.githooks/"
cat > "$C/.github/scripts/secret-scan-local.sh" <<'STUB'
#!/usr/bin/env bash
echo "$*" >> "$ARGS"
case "${SCAN_MODE:-clean}" in
    clean) exit 0 ;;
    found) echo "::error file=a.txt,line=1::generic-api-key in the staged change"; exit 1 ;;
    broken) echo "::error::no betterleaks to scan with"; exit 2 ;;
esac
STUB
chmod +x "$C/.github/scripts/secret-scan-local.sh"
export ARGS
(cd "$C" && git init -q -b main && g -c core.hooksPath=/dev/null commit -q --allow-empty -m base \
    && git config core.hooksPath .githooks) || { echo "::error::cannot set up the clone"; exit 1; }

# commit <name> <want 0|1> <file> — stages a change to <file> and commits it; the exit, HEAD and the index must agree
commit() {
    local name=$1 want=$2 file=$3 before rc=0 out
    : > "$ARGS"
    echo "$RANDOM" >> "$C/$file"; git -C "$C" add "$file"
    before=$(git -C "$C" rev-parse HEAD)
    out=$(cd "$C" && g commit -q -m "change $file" 2>&1) || rc=1
    if [ "$rc" != "$want" ]; then fail "$name: commit exit $rc, not $want: $out"; return; fi
    if [ "$(cat "$ARGS")" != --staged ]; then fail "$name: the scan was given '$(cat "$ARGS")', not --staged"; return; fi
    if [ "$want" = 1 ]; then
        [ "$(git -C "$C" rev-parse HEAD)" = "$before" ] || { fail "$name: a refused commit moved HEAD"; return; }
        git -C "$C" diff --cached --quiet && { fail "$name: a refused commit emptied the index"; return; }
        git -C "$C" reset -q
    fi
    LAST=$out
    ok "$name"
}

echo "pre-commit: what it scans and what it refuses"
commit "a clean staged change is committed, scanned with --staged" 0 app.txt
SCAN_MODE=found commit "a finding refuses the commit, HEAD and the index left as they were" 1 a.txt
case "$LAST" in *"generic-api-key in the staged change"*"the commit is refused"*"gitleaks:allow: <why it is none>"*) ok "the refusal shows the scan's lines and how to fix it" ;;
    *) fail "the refusal does not show the scan's lines and the fix: $LAST" ;; esac
SCAN_MODE=broken commit "a scan that cannot run refuses the commit" 1 a.txt
case "$LAST" in *"no betterleaks to scan with"*) ok "the refusal says the scan could not run" ;; *) fail "the refusal hides why: $LAST" ;; esac
mkdir -p "$C/sub"
: > "$ARGS"; echo x > "$C/sub/b.txt"; git -C "$C" add sub/b.txt
if (cd "$C/sub" && g commit -q -m sub >/dev/null 2>&1) && [ "$(cat "$ARGS")" = --staged ]; then ok "a commit made from a subdirectory is scanned too"
else fail "a commit from a subdirectory: '$(cat "$ARGS")'"; fi

if [ "$failures" -gt 0 ]; then echo "$failures pre-commit case(s) failed"; exit 1; fi
echo "All $passed pre-commit cases passed."
