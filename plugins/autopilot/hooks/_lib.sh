#!/usr/bin/env bash
# Shared helpers for the PreToolUse hooks in this directory. Sourced, not run.
#
# A hook gets the tool call as JSON on stdin (tool_name, tool_input.command / file_path, cwd). Exit 0 lets
# the call go through the normal permission flow, exit 2 blocks it and shows stderr to the agent.
#
# Since backlog #0-346 (step 4a.2 of .ai/context/migration/plugin.md) these are the autopilot plugin's hooks: wired once,
# in ../hooks/hooks.json, loaded in every session of the repository through the directory marketplace of
# .claude/settings.json. Two rules follow, both below: the plugin must be this repository's own (plugin_root_checked),
# and a guard of the autopilot's own session lets the owner's session through (autopilot_only).

# json_get <json> <jq path> — prints the value, or nothing when the field is absent (exit 0). Uses jq, falls back
# to python3. Exit 3: neither is installed; exit 4: the parser failed or the input is empty. Callers check with json_checked: before
# backlog #0-162 a parser that failed printed nothing with a status no hook looked at, and the Bash hooks read
# that empty command as "nothing to check" and let the call through.
json_get() {
    local json=$1 path=$2
    # jq reads empty input as no input at all and prints nothing with exit 0, which would read as "no such
    # field"; python3 refuses it. A tool call is never empty, so both refuse it (security review of #0-162).
    [ -n "$json" ] || return 4
    if command -v jq >/dev/null 2>&1; then
        printf '%s' "$json" | jq -r "$path // empty" 2>/dev/null || return 4
    elif command -v python3 >/dev/null 2>&1; then
        printf '%s' "$json" | python3 -c '
import json, sys
d = json.load(sys.stdin)
for key in sys.argv[1].lstrip(".").split("."):
    d = d.get(key) if isinstance(d, dict) else None
print("" if d is None else d)' "$path" 2>/dev/null || return 4
    else
        return 3
    fi
}

# json_checked <json_get's exit status> <what reads the call> — refuses unless json_get read the tool call.
json_checked() {
    case "$1" in
        0) return 0 ;;
        3) block "jq or python3 is required for $2" ;;
        *) block "$2 could not read the tool call (the JSON parser failed, exit $1), so the call is refused" ;;
    esac
}

# plugin_root_checked — refuses unless the plugin Claude Code loaded is this repository's plugins/autopilot. A marketplace's
# name is the user's, not the project's: with two clones registering one name, each session ran the other clone's hooks
# (spike 4a.0 of #0-346), so a branch's hooks could guard main's session. Outside Claude Code (the tests, a script run
# by hand) neither variable is set and there is nothing to compare.
plugin_root_checked() {
    [ -n "${CLAUDE_PLUGIN_ROOT:-}" ] || return 0
    local want got
    want=$(cd -P "${CLAUDE_PROJECT_DIR:-.}/plugins/autopilot" 2>/dev/null && pwd) \
        || block "this session's project has no plugins/autopilot, so the plugin's hooks (${CLAUDE_PLUGIN_ROOT}) are not its own"
    got=$(cd -P "$CLAUDE_PLUGIN_ROOT" 2>/dev/null && pwd) || block "cannot resolve the plugin's directory ${CLAUDE_PLUGIN_ROOT}"
    [ "$got" = "$want" ] || block "the loaded plugin ($got) is not this repository's ($want): another clone registered the marketplace; run /plugin marketplace update <the marketplace this project's plugins/.claude-plugin/marketplace.json names> in this clone, or remove the other registration"
}

# autopilot_only <json> — returns (exit 0 from the hook) unless this is an autopilot session: settings.autopilot.json's
# env (FACTORY_SESSION=autopilot), or a call in dontAsk mode, the autopilot's (permission_mode in the hook's input).
# Either is enough, so a session that lost one of them is still guarded; the owner's session (default mode, no marker)
# is not, as before #0-346, when these guards were wired in settings.autopilot.json only. The preflight refuses an
# autopilot session without the marker (its FACTORY_* env).
autopilot_only() {
    [ "${FACTORY_SESSION:-}" = autopilot ] && return 0
    local mode rc
    mode=$(json_get "$1" '.permission_mode'); rc=$?
    # A call this cannot read is refused, not taken for the owner's (review round 1 of #0-346, FAC-S04).
    json_checked "$rc" "the autopilot's session check"
    [ "$mode" = dontAsk ] && return 0
    exit 0
}

block() {
    echo "BLOCKED by $(basename "$0"): $*" >&2
    exit 2
}

# applies_to_agent <names> <input> — for a guard keyed on agents, `<hook> --agent <name>[,<name>]...` in the plugin's
# hooks.json (backlog #0-164, ADR-0041; it was the settings files' session-level twin until #0-346): 0 when the call's `agent_type` is one of the names, 1 when it is
# another agent's or the main session's (which has no agent_type). Frontmatter hooks are documented for agents of
# the Agent tool, not for the agents a Workflow spawns; session-level hooks get every subagent's call with its
# agent_type (spikes of 2026-10-23 and 2026-10-25). A list that is not lowercase names separated by single
# commas, and an input that does not parse, refuse: a guard that cannot tell whom it guards fails closed. What it
# cannot see: a Claude Code that stops sending agent_type, which reads as the main session, so the guard passes;
# the frontmatter hook, which needed no agent_type, covered that until #0-346 removed it (ADR-0041 amended: the
# preflight pins Claude Code's version, ADR-0065, so such a change arrives only through the owner's bump).
applies_to_agent() {
    local names=$1 input=$2 agent rc
    # A name is `<agent>` (a product's own) or `<plugin>:<agent>`, as Claude Code gives a plugin agent's agent_type
    # (backlog #0-347, spike 4b.0): at most one `:`, a name on each side of it. Matched in the C locale (finds): a
    # `case` range such as [a-z] took `Autopilot:x` as lowercase in the owner's macOS locale (found writing 4b.1).
    finds "$names" '^([a-z0-9-]+:)?[a-z0-9-]+(,([a-z0-9-]+:)?[a-z0-9-]+)*$' \
        || block "--agent needs agent names (<agent> or <plugin>:<agent>) separated by commas, not '$names'"
    agent=$(json_get "$input" '.agent_type'); rc=$?
    json_checked "$rc" "the session-level guard"
    [ -n "$agent" ] || return 1
    case ",$names," in *",$agent,"*) return 0 ;; esac
    return 1
}

