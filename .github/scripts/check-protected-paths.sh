#!/usr/bin/env bash
# ============================================================
# Checks that the copies of the protected paths that cannot read their one definition still cover it.
#   check-protected-paths.sh [settings.json] [hook] [CODEOWNERS]
# The list: .ai/rules/protected-paths.md (its "protected", "build-config" and "runtime" lists), read by
# plugins/autopilot/scripts/_protected.sh. For every entry:
#   - .claude/settings.autopilot.json denies Edit (a directory as "<dir>**"): Claude Code checks every file tool, Write
#     included, against Edit(path) rules only (backlog #0-210; the generator refuses a Write(path) rule, and its --check
#     holds this file to what it writes);
#   - plugins/autopilot/hooks/guard-protected-bash.sh blocks a shell write to it (`cp x <path>`, under a directory a
#     file in it: the text patterns; not `echo x > <path>`, which the hook refuses for any path since #0-372 AC9, so
#     it would pass on a pattern that misses the entry) and a `git rm -r` of it spelt past the text (`A''GENTS.md`: the
#     entries it reads as words, backlog #0-372 AC9) — tested by running the hook with what the settings carry (env.FACTORY_PROTECTED_RE,
#     FACTORY_PROTECTED_RUN_RE, FACTORY_PROTECTED_ENTRIES and, since #0-211, FACTORY_SECRET_RE), not by reading them. The hook
#     refuses every command when one of them is missing, and every probe here expects a refusal, so first the same two
#     commands on a path no list names must pass: a hook that refuses all would otherwise read as one that covers all;
#   - for the "protected" list: in .github/CODEOWNERS the rule GitHub applies — the LAST one that matches
#     (`*`, "/<path>", or "/<dir>/" above it) — names at least one owner, so a PR changing it needs one. A
#     later, narrower line without an owner would take the review away, and fails here. Patterns without a
#     leading "/" (match at any depth) are not interpreted; the file uses none. (The build-config list is
#     guarded on PRs by check-factory-guards.sh rule 6, which reads this list itself.)
# And the other way (backlog #0-168): every Edit(./…) deny of the settings is an entry of those lists. Before it, a copy could protect a path the list did
# not hold, and the code that reads the list (changed-paths.sh, next-item.sh, check-factory-guards.sh rule 6)
# would not apply it: .node-version was in both copies, and in the documents, before it was on the list. The hook's
# patterns are not compared that way since #0-372: autopilot-settings writes them from these same lists, and its
# --check holds them so, as it does the denies. Those copies stay static on purpose: the last line of defence must
# not depend on parsing a Markdown file.
# Fixed (backlog #0-122): the copies had drifted (the hook did not cover .ai/audit/decisions.md).
# Run by .github/workflows/factory-guards.yml; tested by .github/scripts/test-protected-paths.sh.
# ============================================================
set -uo pipefail

ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "::error::not inside the repository"; exit 1; }
settings=${1:-$ROOT/.claude/settings.autopilot.json}
hook=${2:-$ROOT/plugins/autopilot/hooks/guard-protected-bash.sh}
codeowners=${3:-$ROOT/.github/CODEOWNERS}
cd "$ROOT" || exit 1
. plugins/autopilot/scripts/_protected.sh

entries=$(protected_paths protected && protected_paths build-config && protected_paths runtime) \
    || { echo "::error::cannot read the lists of $PROTECTED_PATHS_FILE"; exit 1; }
