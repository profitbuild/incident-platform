#!/usr/bin/env bash
# ============================================================
# Tests scripts/factory-admin/challenge-factory-pr.sh (backlog #0-424): a fake `gh` on PATH serves one pull request
# from files (its view and its commits), a local repository stands for profitbuild/factory (with refs/pull/7/head), and
# each case changes one of them. Every refusing case names its message and checks that no patch was written.
#
# Run by Factory guards (.github/workflows/factory-guards.yml); locally: .github/scripts/test-challenge-factory-pr.sh
# ============================================================
set -euo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
SCRIPT=$HERE/../../scripts/factory-admin/challenge-factory-pr.sh
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
failures=0
ok()   { echo "  ok: $1"; }
fail() { echo "::error::$1"; failures=$((failures+1)); }

# The factory stand-in: main with one commit, a pull request's head with one more on top of it.
git init -q -b main "$WORK/factory"
g() { git -C "$WORK/factory" -c user.name=t -c user.email=t@t "$@"; }
printf 'one\n' > "$WORK/factory/a.txt"; g add a.txt; g commit -qm base
BASE=$(g rev-parse HEAD)
g switch -q -c topic; printf 'two\n' >> "$WORK/factory/a.txt"; printf 'new\n' > "$WORK/factory/b.txt"
printf '\0\1\2' > "$WORK/factory/c.bin"; g add -A; g update-index --add --cacheinfo "160000,$BASE,sub"; g commit -qm change
HEAD=$(g rev-parse HEAD)
g update-ref refs/pull/7/head "$HEAD"; g switch -q main
export CHALLENGE_FACTORY_URL="$WORK/factory"

# The fake gh: `pr view` serves view.json, `api …/pulls/7/commits` commits.json, `api …/pulls/7` pr.json (the commit
# count), with --jq applied as gh does.
mkdir -p "$WORK/bin" "$WORK/fake"
cat > "$WORK/bin/gh" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
jqexpr=""; args=()
while [ $# -gt 0 ]; do case "$1" in --jq) jqexpr=$2; shift 2 ;; --paginate) shift ;; *) args+=("$1"); shift ;; esac; done
set -- "${args[@]}"
out() { if [ -n "$jqexpr" ]; then jq -c "$jqexpr" "$1"; else cat "$1"; fi; }
case "$1 $2" in
    "pr view") out "$FAKE/view.json" ;;
    "api repos/profitbuild/factory/pulls/7/commits") out "$FAKE/commits.json" ;;
    "api repos/profitbuild/factory/pulls/7") out "$FAKE/pr.json" ;;
    "api user") printf '%s\n' "${FAKE_LOGIN-owner-login}" ;;
    *) echo "fake gh: unexpected $*" >&2; exit 1 ;;
esac
EOF
chmod +x "$WORK/bin/gh"
export FAKE=$WORK/fake PATH="$WORK/bin:$PATH" TMPDIR="$WORK/tmp"
mkdir -p "$TMPDIR"
APP='358440930+profitbuild-factory-dev[bot]@users.noreply.github.com'
OWNER='Owner@Example.org'
export GIT_AUTHOR_NAME=o GIT_AUTHOR_EMAIL=owner@example.org

# view [state] [head] [base] [opener] [cross]: the pull request as `gh pr view` serves it.
view() { jq -n --arg s "${1:-OPEN}" --arg h "${2:-$HEAD}" --arg b "${3:-main}" --arg o "${4-app/profitbuild-factory-dev}" --argjson x "${5:-false}" \
    '{state: $s, headRefOid: $h, baseRefName: $b, author: {login: $o}, isCrossRepository: $x}' > "$FAKE/view.json"; }
commits() { printf '%s\n' "$@" | jq -R 'split(" ") | {sha: "'"$HEAD"'", commit: {author: {email: .[0]}, committer: {email: .[1]}}}' | jq -s . > "$FAKE/commits.json"; count "$#"; }
count() { jq -n --argjson n "$1" '{commits: $n}' > "$FAKE/pr.json"; }
run() { (cd "$WORK/product" && "$SCRIPT" "$@" 2>/dev/null); }
mkdir -p "$WORK/product"
patch_file=$WORK/product/.ai/runs/manual/challenge.patch
# gate <head> [base] [status] [pull request]: what fetch-factory-pr.sh wrote for that head of pull request 7.
gate() { local d=$WORK/product/.ai/runs/manual/factory-pr7-${1:0:12}; mkdir -p "$d"
    jq -n --arg h "$1" --arg b "${2:-$BASE}" --arg s "${3:-pass}" --argjson n "${4:-7}" '{pullRequest: $n, status: $s, head: $h, base: $b}' > "$d/gate-r1.json"; }