# repo_rel <path> — the path relative to the repository root, or the absolute path when it is outside.
# Symlinks are resolved on both sides first: on macOS /var is /private/var, and a project can sit under a
# symlinked directory; git reports the resolved root, a tool may pass the unresolved path. Comparing them
# as strings would put a file of this repository "outside" it — a guard keyed on the path would then let
# it through (fail open) or refuse a legitimate write. Works for files that do not exist yet: the nearest
# existing directory is resolved, and the rest is normalised lexically (`.` dropped, `..` removes the
# segment before it), as a tool that resolves the path before writing would. Kept as given, the rest made
# `nosuchdir/../../x` look like a path inside the repository (review of the factory hardening, arc-5e1d).
# Returns 1 outside a git repository.
repo_rel() {
    local f=$1 root d rest="" seg
    root=$(git rev-parse --show-toplevel 2>/dev/null) || return 1
    root=$(cd "$root" 2>/dev/null && pwd -P) || return 1
    case "$f" in
        /*) ;;
        *) f="$(pwd -P)/${f#./}" ;;
    esac
    d=$f
    while [ ! -d "$d" ]; do rest="/$(basename "$d")$rest"; d=$(dirname "$d"); done
    d=$(cd "$d" 2>/dev/null && pwd -P) || return 1
    local IFS=/
    for seg in ${rest#/}; do
        case "$seg" in
            ''|.) ;;
            ..) d=$(dirname "$d") ;;
            *) [ "$d" = / ] && d=""; d="$d/$seg" ;;
        esac
    done
    unset IFS
    f=$d
    case "$f" in
        "$root"/*) printf '%s\n' "${f#"$root"/}" ;;
        *) printf '%s\n' "$f" ;;
    esac
}

# require_in_repo <path> [prefix ...] — blocks unless the path is a file of this repository (and, with
# prefixes, under one of them, relative to the root). The one check behind every write guard
# (guard-write-in-repo.sh, write-scope.sh) and of read-scope.sh, so a fix lands in all of them. Refused: any `..`
# (no legitimate write needs one), a final component that is a symlink (the write would follow it out of the
# repository), and a path outside the repository. $SCOPE_VERB names the access in the refusal (default: write).
require_in_repo() {
    local file=$1 rel prefix; shift
    [ -n "$file" ] || block "no file path in the tool call"
    case "/$file/" in */../*) block "path with '..' refused: $file" ;; esac
    [ -L "$file" ] && block "the file is a symlink, a ${SCOPE_VERB:-write} would follow it: $file"
    rel=$(repo_rel "$file") || block "not in a git repository"
    case "$rel" in /*) block "${SCOPE_VERB:-write}s outside the repository are refused: $rel" ;; esac
    [ "$#" -eq 0 ] && return 0
    for prefix in "$@"; do
        case "$rel" in "$prefix"*) return 0 ;; esac
    done
    block "this agent may ${SCOPE_VERB:-write} only under: $* (tried $rel)"
}

# shell_words <command> — splits a command into words the way bash would, one per line, quotes and
# backslashes removed; a word holding an unquoted glob character is prefixed with a tab. Three answers, by its
# exit status alone (backlog #0-132): 0 and the words; 3 and the reason it refuses, nothing else; any other status,
# it failed. It refuses what bash would expand into words it does not show: `$` (variables,
# command substitution, $'..' quoting) outside single quotes, an unquoted `{` (brace expansion), an
# unterminated quote, a line continuation (bash drops a backslash-newline, so the words it runs differ);
# and for an unquoted command separator or redirect (`;` `&` `|` `(` `)` `<` `>`, a
# newline), so that what it returns is the words of exactly one command. Bash 3.2 compatible.
# Fixed (backlog #0-132): it printed its refusal after the words it had already printed, with status 1, and a
# shim told a refusal from a failure by the text; the words are now kept until the end.
shell_words() {
    local s=$1 i=0 n c q="" tok="" have=0 glob=0 nl=$'\n' out=""
    n=${#s}
    while [ "$i" -lt "$n" ]; do
        c=${s:$i:1}
        if [ "$q" = "'" ]; then
            if [ "$c" = "'" ]; then q=""; else tok="$tok$c"; fi
        elif [ "$q" = '"' ]; then
            # '\' is one literal backslash, matched as a character (backlog #0-149).
            # shellcheck disable=SC1003
            case "$c" in
                '"') q="" ;;
                '$'|'`') echo "expansion inside double quotes"; return 3 ;;
                '\') i=$((i + 1))
                     [ "${s:$i:1}" = "$nl" ] && { echo "a line continuation (backslash-newline)"; return 3; }
                     tok="$tok${s:$i:1}" ;;
                *) tok="$tok$c" ;;
            esac
        else
            # '\' is one literal backslash, matched as a character (backlog #0-149).
            # shellcheck disable=SC1003
            case "$c" in
                "'"|'"') q=$c; have=1 ;;
                '\') i=$((i + 1))
                     [ "${s:$i:1}" = "$nl" ] && { echo "a line continuation (backslash-newline)"; return 3; }
                     tok="$tok${s:$i:1}"; have=1 ;;
                ' '|"$(printf '\t')")
                    if [ "$have" = 1 ]; then
                        if [ "$glob" = 1 ]; then out="$out$(printf '\t')$tok$nl"; else out="$out$tok$nl"; fi
                    fi
                    tok=""; have=0; glob=0 ;;
                '$'|'`') echo "expansion (\$ or a backtick)"; return 3 ;;
                '{') echo "an unquoted { (brace expansion)"; return 3 ;;
                ';'|'&'|'|'|'('|')'|'<'|'>'|"$nl") echo "a command separator or redirect: run it as a command of its own"; return 3 ;;
                '*'|'?'|'[') tok="$tok$c"; glob=1; have=1 ;;
                *) tok="$tok$c"; have=1 ;;
            esac
        fi
        i=$((i + 1))
    done
    [ -z "$q" ] || { echo "unterminated quote"; return 3; }
    if [ "$have" = 1 ]; then
        if [ "$glob" = 1 ]; then out="$out$(printf '\t')$tok$nl"; else out="$out$tok$nl"; fi
    fi
    printf '%s' "$out"
}

# The command checks below (git_grep_unsafe, gh_label_unsafe) answer in three ways: exit 0 and no output — the
# command may run; exit 0 and a reason — refused; any other exit status — the check itself failed, and the caller
# refuses (`why=$(check "$cmd") || block …`).
# Fixed (backlog #0-130): a caller used to look only at the output, and a check run in `$(…)` reports a failure
# only by its exit status: an unset variable under `set -u` aborts it with nothing printed, which read as "may
# run". A failure that does not abort was the same: `grep -q … || return 0` took grep's error (2) for "no match",
# and a `sed` or `tr` that failed left an empty word list that matched nothing. Every such step now returns 2.
# Matching is bash's own (`matches`, `case`), not grep on a here-string: a here-string bash cannot write (bash 3.2
# puts it in a file in $TMPDIR) fails the command with exit 1, which is grep's "no match" again.
# The checks rely on the caller's `set -o pipefail` (both hooks set it) for a pipeline's failure to show.

# matches <text> <ERE> — 0 the text matches, 1 it does not, 2 the expression is invalid. In the C locale: bash returns
# 1 for an error while matching too, and in UTF-8 a byte that is not valid UTF-8 is one (`printf '\xff git grep'`
# did not match `git[[:space:]]`); in C every byte is a character (review of #0-130, sec-9c27). The expressions
# are ASCII, and a non-ASCII letter next to `grep` is then not [[:alnum:]], which only refuses more.
matches() {
    local LC_ALL=C
    [[ $1 =~ $2 ]]
    case $? in 0) return 0 ;; 1) return 1 ;; *) return 2 ;; esac
}

# finds <text> <ERE> — 0 when the text matches, 1 when it does not; a match that fails (an invalid expression) refuses
# the call, so a check that cannot tell never reads as "no match" (backlog #0-132). Bash's own match (matches), not
# grep: grep's error (2) and a missing grep (127) both read as "no match" in an `if` or behind `||`, which let the call
# through. And the whole text, not line by line: grep took a command whose first line matched an allow pattern
# (`^git fetch origin main$`) as that command, whatever its next line ran. A deny pattern's `[^;&|]*` now spans
# lines too, so a multi-line command may be refused for words on two lines: it refuses more, never less.
finds() {
    matches "$1" "$2"
    case $? in 0) return 0 ;; 1) return 1 ;; *) block "a check of ${0##*/} failed (an invalid expression), so the call is refused" ;; esac
}

