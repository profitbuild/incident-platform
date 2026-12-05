#!/usr/bin/env bash
# ============================================================
# Turns on the secret-scan hooks in a clone on a host (backlog #0-156, ADR-0075): the opt-in that the devcontainer
# makes for every commit and push in it (its core.hooksPath, .devcontainer/githooks/).
#
#   .github/scripts/install-git-hooks.sh
#
# Writes two wrappers into the clone's own hooks directory (.git/hooks, shared by its worktrees), pre-commit and
# pre-push, each running the checked-out tree's .githooks/<hook>: the scan of the staged change, and of what a push
# sends, with CI's script, rules and betterleaks version (install betterleaks at ci.yml's BETTERLEAKS_VERSION, or set
# BETTERLEAKS=<path>; without it a commit is refused, saying so).
#
# Not `git config core.hooksPath .githooks` (review round 1 of #0-156, sec-a7d2): a hooks path inside the tree makes git
# run whatever hook the checked-out tree holds, post-checkout and post-merge included, so checking out an outside
# contributor's branch would run its code at once. .git/hooks is no part of any tree: only these two names run, and only
# at a commit or a push, where the branch's own code runs anyway. Refuses, changing nothing: a clone with core.hooksPath
# set (git would not read .git/hooks; the devcontainer sets it, and needs nothing from this), and a hook of another
# origin already in place (this writes only over its own). Run it again after a change of the wrappers below.
# Tests: test-install-git-hooks.sh.
# ============================================================
set -euo pipefail

MARK='# installed by .github/scripts/install-git-hooks.sh (backlog #0-156)'
root=$(git rev-parse --show-toplevel) || exit 1
if set_path=$(git config --get core.hooksPath); then
    echo "install-git-hooks: core.hooksPath is set ($set_path), so git does not read .git/hooks; unset it first (git config --unset core.hooksPath), or, in the devcontainer, nothing is needed: its hooks are on (backlog #0-156)" >&2
    exit 1
fi
common=$(cd "$root" && cd "$(git rev-parse --git-common-dir)" && pwd)
hooks="$common/hooks"
mkdir -p "$hooks"
for h in pre-commit pre-push; do
    if [ -e "$hooks/$h" ] && ! grep -qxF "$MARK" "$hooks/$h"; then
        echo "install-git-hooks: $hooks/$h exists and is not this script's: move it away first, nothing was changed" >&2
        exit 1
    fi
done
for h in pre-commit pre-push; do
    cat > "$hooks/$h.tmp" <<HOOK
#!/usr/bin/env bash
$MARK
# Runs the checked-out tree's .githooks/$h: the secret scan (ADR-0075). Nothing else of the tree runs as a hook.
root=\$(git rev-parse --show-toplevel) || exit 1
hook="\$root/.githooks/$h"
if [ ! -x "\$hook" ]; then
    echo "$h: \$hook is missing, so nothing scans this for secrets: rebase the branch on main (backlog #0-156)" >&2
    exit 1
fi
exec "\$hook" "\$@"
HOOK
    chmod 0755 "$hooks/$h.tmp"
    mv "$hooks/$h.tmp" "$hooks/$h"
done
echo "The secret-scan hooks (pre-commit, pre-push) are on in this clone: $hooks."
