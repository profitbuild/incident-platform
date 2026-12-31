#!/usr/bin/env bash
# ============================================================
# The product's configuration for the autopilot holds (backlog #0-344, ADR-0070 decision 3):
#   1. .factory/autopilot.json passes plugins/autopilot/scripts/_config.sh's validation, the one every run uses;
#   2. the validator checks exactly the fields the schema requires (CONFIG_REQUIRED against
#      plugins/autopilot/schemas/autopilot.schema.json's `required`), so the two cannot drift;
#   3. where .factory/adapter.json exists (the paused dispatcher's), its `queue`, `protectedPaths.file` and
#      `gate.contract` equal the configuration's: one product, one queue and one protected list for both runners.
#      The commands are not compared: the session runner's gate is its profile's, not a path (review round 1 of #0-332).
#   4. (gone with backlog #0-346 step 4a.2b: webfetch-allowlist.sh reads the verifier's domains from the configuration
#      itself, so there is no copy to compare; check-web-access.sh holds the settings and the firewall to it.)
#   5. the configured profile is one the plugin holds (plugins/autopilot/profiles/<profile>/profile.json, backlog #0-345),
#      held to plugins/autopilot/schemas/profile.schema.json's rules (no JSON Schema validator in a shell: the same rules,
#      in jq, below): its name is its directory's, it names the four scripts the core runs and each is a file there,
#      every review dimension it may add is one the workflow runs a reviewer for (PANEL_ON_DEMAND, read from it), and it
#      names its test code's paths, `testPaths`, one pattern (backlog #0-415: the claim-settling round may only add files
#      it matches, and a profile without it would let that round change anything).
#   6. the devcontainer's credentials (backlog #0-330 AC1; ADR-0034, "Amendment (#0-330)"): its mounts, workspaceMount
#      and runArgs are a list of what may be there, each compared as one exact text, never a list of what may not
#      (the independent review of #0-330's third pull request found a deny list it could always get past):
#      workspaceMount is the clone's folder at /workspace; one mount is the app's token directory, read-only, at
#      /run/factory-token (the path the session's deny rule and the shell guard name); every other mount is a named
#      volume, with no driver option, never at or above ~/.config/gh, where gh would keep a login, and never the old
#      PAT's volume, incident-platform-gh (the PAT is revoked, #0-330 AC5; no old login comes back); and runArgs are the firewall's two capabilities
#      and Testcontainers' host name. So no key directory, home directory, clone of the owner's, socket or ~/.ssh is
#      mounted through those three, however it is spelt. And FACTORY_NTFY_TOPIC, the notifications' secret, is named by
#      no key or value of the file (backlog #0-336): the environment and the build arguments are printed by
#      `devcontainer up` and kept by Docker, so the topic is a file beside the token, which notify.sh reads. Read with
#      Ruby's JSON, which skips the file's comments.
#   7. the devcontainer's other keys (backlog #0-373 AC5), a list of what may be there too: the file has no other
#      top-level key and `build` no other field, so nothing runs on the host (initializeCommand), adds a privilege
#      (privileged, capAdd, securityOpt) or widens the build (context, options) before it is added here on purpose;
#      the values of all but name, containerEnv, remoteEnv and hostRequirements are exact (build.args too: one names the
#      hosts the firewall opens, and BUILDKIT_SYNTAX would replace the program that builds the image); and the
#      file's only variables are three exact texts, so no other value of the host's environment enters the container
#      or its image. Otherwise those four are not judged: a PATH or GIT_CONFIG_GLOBAL in /workspace passes. And the
#      Dockerfile has no LABEL: `devcontainer up` merges the image's label devcontainer.metadata into this file
#      (ADR-0062), so one would bring back a privilege or a mount refused here. Not seen: a label of the base image.
#
#   check-autopilot-config.sh [<repository root>]     (CI: factory-guards, after test-check-autopilot-config.sh)
# Fails closed: a file it cannot read is a failure.
# ============================================================
set -uo pipefail
ROOT=$(cd "${1:-$(git rev-parse --show-toplevel 2>/dev/null)}" 2>/dev/null && pwd) || { echo "::error::no repository root"; exit 1; }
cd "$ROOT" || exit 1
SCHEMA=plugins/autopilot/schemas/autopilot.schema.json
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
    on_demand=$(sed -n "s/^const PANEL_ON_DEMAND = \[\(.*\)\]$/\1/p" plugins/autopilot/workflows/backlog-autopilot.js | tr -d " '" | tr ',' '\n' | jq -R . | jq -sc .)
    [ "$on_demand" != "[]" ] || fail "cannot read PANEL_ON_DEMAND from plugins/autopilot/workflows/backlog-autopilot.js"
    # shellcheck disable=SC2016 # a jq program: $p, $s and $d are jq's variables
    why=$(jq -r --arg p "$profile" --argjson d "$on_demand" '
        def str: type == "string";
        if type != "object" then ["not a JSON object"] else
          (["name","description","scripts","dimensions","testPaths"] - keys | map("missing field " + .))
          + (keys - ["name","description","scripts","dimensions","testPaths","hooks","stackWords"] | map("unknown field " + .))
          + (if has("testPaths") and ((.testPaths | str and length > 0) | not)
             then ["testPaths is not a pattern"] else [] end)
          + (if has("stackWords") and ((.stackWords | type == "array" and length > 0 and all(.[]; str and length > 0)
                and (length == (unique | length))) | not)
             then ["stackWords is not a list of patterns"] else [] end)
          + (if .name != $p then ["its name is not " + $p] else [] end)
          + (if (.scripts | type) != "object" or ((.scripts | keys) != ["build","compile","paths","preflight"])
                or ([.scripts[] | str and test("^[A-Za-z0-9._-]+\\.sh$")] | all | not)
             then ["scripts does not name exactly build, paths, compile and preflight, each a .sh file"] else [] end)
          + (if (.dimensions | type) != "array" then ["dimensions is not a list"]
             else (.dimensions - $d | map("dimension " + tostring + " is not one the workflow runs a reviewer for")) end)
        end | .[]' "$pjson" 2>/dev/null) || why="cannot read it as JSON"
    # The rules above and the schema's: its fields, and the scripts' names, are the same lists.
    [ "$(jq -c '[(.required | sort), (.properties.scripts.required | sort)]' plugins/autopilot/schemas/profile.schema.json 2>/dev/null)" \
        = '[["description","dimensions","name","scripts","testPaths"],["build","compile","paths","preflight"]]' ] \
        || fail "plugins/autopilot/schemas/profile.schema.json requires other fields or scripts than this check: change both"
    if [ -n "$why" ]; then
        while IFS= read -r r; do fail "$pjson: $r"; done <<<"$why"
    else
        while IFS= read -r s; do
            [ -f "plugins/autopilot/profiles/$profile/$s" ] || fail "$pjson names $s, which is not a file there"
        done < <(jq -r '.scripts[]' "$pjson")
    fi
fi

# 6 and 7. The devcontainer's credentials and its other keys: allow lists (see the header).
# shellcheck disable=SC2016 # a Ruby program: its $ and ${...} are Ruby's and devcontainer.json's, never the shell's
why=$(ruby -rjson -e '
    workspace = "source=${localWorkspaceFolder},target=/workspace,type=bind,consistency=cached"
    token = "source=${localEnv:HOME}/.local/state/profitbuild-autopilot,target=/run/factory-token,type=bind,readonly"
    volume = %r{\Asource=([a-z0-9][a-z0-9_-]*),target=((/\.?[A-Za-z0-9_][A-Za-z0-9_.-]*)+),type=volume\z}
    gh = %w[home dev .config gh]
    dc = JSON.parse(File.read(ARGV[0]))
    puts "workspaceMount is #{dc["workspaceMount"].inspect}, not #{workspace}" unless dc["workspaceMount"] == workspace
    mounts = dc["mounts"] || []
    abort "mounts is not a list" unless mounts.is_a?(Array)
    puts "mounts the token #{mounts.count(token)} times, not once as #{token}" unless mounts.count(token) == 1
    (mounts - [token]).each do |m|
      v = m.is_a?(String) && m.match(volume)
      if !v
        puts "mounts #{m.inspect}, which is neither the token nor a named volume (source=<name>,target=<path>,type=volume)"
      elsif v[1] == "incident-platform-gh"
        puts "mounts the volume incident-platform-gh, which held the classic PAT of the bot (revoked, #0-330 AC5)"
      elsif gh.take(v[2].downcase.split("/").reject(&:empty?).length) == v[2].downcase.split("/").reject(&:empty?)
        puts "mounts a volume at #{v[2]}, at or above ~/.config/gh, where gh would keep a login"
      end
    end
    # Written out again, so an escaped spelling is the same text and a comment is not read.
    if JSON.generate(dc).include?("FACTORY_NTFY_TOPIC")
      puts "names FACTORY_NTFY_TOPIC: the topic is the file ntfy-topic beside the token, never a variable"
    end
    # 7. The other keys (see the header).
    keys = %w[name build runArgs remoteUser updateRemoteUserUID containerUser workspaceMount workspaceFolder mounts
              containerEnv remoteEnv postStartCommand hostRequirements features]
    (dc.keys - keys).each { |k| puts "has the key #{k}, which is not one this check allows (#0-373)" }
    build = dc["build"]
    abort "build is not an object" unless build.is_a?(Hash)
    (build.keys - %w[dockerfile args]).each { |k| puts "has the key build.#{k}, which is not one this check allows (#0-373)" }
    puts "build.dockerfile is #{build["dockerfile"].inspect}, not \"Dockerfile\"" unless build["dockerfile"] == "Dockerfile"
    args = { "FACTORY_NTFY_SERVER" => "${localEnv:FACTORY_NTFY_SERVER}", "FACTORY_ANTHROPIC" => "1" }
    puts "build.args is #{build["args"].inspect}, not #{args.inspect}" unless build["args"] == args
    # runArgs: the firewall needs the two capabilities, Testcontainers the host name; any other argument (a mount, a
    # device, a capability such as SYS_ADMIN, --privileged) is added here first, on purpose.
    { "runArgs" => %w[--cap-add=NET_ADMIN --cap-add=NET_RAW --add-host=host.docker.internal:host-gateway],
      "remoteUser" => "dev", "containerUser" => "root", "updateRemoteUserUID" => false, "workspaceFolder" => "/workspace",
      "postStartCommand" => "sudo /usr/local/bin/init-firewall.sh",
      "features" => { "ghcr.io/devcontainers/features/docker-outside-of-docker:1" => { "moby" => false } }
    }.each { |k, v| puts "#{k} is #{dc[k].inspect}, not #{v.inspect}" unless dc[k] == v }
    variables = %w[${localWorkspaceFolder} ${localEnv:HOME} ${localEnv:FACTORY_NTFY_SERVER}]
    (JSON.generate(dc).scan(/\$\{[^}]*\}?/).uniq - variables).each do |v|
      puts "uses the variable #{v}, which is not one of #{variables.join(" ")}"
    end
  ' "$ROOT/.devcontainer/devcontainer.json" 2>&1) || why="cannot read .devcontainer/devcontainer.json${why:+: $why}"
while IFS= read -r r; do [ -n "$r" ] && fail ".devcontainer/devcontainer.json $r (backlog #0-330, #0-336, #0-373)"; done <<<"$why"
# As Docker reads it: comment lines go first, then a continued line is joined: by \, or by the ` that `# escape=` sets,
# each tried alone, since the other one ends a line there.
labels=$(ruby -e '
    text = File.binread(ARGV[0]).gsub(/^[ \t]*#.*(\n|\z)/, "")
    puts [/\\[ \t\r]*\n/, /`[ \t\r]*\n/].map { |c| text.gsub(c, "").scan(/^[ \t]*(?:ONBUILD[ \t]+)*LABEL\b/i).length }.max
  ' "$ROOT/.devcontainer/Dockerfile" 2>/dev/null) || labels="?"
[ "$labels" = 0 ] || fail ".devcontainer/Dockerfile has a LABEL, or cannot be read ($labels): devcontainer up merges the image's label devcontainer.metadata into the container's configuration (backlog #0-373)"

if [ "$failures" -gt 0 ]; then echo "$failures autopilot configuration problem(s)"; exit 1; fi
echo "The autopilot's configuration holds: valid, the schema's fields, equal to the adapter's shared fields, its profile in the plugin, the devcontainer's credentials and keys."
