#!/usr/bin/env bash
# ============================================================
# Tests for .github/scripts/check-plugin-pin.sh (backlog #0-351 step 8b): a pin naming a state of the source's main
# passes, the merge commit of a pull request included; a pull request's own commit, reachable from main only through
# a merge, fails, as do a commit of an unmerged branch (a tag named main pointing to it: the branch is what is read) and one the source does not have; a pin with a second
# PLUGIN_SOURCE or PLUGIN_COMMIT line, another source, a commit that is not 40 lowercase hex characters, a line ending
# in CR and a missing pin fail; a source that cannot be fetched fails. Local file:// repositories only: no network.
# Run: .github/scripts/test-check-plugin-pin.sh   (also run by .github/workflows/factory-guards.yml)
# ============================================================
set -uo pipefail

CHECK=$(cd "$(dirname "$0")" && pwd)/check-plugin-pin.sh
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
failures=0
ok() { echo "  ok: $1"; }
fail() { echo "::error::$1"; failures=$((failures+1)); }
g() { git -c user.name=t -c user.email=t@example.invalid -c commit.gpgsign=false "$@"; }

# The source: main with two commits, then a pull request of two commits merged with a merge commit, and a branch
# never merged, which a tag named main also points to.
source=$WORK/source
url="file://$source"
g init -q -b main "$source"
g -C "$source" commit -q --allow-empty -m one
g -C "$source" commit -q --allow-empty -m two
first=$(g -C "$source" rev-parse HEAD)
g -C "$source" switch -q -c pr
g -C "$source" commit -q --allow-empty -m "pr before review"
unreviewed=$(g -C "$source" rev-parse HEAD)
g -C "$source" commit -q --allow-empty -m "pr after review"
g -C "$source" switch -q main
g -C "$source" merge -q --no-ff -m "merge pr" pr
merged=$(g -C "$source" rev-parse HEAD)
g -C "$source" switch -q -c unmerged
g -C "$source" commit -q --allow-empty -m "never merged"
unmerged=$(g -C "$source" rev-parse HEAD)
g -C "$source" switch -q main
g -C "$source" tag main "$unmerged"

pin=$WORK/plugin.pin
write() { printf '%s' "$1" > "$pin"; }
expect() { # <name> <exit> <text in the output>
    local out rc
    out=$("$CHECK" "$pin" "$url" 2>&1); rc=$?
    if [ "$rc" = "$2" ] && grep -qF -- "$3" <<<"$out"; then ok "$1"; else fail "$1: exit $rc, output: $out"; fi
}

write "PLUGIN_SOURCE=$url"$'\n'"PLUGIN_COMMIT=$merged"$'\n'
expect "the merge commit of a pull request, main's head, passes" 0 "is a state of"
write "# a comment"$'\n'"PLUGIN_SOURCE=$url"$'\n'"PLUGIN_COMMIT=$first"$'\n'
expect "an earlier state of main passes" 0 "is a state of"
write "PLUGIN_SOURCE=$url"$'\n'"PLUGIN_COMMIT=$unreviewed"$'\n'
expect "a pull request's own commit, reachable only through a merge, fails" 1 "not a state of"
write "PLUGIN_SOURCE=$url"$'\n'"PLUGIN_COMMIT=$unmerged"$'\n'
expect "a commit of a branch never merged, a tag named main pointing to it, fails" 1 "not a state of"
write "PLUGIN_SOURCE=$url"$'\n'"PLUGIN_COMMIT=$(printf '1%.0s' {1..40})"$'\n'
expect "a commit the source does not have fails" 1 "not a state of"
write "PLUGIN_SOURCE=file://$WORK/elsewhere"$'\n'"PLUGIN_SOURCE=$url"$'\n'"PLUGIN_COMMIT=$merged"$'\n'
expect "a second PLUGIN_SOURCE line fails" 1 "exactly one"
write "PLUGIN_SOURCE=$url"$'\n'"PLUGIN_COMMIT=$merged"$'\n'"PLUGIN_COMMIT=$first"$'\n'
expect "a second PLUGIN_COMMIT line fails" 1 "exactly one"
write "PLUGIN_SOURCE=file://$WORK/elsewhere"$'\n'"PLUGIN_COMMIT=$merged"$'\n'
expect "another source fails" 1 "does not name"
write "PLUGIN_SOURCE=$url"$'\r\n'"PLUGIN_COMMIT=$merged"$'\r\n'
expect "a line ending in CR fails" 1 "does not name"
write "PLUGIN_SOURCE=$url"$'\n'"PLUGIN_COMMIT=$(tr a-f A-F <<<"$merged")"$'\n'
expect "an upper-case commit fails" 1 "40 hex"
write "PLUGIN_SOURCE=$url"$'\n'"PLUGIN_COMMIT=${merged:0:12}"$'\n'
expect "a short commit fails" 1 "40 hex"
rm -f "$pin"
expect "a missing pin fails" 1 "does not exist"

out=$("$CHECK" "$pin" 2>&1); rc=$?
if [ "$rc" != 0 ]; then ok "a missing argument fails"; else fail "a missing argument passed: $out"; fi
write "PLUGIN_SOURCE=file://$WORK/absent"$'\n'"PLUGIN_COMMIT=$merged"$'\n'
out=$("$CHECK" "$pin" "file://$WORK/absent" 2>&1); rc=$?
if [ "$rc" = 1 ] && grep -qF "cannot fetch" <<<"$out"; then ok "a source that cannot be fetched fails"
else fail "an unfetchable source: exit $rc, output: $out"; fi

if [ "$failures" -gt 0 ]; then echo "$failures check-plugin-pin case(s) failed."; exit 1; fi
echo "All check-plugin-pin cases passed."
