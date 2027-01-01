# ADR-0075: Commits are scanned for secrets before they exist and before they are pushed: pre-commit and pre-push hooks, the autopilot's gate and push guard, an allow marker that carries its reason

- **Status:** Proposed
- **Backlog:** #0-156
- **Date:** 2026-12-04
- **Author:** human (the owner's session)
- **Reversible:** yes (scripts, two hooks, a workflow step and a configuration field; no data, no history rewritten,
  no setting of GitHub)

## Context

Secret Scan (ADR-0036) and GitHub's push protection both run after the push, and this repository is public: a secret
on a pushed branch is published, so a finding means rotating it. Nothing scanned before: no git hook (`.githooks`,
`core.hooksPath`: none), and the autopilot's push path (`guard-git-push.sh`, the shipper) checked branch names only.
Twice an autopilot PR failed Secret Scan at once on auth-service's two dev-only test keys, copied by the implementer
into a new test (#0-197, PR #590; #0-73, PR #755): the gate, the panel and acceptance passed them, none runs the scan,
and since the scan reads every commit (`git log -p -m`), a fix commit on top did not clear it. Both times the owner
folded `gitleaks:allow: <reason>` into the implementer's commit (`fixup!` + `git rebase --autosquash`) and force-pushed the
bot's branch: the implementer cannot, `settings.autopilot.json` denies `git rebase` (a rebase rewrites what the panel
read). An allow marker passed whatever its line held, its reason unchecked. `guard-tests.sh` already refuses an
agent's `git commit --no-verify`/`-n`: the factory was built for git hooks, and had none.

## Decision

1. **One entry point, CI's script and version.** `.github/scripts/secret-scan-local.sh <from> <to> | --staged` runs
   `secret-scan.sh` with `$BETTERLEAKS` or `betterleaks` on PATH, and exits 2 ("could not scan") unless it is ci.yml's
   `BETTERLEAKS_VERSION`. `secret-scan.sh` gains `--staged` (betterleaks `git --pre-commit --staged`, the same root-file
   and marker checks on `git diff --cached`), and exits 1 for what the change brings (a finding, a bare marker, a config
   or ignore file) and 2 for what stops it from scanning; CI fails on both, as before.
2. **The pre-commit hook is the primary control.** `.githooks/pre-commit` scans the staged change and refuses the
   commit; a secret that never becomes a commit needs no history rewritten. The implementer fixes the file (removes a
   real secret; ends the line of one that is not with `gitleaks:allow: <why>`) and commits again. `.githooks/pre-push`
   scans what each pushed ref adds (`<remote oid>..<local oid>`, or from the merge base with the remote's default branch
   for a new branch, refused when there is none): the second line, for commits git makes without the pre-commit hook.
3. **On in the devcontainer, opt-in on a host, and never a hooks path inside the tree.** The image's
   `core.hooksPath` (system config) is `/usr/local/share/githooks`, root-owned, copied from `.devcontainer/githooks/`
   and holding only `pre-commit` and `pre-push`, each running `/workspace`'s `.githooks/<hook>` there and nothing in any
   other repository; so every commit and push made in `/workspace`, an agent's included, meets both hooks, and
   `guard-tests.sh` keeps agents from skipping them. A host runs `.github/scripts/install-git-hooks.sh`, which writes
   the same two wrappers into the clone's `.git/hooks` (refusing a `core.hooksPath`, and a hook it did not write), with
   betterleaks at CI's version. Not `core.hooksPath .githooks` (review round 1, sec-a7d2): a path in the tree makes git
   run any hook the checked-out tree holds, `post-checkout` and `post-merge` included, so `gh pr checkout` of an outside
   contributor's pull request or a `git clone` would run its code with the machine account's login; with a fixed
   directory a tree can only change the two hooks that run at a commit or a push in the repository, where the branch's
   code runs anyway (its tests). The image installs
   betterleaks from `.devcontainer/betterleaks.pin` (x64 and arm64, `verify=release` pins that `check-pinned-tools.sh`
   checks and Renovate bumps); `secret-scan-local.sh --check-pins` (Factory guards) fails when that version is not
   ci.yml's or its x64 hash is not ci.yml's. `.githooks/` is an Owner-only path (the list, its deny rules, the shell
   guard, CODEOWNERS).
4. **The autopilot checks that the hooks held.** `.factory/autopilot.json`'s new required field `secretScan.command` is
   run by the test gate (`run-tests.sh`) on `<base>..HEAD` before the build, and by the push guard on
   `<the lock's base commit>..refs/heads/<branch>` before the one push it allows (never the name `origin/<base>`, which a
   local branch of that name would shadow: review round 1, sec-5c1e). A finding there is a commit made without the pre-commit
   hook, which only a rewrite fixes: the gate stops for the owner (never `fixable`), with the scan's lines (commit,
   file, line, rule; never the value), and the push guard refuses the push. A scan that cannot run stops both, except
   the gate with `--working-tree` (the owner's `/review` on a host), where it is a line of the summary. The gate's answer
   keeps `factory`'s `gate.schema.json`.
   (Since #0-397 `/autopilot:ship` runs the gate with `--working-tree` too, after its commit and before its push: it
   reads that line and pushes nothing. The skill's text holds this, not a script; a field of the answer is #0-395 AC7.)
5. **An allow marker carries its reason:** a line the change adds with an allow marker whose reason is missing (the
   form is `gitleaks:allow: <reason>`, or `betterleaks:allow: <reason>`) fails, named by commit (or "the staged change")
   and file. What the reason says is the
   reviewer's to judge, as `# not-a-download: <why>` (#0-149). The lines already on `main` are not re-read; all 18 had one.

## Alternatives considered

- **The push guard alone** (#0-156's AC1 at the least cost): the run ends BLOCKED and the owner still folds and
  force-pushes by hand; the commit is final by then.
- **The gate's finding as `fixable`, the implementer's `fixup!` commits folded by a factory script** (`fold-fixups.sh`,
  a non-interactive `rebase --autosquash` of the commits the panel had not read; written and tested first on this
  branch, then dropped by the owner's choice after `/research 0-156`): it works, but finds the secret after the build
  and a fix round, rewrites history by automation, and changes the workflow that step 4b of ADR-0070 moves. The
  pre-commit hook stops the same secret before the commit exists, through a mechanism the factory already guards.
- **The implementer amends** (`git commit --amend` is allowed): fixes only HEAD. Allowing it `git rebase` would let
  an agent rewrite what the panel read.
- **A `.pre-commit-config.yaml`** (the pre-commit framework): a Python tool to install and pin on every host and in
  the image, for two hooks; two wrapper files need nothing.
- **A reason required only where the marker hides a finding** (a second scan with `--ignore-gitleaks-allow`): exact,
  but twice the scan and parsing of the report; a marker on a line with no finding costs its author only the reason.

## Consequences

- An autopilot item no longer reaches GitHub with a secret-shaped string: the implementer meets the refusal at its own
  commit, and the gate and the push guard stop what got past. The owner's force-push of the bot's branch for this
  cause ends; what is left for the owner is a gate stop on a commit git made without the hook, which no agent made so
  far (agents commit with `git commit`, scripts' commits hold templates and records).
- A developer's hooks can be skipped (`--no-verify`, or not opting in); CI's Secret Scan stays the required check.
- The container's hooks run only in `/workspace`: a commit in another repository there, a worktree of the same clone
  included (its top level is not `/workspace`; the dispatcher's task container clones elsewhere), is scanned by the
  autopilot's gate and push guard, and by CI, not by a hook (review round 2).
- The hooks run the checked-out branch's `.github/scripts/secret-scan-local.sh` and `secret-scan.sh`: a commit or a
  push in `/workspace` on top of an outside contributor's pull request runs its scripts. That is the exposure of any
  build or test of that branch there, narrower than round 1's (nothing runs at a checkout); read such a branch before
  committing on it (review round 2).
- The image needs betterleaks, a host needs it to opt in; the pins of ci.yml and `betterleaks.pin` move together.
- `secret-scan.sh` and `test-secret-scan.sh` changed: `profitbuild/factory` holds copies (`check-factory-copies.rb`,
  ADR-0061), which the owner mirrors before this merges.
- A text that names the marker writes it with its reason (`gitleaks:allow: <reason>`) or builds it at run time, as
  `test-secret-scan.sh` does.
- Left open: the two test keys copied across auth-service's tests, the root cause of both incidents (#0-361); the path
  gate reads the HEAD before a fix-tests round's commits (#0-362, found here, not caused by it; fixed 2026-12-14); forms of
  `--no-verify` `guard-tests.sh` does not read (#0-363); the scan's script read from the working tree, not the base,
  and its result missing from the gate's artifact (#0-364).
- Amends ADR-0036's consequences: "Stopping it before the push ... is #0-156" is this ADR, and "The comment's reason
  is not enforced by the script" no longer holds.

## Amendment (backlog #0-396, 2026-12-30): one form of `git commit`, so no spelling skips the hook

`guard-tests.sh`, which the text above names, refused a list: `--no-verify` and a separate `-n`. Git takes more
spellings (`git commit -anm x`, `--no-veri`), and each skipped the pre-commit scan (#0-363). `guard-commit.sh` replaces it
(`profitbuild/factory`#60):

- **The form:** `git commit -m "…"`, then more `-m "…"`, then `--trailer "…"`, and nothing else; the quotes hold no
  `"`, `\`, `$` or backtick. Every other command in which it sees a `git commit` is refused, so no option of git's has to be
  known.
- **What an agent gives up:** a commit is a command of its own (no `git add … && git commit …`), with no `-F` and no
  `--amend`.
- **Weaker, knowingly:** the old guard refused the text `--no-verify` in any command. The new one does not see a
  commit that bash puts together (`git comm${z}it`), that another git command runs (`git rebase -x`), an alias, or
  `git commit-tree`. No allow rule of the session matches one, so `dontAsk` refuses it: the allow rules alone hold these,
  and an allow rule that would match one needs the guard to read it first.
- **Behind it, unchanged:** the test gate and the push guard scan the branch's commits, and CI scans them again.
- **Not chosen:** reading git's options as git does (the next option of git's is missed again), and a longer list.

## Amendment (backlog #0-396, 2026-12-31): a check holds the allow rules, and the hook reads the message

- **The allow rules, checked (AC13):** "no allow rule of the session matches one" above was true and checked by nothing.
  `check-agent-commands.rb` rule 5 (`profitbuild/factory`#63) fails an allow rule, of the session or of a skill an agent
  preloads, that starts with an assignment or a wrapper of `_lib.sh`'s `WRAPPER_PROGRAMS`, is a program pattern other
  than the factory's scripts', or runs git with an option before its subcommand or a subcommand outside a closed list
  that runs no commit of its own. It holds together with rule 4's closed `SAFE_PREFIXES`, not alone.
- **One rule still commits unseen, knowingly:** `Bash(./mvnw *)`, rule 4's exemption (#0-116), runs the build's own
  code, and a plugin's goal can run `git commit -n`. `guard-maven.sh` refused the goals it named, not one given by its
  coordinates (until backlog #0-423, the amendment below); the push guard and CI still scan what such a commit holds.
- **The message, before the commit:** `guard-commit.sh` now also holds the message of the closed form to
  `plugins/autopilot/rules/commit-format.md`, through `plugins/autopilot/bin/check-commit-message`; `/myship`
  (since #0-397 `/autopilot:ship`) runs the same check on the owner's.
  It adds no control against a secret: what a commit holds is still the scan's.

## Amendment (backlog #0-423, 2026-12-31): an agent runs Maven in one closed form

- **What was wrong:** `guard-maven.sh` was a list of what to refuse, matched on the command's text, and Maven and bash
  take more spellings than a list holds: a goal by its coordinates, a goal in quotes, a plugin the list did not name,
  `-D skipTests`, `-sevil.xml`, another POM.
- **Decision (the owner):** as for `git commit` above, one form is allowed and the rest is refused (`profitbuild/factory`#78 and #85):
  `./mvnw` as the command itself, a few options, `-pl`, `-Dtest`, `-Dsurefire.failIfNoSpecifiedTests`, the phases up to
  `verify` that an agent needs, and `dependency:tree`. The refusal gives the form. A goal by its coordinates is refused
  whatever its plugin, Surefire's too: an agent has `test`.
- **A program before `./mvnw` is refused by the hook, not left to the allow rules:** Claude Code takes `timeout`,
  `stdbuf` and a few more off before it matches a rule, so `stdbuf ./mvnw ...` would be `Bash(./mvnw *)` to it.
- **Maven's name counts in any case** (#85): on a disk that ignores case, macOS's by default, `./MVNW` is `./mvnw`; the
  review of this pin found that #78's guard let it through.
- **Weaker, knowingly:** the hook does not see a Maven name that bash puts together (`timeout 60 ./mv?w`), nor what git
  and gh run themselves (`git bisect run ./mvnw ...`, an alias). No allow rule of the session matches one.
- **What stays open:** the build's own code, a test or a plugin's execution an agent writes, can still run
  `git commit -n` (#0-116). And `-Dtest` and `-pl` choose what runs, so an agent can leave a test out; the test gate
  runs them all with its own command.
- **Not chosen:** adding the five plugins the item named to the list (the next one is missed again).

## Amendment (backlog #0-436, 2027-01-01): the scan reads the commits' messages, and a text before it is published

- **What was wrong:** `betterleaks git` reads what a commit adds to files, never its message. A made-up token in a message
  passed every scan above, and nothing read a pull request's title and body. All three are public, the model writes
  them, and GitHub writes the title into the merge commit's message on `main`.
- **Decision (the owner):** `secret-scan.sh <from> <to>` also scans each commit's message on its own (`betterleaks stdin`,
  the same rules), so the pre-push hook, the gate, the push guard and CI read messages with no change of theirs. A new
  `--text` scans the text on stdin, for the ship step and the autopilot's guard to run before `gh pr create` and
  `gh pr edit` (the plugin's part of #0-436). An empty text exits 2.
- **The text as it is, all of it** (the review and the challenge): the message is read from the commit object, not
  through `git log`, which converts it from the encoding the commit names; a `git replace` is not followed; and the scanner
  gets the text after 512 empty lines, since it skips, as clean, what begins like a binary file (`MZ`, `%PDF`).
- **No allow marker in a text:** a message has no line of code whose comment a reviewer reads, so a sentence taken for a
  secret is reworded. Measured on 2027-01-01: no finding in the 2190 commit messages of `main`, nor in 877 pull requests.
- **Found after the commit, knowingly:** the pre-commit hook does not see the message. The owner amends a commit not
  yet pushed; in an autopilot run the gate stops for the owner. A `commit-msg` hook would refuse it sooner, for one more
  hook in each place ADR-0075 lists.
- **Not chosen:** betterleaks 2's `--include commit-messages` (a major version, other rules, and no pull request);
  a scan of the title and body in CI (they are public by then, and an edit does not start CI).