deny=$(jq -r '.permissions.deny[]?' "$settings" 2>/dev/null) || { echo "::error::cannot read $settings"; exit 1; }
FACTORY_PROTECTED_RE=$(jq -r '.env.FACTORY_PROTECTED_RE // empty' "$settings" 2>/dev/null)
# Without it the hook refuses every probe below, so they would pass on nothing (the review of #0-372, architecture).
[ -n "$FACTORY_PROTECTED_RE" ] || { echo "::error::$settings carries no env.FACTORY_PROTECTED_RE, the hook's protected-path pattern: run plugins/autopilot/bin/autopilot-settings"; exit 1; }
FACTORY_PROTECTED_RUN_RE=$(jq -r '.env.FACTORY_PROTECTED_RUN_RE // empty' "$settings" 2>/dev/null)
FACTORY_PROTECTED_ENTRIES=$(jq -r '.env.FACTORY_PROTECTED_ENTRIES // empty' "$settings" 2>/dev/null)
# The same for the entries: without them the hook refuses every path write, so the git rm probes would pass on nothing.
[ -n "$FACTORY_PROTECTED_ENTRIES" ] || { echo "::error::$settings carries no env.FACTORY_PROTECTED_ENTRIES, the entries the hook reads a path write against: run plugins/autopilot/bin/autopilot-settings"; exit 1; }
# The hook's pattern of the secret files (backlog #0-211), without which it refuses every command.
FACTORY_SECRET_RE=$(jq -r '.env.FACTORY_SECRET_RE // empty' "$settings" 2>/dev/null)
[ -n "$FACTORY_SECRET_RE" ] || { echo "::error::$settings carries no env.FACTORY_SECRET_RE, the hook's pattern of the secret files: run plugins/autopilot/bin/autopilot-settings"; exit 1; }
export FACTORY_PROTECTED_RE FACTORY_PROTECTED_RUN_RE FACTORY_PROTECTED_ENTRIES FACTORY_SECRET_RE
[ -n "$deny" ] || { echo "::error::$settings has no deny rules"; exit 1; }
owned=$(protected_paths protected) || { echo "::error::cannot read the protected list of $PROTECTED_PATHS_FILE"; exit 1; }
owner_rules=$(grep -vE '^[[:space:]]*(#|$)' "$codeowners" 2>/dev/null) \
    || { echo "::error::cannot read $codeowners"; exit 1; }

failures=0
# The control of the probes below (backlog #0-211): the same commands on a path of no list pass.
for c in 'cp x protected-paths-control.txt' "git rm -r p''rotected-paths-control.txt"; do
    why=$(jq -cn --arg c "$c" '{tool_name: "Bash", tool_input: {command: $c}}' | FACTORY_SESSION=autopilot bash "$hook" 2>&1 >/dev/null) \
        || { echo "::error::$hook refuses '$c', which no list names, so its refusals below prove nothing: ${why:-no reason given}"; exit 1; }
done
while IFS= read -r p; do
    [ -n "$p" ] || continue
    case "$p" in */) rule="./$p**"; probe="${p}protected-paths-probe.txt" ;; *) rule="./$p"; probe=$p ;; esac
    grep -qxF "Edit($rule)" <<<"$deny" || { echo "::error::$settings does not deny Edit($rule) ($PROTECTED_PATHS_FILE lists $p)"; failures=$((failures+1)); }
    call=$(jq -cn --arg c "cp x $probe" '{tool_name: "Bash", tool_input: {command: $c}}')
    # As the autopilot's session runs it (backlog #0-346: the guard returns in the owner's session, autopilot_only).
    printf '%s' "$call" | FACTORY_SESSION=autopilot bash "$hook" >/dev/null 2>&1
    [ $? -eq 2 ] || { echo "::error::$hook lets a shell write to $probe through ($PROTECTED_PATHS_FILE lists $p)"; failures=$((failures+1)); }
    # Spelt as the text patterns cannot see it (`A''GENTS.md`, which the shell reads as AGENTS.md): the words alone. For
    # the runtime entry .git/ the hook's text pattern refuses first, so this probe cannot see it missing from
    # FACTORY_PROTECTED_ENTRIES: autopilot-settings --check holds that, and the preflight refuses a session without it
    # (review of #0-372 b2; backlog #0-236).
    w=${p%/}; call=$(jq -cn --arg c "git rm -r ${w:0:1}''${w:1}" '{tool_name: "Bash", tool_input: {command: $c}}')
    printf '%s' "$call" | FACTORY_SESSION=autopilot bash "$hook" >/dev/null 2>&1
    [ $? -eq 2 ] || { echo "::error::$hook lets git rm -r ${p%/} through ($PROTECTED_PATHS_FILE lists $p)"; failures=$((failures+1)); }
