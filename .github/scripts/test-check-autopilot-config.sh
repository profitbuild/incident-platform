#!/usr/bin/env bash
# ============================================================
# Tests for .github/scripts/check-autopilot-config.sh (backlog #0-344): on a copy of the files it reads, in a temporary
# directory, each case breaks one of them and the check names what is wrong; the repository's own files pass.
# Run: .github/scripts/test-check-autopilot-config.sh   (also run by .github/workflows/factory-guards.yml)
# ============================================================
set -uo pipefail
SRC=$(cd "$(dirname "$0")/../.." && pwd)
CHECK=$SRC/.github/scripts/check-autopilot-config.sh
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
failures=0
ok()   { echo "  ok: $1"; }
fail() { echo "::error::$1"; failures=$((failures + 1)); }

# fresh <name> — a root holding the files the check reads, as the repository has them.
fresh() {
    R="$WORK/$1"
    mkdir -p "$R/plugins/autopilot/scripts" "$R/.factory" "$R/plugins/autopilot/schemas" "$R/plugins/autopilot/profiles"
    cp "$SRC/plugins/autopilot/scripts/_config.sh" "$R/plugins/autopilot/scripts/"
    cp "$SRC/.factory/autopilot.json" "$SRC/.factory/adapter.json" "$R/.factory/"
    cp "$SRC/plugins/autopilot/schemas/autopilot.schema.json" "$SRC/plugins/autopilot/schemas/profile.schema.json" "$R/plugins/autopilot/schemas/"
    cp -R "$SRC/plugins/autopilot/profiles/spring-boot" "$R/plugins/autopilot/profiles/"
    mkdir -p "$R/plugins/autopilot/workflows" && cp "$SRC/plugins/autopilot/workflows/backlog-autopilot.js" "$R/plugins/autopilot/workflows/"
}
# change <file under the root> <jq program>
change() { jq "$2" "$R/$1" > "$R/$1.new" && mv "$R/$1.new" "$R/$1"; }
# expect <pass|fail> <name> [text the output must hold]
expect() {
    local want=$1 name=$2 text=${3:-} out rc
    out=$("$CHECK" "$R" 2>&1); rc=$?
    if { [ "$want" = pass ] && [ "$rc" -eq 0 ]; } || { [ "$want" = fail ] && [ "$rc" -ne 0 ]; }; then
        if [ -z "$text" ] || grep -qF -- "$text" <<<"$out"; then ok "$name"; return; fi
    fi
    fail "$name: wanted $want${text:+ naming \"$text\"}, got rc $rc: $out"
}

