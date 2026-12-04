#!/usr/bin/env bash
# ============================================================
# The product's configuration for the autopilot holds (backlog #0-344, ADR-0070 decision 3):
#   1. .factory/autopilot.json passes scripts/factory/_config.sh's validation, the one every run uses;
#   2. the validator checks exactly the fields the schema requires (CONFIG_REQUIRED against
#      plugins/autopilot/schemas/autopilot.schema.json's `required`), so the two cannot drift;
#   3. where .factory/adapter.json exists (the paused dispatcher's), its `queue`, `protectedPaths.file` and
#      `gate.contract` equal the configuration's: one product, one queue and one protected list for both runners.
#      The commands are not compared: the session runner's gate is its profile's, not a path (review round 1 of #0-332).
#   4. the verifier's domains the configuration names are the allow-list webfetch-allowlist.sh holds (the hook reads its
#      own copy until step 4a of .ai/context/migration/plugin.md; check-web-access.sh holds the other copies to it).
#
#   check-autopilot-config.sh [<repository root>]     (CI: factory-guards, after test-check-autopilot-config.sh)
# Fails closed: a file it cannot read is a failure.
# ============================================================
set -uo pipefail
ROOT=$(cd "${1:-$(git rev-parse --show-toplevel 2>/dev/null)}" 2>/dev/null && pwd) || { echo "::error::no repository root"; exit 1; }
cd "$ROOT" || exit 1
SCHEMA=plugins/autopilot/schemas/autopilot.schema.json
HOOK=.claude/hooks/webfetch-allowlist.sh
failures=0
fail() { echo "::error::$*"; failures=$((failures + 1)); }

# shellcheck source=scripts/factory/_config.sh
. scripts/factory/_config.sh || { echo "::error::cannot read scripts/factory/_config.sh"; exit 1; }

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
    hook_list=$(bash "$HOOK" --list 2>/dev/null | sort) || hook_list=""
    [ -n "$hook_list" ] || fail "$HOOK --list printed no allow-list"
    cfg_list=$(jq -r '.verifierDomains[]' <<<"$AUTOPILOT_CONFIG" | sort)
    [ "$hook_list" = "$cfg_list" ] \
        || fail "the verifier's domains differ: .factory/autopilot.json names $(tr '\n' ' ' <<<"$cfg_list"), $HOOK allows $(tr '\n' ' ' <<<"$hook_list")"
fi

if [ "$failures" -gt 0 ]; then echo "$failures autopilot configuration problem(s)"; exit 1; fi
echo "The autopilot's configuration holds: valid, the schema's fields, equal to the adapter's shared fields and to the verifier's allow-list."