# The programs that run another command given as their arguments (`env git grep …`, `sh -c "gh pr edit …"`): a check
# that reads a command's own words cannot see what such a program runs, so git_grep_unsafe and gh_label_unsafe refuse a
# command behind one. One list for both (backlog #0-132). Not on it, and not refused here: an interpreter run by its
# path or another name, a listed program behind one that is not (`stdbuf sh -c …`), and a git alias; the autopilot's
# dontAsk allow-list does not let them run, and readonly-bash.sh reads only the first two words (decided in #0-132,
# review round 1: refusing any word on the list would refuse plain commands that contain one, such as `command`; a
# guard that reads a command as bash does is #0-167).
WRAPPER_PROGRAMS='sh bash zsh dash env xargs eval exec command nohup timeout nice sudo time'
is_wrapper() {
    local p
    for p in $WRAPPER_PROGRAMS; do [ "$1" = "$p" ] && return 0; done
    return 1
}

# git_grep_unsafe <command> — prints why a `git grep` command is refused, or nothing when it may run.
# `git grep` is the agents' only search (Claude Code has no Grep or Glob tool in this version, and plain
# `grep -r` would read gitignored secrets such as docker/.env). It searches tracked files only, and an
# allow-list of options keeps it that way: no --untracked/--no-exclude-standard (ignored files: the
# secrets), --no-index, -f/--file, -O/--open-files-in-pager (runs a program). An allow-list, not a list of
# refusals: git accepts any unique prefix of a long option (`--untr`), and the first version, which matched
# exact names, let those through (review of the factory hardening, sec-4c1e). The command is split as bash
# splits it (shell_words), so quoting (`'-Osh'`) cannot hide an option, and an unquoted glob before `--` is
# refused: bash would expand it into file names, and a file named `--untracked` would become an option.
git_grep_unsafe() {
    local cmd=$1 plain words w value=0 paths=0 glob first second why what rc nl=$'\n'
    # Detected on the text without quotes, backslashes and newlines: bash removes them, so `git gr\ep`,
    # `git "grep"` and a line continuation (`git gr\<newline>ep`, review round 2, sec-b7d2) are git grep too.
    plain=$(printf '%s' "$cmd" | tr -d "'\"\\\\\n") || return 2
    # git by its name or a path (`/usr/bin/git`), or a glob that bash may expand into it (`/usr/bin/gi[t]`).
    matches "$plain" '(^|[[:space:];&|(/])git[[:space:]]|[][*?]' || { [ $? -eq 1 ] && return 0; return 2; }
    # The word grep, or a glob made only of grep's letters that bash may expand into it (`gr?p`, `g[r]ep`, `*`) when a
    # file of that name exists (review round 4 of #0-130). A glob with other letters (`src/*.txt`) cannot become grep.
    # Kept knowingly (backlog #0-132): `<the build's test command> | grep FAIL` is refused ("a command with grep and a
    # glob"); grep is not on the autopilot's allow-list, so it costs a prompt in the owner's session only.
    matches "$plain" '(^|[^[:alnum:]_-])grep([^[:alnum:]_-]|$)' || {
        [ $? -eq 1 ] || return 2
        matches "$plain" '(^|[[:space:]])[]grep*?!^[]*[][*?][]grep*?!^[]*([[:space:]]|$)' || { [ $? -eq 1 ] && return 0; return 2; }
    }
    # The words "git" and "grep" appear somewhere. Split as bash would: with no unquoted separator this is one
    # command, and unless its first two words are `git grep` the words were text (a commit message saying
    # "use git grep"), which runs nothing. A real git grep after `&&` or `;` is refused with the separator.
    words=$(shell_words "$cmd"); rc=$?
    [ "$rc" -eq 0 ] || {
        [ "$rc" -eq 3 ] || return 2
        why=$words
        # Only a glob let the command this far (no word git in it): say so, not "git grep" (review round 3 of #0-130).
        # Fixed (backlog #0-207): every other command was named "git grep" too, so `git show <sha>:BACKLOG.md | grep x`
        # was refused as "git grep: a command separator or redirect", and the picker went on rewriting a git grep it
        # had never run. Named by its first two words now (`git show`), "git grep" only when it is one.
        what="git grep"
        matches "$plain" '(^|[[:space:];&|(/])git[[:space:]]' || { [ $? -eq 1 ] || return 2; what="a command with grep and a glob"; }
        if [ "$what" = "git grep" ]; then
            set -f
            # shellcheck disable=SC2086
            set -- $plain
            set +f
            case "${1:-} ${2:-}" in
                "git grep") ;;
                git\ *) what="${1} ${2:-}"; what=${what%%[;&|<>()]*} ;;
                *) what="the command ${1%%[;&|<>()]*}" ;;
            esac
        fi
        echo "$what: $why"; return 0
    }
    first=$(printf '%s\n' "$words" | sed -n 1p) || return 2
    second=$(printf '%s\n' "$words" | sed -n 2p) || return 2
    # git grep run by another program (`env git grep …`, `sh -c "git grep …"`): its options are not visible here.
    if is_wrapper "$first"; then echo "run git grep as the command itself, not through $first"; return 0; fi
    case "$first" in
        git) ;;
        *)
            # A word `grep` with git behind something (`/usr/bin/git grep`, `GIT_DIR=x git grep`) or a glob that bash may
            # expand into git (`/usr/bin/gi[t] grep`) is git grep to bash, but not to the checks below, which start at
            # word 1 (review round 2 of #0-130, as gh_label_unsafe does for gh). `--grep=…` is one word, not this.
            case "$nl$words$nl" in
                *"${nl}grep$nl"*)
                    case "$nl$words$nl" in
                        *"${nl}git$nl"*|*"/git$nl"*|*"$nl$(printf '\t')"*)
                            echo "run git grep as the command itself (no path, program, assignment or glob before it)" ;;
                    esac ;;
            esac
            return 0 ;;
    esac
    # A glob where the subcommand goes (`git gr?p`): bash may expand it into grep, which the checks below would not see.
    case "$second" in "$(printf '\t')"*) echo "git: a glob where the subcommand goes (${second#?}): write the subcommand"; return 0 ;; esac
    if [ "$second" != grep ]; then
        # Git options before the subcommand and a glob that may become grep (`git -C . gr?p`): refused like `git -C . grep`.
        case "$second" in
            -*) case "$nl$words$nl" in *"$nl$(printf '\t')"*) echo "git options before a glob that may expand to a subcommand: write the subcommand first"; return 0 ;; esac ;;
        esac
        # A git command with a word `grep` elsewhere (`git -C . grep`, `git -c x=y grep`) is git grep with
        # git options before it: refused. `--grep=…` or a message containing "grep" is one word, not this.
        case "$nl$words$nl" in *"${nl}grep$nl"*) echo "only 'git grep' itself (no git options before it)" ;; esac
        return 0
    fi
    # The words are read one per line below, so a newline inside a quoted word would make one argument two words
    # here: `'x<newline>--'` read as `--`, every option after it as a path (review of #0-130, sec-4e1a). An unquoted
    # newline is already refused (shell_words), so any newline left is inside a word.
    case "$cmd" in *"$nl"*) echo "git grep: a newline inside a quoted word: write the command on one line (one -e per pattern)"; return 0 ;; esac
    words=$(printf '%s\n' "$words" | sed 1,2d) || return 2
    [ -n "$words" ] || return 0
    while IFS= read -r w; do
        glob=0
        case "$w" in "$(printf '\t')"*) glob=1; w=${w#?} ;; esac
        if [ "$paths" = 1 ]; then continue; fi
        if [ "$glob" = 1 ]; then echo "an unquoted glob before -- ($w): quote the pattern, put paths after --"; return 0; fi
        if [ "$value" = 1 ]; then value=0; continue; fi
        case "$w" in
            --) paths=1 ;;
            -e|-A|-B|-C|--max-depth|--max-count|-m) value=1 ;;
            -[ABCm][0-9]*)
                case "${w#-?}" in *[!0-9]*) echo "git grep option not allowed: $w"; return 0 ;; esac ;;
            --context=[0-9]*|--after-context=[0-9]*|--before-context=[0-9]*|--max-depth=[0-9]*|--max-count=[0-9]*)
                case "${w#*=}" in *[!0-9]*) echo "git grep option not allowed: $w"; return 0 ;; esac ;;
            --line-number|--column|--ignore-case|--word-regexp|--files-with-matches|--name-only|--files-without-match|--count|--no-filename|--with-filename|--extended-regexp|--basic-regexp|--fixed-strings|--perl-regexp|--invert-match|--only-matching|--quiet|--heading|--break|--show-function|--function-context|--full-name|--null|--cached|--and|--or|--not|--all-match|-I|--text)
                ;;
            -[niwlLchHEGFPvoqzpW]*)
                case "${w#-}" in *[!niwlLchHEGFPvoqzpW]*) echo "git grep option not allowed: $w"; return 0 ;; esac ;;
            -*) echo "git grep option not on the allow-list: $w (tracked files only; no -O, --no-index, --untracked, -f)"; return 0 ;;
        esac
        :   # a pass ends in status 0, whatever the branch above, so the status below is only the here-string's
    done <<<"$words" || return 2   # a here-string bash could not write
    return 0
}