echo "check-autopilot-config.sh"
fresh repo;          expect pass "the repository's files hold"
fresh missing;       rm "$R/.factory/autopilot.json"; expect fail "no configuration (fail closed)" ".factory/autopilot.json is missing"
fresh invalid;       change .factory/autopilot.json '.version = 2 | .extra = 1'
expect fail "an invalid configuration, each reason named" "unknown field extra"
fresh schema;        change plugins/autopilot/schemas/autopilot.schema.json '.required += ["newField"]'
expect fail "the schema requires a field the validator does not check" "the schema requires"
fresh queue;         change .factory/adapter.json '.queue.files = ["BACKLOG.md"]'
expect fail "the adapter's queue differs" ".queue differs"
fresh protected;     change .factory/adapter.json '.protectedPaths.file = "other.md"'
expect fail "the adapter's protected list differs" ".protectedPaths.file differs"
fresh no-adapter;    rm "$R/.factory/adapter.json"; expect pass "no adapter (a product without the dispatcher) passes"
fresh commands;      change .factory/adapter.json '.gate.command = ["elsewhere/run.sh"]'
expect pass "the adapter's commands are not compared (the gate is the profile's)"
fresh empty;         : > "$R/.factory/autopilot.json"
expect fail "an empty file (no object at all)" "exactly one JSON object, it holds 0"
fresh two;           { cat "$R/.factory/autopilot.json"; cat "$R/.factory/autopilot.json"; } > "$R/two" && mv "$R/two" "$R/.factory/autopilot.json"
expect fail "two objects in one file" "exactly one JSON object, it holds 2"
fresh dupmodule;     change .factory/autopilot.json '.modules += ["shared"]'
expect fail "a module named twice" "modules is not a non-empty list of distinct module names"
fresh sharedunknown; change .factory/autopilot.json '.sharedModules += ["nowhere"]'
expect fail "a shared module that is not a module" "sharedModules is not a list of distinct names of modules"
fresh overlap;       change .factory/autopilot.json '.areas += ["shared"]'
expect fail "a name both a module and an area" "a name is both a module and an area"
fresh labelspace;    change .factory/autopilot.json '.labels.blocked = " blocked"'
expect fail "a label starting with a space" "labels does not name"
fresh dashbranch;    change .factory/autopilot.json '.baseBranch = "--prune"'
expect fail "a base branch git would read as an option" "baseBranch is not a branch name"
fresh dotbranch;     change .factory/autopilot.json '.baseBranch = "a..b"'
expect fail "a base branch with .." "baseBranch is not a branch name"
fresh otherlist;     change .factory/autopilot.json '.protectedPaths.file = "docs/protected.md"'
expect fail "a protected-path file the plugin does not read (#0-372 AC6)" "protectedPaths is not {file: .ai/rules/protected-paths.md}"
fresh humanlabel;   change .factory/autopilot.json '.labels.shadow = "Human:agree"'
expect fail "a label named as the owner's (#0-372 AC10)" "labels names one that starts with human: or holds a comma"
fresh commalabel;   change .factory/autopilot.json '.labels.blocked = "blocked,x"'
expect fail "a label name with a comma (#0-372 AC10)" "labels names one that starts with human: or holds a comma"
fresh nowords;      change plugins/autopilot/profiles/spring-boot/profile.json '.stackWords = ["x", 3]'
expect fail "a profile whose stack words are not all patterns (#0-372 AC5)" "stackWords is not a list of patterns"
# secretScan (backlog #0-156): {command: <a path in the repository>}, nothing else; review round 1 found no negative case.
fresh noscan;        change .factory/autopilot.json 'del(.secretScan)'
expect fail "no secretScan" "missing field secretScan"
fresh scanstring;    change .factory/autopilot.json '.secretScan = ".github/scripts/secret-scan-local.sh"'
expect fail "a secretScan that is not an object" "secretScan is not {command: <a path in the repository>}"
fresh scanextra;     change .factory/autopilot.json '.secretScan.args = ["x"]'
expect fail "a secretScan with another field" "secretScan is not {command: <a path in the repository>}"
fresh scanabs;       change .factory/autopilot.json '.secretScan.command = "/usr/bin/true"'
expect fail "a secretScan command outside the repository (absolute)" "secretScan is not {command: <a path in the repository>}"
fresh scanup;        change .factory/autopilot.json '.secretScan.command = "a/../../x.sh"'
expect fail "a secretScan command with .." "secretScan is not {command: <a path in the repository>}"
fresh scandash;      change .factory/autopilot.json '.secretScan.command = "-x.sh"'
expect fail "a secretScan command git or bash would read as an option" "secretScan is not {command: <a path in the repository>}"
fresh noprofile;     change .factory/autopilot.json '.profile = "quarkus"'
expect fail "a profile the plugin does not hold" "plugins/autopilot/profiles/quarkus/profile.json: cannot read it as JSON"
fresh noscript;      rm "$R/plugins/autopilot/profiles/spring-boot/build.sh"
expect fail "a script the profile names that is not there" "names build.sh, which is not a file there"
fresh nopreflight;   change plugins/autopilot/profiles/spring-boot/profile.json 'del(.scripts.preflight)'
expect fail "a profile that does not name the four scripts" "scripts does not name exactly build, paths, compile and preflight"
fresh newdim;        change plugins/autopilot/profiles/spring-boot/profile.json '.dimensions += ["frontend"]'
expect fail "a dimension no reviewer runs for" "dimension frontend is not one the workflow runs a reviewer for"
fresh pschema;       change plugins/autopilot/schemas/profile.schema.json '.properties.scripts.required += ["deploy"]'
expect fail "the profile schema requires a script the check does not" "requires other fields or scripts than this check"
fresh wrongname;     change plugins/autopilot/profiles/spring-boot/profile.json '.name = "spring"'
expect fail "a profile whose name is not its directory's" "its name is not spring-boot"
fresh phooks;        change plugins/autopilot/profiles/spring-boot/profile.json '.hooks = {"Bash": []}'
expect pass "a profile with hooks (backlog #0-346 AC5)" ""
fresh pextra;        change plugins/autopilot/profiles/spring-boot/profile.json '.deploy = "x"'
expect fail "a profile field the schema does not have" "unknown field deploy"

if [ "$failures" -gt 0 ]; then echo "$failures check-autopilot-config case(s) failed."; exit 1; fi
echo "All check-autopilot-config cases passed."
