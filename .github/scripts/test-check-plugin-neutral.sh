#!/usr/bin/env bash
# ============================================================
# Tests .github/scripts/check-plugin-neutral.rb (backlog #0-348): one temporary directory per case, holding a
# product's .factory/autopilot.json and a plugin whose agent, skill and workflow name nothing of it, which the case
# then breaks (or extends), and the checker run on it. Every failing case names the message it must give, so a case
# cannot pass on another rule's refusal.
#
# Run by the factory-guards workflow, before the checker; locally:
#   .github/scripts/test-check-plugin-neutral.sh
# ============================================================
# The cases write Markdown and commands as literal text: backticks and `$` in single quotes are meant (backlog #0-348).
# shellcheck disable=SC2016
set -euo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
CHECKER=$HERE/check-plugin-neutral.rb
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
failures=0
n=0
dir=""

# put <file> <line...>: writes the lines into the case's file.
put() {
    local file=$1; shift
    mkdir -p "$(dirname "$dir/$file")"
    printf '%s\n' "$@" > "$dir/$file"
}
# add <file> <line...>: appends the lines to the case's file.
add() {
    local file=$1; shift
    printf '%s\n' "$@" >> "$dir/$file"
}

AGENT=plugins/autopilot/agents/implementer.md
SKILL=plugins/autopilot/skills/review/SKILL.md
FLOW=plugins/autopilot/workflows/run.js

# The case's layout: a product with a hyphenated module and a one-word one, and a neutral plugin.
layout() {
    put .factory/autopilot.json '{"profile": "spring-boot", "modules": ["shared", "billing-service"],' \
        '"verifierDomains": ["repo1.maven.org/maven2/", "spring.io/security/"]}'
    put "$AGENT" '---' 'name: implementer' '---' \
        'Run the tests as the product'"'"'s CLAUDE.md "Commands" says (backlog #0-222, ADR-0050, .ai/rules/x.md).' \
        'The shared chain of the product is its own; the verifier fetches repo1.maven.org/maven2/ and spring.io/security/.' \
        'A version exists when `https://repo1.maven.org/maven2/<group-as-a-path>/<artifact>/maven-metadata.xml` lists it.' \
        '<!-- commands:start -->' \
        '- `./mvnw -q test -pl orders-service -am -Dtest=OrderTest`' \
        '- `ls orders-service/target/surefire-reports`' \
        '<!-- commands:end -->'
    put "$SKILL" 'Review the uncommitted changes: data isolation between customers, message throughput.'
    put "$FLOW" "const prompt = 'The test gate passed (the profile build of the affected modules).'"
}

# [MSG=<regex>] case_ <expect: pass|fail> <name> <setup command...>
case_() {
    local expect=$1 name=$2; shift 2
    dir="$WORK/case$((n += 1))"
    mkdir -p "$dir"
    layout
    "$@"
    local out rc
    set +e
    out=$(ruby "$CHECKER" "$dir" 2>&1)
    rc=$?
    set -e
    if { [ "$expect" = pass ] && [ "$rc" -eq 0 ] && grep -qE "name no module, stack or domain" <<<"$out"; } \
       || { [ "$expect" = fail ] && [ "$rc" -eq 1 ] && grep -qE "backlog #0-348" <<<"$out" \
            && grep -qE "$MSG" <<<"$out"; }; then
        echo "  ok: $expect - $name"
    else
        echo "::error::expected $expect - $name (exit $rc): $out"
        failures=$((failures + 1))
    fi
}

