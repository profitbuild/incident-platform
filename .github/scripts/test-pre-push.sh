#!/usr/bin/env bash
# ============================================================
# Tests .githooks/pre-push (backlog #0-156): which commits a push has scanned, and that a finding or a scan that cannot
# run refuses the push. A temporary clone with core.hooksPath at its .githooks, a bare remote, and a stub
# secret-scan-local.sh that records each range it is given and answers as SCAN_MODE says (what the real scan finds is
# test-secret-scan.sh's and test-secret-scan-local.sh's). Needs no network and no betterleaks.
# Run: .github/scripts/test-pre-push.sh   (also run by .github/workflows/factory-guards.yml)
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

C="$WORK/clone" REMOTE="$WORK/remote.git" RANGES="$WORK/ranges"
git init -q --bare -b main "$REMOTE"
mkdir -p "$C/.githooks" "$C/.github/scripts"
cp "$SRC/.githooks/pre-push" "$C/.githooks/"
cat > "$C/.github/scripts/secret-scan-local.sh" <<'STUB'
#!/usr/bin/env bash
echo "$1..$2" >> "$RANGES"
case "${SCAN_MODE:-clean}" in
    clean) exit 0 ;;
    found) echo "::error file=a.txt,line=1::generic-api-key in commit ${2:0:12}"; exit 1 ;;
    broken) echo "::error::no betterleaks to scan with"; exit 2 ;;
esac
STUB
chmod +x "$C/.github/scripts/secret-scan-local.sh"
(cd "$C" && git init -q -b main && git config core.hooksPath .githooks && git remote add origin "$REMOTE" \
    && g add -A && g commit -qm base) || { echo "::error::cannot set up the clone"; exit 1; }
export RANGES

# push <name> <want 0|1> <expected ranges, one per line, or -> <git push args...> — the push's exit and the ranges scanned
push() {
    local name=$1 want=$2 ranges=$3 rc=0 out; shift 3
    : > "$RANGES"
    out=$(cd "$C" && git push -q "$@" 2>&1) || rc=1
    if [ "$rc" != "$want" ]; then fail "$name: push exit $rc, not $want: $out"; return; fi
    local got; got=$(cat "$RANGES")
    [ "$ranges" = - ] && ranges=""
    if [ "$got" != "$ranges" ]; then fail "$name: scanned '$got', not '$ranges'"; return; fi
    ok "$name"
}
sha() { git -C "$C" rev-parse "$1"; }

echo "pre-push: what a push has scanned"
# The first push of main: no remote branch, no origin/main yet, so nothing to scan from: refused, nothing pushed.
push "a first push with no remote default branch to scan from: refused" 1 - origin main
if git -C "$REMOTE" rev-parse -q --verify refs/heads/main >/dev/null; then fail "the refused push reached the remote"; else ok "the refused push reached nothing"; fi
# Seed the remote past the hook, as the repository's first commit would be.
(cd "$C" && git -c core.hooksPath=/dev/null push -q origin main && git fetch -q origin && git remote set-head origin main >/dev/null)
(cd "$C" && echo a > a.txt && g add -A && g commit -qm a)
push "an update scans <remote oid>..<local oid>" 0 "$(sha origin/main)..$(sha main)" origin main
(cd "$C" && git switch -qc feat/x && echo b > b.txt && g add -A && g commit -qm b && echo c > c.txt && g add -A && g commit -qm c)
push "a new branch scans from its merge base with origin's default branch" 0 "$(sha main)..$(sha feat/x)" origin feat/x
(cd "$C" && g commit -q --amend -m c2)
push "a force-push scans from the remote's commit (what the remote lacks)" 0 "$(sha origin/feat/x)..$(sha feat/x)" --force origin feat/x
push "a deletion is not scanned" 0 - origin :feat/x
(cd "$C" && git switch -q main)
push "nothing new: nothing scanned" 0 - origin main

echo "pre-push: what refuses the push"
(cd "$C" && echo d > d.txt && g add -A && g commit -qm d)
before=$(git -C "$REMOTE" rev-parse main)
SCAN_MODE=found push "a finding refuses the push" 1 "$(sha origin/main)..$(sha main)" origin main
if [ "$(git -C "$REMOTE" rev-parse main)" = "$before" ]; then ok "the refused push left the remote as it was"; else fail "the refused push reached the remote"; fi
SCAN_MODE=broken push "a scan that cannot run refuses the push" 1 "$(sha origin/main)..$(sha main)" origin main
out=$(cd "$C" && SCAN_MODE=found git push -q origin main 2>&1)
case "$out" in *"generic-api-key in commit"*"the push is refused"*) ok "the refusal shows the scan's lines and says the push is refused" ;;
    *) fail "the refusal does not show the scan's lines: $out" ;; esac
(cd "$C" && git switch -qc feat/y && echo e > e.txt && g add -A && g commit -qm e && git switch -qc feat/z && echo f > f.txt && g add -A && g commit -qm f)
SCAN_MODE=found push "two refs in one push: each scanned, the push refused" 1 "$(printf '%s..%s\n%s..%s' "$(sha origin/main)" "$(sha feat/y)" "$(sha origin/main)" "$(sha feat/z)")" origin feat/y feat/z

if [ "$failures" -gt 0 ]; then echo "$failures pre-push case(s) failed"; exit 1; fi
echo "All $passed pre-push cases passed."
