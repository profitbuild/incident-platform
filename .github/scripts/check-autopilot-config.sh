#!/usr/bin/env bash
# ============================================================
# The product's configuration for the autopilot holds (backlog #0-344, ADR-0070 decision 3):
#   1. .factory/autopilot.json passes plugins/autopilot/scripts/_config.sh's validation, the one every run uses;
#   2. the validator checks exactly the fields the schema requires (CONFIG_REQUIRED against
#      plugins/autopilot/schemas/autopilot.schema.json's `required`), so the two cannot drift;
#   3. where .factory/adapter.json exists (the paused dispatcher's), its `queue`, `protectedPaths.file` and
#      `gate.contract` equal the configuration's: one product, one queue and one protected list for both runners.
#      The commands are not compared: the session runner's gate is its profile's, not a path (review round 1 of #0-332).
#   4. the verifier's domains the configuration names are the allow-list webfetch-allowlist.sh holds (the hook reads its
#      own copy until step 4a of .ai/context/migration/plugin.md; check-web-access.sh holds the other copies to it).
#   5. the configured profile is one the plugin holds (plugins/autopilot/profiles/<profile>/profile.json, backlog #0-345),
#      held to plugins/autopilot/schemas/profile.schema.json's rules (no JSON Schema validator in a shell: the same rules,
#      in jq, below): its name is its directory's, it names the four scripts the core runs and each is a file there, and
#      every review dimension it may add is one the workflow runs a reviewer for (PANEL_ON_DEMAND, read from it).
#
#   check-autopilot-config.sh [<repository root>]     (CI: factory-guards, after test-check-autopilot-config.sh)
# Fails closed: a file it cannot read is a failure.
# ============================================================
set -uo pipefail
ROOT=$(cd "${1:-$(git rev-parse --show-toplevel 2>/dev/null)}" 2>/dev/null && pwd) || { echo "::error::no repository root"; exit 1; }
cd "$ROOT" || exit 1
SCHEMA=plugins/autopilot/schemas/autopilot.schema.json
HOOK=plugins/autopilot/hooks/webfetch-allowlist.sh
failures=0
fail() { echo "::error::$*"; failures=$((failures + 1)); }

# shellcheck source=plugins/autopilot/scripts/_config.sh
. plugins/autopilot/scripts/_config.sh || { echo "::error::cannot read plugins/autopilot/scripts/_config.sh"; exit 1; }

if why=$(config_load 2>&1 >/dev/null); then config_load 2>/dev/null
else while IFS= read -r r; do [ -n "$r" ] && fail "$r"; done <<<"$why"; fi

required=$(jq -c '.required | sort' "$SCHEMA" 2>/dev/null) || { fail "cannot read $SCHEMA"; required='[]'; }
[ "$required" = "$(jq -c 'sort' <<<"$CONFIG_REQUIRED")" ] \
    || fail "_config.sh checks $(jq -c 'sort' <<<"$CONFIG_REQUIRED"), the schema requires $required: change both"

if [ -n "${AUTOPILOT_CONFIG:-}" ]; then
    if [ -f .factory/adapter.json ]; then
        jq -e . .factory/adapter.json >/dev/null 2>&1 || fail "cannot read .factory/adapter.json"
        for f in '.queue' '.protectedPaths.file' '.gate.contract'; do
            a=$(jq -c "$f" .factory/adapter.json 2>/dev/null) c=$(jq -c "$f" <<<"$AUTOPILOT_CONFIG")
            [ "$a" = "$c" ] || fail "$f differs: .factory/autopilot.json has $c, .factory/adapter.json $a"
        done
    fi
    profile=$(jq -r .profile <<<"$AUTOPILOT_CONFIG")
    pjson="plugins/autopilot/profiles/$profile/profile.json"
    on_demand=$(sed -n "s/^const PANEL_ON_DEMAND = \[\(.*\)\]$/\1/p" .claude/workflows/backlog-autopilot.js | tr -d " '" | tr ',' '\n' | jq -R . | jq -sc .)
    [ "$on_demand" != "[]" ] || fail "cannot read PANEL_ON_DEMAND from .claude/workflows/backlog-autopilot.js"
    # shellcheck disable=SC2016 # a jq program: $p, $s and $d are jq's variables
    why=$(jq -r --arg p "$profile" --argjson d "$on_demand" '
        def str: type == "string";
        if type != "object" then ["not a JSON object"] else
          (["name","description","scripts","dimensions"] - keys | map("missing field " + .))
          + (keys - ["name","description","scripts","dimensions"] | map("unknown field " + .))
          + (if .name != $p then ["its name is not " + $p] else [] end)
          + (if (.scripts | type) != "object" or ((.scripts | keys) != ["build","compile","paths","preflight"])
                or ([.scripts[] | str and test("^[A-Za-z0-9._-]+\\.sh$")] | all | not)
             then ["scripts does not name exactly build, paths, compile and preflight, each a .sh file"] else [] end)
          + (if (.dimensions | type) != "array" then ["dimensions is not a list"]
             else (.dimensions - $d | map("dimension " + tostring + " is not one the workflow runs a reviewer for")) end)
        end | .[]' "$pjson" 2>/dev/null) || why="cannot read it as JSON"
    # The rules above and the schema's: its fields, and the scripts' names, are the same lists.
    [ "$(jq -c '[(.required | sort), (.properties.scripts.required | sort)]' plugins/autopilot/schemas/profile.schema.json 2>/dev/null)" \
        = '[["description","dimensions","name","scripts"],["build","compile","paths","preflight"]]' ] \
        || fail "plugins/autopilot/schemas/profile.schema.json requires other fields or scripts than this check: change both"
    if [ -n "$why" ]; then
        while IFS= read -r r; do fail "$pjson: $r"; done <<<"$why"
    else
        while IFS= read -r s; do
            [ -f "plugins/autopilot/profiles/$profile/$s" ] || fail "$pjson names $s, which is not a file there"
        done < <(jq -r '.scripts[]' "$pjson")
    fi
    hook_list=$(bash "$HOOK" --list 2>/dev/null | sort) || hook_list=""
    [ -n "$hook_list" ] || fail "$HOOK --list printed no allow-list"
    cfg_list=$(jq -r '.verifierDomains[]' <<<"$AUTOPILOT_CONFIG" | sort)
    [ "$hook_list" = "$cfg_list" ] \
        || fail "the verifier's domains differ: .factory/autopilot.json names $(tr '\n' ' ' <<<"$cfg_list"), $HOOK allows $(tr '\n' ' ' <<<"$hook_list")"
fi

if [ "$failures" -gt 0 ]; then echo "$failures autopilot configuration problem(s)"; exit 1; fi
echo "The autopilot's configuration holds: valid, the schema's fields, equal to the adapter's shared fields and to the verifier's allow-list, its profile in the plugin."
