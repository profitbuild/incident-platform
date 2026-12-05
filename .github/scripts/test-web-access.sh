#!/usr/bin/env bash
# ============================================================
# Tests for .github/scripts/check-web-access.sh: it passes on the repository's own files and fails when an
# agent other than the verifier gets WebFetch (or any agent WebSearch, or one declares no tools), when the
# verifier gets more than Read and WebFetch, when the plugin's hooks.json loses the hook or the verifier's read scope or
# widens it past the gate's files (backlog #0-346), when the autopilot's settings allow a host off the list or a bare
# WebFetch, when the owner's settings allow WebFetch, and when the firewall does not open a host of the list (#0-160).
# Run: .github/scripts/test-web-access.sh   (also run by .github/workflows/factory-guards.yml)
# ============================================================
set -uo pipefail

SRC=$(cd "$(dirname "$0")/../.." && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
failures=0
CHECK="$SRC/.github/scripts/check-web-access.sh"
AP="$SRC/.claude/settings.autopilot.json"
SH="$SRC/.claude/settings.json"
AG="$SRC/plugins/autopilot/agents"
PA="$WORK/no-project-agents"   # the product's own agents: none here (backlog #0-347)
mkdir -p "$PA"
CFG="$SRC/.factory/autopilot.json"
FW="$SRC/.devcontainer/init-firewall.sh"
HJ="$SRC/plugins/autopilot/hooks/hooks.json"

# expect <0|1> <name> [settings.autopilot.json] [settings.json] [agents dir] [autopilot.json] [firewall] [hooks.json]
#        [project agents dir]
expect() {
    local want=$1 name=$2; shift 2
    local rc
    (cd "$SRC" && "$CHECK" "${1:-$AP}" "${2:-$SH}" "${3:-$AG}" "${4:-$CFG}" "${5:-$FW}" "${6:-$HJ}" "${7:-$PA}" >/dev/null 2>&1); rc=$?
    if [ "$rc" -eq "$want" ]; then echo "  ok: $name"; else echo "::error::$name: expected exit $want, got $rc"; failures=$((failures+1)); fi
}
# agents_with <file> <sed expression> — a copy of the agents directory with one definition changed.
agents_with() {
    local dir; dir=$(mktemp -d "$WORK/agents.XXXX")
    cp "$AG"/*.md "$dir/"
    sed -i.bak "$2" "$dir/$1" && rm -f "$dir/$1.bak"
    printf '%s' "$dir"
}

echo "check-web-access"
expect 0 "the repository's own files"

expect 1 "a reviewer with WebFetch"            "$AP" "$SH" "$(agents_with review-security.md 's/^tools: .*/tools: Read, Grep, Glob, Bash, WebFetch/')"
expect 1 "an agent with WebSearch"             "$AP" "$SH" "$(agents_with planner.md 's/^tools: .*/&, WebSearch/')"
expect 1 "an agent without tools:"             "$AP" "$SH" "$(agents_with shipper.md '/^tools:/d')"
expect 1 "the verifier with Bash"              "$AP" "$SH" "$(agents_with verifier.md 's/^tools: .*/tools: Read, WebFetch, Bash/')"
expect 1 "the verifier with WebSearch"         "$AP" "$SH" "$(agents_with verifier.md 's/^tools: .*/tools: Read, WebFetch, WebSearch/')"
# The backticks are Markdown's code quotes in the sed expressions, not command substitutions (backlog #0-149).
# shellcheck disable=SC2016
expect 1 "the verifier names a prefix the configuration lacks" "$AP" "$SH" "$(agents_with verifier.md 's/`spring.io\/security\/`/`spring.io\/security\/`, `example.com\/x\/`/')"
# shellcheck disable=SC2016
expect 1 "the verifier omits a prefix of the configuration" "$AP" "$SH" "$(agents_with verifier.md 's/, `spring.io\/security\/`//')"
expect 1 "the verifier missing"                "$AP" "$SH" "$(d=$(agents_with verifier.md 's/x/x/'); rm "$d/verifier.md"; printf '%s' "$d")"

# The plugin's hooks.json (backlog #0-346): the hook and the verifier's read scope, wired once.
jq '.hooks.PreToolUse |= map(select(.matcher != "WebFetch"))' "$HJ" > "$WORK/hj-no-hook.json"
expect 1 "hooks.json: the hook removed"         "$AP" "$SH" "$AG" "$CFG" "$FW" "$WORK/hj-no-hook.json"
jq '(.hooks.PreToolUse[] | select(.matcher == "WebFetch") | .hooks[0].command) |= . + " --interactive"' "$HJ" > "$WORK/hj-interactive.json"
expect 1 "hooks.json: the hook pinned to --interactive" "$AP" "$SH" "$AG" "$CFG" "$FW" "$WORK/hj-interactive.json"
jq '(.hooks.PreToolUse[] | select(.matcher == "WebFetch") | .matcher) = "Read|WebFetch"' "$HJ" > "$WORK/hj-matcher.json"
expect 0 "hooks.json: a matcher naming WebFetch among others" "$AP" "$SH" "$AG" "$CFG" "$FW" "$WORK/hj-matcher.json"
jq '.hooks.PreToolUse |= map(select(.matcher != "Read"))' "$HJ" > "$WORK/hj-no-read.json"
expect 1 "hooks.json: the verifier's read scope removed" "$AP" "$SH" "$AG" "$CFG" "$FW" "$WORK/hj-no-read.json"
jq '(.hooks.PreToolUse[] | select(.matcher == "Read") | .hooks[0].command) |= sub(" --agent autopilot:verifier"; "")' "$HJ" > "$WORK/hj-read-all.json"
expect 1 "hooks.json: the read scope without --agent autopilot:verifier" "$AP" "$SH" "$AG" "$CFG" "$FW" "$WORK/hj-read-all.json"
jq --arg names " --name '[^']*'" '(.hooks.PreToolUse[] | select(.matcher == "Read") | .hooks[0].command) |= gsub($names; "")' "$HJ" > "$WORK/hj-read-runs.json"
expect 1 "hooks.json: the read scope widened to .ai/runs/" "$AP" "$SH" "$AG" "$CFG" "$FW" "$WORK/hj-read-runs.json"
jq '(.hooks.PreToolUse[] | select(.matcher == "Read") | .matcher) = "Write"' "$HJ" > "$WORK/hj-read-write.json"
expect 1 "hooks.json: the read scope on a Write matcher" "$AP" "$SH" "$AG" "$CFG" "$FW" "$WORK/hj-read-write.json"

jq '.permissions.allow += ["WebFetch"]' "$AP" > "$WORK/ap-bare.json"
expect 1 "autopilot: a bare WebFetch allow"    "$WORK/ap-bare.json"
jq '.permissions.allow += ["WebFetch(domain:example.com)"]' "$AP" > "$WORK/ap-host.json"
expect 1 "autopilot: a host off the list"      "$WORK/ap-host.json"
jq '.permissions.allow += ["WebFetch(domain:*.osv.dev)"]' "$AP" > "$WORK/ap-wild.json"
expect 1 "autopilot: a wildcard host"          "$WORK/ap-wild.json"
jq '.permissions.allow |= map(select(. != "WebFetch(domain:osv.dev)"))' "$AP" > "$WORK/ap-missing.json"
expect 1 "autopilot: a host of the list not allowed" "$WORK/ap-missing.json"
jq '.permissions.deny |= map(select(. != "WebSearch"))' "$AP" > "$WORK/ap-search.json"
expect 1 "autopilot: WebSearch not denied"     "$WORK/ap-search.json"
jq '.permissions.allow = ["WebFetch(domain:osv.dev)"]' "$SH" > "$WORK/sh-allow.json"
expect 1 "owner: a WebFetch allow rule"        "$AP" "$WORK/sh-allow.json"

sed 's/ api\.osv\.dev / /' "$FW" > "$WORK/fw-missing.sh"
expect 1 "firewall: a host of the list not open" "$AP" "$SH" "$AG" "$CFG" "$WORK/fw-missing.sh"
printf 'echo nothing\n' > "$WORK/fw-none.sh"
expect 1 "firewall: no ALLOWED_DOMAINS"        "$AP" "$SH" "$AG" "$CFG" "$WORK/fw-none.sh"

# The allow-list is the configuration's verifierDomains (backlog #0-346 step 4a.2b): a configuration without it, or
# with an empty one, fails (review round 1 of step 4a.2b: this case passed a shell script, the hook's old copy, and
# passed only because jq could not parse it).
jq 'del(.verifierDomains)' "$CFG" > "$WORK/cfg-no-domains.json"
expect 1 "a configuration without verifierDomains" "$AP" "$SH" "$AG" "$WORK/cfg-no-domains.json"
jq '.verifierDomains = []' "$CFG" > "$WORK/cfg-empty-domains.json"
expect 1 "a configuration with no verifierDomains" "$AP" "$SH" "$AG" "$WORK/cfg-empty-domains.json"
jq '.verifierDomains += ["example.com/x/"]' "$CFG" > "$WORK/cfg-extra-domain.json"
expect 1 "a configuration naming a host the settings do not allow" "$AP" "$SH" "$AG" "$WORK/cfg-extra-domain.json"

# Backlog #0-347: the agents are the plugin's; the read scope is keyed on autopilot:verifier, and a product's own agents
# (.claude/agents/) are held to rule 1 too.
jq '(.hooks.PreToolUse[] | select(.matcher == "Read") | .hooks[0].command) |= sub("autopilot:verifier"; "verifier")' "$HJ" > "$WORK/hj-read-bare.json"
expect 1 "hooks.json: the read scope keyed on a bare verifier" "$AP" "$SH" "$AG" "$CFG" "$FW" "$WORK/hj-read-bare.json"
mkdir -p "$WORK/pa-fetch" && printf -- '---\nname: helper\ndescription: d\ntools: Read, WebFetch\n---\n' > "$WORK/pa-fetch/helper.md"
expect 1 "a product's own agent with WebFetch" "$AP" "$SH" "$AG" "$CFG" "$FW" "$HJ" "$WORK/pa-fetch"
mkdir -p "$WORK/pa-verifier" && cp "$AG/verifier.md" "$WORK/pa-verifier/verifier.md"
expect 1 "a product's own verifier beside the plugin's" "$AP" "$SH" "$AG" "$CFG" "$FW" "$HJ" "$WORK/pa-verifier"
mkdir -p "$WORK/pa-plain" && printf -- '---\nname: helper\ndescription: d\ntools: Read\n---\n' > "$WORK/pa-plain/helper.md"
expect 0 "a product's own agent without web access" "$AP" "$SH" "$AG" "$CFG" "$FW" "$HJ" "$WORK/pa-plain"

if [ "$failures" -gt 0 ]; then echo "$failures web access test(s) failed"; exit 1; fi
echo "All web access tests passed."