# gh_label_unsafe <command> — prints why a `gh pr|issue create|new|edit` command is refused, or nothing when it
# may run. The audits count a `human:*` label on a PR as the owner's word (plugins/autopilot/rules/audit.md), so an autopilot
# session may add or remove only the shipper's own labels (backlog #0-126). An allow-list of label values, not a
# refusal of `human:`: the same reasoning as git_grep_unsafe — gh accepts --label, --label=, -l, -l attached, -l in a
# short-flag cluster and comma lists, and bash joins quoted pieces (`"hu"man:x`). The command is split as bash
# splits it (shell_words), which refuses any expansion: a label or a label flag from a variable cannot be checked.
# `gh issue edit` sets labels on a PR too (a PR is an issue to GitHub) and is checked the same way.
# The labels are the product's (backlog #0-372 AC4): the names `.factory/autopilot.json` gives the roles the shipper
# sets (`autopilot`, `shadow`, `blocked`, `riskHigh`, `needsDecision`, the workflow's SHIPPER_ROLES in
# plugins/autopilot/workflows/backlog-autopilot.js: change both together; never `stop`, the owner's), read from the base
# (base_config) only when the command is a gh create or edit, one name per line (a name may hold a space). It was a
# list of this repository's names, so a product that names its labels otherwise had every `gh pr create` refused.
# Removing is narrower: the shipper only ever removes the `blocked` role's. Removing `autopilot` would take a PR out of
# the audit's data (it lists PRs by that label); removing a human:* label would erase the owner's word (review round 2).
# gh_labels_load — sets GH_LABELS_ALLOWED and GH_LABELS_REMOVABLE from the base's configuration; returns 2 on any
# failure (no base, a configuration that does not validate, a role without a name), so the guard refuses, with the
# reason in GH_LABELS_WHY (not on stdout: a $(...) would lose the lists it sets).
gh_labels_load() {
    base_config >/dev/null 2>&1 || { GH_LABELS_WHY="the base's configuration (.factory/autopilot.json) cannot be read or does not validate"; return 2; }
    GH_LABELS_ALLOWED=$(jq -er '.labels | [.autopilot, .shadow, .blocked, .riskHigh, .needsDecision]
        | if all(type == "string" and length > 0) then .[] else error("a role without a name") end' \
        <<<"$AUTOPILOT_CONFIG" 2>/dev/null) || { GH_LABELS_WHY="a label role the shipper sets has no name in the base's configuration"; return 2; }
    GH_LABELS_REMOVABLE=$(jq -er '.labels.blocked | select(type == "string" and length > 0)' <<<"$AUTOPILOT_CONFIG" 2>/dev/null) \
        || { GH_LABELS_WHY="the blocked role has no name in the base's configuration"; return 2; }
}
gh_label_unsafe() {
    local cmd=$1 plain head words w first second third value="" skip=0 rest why rc nl=$'\n'
    plain=$(printf '%s' "$cmd" | tr -d "'\"\\\\\n") || return 2
    matches "$plain" '(^|[^[:alnum:]_-])(create|new|edit)([^[:alnum:]_-]|$)' || { [ $? -eq 1 ] && return 0; return 2; }
    matches "$plain" '(^|[^[:alnum:]_-])(pr|issue)([^[:alnum:]_-]|$)' || { [ $? -eq 1 ] && return 0; return 2; }
    # A glob before the `pr`/`issue` word (`g? pr edit`, `/opt/homebrew/bin/g[h] pr edit`) is gh to bash but no word
    # `gh` to the checks below (review round 4).
    head=$(printf '%s' "$plain" | sed -E 's/(^|[[:space:]])(pr|issue)([[:space:]]|$).*//') || return 2
    case "$head" in
        *[\*\?\[]*) echo "a glob before the gh subcommand: run gh by its name"; return 0 ;;
    esac
    matches "$plain" '(^|[^[:alnum:]_-])gh([^[:alnum:]_-]|$)' || { [ $? -eq 1 ] && return 0; return 2; }
    words=$(shell_words "$cmd"); rc=$?
    [ "$rc" -eq 0 ] || {
        [ "$rc" -eq 3 ] || return 2
        why=$words
        echo "gh pr create/edit: $why (labels are checked; write the command plainly)"; return 0
    }
    first=$(printf '%s\n' "$words" | sed -n 1p) || return 2
    second=$(printf '%s\n' "$words" | sed -n 2p) || return 2
    third=$(printf '%s\n' "$words" | sed -n 3p) || return 2
    # gh run by another program (`sh -c "gh pr edit …"`, `env gh`): the label it sets is not visible here.
    if is_wrapper "$first"; then echo "run gh as the command itself, not through $first"; return 0; fi
    case "$first" in
        gh)
            # Read one word per line below, as in git_grep_unsafe: a newline inside a quoted word (`'a<newline>--title'`)
            # would turn one argument into two words here (review of #0-130, sec-4e1a). A multi-line body goes in a file.
            case "$cmd" in *"$nl"*) echo "gh: a newline inside a quoted word (a multi-line --title or --body): write the body to a file and use --body-file"; return 0 ;; esac
            ;;
        */gh) echo "run gh by its name, not by a path"; return 0 ;;
        *)
            # One command (shell_words refused separators). A word `gh` that is not the first one is gh run behind
            # something (`GH_REPO=x gh`); `gh` inside a quoted message is part of one word, not this.
            case "$nl$words$nl" in *"${nl}gh$nl"*|*"/gh$nl"*) echo "run gh as the command itself (no prefix before it)" ;; esac
            return 0 ;;
    esac
    # gh finds the subcommand behind flags (`gh --repo x pr edit`, `gh pr -R x edit`, review round 1): any flag before
    # it is refused, so the subcommand is always words 2-3.
    case "$second" in -*) echo "put the subcommand first (gh pr edit …): no flag before it"; return 0 ;; esac
    case "$second" in pr|issue) case "$third" in -*) echo "put the subcommand first (gh $second edit …): no flag before it"; return 0 ;; esac ;; esac
    # `new` is gh's alias of `create` (gh pr new, gh issue new).
    case "$second $third" in "pr create"|"pr new"|"pr edit"|"issue create"|"issue new"|"issue edit") ;; *) return 0 ;; esac
    GH_LABELS_WHY=""
    gh_labels_load || { echo "$GH_LABELS_WHY"; return 2; }
    label_ok() {   # label_ok <allowed list, one per line> <comma-separated values>
        local IFS=, x
        # No glob expansion of a value (`--add-label "*"` named a file; the independent review of #0-372 part a).
        local restore_f=; case $- in *f*) ;; *) restore_f=1; set -f ;; esac
        for x in $2; do
            case "$nl$1$nl" in *"$nl$x$nl"*) ;; *) echo "label '$x' is not one an agent may set or remove here (allowed: ${1//$nl/, }; human:* labels are the owner's)"; [ -z "$restore_f" ] || set +f; return 1 ;; esac
        done
        [ -z "$restore_f" ] || set +f
    }
    words=$(printf '%s\n' "$words" | sed 1,3d) || return 2
    while IFS= read -r w; do
        # An unquoted glob: bash expands it into file names, which an agent can create (`./--remove-label`,
        # `./human:x`), so what runs is not what is read here — refused, as git_grep_unsafe does (review round 3, sec-3a9c).
        case "$w" in "$(printf '\t')"*) echo "an unquoted glob (${w#?}) in gh $second $third: quote it"; return 0 ;; esac
        if [ -n "$value" ]; then label_ok "$value" "$w" || return 0; value=""; continue; fi
        if [ "$skip" = 1 ]; then skip=0; continue; fi
        case "$w" in
            --label|--add-label|-l) value=$GH_LABELS_ALLOWED ;;
            --remove-label) value=$GH_LABELS_REMOVABLE ;;
            --label=*|--add-label=*) label_ok "$GH_LABELS_ALLOWED" "${w#*=}" || return 0 ;;
            --remove-label=*) label_ok "$GH_LABELS_REMOVABLE" "${w#*=}" || return 0 ;;
            # A recover file carries the PR's metadata, labels included, where no word here shows them.
            --recover|--recover=*) echo "gh pr create --recover reads labels from a file: not allowed"; return 0 ;;
            # A flag that takes a value: its value is text (a title may start with a dash), not a flag.
            --title|-t|--body|-b|--body-file|-F|--base|-B|--head|-H|--assignee|-a|--add-assignee|--remove-assignee|--reviewer|-r|--add-reviewer|--remove-reviewer|--milestone|-m|--project|-p|--add-project|--remove-project|--template|-T|--repo|-R)
                skip=1 ;;
            --*) ;;
            *)
                # A short-flag cluster with l (`-dl x`, `-lx`): what follows l is its value, else the next word is.
                if [[ "$w" =~ ^-[A-Za-z]*l(.*)$ ]]; then
                    rest=${BASH_REMATCH[1]}
                    if [ -n "$rest" ]; then label_ok "$GH_LABELS_ALLOWED" "$rest" || return 0; else value=$GH_LABELS_ALLOWED; fi
                fi ;;
        esac
        :   # a pass ends in status 0, whatever the branch above, so the status below is only the here-string's
    done <<<"$words" || return 2   # a here-string bash could not write
    return 0
}

