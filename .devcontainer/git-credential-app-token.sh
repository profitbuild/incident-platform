#!/usr/bin/env bash
# git's credential helper for https://github.com in this container (backlog #0-330): answers `get` with the hour token
# of the app `profitbuild-autopilot`, read at every call from the file the host keeps fresh (gh-app-token.sh beside it
# says which); `store` and `erase` do nothing, since the token is the host's to replace. git reads the answer from
# stdout, so the token never sits in a URL, an argument or the environment. With no token it answers `quit=1`, so git
# asks no helper after it: a helper an IDE added to ~/.gitconfig (VS Code's asks the host's, the owner's own login)
# would come next otherwise. Made after profitbuild/factory's .devcontainer/git-credential-app-token.sh.
set -euo pipefail
token_file=/run/factory-token/token
# git sends the request's attributes on stdin; none of them changes the answer.
cat >/dev/null
[ "${1:-}" = get ] || exit 0
if [ ! -s "$token_file" ]; then
    echo "git-credential-app-token: no app token in $token_file: on the host, run node dispatcher/bin/dev-token.mjs --app autopilot --watch" >&2
    printf 'quit=1\n'
    exit 0
fi
printf 'username=x-access-token\npassword=%s\n' "$(<"$token_file")"
