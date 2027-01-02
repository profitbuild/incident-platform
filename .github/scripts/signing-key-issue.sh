#!/usr/bin/env bash
# ============================================================
# Tells the owner what watch-signing-keys.sh found (backlog #0-152, #0-312): one open issue per kind, "a key changed" or
# "a key could not be checked", and a comment on it for whatever it does not say yet.
#
#   GH_TOKEN=... GH_REPO=... signing-key-issue.sh <the watch's exit code, 1 or 3> <file with its output>
#
# Fixed (backlog #0-312, the challenge of its pull request): the step this was did nothing while an issue was open. Two
# publishers are watched now (Snyk, Anthropic), so an open issue about one's rotation hid the other's revocation, the
# case where every day counts. And a run in which one key could not be fetched and another was revoked (exit 1) was
# titled as the first alone.
#
# The issue is found by its label, its author and its exact title, compared by jq (a search query would have to escape
# the title's colons and parentheses): only a collaborator can set a label and only the workflow's token writes as
# github-actions, so an issue someone else opens cannot silence the watch (the repository is public; review round 1 of
# #0-152). Of its comments only github-actions' own count, for the same reason. A finding is compared without its
# details in parentheses (a date, a client's message), so a repeated one adds no comment each week.
# Exits non-zero when gh fails: the job is then red, never quiet. Tests: test-watch-signing-keys.sh.
# ============================================================
set -euo pipefail
[ $# -eq 2 ] && [ -r "$2" ] || { echo "usage: $0 <exit code> <output file>" >&2; exit 2; }
rc=$1 out=$2

if grep -Eq '^(rotated|revoked|extended): ' "$out"; then
    title="A signing key changed at its publisher: refresh the key file (backlog #0-152)"
    next="Refresh the key file after ADR-0033's three-way fingerprint check (the publisher's own place, its documentation, keys.openpgp.org): for a new key add its file and .source, and move the pin to a release that key signed, in one pull request (under .github/keys/ the pin's verify=gpg:, under .devcontainer/keys/ CLAUDE_CODE_KEY in claude-code.pin); for a revoked key refresh the file at once. An ::error:: line above is a key the watch could not check: fix its .source or its file too. Close this issue when it is merged."
else
    title="The signing key watch could not check every key (backlog #0-152)"
    next="The watch could not read a key, its .source or the publisher's file (moved, renamed, unreachable). Find where the publisher keeps the key now and fix the .source, or the key file, in a pull request. Close this issue when the watch is green."
fi
body=$(printf 'watch-signing-keys.sh (exit %s):\n\n~~~\n%s\n~~~\n\n%s\n' "$rc" "$(cat "$out")" "$next")

number=$(gh issue list --state open --label security --author app/github-actions --limit 200 --json number,title |
    jq -r --arg t "$title" '[.[] | select(.title == $t) | .number] | first // empty')
if [ -z "$number" ]; then
    gh issue create --title "$title" --label security --body "$body"
    exit 0
fi
said=$(gh api "repos/$GH_REPO/issues/$number" --jq '.body // ""')
said+=$'\n'$(gh api --paginate "repos/$GH_REPO/issues/$number/comments" --jq '.[] | select(.user.login == "github-actions[bot]") | .body')
new=0
while IFS= read -r line; do
    case "$line" in 'rotated: '*|'revoked: '*|'extended: '*|'::error::'*) ;; *) continue ;; esac
    [[ "$said" == *"${line%% (*}"* ]] || new=1
done < "$out"
if [ "$new" = 1 ]; then
    gh issue comment "$number" --body "$body"
else
    echo "issue #$number is open and says all of this already"
fi