# seed_record — the /autopilot:seed-bugs run on the checked-out branch (backlog #0-172): `<base> <head>` from .ai/runs/SEED
# (`<branch> <base> <head>`, written by plugins/autopilot/scripts/seed-branch.sh, removed by return-to-main.sh), when HEAD is
# on the `review/<8 hex>` branch it names. Nothing on any other branch, so a record a crashed run left behind speaks
# for its own branch only (seed-branch.sh refuses a branch that exists). Returns 2 when the record exists but cannot
# be read, names a branch or commits that are not ones, or, on its branch, commits this repository does not hold
# (security review round 1: a well-formed sha of no commit sent guard-migrations.sh to its "base not found" exception).
seed_record() {
    local root rec line branch base head on
    root=$(git rev-parse --show-toplevel 2>/dev/null) || return 0
    rec="$root/.ai/runs/SEED"
    [ -e "$rec" ] || return 0
    [ -f "$rec" ] && [ -r "$rec" ] || return 2
    IFS= read -r line <"$rec" || [ -n "$line" ] || return 2
    read -r branch base head _ <<<"$line"
    [[ $branch =~ ^review/[0-9a-f]{8}$ && $base =~ ^[0-9a-f]{40}$ && $head =~ ^[0-9a-f]{40}$ ]] || return 2
    on=$(git symbolic-ref --quiet --short HEAD 2>/dev/null) || return 0
    [ "$on" = "$branch" ] || return 0
    git cat-file -e "$base^{commit}" 2>/dev/null && git cat-file -e "$head^{commit}" 2>/dev/null || return 2
    printf '%s %s\n' "$base" "$head"
}

