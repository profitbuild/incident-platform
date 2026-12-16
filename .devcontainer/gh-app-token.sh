#!/usr/bin/env bash
# Installed as /usr/local/bin/gh, ahead of GitHub's own /usr/bin/gh on PATH (backlog #0-330): gives gh the hour token of
# the app `profitbuild-autopilot` through GH_TOKEN, in the environment of this one gh process only, read at every call
# from the file the host keeps fresh (factory's dispatcher/bin/dev-token.mjs --app autopilot --watch, docs/ai-factory.md
# "Setup"), mounted read-only at /run/factory-token. There is no gh login in this container to fall back on, and the
# preflight refuses one. Made after profitbuild/factory's .devcontainer/gh-app-token.sh; its hint names this app.
set -euo pipefail
token_file=/run/factory-token/token
if [ ! -s "$token_file" ]; then
    echo "gh: no app token in $token_file: on the host, run node dispatcher/bin/dev-token.mjs --app autopilot --watch" >&2
    exit 1
fi
GH_TOKEN=$(<"$token_file")
export GH_TOKEN
exec /usr/bin/gh "$@"