as_is() { :; }
module_in_prose() { add "$AGENT" 'Commit as `fix(billing-service): …`.'; }
module_in_commands() {
    put "$AGENT" '<!-- commands:start -->' '- `./mvnw -q verify -pl billing-service -am`' '<!-- commands:end -->'
}
one_word_module_path() { add "$SKILL" 'Maven takes shared/ from the local repository.'; }
one_word_module_ticks() { add "$FLOW" '// the module `shared` changes all services'; }
stack_in_prose() { add "$SKILL" 'The gate is ./mvnw verify of the affected modules.'; }
stack_word_in_prose() { add "$FLOW" '// Flyway refuses an edited migration'; }
stack_after_commands() { add "$AGENT" 'Read the surefire report.'; }
domain_word() { add "$AGENT" 'Resolve the tenant per record.'; }
domain_product_name() { add "$SKILL" 'Accept the marketplace incident-platform.'; }
stack_lower_case() { add "$SKILL" 'the maven build of the modules'; }
stack_new_words() { add "$FLOW" '// read the dependency:tree file'; }
stack_pl_flag() { add "$SKILL" 'Run it with -pl orders-service.'; }
domain_in_commands() {
    put "$AGENT" '<!-- commands:start -->' '- `git grep -n -e tenant -- orders-service`' '<!-- commands:end -->'
}
history_with_a_module() { add "$SKILL" "Backlog #0-133's lost billing-service shows why (ADR-0001)."; }
history_reference() { add "$SKILL" 'Fixed in backlog #0-222 (ADR-0050, .ai/rules/implementation.md).'; }
list_in_a_skill() { add "$SKILL" '<!-- commands:start -->' 'The gate is ./mvnw verify.' '<!-- commands:end -->'; }
second_list() { add "$AGENT" '<!-- commands:start -->' '- `ls orders-service`' '<!-- commands:end -->'; }
unclosed_list() { put "$AGENT" '---' 'name: implementer' '---' '<!-- commands:start -->' '- `./mvnw -q verify -pl orders-service -am`'; }
text_beside_a_marker() { put "$AGENT" '<!-- commands:start --> run ./mvnw' '<!-- commands:end --> then Flyway'; }
other_profile() { put .factory/autopilot.json '{"profile": "react", "modules": ["web"]}'; }
no_modules() { put .factory/autopilot.json '{"profile": "spring-boot", "modules": []}'; }
no_config() { rm "$dir/.factory/autopilot.json"; }
no_plugin() { rm -r "$dir/plugins"; }

echo "check-plugin-neutral.rb"
case_ pass "a neutral plugin: history, a one-word module as a word, the verifier's hosts, the stack in a command list" as_is
MSG='module "billing-service"' case_ fail "a module named in an agent's prose" module_in_prose
MSG='module "billing-service"' case_ fail "a module named inside a command list (made-up ones only)" module_in_commands
MSG='module "shared/"' case_ fail "a one-word module as a path" one_word_module_path
MSG='module "`shared`"' case_ fail "a one-word module in backticks" one_word_module_ticks
MSG='stack \("\./mvnw"\)' case_ fail "the stack's command in a skill's prose" stack_in_prose
MSG='stack \("Flyway"\)' case_ fail "a stack word in a workflow" stack_word_in_prose
MSG='stack \("surefire"\)' case_ fail "a stack word after the command list closed" stack_after_commands
MSG='domain \("tenant"\)' case_ fail "a domain word" domain_word
MSG='domain \("incident-platform"\)' case_ fail "the product's name" domain_product_name
MSG='stack \("maven"\)' case_ fail "a stack word in lower case" stack_lower_case
MSG='stack \("dependency:tree"\)' case_ fail "a stack word added after the independent review" stack_new_words
MSG='stack \("-pl "\)' case_ fail "the build's module flag in prose" stack_pl_flag
MSG='domain \("tenant"\)' case_ fail "a domain word inside a command list (only the stack is allowed there)" domain_in_commands
MSG='module "billing-service"' case_ fail "a sentence of history that names a module (D3 keeps references, not names)" history_with_a_module
case_ pass "a history reference: backlog #, ADR- and a .ai/ path" history_reference
MSG='holds a command list: only an agent' case_ fail "a command list in a skill hides nothing" list_in_a_skill
MSG='holds a second command list' case_ fail "a second command list in an agent" second_list
MSG='never closes' case_ fail "a command list that is never closed" unclosed_list
MSG='stack \("Flyway"\)' case_ fail "the text beside a closing marker is read" text_beside_a_marker
MSG='no stack for "react"' case_ fail "a profile the check has no stack for" other_profile
MSG='names no modules' case_ fail "a configuration without modules" no_modules
MSG='cannot read' case_ fail "no configuration" no_config
MSG='no file under' case_ fail "no plugin (not run from the root)" no_plugin

if [ "$failures" -ne 0 ]; then
    echo "$failures case(s) failed"
    exit 1
fi
echo "All check-plugin-neutral cases passed."