done <<<"$entries"

# CODEOWNERS: GitHub applies the last matching line; it must name an owner. Probed for the entry itself and
# for every path under it that has a line of its own (a narrower line could take part of it away). The entry
# also needs a line of its own ("/<path>" or "/<dir>/" above it): the shadow-mode catch-all `*` (backlog
# #0-113) matches every path, so without this a deleted line would go unnoticed until phase 3 removes `*`.
set -f   # `*` is a CODEOWNERS pattern here, not a glob
last_owners() {   # last_owners <path> — prints "<pattern> <owner count> <own>" of the last line matching it;
                  # <own> is 1 when a line other than `*` matches it
    local path=$1 line pattern last="" owners=0 own=0
    while IFS= read -r line; do
        # Split into words on purpose, the pattern and its owners; no glob expansion (set -f above).
        # shellcheck disable=SC2086
        set -- $line
        pattern=${1:-}; shift || true
        case "$pattern" in
            '*'|"$path") ;;
            */) case "$path" in "$pattern"*) ;; *) continue ;; esac ;;
            *) continue ;;
        esac
        last=$pattern; owners=$#
        [ "$pattern" = '*' ] || own=1
    done <<<"$owner_rules"
    [ -n "$last" ] && echo "$last $owners $own"
}
while IFS= read -r p; do
    [ -n "$p" ] || continue
    probes="/$p"
    case "$p" in */)
        probes="$probes"$'\n'"$(awk -v d="/$p" 'index($1, d) == 1 && $1 != d {print $1}' <<<"$owner_rules")" ;;
    esac
    while IFS= read -r probe; do
        [ -n "$probe" ] || continue
        res=$(last_owners "$probe")
        read -r last owners own <<<"$res"
        if [ -z "$res" ] || [ "$own" != 1 ]; then
            echo "::error::$codeowners has no rule for $probe ($PROTECTED_PATHS_FILE lists $p; the shadow-mode '*' does not count)"; failures=$((failures+1))
        elif [ "$owners" -eq 0 ]; then
            echo "::error::$codeowners: the last rule matching $probe is '$last' with no owner ($PROTECTED_PATHS_FILE lists $p)"; failures=$((failures+1))
        fi
    done <<<"$probes"
done <<<"$owned"
set +f

# The other way: nothing in a copy that the lists lack. An entry is compared as written (a directory with its
# slash), so a deny of `X/**` must be the entry `X/` and a deny of `X` the entry `X`.
while IFS= read -r rule; do
    [ -n "$rule" ] || continue
    path=${rule#*\(./}; path=${path%\)}
    case "$path" in *'/**') path=${path%'**'} ;; esac
    grep -qxF -- "$path" <<<"$entries" \
        || { echo "::error::$settings denies $rule, but $PROTECTED_PATHS_FILE lists no $path: add it to a list there, or drop the deny"; failures=$((failures+1)); }
done < <(grep -E '^Edit\(\./.+\)$' <<<"$deny")
# A path deny in any other spelling (`Edit(.x)`, `Edit(/x)`, `Edit(**/x)`) would escape the comparison above: refused,
# so every Edit deny of a path is written the one way this check reads (review round 1 of #0-168).
while IFS= read -r rule; do
    [ -n "$rule" ] || continue
    echo "::error::$settings denies $rule: write a path deny as Edit(./<path>), the form this check compares with $PROTECTED_PATHS_FILE"; failures=$((failures+1))
done < <(grep -E '^Edit\(' <<<"$deny" | grep -vE '^Edit\(\./.+\)$')
if [ "$failures" -gt 0 ]; then echo "$failures protected-path copy problem(s)"; exit 1; fi
echo "Protected paths: settings.autopilot.json's denies and guard-protected-bash.sh (with the settings' patterns) cover all $(grep -c . <<<"$entries") entries, the denies protect nothing else, CODEOWNERS the $(grep -c . <<<"$owned") owner-only ones."
