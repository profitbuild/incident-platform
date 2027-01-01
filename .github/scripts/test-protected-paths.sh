#!/usr/bin/env bash
# ============================================================
# Tests for .github/scripts/check-protected-paths.sh: it passes on the repository's own files and fails when
# the settings miss a deny rule, when the hook lets a write through, when CODEOWNERS misses an owner-only
# path, or when the list cannot be read; and, the other way (backlog #0-168), when a copy protects a path the
# list lacks, or the hook's patterns in the settings miss an entry. Those cases name the message they must give, so a
# case cannot pass on another rule's refusal.
# Run: .github/scripts/test-protected-paths.sh   (also run by .github/workflows/factory-guards.yml)
# ============================================================
set -uo pipefail

SRC=$(cd "$(dirname "$0")/../.." && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
failures=0
CHECK="$SRC/.github/scripts/check-protected-paths.sh"

# expect <0|1> <name> <args...>   (run from the repository root, like CI)
expect() {
    local want=$1 name=$2; shift 2
    local rc
    (cd "$SRC" && "$CHECK" "$@" >/dev/null 2>&1); rc=$?
    if [ "$rc" -eq "$want" ]; then echo "  ok: $name"; else echo "::error::$name: expected exit $want, got $rc"; failures=$((failures+1)); fi
}

# expect_msg <name> <regex the output must match> <args...> — exit 1 with that message.
expect_msg() {
    local name=$1 re=$2 out rc; shift 2
    out=$(cd "$SRC" && "$CHECK" "$@" 2>&1); rc=$?
    if [ "$rc" -eq 1 ] && grep -qE -- "$re" <<<"$out"; then echo "  ok: $name"
    else echo "::error::$name: expected exit 1 and /$re/, got $rc: $out"; failures=$((failures+1)); fi
}
SETTINGS=$SRC/.claude/settings.autopilot.json

echo "check-protected-paths"
expect 0 "the repository's own copies cover the list"

jq '.permissions.deny |= map(select(. != "Edit(./mvnw)"))' "$SRC/.claude/settings.autopilot.json" > "$WORK/no-edit.json"
expect 1 "a missing deny for a build-config file fails" "$WORK/no-edit.json"

printf '#!/usr/bin/env bash\ncat >/dev/null\nexit 0\n' > "$WORK/open-hook.sh"
expect 1 "a hook that lets writes through fails" "$SRC/.claude/settings.autopilot.json" "$WORK/open-hook.sh"

# The shadow-mode catch-all (`*`, backlog #0-113) still matches the path, and does not count as its rule.
grep -v '^/.ai/audit/decisions.md' "$SRC/.github/CODEOWNERS" > "$WORK/CODEOWNERS-missing"
expect 1 "a protected path without a CODEOWNERS rule fails" "$SRC/.claude/settings.autopilot.json" "$SRC/plugins/autopilot/hooks/guard-protected-bash.sh" "$WORK/CODEOWNERS-missing"

printf '/.ai/   @owner\n/.claude/ @owner\n/.github/ @owner\n/architecture-tests/ @owner\n/AGENTS.md @owner\n/scripts/ @owner\n/.devcontainer/ @owner\n/.factory/ @owner\n/plugins/ @owner\n/.githooks/ @owner\n' > "$WORK/CODEOWNERS-parents"
expect 0 "a rule for a directory above covers it" "$SRC/.claude/settings.autopilot.json" "$SRC/plugins/autopilot/hooks/guard-protected-bash.sh" "$WORK/CODEOWNERS-parents"

{ cat "$SRC/.github/CODEOWNERS"; echo '/.github/workflows/'; } > "$WORK/CODEOWNERS-unowned"
expect 1 "a later narrower line without an owner fails (last match wins)" "$SRC/.claude/settings.autopilot.json" "$SRC/plugins/autopilot/hooks/guard-protected-bash.sh" "$WORK/CODEOWNERS-unowned"

{ echo '/.github/workflows/'; cat "$SRC/.github/CODEOWNERS"; } > "$WORK/CODEOWNERS-unowned-first"
expect 0 "an unowned line before the owned one is overridden" "$SRC/.claude/settings.autopilot.json" "$SRC/plugins/autopilot/hooks/guard-protected-bash.sh" "$WORK/CODEOWNERS-unowned-first"

printf '* @owner\n' > "$WORK/CODEOWNERS-star"
# The shadow-mode catch-all (backlog #0-113) is not a protected path's own rule: removed in phase 3, it would take
# every path with it.
expect 1 "a global * rule alone is no path's own rule" "$SRC/.claude/settings.autopilot.json" "$SRC/plugins/autopilot/hooks/guard-protected-bash.sh" "$WORK/CODEOWNERS-star"

{ cat "$SRC/.github/CODEOWNERS"; echo '*'; } > "$WORK/CODEOWNERS-star-last"
expect 1 "a last * line without an owner takes every review away" "$SRC/.claude/settings.autopilot.json" "$SRC/plugins/autopilot/hooks/guard-protected-bash.sh" "$WORK/CODEOWNERS-star-last"

echo "check-protected-paths: the other way, nothing in a copy the list lacks (backlog #0-168)"
jq '.permissions.deny += ["Edit(./.zshrc)"]' "$SETTINGS" > "$WORK/extra-deny.json"
expect_msg "a deny of a path the list lacks fails" 'denies Edit\(\./\.zshrc\), but .* lists no \.zshrc' "$WORK/extra-deny.json"
jq '.permissions.deny += ["Edit(./.node-version/**)"]' "$SETTINGS" > "$WORK/dir-deny.json"
expect_msg "a deny of a file entry as a directory fails" 'lists no \.node-version/' "$WORK/dir-deny.json"
jq '.permissions.deny += ["Edit(**/.zshrc)"]' "$SETTINGS" > "$WORK/odd-deny.json"
expect_msg "a path deny in another spelling than ./ fails" 'denies Edit\(\*\*/\.zshrc\): write a path deny as Edit\(\./' "$WORK/odd-deny.json"
jq '.permissions.deny += ["Bash(rm -rf *)", "Read(./secret.txt)"]' "$SETTINGS" > "$WORK/other-deny.json"
expect 0 "denies of other tools are not paths of the list" "$WORK/other-deny.json"
# The hook's patterns come from the settings (backlog #0-372 AC1): one that drops an entry lets its write through.
jq '.env.FACTORY_PROTECTED_RE |= sub("AGENTS\\\\\\.md\\|"; "")' "$SETTINGS" > "$WORK/short-pattern.json"
grep -q 'AGENTS' <(jq -r .env.FACTORY_PROTECTED_RE "$WORK/short-pattern.json") && { echo "::error::the short-pattern case did not change the pattern"; failures=$((failures+1)); }
expect_msg "a pattern missing an entry fails" 'lets a shell write to AGENTS\.md through' "$WORK/short-pattern.json"
jq 'del(.env.FACTORY_PROTECTED_RE)' "$SETTINGS" > "$WORK/no-pattern.json"
expect_msg "settings without the hook's pattern fail, not pass on a hook that refuses all" 'carries no env.FACTORY_PROTECTED_RE' "$WORK/no-pattern.json"
jq '.env.FACTORY_PROTECTED_RUN_RE = ""' "$SETTINGS" > "$WORK/no-run-pattern.json"
expect_msg "no run pattern: the wrapper unguarded fails" 'lets a shell write to mvnw through' "$WORK/no-run-pattern.json"

# The entries the hook reads a path write against (backlog #0-372 AC9): one that drops an entry lets its git rm through.
jq '.env.FACTORY_PROTECTED_ENTRIES |= (split(":") | map(select(. != "AGENTS.md")) | join(":"))' "$SETTINGS" > "$WORK/short-entries.json"
expect_msg "the entries missing one fails" 'lets git rm -r AGENTS\.md through' "$WORK/short-entries.json"
jq 'del(.env.FACTORY_PROTECTED_ENTRIES)' "$SETTINGS" > "$WORK/no-entries.json"
expect_msg "settings without the entries fail, not pass on a hook that refuses every path write" 'carries no env.FACTORY_PROTECTED_ENTRIES' "$WORK/no-entries.json"

# The hook's pattern of the secret files (backlog #0-211): without it, or with one it cannot use, the hook refuses every
# command, and every probe would pass on nothing.
jq 'del(.env.FACTORY_SECRET_RE)' "$SETTINGS" > "$WORK/no-secrets.json"
expect_msg "settings without the secret files' pattern fail, not pass on a hook that refuses all" 'carries no env.FACTORY_SECRET_RE' "$WORK/no-secrets.json"
jq '.env.FACTORY_SECRET_RE = "("' "$SETTINGS" > "$WORK/bad-secrets.json"
expect_msg "a pattern the hook cannot use fails" 'which no list names, so its refusals below prove nothing' "$WORK/bad-secrets.json"
printf '#!/usr/bin/env bash\ncat >/dev/null\nexit 2\n' > "$WORK/closed-hook.sh"
expect_msg "a hook that refuses everything fails" 'which no list names, so its refusals below prove nothing' "$SETTINGS" "$WORK/closed-hook.sh"

echo '{"permissions":{"deny":[]}}' > "$WORK/empty.json"
expect 1 "settings without deny rules fail" "$WORK/empty.json"

# The list itself unreadable: a copy of the repository without the file.
git clone -q "$SRC" "$WORK/clone" 2>/dev/null || cp -R "$SRC" "$WORK/clone"
mkdir -p "$WORK/clone/plugins/autopilot/scripts" && cp "$SRC/plugins/autopilot/scripts/_protected.sh" "$WORK/clone/plugins/autopilot/scripts/"
cp "$CHECK" "$WORK/clone/.github/scripts/"
cp "$SRC/.claude/settings.autopilot.json" "$WORK/clone/.claude/"
mkdir -p "$WORK/clone/plugins/autopilot/hooks" && cp "$SRC/plugins/autopilot/hooks/guard-protected-bash.sh" "$SRC/plugins/autopilot/hooks/_lib.sh" "$WORK/clone/plugins/autopilot/hooks/"
# A path dropped from the list while the settings still protect it (backlog #0-168): a build-config one, since the
# runtime list holds .git/ alone since #0-236 and an empty list fails closed on its own (the case below).
# The backticks are the list's Markdown, matched literally (backlog #0-168).
# shellcheck disable=SC2016
grep -v '^- `\.node-version`' "$SRC/.ai/rules/protected-paths.md" > "$WORK/clone/.ai/rules/protected-paths.md"
out=$(cd "$WORK/clone" && .github/scripts/check-protected-paths.sh 2>&1); rc=$?
# The hook's pattern, in the same settings, is held to the list by autopilot-settings --check (backlog #0-372 AC1).
if [ "$rc" -eq 1 ] && grep -q 'denies Edit(./.node-version)' <<<"$out"; then echo "  ok: a path dropped from the list, still denied, fails"
else echo "::error::a path dropped from the list: expected exit 1 naming the deny, got $rc: $out"; failures=$((failures+1)); fi
rm -f "$WORK/clone/.ai/rules/protected-paths.md"
rc=0; (cd "$WORK/clone" && .github/scripts/check-protected-paths.sh >/dev/null 2>&1) || rc=$?
if [ "$rc" -eq 1 ]; then echo "  ok: no list: fail closed"; else echo "::error::no list: expected exit 1, got $rc"; failures=$((failures+1)); fi

if [ "$failures" -gt 0 ]; then echo "$failures protected-path test(s) failed"; exit 1; fi
echo "All protected-path tests passed."