# runtime_path <word> — the repository-relative form of a path argument, resolved as git resolves it (`//`, `.` and
# `..` components), on stdout; exit 3 when it cannot be resolved inside the repository (an absolute or `~` path, a
# `..` above the root). The root itself is the empty string.
runtime_path() {
    local w=$1 part out=""
    local -a parts=()
    case "$w" in /*|~*) return 3 ;; esac
    # Split by read, not by an unquoted $w: a word bash would glob (`.ai/*`, quoted in the command) must stay as written
    # (security review round 3 of #0-235), not expand against the hook's working directory.
    IFS=/ read -r -a parts <<<"$w"
    for part in ${parts[@]+"${parts[@]}"}; do
        case "$part" in
            ""|.) ;;
            ..) [ -n "$out" ] || return 3
                case "$out" in */*) out=${out%/*} ;; *) out="" ;; esac ;;
            *) out=${out:+$out/}$part ;;
        esac
    done
    printf '%s' "$out"
}

# git_runtime_unsafe <command> — the reason a git command could remove, move or overwrite the gitignored runtime state
# (.ai/runs/LOCK, state.json, the factory-ops marks, .ai/STOP), or nothing (backlog #0-235, review rounds 1 and 2,
# sec-4a1d). A heuristic second line, not the control: the state lives in the working tree every allowed git command
# acts on, and an agent that edits .gitignore makes a plain `git add .ai/runs` stage it; moving the state out of the
# working tree is backlog #0-236. What it refuses:
#   - `git add -f`/`--force`, which stages ignored files (then `git rm -r -f` deletes them): `-f` in a cluster of short
#     options and every abbreviation of `--force` (git takes a unique prefix: `--forc`), up to a `--`;
#   - a `git add`, `rm` or `mv` path that resolves to the state or under .ai/runs (`.ai/runs//LOCK`, `.ai/./runs`),
#     and a `git mv` path that resolves to an ancestor of it (`.ai`, `.ai/runs`, the root; `.//.ai`, `x/../.ai`):
#     git renames the directory with the ignored files in it, and `git mv -f f .ai/runs/LOCK` overwrites the lock;
#   - such a path that cannot be resolved inside the repository (absolute, `~`, `..` above the root); a glob in
#     `git mv`, and in `git add`/`rm` one that can reach a dot directory (`.a*`).
# The subcommand is the first word after `git` and its global options (`-c <x>`, `-C <dir>` take a value). A compound
# command is cut at its separators and redirects and each part is checked; a part shell_words still refuses (a
# substitution, a quote across a separator) is refused when its text, quotes and backslashes removed as bash removes
# them, holds `git … add|rm|mv`. Exit 0 always but on a failure of its own (2).
git_runtime_unsafe() {
    local cmd=$1 words rc w sub="" i=0 n opts=1 path part why plain tab
    local -a list=()
    tab=$(printf '\t')
    words=$(shell_words "$cmd"); rc=$?
    if [ "$rc" -eq 3 ]; then
        matches "$cmd" '[;&|()<>]'; rc=$?
        [ "$rc" -le 1 ] || return 2
        if [ "$rc" -eq 0 ]; then
            while IFS= read -r part; do
                [ -n "${part//[[:space:]]/}" ] || continue
                [ "$part" != "$cmd" ] || break
                why=$(git_runtime_unsafe "$part") || return 2
                [ -z "$why" ] || { echo "$why"; return 0; }
            done <<<"${cmd//[;&|()<>]/$'\n'}"
            return 0
        fi
        plain=$(printf '%s' "$cmd" | tr -d "'\"\\\\") || return 2
        if matches "$plain" '(^|[^[:alnum:]_.-])git([[:space:]][^;&|]*)?[[:space:]](add|rm|mv)([[:space:]]|$)'; then
            echo "git add, rm or mv in a command shell_words cannot split ($words): run it as one plain command"
        else
            [ $? -eq 1 ] || return 2
        fi
        return 0
    fi
    [ "$rc" -eq 0 ] || return 2
    while IFS= read -r w; do list+=("$w"); done <<<"$words"
    n=${#list[@]}
    [ "$n" -gt 0 ] && [ "${list[0]##*/}" = git ] || return 0
    i=1
    while [ "$i" -lt "$n" ]; do
        w=${list[$i]}
        case "$w" in
            -c|-C|--git-dir|--work-tree|--namespace) i=$((i + 2)) ;;
            -*) i=$((i + 1)) ;;
            *) sub=$w; i=$((i + 1)); break ;;
        esac
    done
    case "$sub" in add|rm|mv) ;; *) return 0 ;; esac
    while [ "$i" -lt "$n" ]; do
        w=${list[$i]}; i=$((i + 1))
        if [ "$opts" = 1 ]; then
            [ "$w" = -- ] && { opts=0; continue; }
            if [ "$sub" = add ]; then
                case "$w" in
                    --f|--fo|--for|--forc|--force|--force=*) echo "git add $w stages ignored files, which the runtime state is (.ai/runs/LOCK, the factory-ops marks): no agent adds an ignored file (backlog #0-235)"; return 0 ;;
                    --*) continue ;;
                    -*f*) echo "git add $w holds -f, which stages ignored files, which the runtime state is (.ai/runs/LOCK, the factory-ops marks): no agent adds an ignored file (backlog #0-235)"; return 0 ;;
                esac
            fi
            case "$w" in -*) continue ;; esac
        fi
        # A glob: for git mv any (it could expand into .ai), for add and rm one that can reach a dot directory (bash's
        # glob reaches a name starting with a dot only through a segment that starts with one: `src/*.txt` cannot
        # become .ai/runs, `.a*` can).
        case "$w" in
            "$tab"*)
                if [ "$sub" = mv ] || matches "${w#?}" '(^|/)[.]'; then
                    echo "git $sub with a glob (${w#?}), which could expand into the runtime state or a directory that holds it: name the paths (backlog #0-235)"; return 0
                fi
                continue ;;
        esac
        path=$(runtime_path "$w") || { echo "git $sub of $w, a path that does not resolve inside the repository: name it relative to the root, without .. (backlog #0-235)"; return 0; }
        case "$path" in
            .ai/runs|.ai/runs/*|.ai/STOP) echo "git $sub of $w reaches the gitignored runtime state ($path), which no diff shows (backlog #0-235)"; return 0 ;;
        esac
        if [ "$sub" = mv ]; then
            case "$path" in
                ""|.ai) echo "git mv of $w moves the gitignored runtime state with it (.ai/runs/LOCK, the factory-ops marks, .ai/STOP), which no diff shows (backlog #0-235)"; return 0 ;;
            esac
        fi
    done
    return 0
}

# The base an autopilot run compares against is the commit the preflight recorded in .ai/runs/LOCK
# (`<runId> <sha>`), not a ref: a ref can be moved by the session (`git fetch . HEAD:refs/remotes/origin/main`,
# a local branch named origin/main), a recorded sha cannot. Outside a run: $FACTORY_BASE_REF, origin's default branch (origin/HEAD), origin/main, main.
base_ref() {
    local root lock sha
    root=$(git rev-parse --show-toplevel 2>/dev/null) || root=.
    lock="$root/.ai/runs/LOCK"
    if [ -f "$lock" ]; then
        sha=$(awk '{print $2}' "$lock" 2>/dev/null)
        case "$sha" in [0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]*) echo "$sha"; return ;; esac
    fi
    if [ -n "${FACTORY_BASE_REF:-}" ]; then echo "$FACTORY_BASE_REF"; return; fi
    # The base branch's ref (backlog #0-344, review round 1): origin's default branch as git records it
    # (refs/remotes/origin/HEAD), else main. Never the working tree's .factory/autopilot.json, which an agent's branch
    # could change. The autopilot has no allow rule for `git remote` or `git symbolic-ref`, which move it, and during a
    # run the LOCK's sha above comes first; the preflight stops when this branch is not the configuration's baseBranch.
    # plugins/autopilot/scripts/_common.sh and plugins/autopilot/hooks/_lib.sh hold this same rule.
    local head
    head=$(git symbolic-ref --quiet refs/remotes/origin/HEAD 2>/dev/null)
    if [ -n "$head" ] && git rev-parse --verify --quiet "$head" >/dev/null 2>&1; then echo "$head"; return; fi
    if git rev-parse --verify --quiet refs/remotes/origin/main >/dev/null 2>&1; then echo refs/remotes/origin/main; else echo refs/heads/main; fi
}

# migration_base_ref — the base guard-migrations.sh compares with: base_ref, except on a /autopilot:seed-bugs run's branch
# (backlog #0-172), where it is the run's base, main with the merged change reverted. A migration the change added is
# new there, as it was on the change's own branch, so the seeder can plant in it with Edit (against origin/main, where
# every migration of a merged change is, P-19 was refused). Only this guard reads it: base_ref stays main's (or the
# lock's) for every other check, factory_scripts_intact above all (architecture review round 1 of #0-172). The lock
# comes first: seed-branch.sh refuses to start while an autopilot run holds it, and during a run a record an agent
# wrote itself (.ai/runs/SEED is not denied to it) changes nothing. A record that cannot be read, or names a commit
# that does not exist, is ignored (base_ref, the stricter answer); write-scope.sh --seed refuses on it.
migration_base_ref() {
    local root seed
    root=$(git rev-parse --show-toplevel 2>/dev/null) || root=.
    if [ ! -f "$root/.ai/runs/LOCK" ] && seed=$(seed_record) && [ -n "$seed" ]; then echo "${seed%% *}"; return; fi
    base_ref
}

# base_config — the product's configuration (.factory/autopilot.json) as base_ref records it, validated by
# _config.sh's config_load (the one validator, backlog #0-344): sets AUTOPILOT_CONFIG and returns 0, or names the
# reasons on stderr and returns 1. Never the working tree's file, which an agent's branch could change: the rule of
# base_ref and of the scripts' runs (backlog #0-346 step 4a.2b, the owner: read at every call that needs it, from the
# base). Read by guard-git-push.sh (baseBranch), webfetch-allowlist.sh (verifierDomains) and profile-hook.sh (profile).
# Returns 3, nothing read, when the base itself does not exist (a clone without main or origin). profile-hook.sh lets
# the owner's session through with a warning on any failure here, 1 or 3 (FAC-S04, ADR-0070's amendment); the other
# callers guard the autopilot's session only and refuse on both.
base_config() {
    local here base
    here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd) || return 1
    # shellcheck source=plugins/autopilot/scripts/_config.sh
    . "$here/../scripts/_config.sh" || { echo "cannot load the plugin's _config.sh" >&2; return 1; }
    base=$(base_ref)
    git rev-parse --verify --quiet "$base^{commit}" >/dev/null 2>&1 || { echo "base $base not found" >&2; return 3; }
    config_load "$base"
}

# run_branch — the feature branch the workflow recorded for this run's item: the third field of .ai/runs/LOCK
# (`<runId> <sha> <branch>`, written by plugins/autopilot/scripts/state.sh branch, backlog #0-131). Nothing outside a run,
# or before the workflow recorded it. Like the sha, it is written by a factory script, which only factory-ops runs
# (guard-factory-scripts.sh), and the autopilot refuses an agent's writes to the lock itself (its denies, and
# guard-protected-bash.sh, git's --output included), except code run through the build (#0-116) and a command shaped
# past the shell guard's text match (#0-167). Returns 2 when the lock exists but cannot be read.
run_branch() {
    local root lock
    root=$(git rev-parse --show-toplevel 2>/dev/null) || root=.
    lock="$root/.ai/runs/LOCK"
    [ -f "$lock" ] || return 0
    [ -r "$lock" ] || return 2
    awk 'NR == 1 { print $3 }' "$lock" || return 2
}

# The factory's own scripts must be exactly what the base branch has: the item branch is untrusted code,
# and a gate that the branch can rewrite is no gate. Prints a reason and returns 1 when they differ. The plugin's
# directory too (backlog #0-345): the gate runs its profile's scripts (plugins/autopilot/profiles/<profile>/).
# Its twin: plugins/autopilot/scripts/resume-item.sh makes the same comparison on a branch before it is checked out (backlog
# #0-253, so a resume never switches to a branch this guard would refuse): change both together.
factory_scripts_intact() {
    local base; base=$(base_ref)
    git rev-parse --verify --quiet "$base" >/dev/null 2>&1 || { echo "base ref $base not found"; return 1; }
    # The whole of plugins/: the plugin's scripts (scripts/factory/ before backlog #0-346), its profiles (#0-345), its
    # hooks, and the marketplace that says where the plugin loads from (review round 1 of #0-346).
    if ! git diff --quiet "$base" -- plugins 2>/dev/null; then echo "plugins differs from $base"; return 1; fi
    if [ -n "$(git ls-files --others --exclude-standard -- plugins 2>/dev/null)" ]; then echo "untracked files in plugins"; return 1; fi
    return 0
}

# Every hook that sources this file refuses a plugin that is not this repository's (backlog #0-346).
plugin_root_checked