refused() {   # refused <name> <message part> <args...>
    local name=$1 want=$2 out rc; shift 2
    rm -f "$patch_file"
    out=$(run "$@"); rc=$?
    if [ "$rc" -ne 0 ] && jq -e --arg w "$want" '.error | contains($w)' <<<"$out" >/dev/null && [ ! -e "$patch_file" ]; then ok "$name"
    else fail "$name: rc $rc, $out"; fi
}

echo "challenge-factory-pr (backlog #0-424)"
view; commits "$APP $APP"; gate "$HEAD"
set +e
out=$(run 7 --head "$HEAD"); rc=$?
set -e
if [ "$rc" -eq 0 ] && jq -e --arg b "$BASE" --arg h "$HEAD" '.base == $b and .head == $h and (.repo | startswith("'"$TMPDIR"'")) and (.patch | endswith("/.ai/runs/manual/challenge.patch"))' <<<"$out" >/dev/null; then
    ok "the app's commits: frozen, the base the merge base, the clone in the temporary directory"
else fail "the app's commits: rc $rc, $out"; fi
repo=$(jq -r .repo <<<"$out"); hash=$(jq -r .hash <<<"$out")
if [ "$(git hash-object "$patch_file")" = "$hash" ] && grep -q '^+two$' "$patch_file" && grep -q 'b.txt' "$patch_file"; then ok "the patch is the change, new file included, and its id is printed"
else fail "the patch: $(head -c 300 "$patch_file")"; fi
if (cd "$repo" && git cat-file -e "$BASE^{commit}" && wt=$(mktemp -d) && rmdir "$wt" && git worktree add -q "$wt" "$BASE" && (cd "$wt" && git apply --binary "$patch_file") && [ -e "$wt/b.txt" ] && cmp -s "$wt/c.bin" <(printf '\0\1\2') && git worktree remove --force "$wt"); then
    ok "the brief's steps work in the clone: a worktree of the base, the patch applied"
else fail "a worktree of the base with the patch applied"; fi
# The owner's global git settings: each would change the patch, or run a hook in the clone.
mkdir "$WORK/hooks"; printf '#!/bin/sh\ntouch "%s/hook-ran"\n' "$WORK" > "$WORK/hooks/post-checkout"
cp "$WORK/hooks/post-checkout" "$WORK/hooks/reference-transaction"; chmod +x "$WORK/hooks/"*
set +e
out=$(export GIT_CONFIG_COUNT=6 GIT_CONFIG_KEY_3=diff.context GIT_CONFIG_VALUE_3=0 GIT_CONFIG_KEY_4=diff.ignoreSubmodules GIT_CONFIG_VALUE_4=all \
    GIT_CONFIG_KEY_5=core.hooksPath GIT_CONFIG_VALUE_5="$WORK/hooks" GIT_DIFF_OPTS=--unified=0 GIT_CONFIG_KEY_0=diff.noprefix GIT_CONFIG_VALUE_0=true GIT_CONFIG_KEY_1=color.ui GIT_CONFIG_VALUE_1=always \
    GIT_CONFIG_KEY_2=diff.external GIT_CONFIG_VALUE_2=false; run 7 --head "$HEAD"); rc=$?
set -e
if [ "$rc" -eq 0 ] && [ "$(jq -r .hash <<<"$out")" = "$hash" ]; then ok "the owner's own diff settings do not change the patch"
else fail "the owner's diff settings: rc $rc, $out"; fi
if [ ! -e "$WORK/hook-ran" ]; then ok "no hook of the owner's global hooksPath runs"; else fail "a global hook ran in the clone"; fi
commits "$OWNER $OWNER"
set +e; out=$(run 7 --head "$HEAD"); rc=$?; set -e
if [ "$rc" -eq 0 ]; then ok "the owner's own commits, another case: frozen"; else fail "the owner's commits: $out"; fi
commits "$APP noreply@github.com"
set +e; out=$(run 7 --head "$HEAD"); rc=$?; set -e
if [ "$rc" -eq 0 ]; then ok "a merge made on GitHub (its committer): frozen"; else fail "GitHub as committer: $out"; fi

