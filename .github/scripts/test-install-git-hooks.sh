#!/usr/bin/env bash
# ============================================================
# Tests the two ways the secret-scan hooks run (backlog #0-156, ADR-0075; review round 1, sec-a7d2): a host's
# .github/scripts/install-git-hooks.sh, and the devcontainer's fixed hooks directory (.devcontainer/githooks/, its
# /workspace replaced by a temporary clone). Both must run the tree's .githooks/pre-commit and pre-push, and nothing
# else of a tree: a branch carrying its own .githooks/post-checkout must not run it when checked out. The tree's hooks
# here are stubs that record their call (the scan itself is test-pre-commit.sh's and test-pre-push.sh's).
# Run: .github/scripts/test-install-git-hooks.sh   (also run by .github/workflows/factory-guards.yml)
# ============================================================
set -uo pipefail

SRC=$(cd "$(dirname "$0")/../.." && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
failures=0
passed=0
n=0
ok()   { echo "  ok: $1"; passed=$((passed+1)); }
fail() { echo "::error::$1"; failures=$((failures+1)); }
g() { git -c user.email=t@t -c user.name=t "$@"; }
INSTALL="$SRC/.github/scripts/install-git-hooks.sh"
# The env every git call here runs in: no system or global config of this machine (a devcontainer's core.hooksPath).
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null

# fresh: a clone whose tree holds stub .githooks that append their name to $D/ran, and a branch `evil` that also
# carries .githooks/post-checkout
fresh() {
    n=$((n+1)); D=$(cd "$WORK" && mkdir "case$n" && cd "case$n" && pwd -P)
    mkdir -p "$D/.githooks"
    for h in pre-commit pre-push; do printf '#!/bin/sh\necho %s >> "%s/ran"\n' "$h" "$D" > "$D/.githooks/$h"; chmod +x "$D/.githooks/$h"; done
    printf 'ran\n' > "$D/.gitignore"
    (cd "$D" && git init -q -b main && g add -A && g commit -q --no-verify -m base \
        && git switch -qc evil && printf '#!/bin/sh\necho post-checkout >> "%s/ran"\n' "$D" > .githooks/post-checkout \
        && chmod +x .githooks/post-checkout && g add -A && g commit -q --no-verify -m evil && git switch -q main) \
        || { echo "::error::cannot set up case $n"; exit 1; }
    rm -f "$D/ran"
}
ran() { cat "$D/ran" 2>/dev/null | paste -sd, -; }
# expect_ran <name> <the hooks that must have run, comma-separated, or empty>
expect_ran() { if [ "$(ran)" = "$2" ]; then ok "$1"; else fail "$1: ran '$(ran)', not '$2'"; fi; }

echo "install-git-hooks.sh: a host's opt-in"
fresh
if out=$(cd "$D" && "$INSTALL" 2>&1); then ok "it installs"; else fail "it refused: $out"; fi
(cd "$D" && echo x > a.txt && g add a.txt && g commit -q -m a)
expect_ran "a commit runs the tree's .githooks/pre-commit" pre-commit
rm -f "$D/ran"; (cd "$D" && git switch -q evil && git switch -q main)
expect_ran "checking out a branch with its own .githooks/post-checkout runs nothing" ""
if out=$(cd "$D" && "$INSTALL" 2>&1); then ok "it runs again over its own hooks"; else fail "a second run refused: $out"; fi
mkdir -p "$D/sub"; rm -f "$D/ran"
(cd "$D/sub" && echo y > b.txt && g add b.txt && g commit -q -m b)
expect_ran "a commit from a subdirectory runs it too" pre-commit
rm "$D/.githooks/pre-commit"
if (cd "$D" && echo z >> a.txt && g commit -qam z >/dev/null 2>&1); then fail "a tree without .githooks/pre-commit was committed unscanned"
else ok "a tree without .githooks/pre-commit refuses the commit"; fi
fresh
printf '#!/bin/sh\nexit 0\n' > "$D/.git/hooks/pre-commit"
if (cd "$D" && "$INSTALL" >/dev/null 2>&1); then fail "it wrote over a hook of another origin"
elif [ "$(cat "$D/.git/hooks/pre-commit")" = "$(printf '#!/bin/sh\nexit 0')" ] && [ ! -e "$D/.git/hooks/pre-push" ]; then ok "a hook of another origin: refused, nothing changed"
else fail "a refused install changed the hooks"; fi
fresh
git -C "$D" config core.hooksPath .githooks
if (cd "$D" && "$INSTALL" >/dev/null 2>&1); then fail "it installed where core.hooksPath is set"; else ok "core.hooksPath set: refused"; fi

echo "the devcontainer's hooks directory (.devcontainer/githooks/)"
fresh
mkdir -p "$WORK/imagehooks-$n"
for h in pre-commit pre-push; do
    sed "s#^workspace=/workspace\$#workspace=$D#" "$SRC/.devcontainer/githooks/$h" > "$WORK/imagehooks-$n/$h"; chmod +x "$WORK/imagehooks-$n/$h"
    grep -qx "workspace=$D" "$WORK/imagehooks-$n/$h" || fail "$h: its workspace line was not found to replace"
done
git -C "$D" config core.hooksPath "$WORK/imagehooks-$n"
(cd "$D" && echo x > a.txt && g add a.txt && g commit -q -m a)
expect_ran "in the workspace, a commit runs the tree's .githooks/pre-commit" pre-commit
rm -f "$D/ran"; (cd "$D" && git switch -q evil && git switch -q main)
expect_ran "in the workspace, a checkout runs no hook of the tree" ""
other="$D-other"; git clone -q "$D" "$other" 2>/dev/null
git -C "$other" config core.hooksPath "$WORK/imagehooks-$n"
rm -f "$D/ran"
(cd "$other" && git switch -q evil && echo w > w.txt && g add w.txt && g commit -q -m w)
expect_ran "in another repository, nothing runs: no checkout hook, no commit hook" ""
rm "$D/.githooks/pre-commit"
if (cd "$D" && echo z >> a.txt && g commit -qam z >/dev/null 2>&1); then fail "a workspace without .githooks/pre-commit was committed unscanned"
else ok "a workspace without .githooks/pre-commit refuses the commit"; fi

if [ "$failures" -gt 0 ]; then echo "$failures install-git-hooks case(s) failed"; exit 1; fi
echo "All $passed install-git-hooks cases passed."
