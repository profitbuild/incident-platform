#!/usr/bin/env bash
# ============================================================
# Owner-run (scripts/factory-admin/: autopilot sessions may not run it). Freezes one pull request of profitbuild/factory
# for `/autopilot:challenge factory#<n>` (backlog #0-424), as fetch-factory-pr.sh fetches one for `/autopilot:review
# factory#<n>`: the skill's own freeze (`git diff HEAD` of the tree it runs in) cannot reach a change that is commits in
# another repository, so the challenge of factory#63 was made by hand in a throwaway clone.
#
#   scripts/factory-admin/challenge-factory-pr.sh <pr number> --head <the head the panel reviewed, 40 hex>
#
# The challenge's subagent runs the change's own code with the owner's credentials in reach, so it is only for the
# owner's own change (the skill's rule, ADR-0076), and who the change is from rests on what GitHub authenticates, never
# on a commit's author alone, which the pusher writes (review round 1 of #0-424, security: a fork's commit carrying the
# owner's public address passed the first version). It refuses, writing no patch and leaving an earlier one as it was (a
# refusal after the clone leaves that clone in the temporary directory): a pull request that is not open; one
# from a fork (`isCrossRepository`); one opened by anyone but the owner (`gh api user`, the login gh holds here) or the
# factory's app, which commits for the owner's sessions from the owner's container (FACTORY_DEV_APP below); one whose
# head is not the head the panel reviewed (`--head`, from the newest .ai/runs/manual/factory-pr<n>-*/gate-r1.json: a
# push after the review would run unreviewed); one whose head has no such gate of fetch-factory-pr.sh with `status: pass`,
# or whose change now starts elsewhere than the one fetched for the review (a pull request stacked on another branch,
# reviewed against it and then retargeted to main, would bring that branch's commits in unread: the challenge of
# #0-424); and, a second line, a commit whose author or committer is not the owner
# (`git var GIT_AUTHOR_IDENT`, without regard to case) or the app, GitHub's own committer of a merge made on GitHub
# excepted; one with more commits than GitHub lists, as fetch-factory-pr.sh does (the list is capped, and an unlisted
# commit's author would go unread); a head that the clone's `pull/<n>/head` does not hold; one that changes nothing; one into
# another branch than main, whose base no review read. The gate shows that this head was fetched for a review with its CI green, not what the panel said of it:
# that its verdict was clean is for the skill's session and the owner to hold.
# Then it clones the repository into a new directory outside this one (mktemp -d), fetches the pull request's head, and
# writes the patch of its change, from the merge base with the base branch to the head (`git diff --binary`, what
# GitHub's diff of the pull request shows), to .ai/runs/manual/challenge.patch, over any earlier one. It prints
#   {"repo": <the clone>, "base": <merge base>, "head": <head>, "patch": <absolute path>, "hash": <the patch's blob id>}
# the values the skill puts in its brief. Nothing of the change runs here: git only reads and writes the clone, whose
# configuration is a fresh clone's, never the repository's, and runs no hook, not even one of the owner's global
# `core.hooksPath`. The clone stays for the subagent's worktree; the system removes its temporary directory.
# Needs gh (logged in), git and jq. Tests: .github/scripts/test-challenge-factory-pr.sh.
# ============================================================
set -euo pipefail