set +e
commits "evil@example.org $APP"; refused "a commit someone else wrote"            "commits someone other than the owner wrote" 7 --head "$HEAD"
commits "$APP evil@example.org"; refused "a commit someone else committed"        "commits someone other than the owner wrote" 7 --head "$HEAD"
commits "1+profitbuild-factory-dev[bot]@users.noreply.github.com.evil.org $APP"; refused "an address that only begins as the app's" "someone other than the owner" 7 --head "$HEAD"
commits "x+profitbuild-factory-dev[bot]@users.noreply.github.com $APP"; refused "the app's suffix without its numeric id" "someone other than the owner" 7 --head "$HEAD"
commits "noreply@github.com $APP"; refused "GitHub's own address as an author"    "someone other than the owner" 7 --head "$HEAD"
commits "$APP $APP"; count 2;     refused "more commits than GitHub lists"        "has 2 commits, GitHub listed 1" 7 --head "$HEAD"
echo '[]' > "$FAKE/commits.json"; count 0; refused "no commit"                     "has no commit" 7 --head "$HEAD"
commits "$APP $APP"
view CLOSED;                      refused "a pull request that is not open"       "is CLOSED, not open" 7 --head "$HEAD"
view OPEN 4444444444444444444444444444444444444444; gate 4444444444444444444444444444444444444444; refused "a head the clone's pull/7/head does not hold" "the pull request moved" 7 --head 4444444444444444444444444444444444444444
view OPEN "$HEAD" release;         refused "a pull request into another branch than main" "targets release, not main" 7 --head "$HEAD"
# What the review was of: the gate of this head, its CI green, and the base it was fetched against. The stacked pull
# request (the challenge of #0-424): `lower` holds a commit, the pull request on top of it was reviewed against `lower`,
# then retargeted to main with the same head.
view
rm -r "$WORK/product/.ai/runs/manual/factory-pr7-${HEAD:0:12}"; refused "a head never fetched for a review" "was not fetched for a review" 7 --head "$HEAD"
gate "$HEAD" "$BASE" fixable;     refused "a head whose CI was red"              "with its CI green" 7 --head "$HEAD"
gate "$HEAD" "$BASE" pass 8;      refused "a gate of another pull request"       "does not show pull request #7" 7 --head "$HEAD"
g switch -q -c lower main; printf 'l\n' > "$WORK/factory/lower.sh"; g add lower.sh; g commit -qm lower; LOWER=$(g rev-parse HEAD)
g switch -q -c upper; printf 'u\n' > "$WORK/factory/upper.sh"; g add upper.sh; g commit -qm upper; UPPER=$(g rev-parse HEAD)
g update-ref refs/pull/7/head "$UPPER"; g switch -q main
view OPEN "$UPPER"; gate "$UPPER" "$LOWER"; refused "reviewed against another branch, then retargeted to main" "was reviewed against another base" 7 --head "$UPPER"
gate "$UPPER" 6666666666666666666666666666666666666666; refused "a reviewed base the clone does not hold" "was reviewed against another base" 7 --head "$UPPER"
g update-ref refs/pull/7/head "$HEAD"; gate "$HEAD"
# Review round 1 of #0-424 (security, sec-4c1e): who the change is from rests on what GitHub authenticates. A fork's
# commits carrying the owner's own address pass the authors' check, and are refused for the fork; so is an opener who
# is neither the owner nor the app, and a head other than the reviewed one (a push after the review).
commits "$OWNER $OWNER"
view OPEN "$HEAD" main someone-else true;  refused "a fork whose commits carry the owner's address" "comes from a fork" 7 --head "$HEAD"
view OPEN "$HEAD" main someone-else false; refused "a pull request opened by someone else"        "was opened by someone-else" 7 --head "$HEAD"
view OPEN "$HEAD" main "";                 refused "a pull request whose opener GitHub names not" "opened by no one GitHub names" 7 --head "$HEAD"
export FAKE_LOGIN="";                      refused "no login of gh, and no opener to match it" "cannot read the login" 7 --head "$HEAD"
unset FAKE_LOGIN
view;                                      refused "a head other than the reviewed one"           "not the reviewed" 7 --head 5555555555555555555555555555555555555555
                                           refused "no reviewed head given"                       "usage" 7
                                           refused "a reviewed head that is not 40 hex"           "usage" 7 --head abc
view OPEN "$HEAD" main owner-login;        commits "$OWNER $OWNER"
set +e; out=$(run 7 --head "$HEAD"); rc=$?; set -e
if [ "$rc" -eq 0 ]; then ok "a pull request the owner opened: frozen"; else fail "the owner as opener: $out"; fi
set +e
view;                             refused "no number"                             "usage" "" --head "$HEAD"
                                  refused "a number with letters"                 "usage" 7a --head "$HEAD"
# A pull request that changes nothing, refused after the clone: an earlier patch stays as it was.
commits "$APP $APP"; view OPEN "$BASE"; gate "$BASE"; g update-ref refs/pull/7/head "$BASE"
refused "a pull request that changes nothing" "changes nothing" 7 --head "$BASE"
echo earlier > "$patch_file"; run 7 --head "$BASE" >/dev/null; rc=$?
if [ "$rc" -ne 0 ] && [ "$(cat "$patch_file")" = earlier ]; then ok "its refusal leaves an earlier patch as it was"
else fail "an earlier patch after a refusal: rc $rc, $(head -c 100 "$patch_file")"; fi
set -e

if [ "$failures" -gt 0 ]; then echo "$failures challenge-factory-pr test(s) failed."; exit 1; fi
echo "All challenge-factory-pr tests passed."
