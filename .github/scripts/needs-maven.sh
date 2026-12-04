#!/usr/bin/env bash
# ============================================================
# Does a pull request change anything the Maven build reads? (backlog #0-341)
#
#   needs-maven.sh < <changed paths, one per line>      prints `true` or `false`; the reason on stderr
#
# Why: build-and-test (ci.yml) ran its whole Maven build, ~5.5 min of `verify`, on every pull request with a file that
# is not Markdown, though most are the factory's own (.claude/, .ai/, scripts/factory/, .github/scripts/), which no
# module, POM or Maven step reads (PR #738: 372 s for nothing it tests). detect-changes now runs this on the pull
# request's files, and build-and-test gates its Maven steps on the answer; its structural checks still run.
#
# Fail closed: a path needs Maven unless it is Markdown or under a prefix below, known not to be read by the build, and
# so does an empty list (nothing to go by). What needs Maven although it is outside a module: the root POM, `.mvn/`,
# `mvnw`, ci.yml (the job itself), the composite actions (its caches and setups), the scripts of its Maven steps (the
# jar check, the wrapper's sum), and docker/, k8s/, a Dockerfile, .dockerignore and test-log-collection.sh: the smoke
# test packages the jars this build makes, so every path that runs it must run the build (detect-changes' `infra`).
# A new top-level path needs Maven until it is listed here, which is the error that costs only time.
# Tested by test-needs-maven.sh, which detect-changes runs first, so a broken classifier cannot answer.
# ============================================================
set -uo pipefail

# Prefixes no Maven step reads. `.github/` comes with its exceptions, matched before it.
skip_re='^(\.claude/|\.ai/|docs/|scripts/factory/|scripts/factory-admin/|\.devcontainer/|\.factory/|plugins/autopilot/|\.github/keys/|\.github/repository-settings/|\.github/scripts/|\.github/workflows/|\.github/CODEOWNERS$|\.github/zizmor\.yml$|\.ruby-version$|\.node-version$|LICENSE$)'
build_github_re='^(\.github/workflows/ci\.yml$|\.github/actions/|\.github/scripts/(test-|check-)?(no-local-config-in-jars|maven-wrapper-sum)\.sh$|\.github/scripts/test-log-collection\.sh$)'

count=0
while IFS= read -r path || [ -n "$path" ]; do
    [ -n "$path" ] || continue
    count=$((count + 1))
    case "$path" in *.md) continue ;; esac
    if [[ $path =~ $build_github_re ]]; then echo "needs Maven: $path (read by the build job)" >&2; echo true; exit 0; fi
    if [[ $path =~ $skip_re ]]; then continue; fi
    echo "needs Maven: $path" >&2
    echo true
    exit 0
done

if [ "$count" -eq 0 ]; then echo "needs Maven: no changed path was given (fail closed)" >&2; echo true; exit 0; fi
echo "no Maven: none of the $count changed paths is read by the build" >&2
echo false