REPO=profitbuild/factory
URL=${CHALLENGE_FACTORY_URL:-https://github.com/$REPO.git}
# The factory's app (incident-platform backlog #0-330): its commits are the owner's sessions', made in the container.
FACTORY_DEV_APP='profitbuild-factory-dev[bot]'
# The pull request's opener as GitHub names the app (its `author.login` in `gh pr view`).
FACTORY_DEV_APP_LOGIN='app/profitbuild-factory-dev'
OUT_ROOT=${CHALLENGE_FACTORY_OUT_ROOT:-.ai/runs/manual}

die() { echo "challenge-factory-pr: $1" >&2; jq -n --arg e "$1" '{error: $e}'; exit "${2:-1}"; }
[ $# -eq 3 ] && [[ $1 =~ ^[1-9][0-9]{0,6}$ ]] && [ "$2" = --head ] && [[ $3 =~ ^[0-9a-f]{40}$ ]] \
    || die "usage: $0 <pr number> --head <the reviewed head, 40 hex>" 2
pr=$1 reviewed=$3
command -v jq >/dev/null || die "jq is required"

view=$(gh pr view "$pr" --repo "$REPO" --json state,headRefOid,baseRefName,isCrossRepository,author) || die "cannot read pull request #$pr of $REPO"
[ "$(jq -r .state <<<"$view")" = OPEN ] || die "pull request #$pr of $REPO is $(jq -r .state <<<"$view"), not open"
[ "$(jq -r '.isCrossRepository' <<<"$view")" = false ] || die "pull request #$pr of $REPO comes from a fork, not from a branch of $REPO: it is not the owner's"
me=$(gh api user --jq .login) && [ -n "$me" ] || die "cannot read the login gh holds (gh api user)"
opener=$(jq -r '.author.login // empty' <<<"$view")
[ "$opener" = "$me" ] || [ "$opener" = "$FACTORY_DEV_APP_LOGIN" ] \
    || die "pull request #$pr of $REPO was opened by ${opener:-no one GitHub names}, not by $me or the factory's app: read it first, as /autopilot:review's \"A branch you did not write\" says"
head=$(jq -r .headRefOid <<<"$view")
base_ref=$(jq -r .baseRefName <<<"$view")
[[ $head =~ ^[0-9a-f]{40}$ ]] || die "no head SHA for pull request #$pr"
[ "$head" = "$reviewed" ] || die "pull request #$pr's head is $head, not the reviewed $reviewed: review the new head first (/autopilot:review factory#$pr)"
# Only into main: the subagent takes its commands and tests from the base, and only main's were reviewed; the panel saw
# the difference from a base, not the base (the challenge of factory#82).
[ "$base_ref" = main ] || die "pull request #$pr of $REPO targets $base_ref, not main: a base no one reviewed would choose what the challenge runs"
# What the review was of: the gate fetch-factory-pr.sh wrote for this head, its CI green, and the base it was fetched against.
gate=$OUT_ROOT/factory-pr$pr-${head:0:12}/gate-r1.json
[ -f "$gate" ] || die "no $gate: the head $head was not fetched for a review (/autopilot:review factory#$pr)"
reviewed_base=$(jq -er --arg h "$head" --argjson n "$pr" 'select(.pullRequest == $n and .head == $h and .status == "pass") | .base' "$gate") \
    || die "$gate does not show pull request #$pr at $head with its CI green (status: pass)"

# Who wrote it: every commit's author and committer is the owner or the factory's app.
ident=$(git var GIT_AUTHOR_IDENT) || die "cannot read the owner's identity (git var GIT_AUTHOR_IDENT)"
owner=$(sed -n 's/.*<\([^>]*\)>.*/\1/p' <<<"$ident" | tr '[:upper:]' '[:lower:]')
[ -n "$owner" ] || die "the owner's identity holds no address"
commits=$(gh api --paginate "repos/$REPO/pulls/$pr/commits" --jq '.[] | {sha, author: .commit.author.email, committer: .commit.committer.email}' | jq -s .) \
    || die "cannot read the commits of pull request #$pr"
listed=$(jq length <<<"$commits")
[ "$listed" -gt 0 ] || die "pull request #$pr has no commit"
count=$(gh api "repos/$REPO/pulls/$pr" --jq .commits) || die "cannot read how many commits pull request #$pr has"
[ "$count" = "$listed" ] || die "pull request #$pr has $count commits, GitHub listed $listed: too many to read who wrote each"
others=$(jq -r --arg o "$owner" --arg app "$FACTORY_DEV_APP" '
    def mine($e): ($e | ascii_downcase) as $l | ("+" + ($app | ascii_downcase) + "@users.noreply.github.com") as $sfx
        | $l == $o or (($l | endswith($sfx)) and ($l[0:($l | length) - ($sfx | length)] | test("^[0-9]+$")));
    [ .[] | select((mine(.author) | not) or ((mine(.committer) or .committer == "noreply@github.com") | not)) | "\(.sha[0:12]) \(.author) \(.committer)" ] | join("; ")' <<<"$commits") \
    || die "cannot compare the commits' authors"
[ -z "$others" ] || die "pull request #$pr has commits someone other than the owner wrote ($others): read it first, as /autopilot:review's \"A branch you did not write\" says"

dir=$(mktemp -d "${TMPDIR:-/tmp}/factory-pr$pr-challenge.XXXXXX") || die "cannot make a temporary directory"
git -c core.hooksPath=/dev/null clone -q --no-tags "$URL" "$dir/repo" 2>/dev/null || die "cannot clone $URL"
git -C "$dir/repo" -c core.hooksPath=/dev/null fetch -q origin "+refs/pull/$pr/head:refs/remotes/origin/pr-$pr" 2>/dev/null \
    || die "cannot fetch the head of pull request #$pr"
[ "$(git -C "$dir/repo" rev-parse "refs/remotes/origin/pr-$pr")" = "$head" ] \
    || die "the clone's pull/$pr/head is not the head GitHub names ($head): the pull request moved, run again"
base=$(git -C "$dir/repo" merge-base "refs/remotes/origin/$base_ref" "$head") || die "no merge base of $head and $base_ref"
# The same commits as the review's: a head says nothing of where the change starts, which retargeting moves.
[ "$(git -C "$dir/repo" merge-base "$reviewed_base" "$head" 2>/dev/null)" = "$base" ] \
    || die "pull request #$pr was reviewed against another base ($reviewed_base): its change into $base_ref holds commits no review read; push a new head and review that"

mkdir -p "$OUT_ROOT" || die "cannot make $OUT_ROOT"
patch=$(cd "$OUT_ROOT" >/dev/null && pwd)/challenge.patch || die "cannot enter $OUT_ROOT"
# Beside the clone first, so that a refusal leaves an earlier patch as it was; the options keep the owner's global
# configuration (an external diff, textconv, colour, other prefixes, less context, submodules left out) out of it: the
# brief applies it with `git apply`. GIT_DIFF_OPTS goes, since it wins over -U3.
env -u GIT_DIFF_OPTS git -C "$dir/repo" diff --binary --no-ext-diff --no-textconv --no-color --src-prefix=a/ --dst-prefix=b/ -U3 \
    --submodule=short --ignore-submodules=none "$base" "$head" \
    > "$dir/challenge.patch" || die "cannot write the patch"
[ -s "$dir/challenge.patch" ] || die "pull request #$pr changes nothing between $base and $head"
mv "$dir/challenge.patch" "$patch" || die "cannot write $patch"
hash=$(git hash-object "$patch")
jq -n --arg repo "$dir/repo" --arg base "$base" --arg head "$head" --arg patch "$patch" --arg hash "$hash" \
    '{repo: $repo, base: $base, head: $head, patch: $patch, hash: $hash}'
