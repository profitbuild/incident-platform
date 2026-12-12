#!/usr/bin/env bash
# ============================================================
# The autopilot plugin's pin names a reviewed state of the plugin's own repository (backlog #0-351 step 8b, ADR-0070
# amended): `.factory/plugin.pin` holds exactly one PLUGIN_SOURCE and one PLUGIN_COMMIT line (autopilot-vendor reads
# the first of each, so a second line would be one this check reads and the script does not), the source is the one
# expected, and the commit is on the first-parent line of that repository's main: a state main was in after a merge,
# not a pull request's commit before its review's fixes, which merging with a merge commit also makes reachable from
# main (the independent review of 8b). The copy itself is autopilot-vendor --check's (Factory guards runs both).
#
#   check-plugin-pin.sh <pin file> <expected source URL>
#
# Only the source's commits are fetched (`--filter=tree:0`), into a throwaway bare repository: none of its hooks or
# configuration runs. Exit 0 when the pin holds; 1 with an `::error` line when it does not or the history cannot be
# read (fail closed). Run by .github/workflows/factory-guards.yml ("The autopilot plugin is the pinned commit's"),
# tested by test-check-plugin-pin.sh.
# ============================================================
set -euo pipefail

pin=${1:?usage: check-plugin-pin.sh <pin file> <expected source URL>}
source_url=${2:?usage: check-plugin-pin.sh <pin file> <expected source URL>}
fail() { echo "::error file=$pin::$1"; exit 1; }

[ -f "$pin" ] || fail "$pin does not exist"
if [ "$(grep -c '^PLUGIN_SOURCE=' "$pin")" != 1 ] || [ "$(grep -c '^PLUGIN_COMMIT=' "$pin")" != 1 ]; then
    fail "$pin must hold exactly one PLUGIN_SOURCE and one PLUGIN_COMMIT line"
fi
grep -qxF "PLUGIN_SOURCE=$source_url" "$pin" || fail "$pin does not name $source_url as PLUGIN_SOURCE"
commit=$(sed -n 's/^PLUGIN_COMMIT=\([0-9a-f]\{40\}\)$/\1/p' "$pin")
[ -n "$commit" ] || fail "$pin holds no PLUGIN_COMMIT of 40 hex characters"

history=$(mktemp -d)
trap 'rm -rf "$history"' EXIT
git init -q --bare "$history"
# The branch by its full name: a short `main` names a tag `main` first, if the source has one (round 4 of the review
# of 8b, security), whose history may hold any commit.
git -C "$history" fetch -q --filter=tree:0 "$source_url" refs/heads/main 2>/dev/null || fail "cannot fetch $source_url's main"
# The list is read whole before it is searched: `rev-list | grep -q` under pipefail fails when grep stops early.
line=$(git -C "$history" rev-list --first-parent FETCH_HEAD) || fail "cannot read $source_url's main"
grep -qx "$commit" <<<"$line" || fail "PLUGIN_COMMIT $commit is not a state of $source_url's main (its first-parent line)"
echo "check-plugin-pin: $commit is a state of $source_url's main"
