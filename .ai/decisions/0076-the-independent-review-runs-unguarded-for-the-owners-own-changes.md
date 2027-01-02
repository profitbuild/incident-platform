# ADR-0076: The independent review runs the change in the owner's session, unguarded, for the owner's own changes only

- **Status:** Accepted (the owner, 2026-12-11: option A of the security review of #0-377); amended by #0-389 (2026-12-12): no
  question, the typed command and a check of the branch's authors; amended by #0-374 (2026-12-31): the exception covers
  the diff alone, and the brief limits what the subagent reads; and by #0-424 (2026-12-31): a factory pull request, by
  its branch, its opener and its reviewed head (all below)
- **Backlog:** #0-377
- **Date:** 2026-12-11
- **Author:** human (the owner's decision, option A of the security review of #0-377), written by the session
- **Reversible:** yes

## Context

`/autopilot:challenge` (`plugins/autopilot/skills/challenge/`) has a `general-purpose` subagent review the owner's
uncommitted change from a fixed brief: it applies the frozen patch in a throwaway worktree and runs the change's tests
and checks, and tries to get past every check it adds. That running is its edge over the panel, which runs nothing of
a change but its gate (#0-348 step 4c.1, #0-372 part a: a reviewer that ran the change found what four panel rounds
passed). In the owner's session that subagent has every tool, the owner's `gh` login and the network, and no guard of
the plugin keyed on its agent type (the agent guards end at `autopilot_only`; it is no plugin agent): it reads the
diff, can reach secrets, and can send data out, the three parts the rule of two keeps apart (FAC-S01, `plugins/autopilot/rules/review/factory.md`). A `git worktree` shares the
repository's `.git/config`, its remotes and credentials, so the worktree isolates files, not the owner's account (the
security review of #0-377: a subagent proving a way past a tag deny could push a real tag).

## Decision

1. The skill runs only on a change the owner made in their own session. Since #0-389 (below) the owner's typed
   command is the statement, and a check of the branch's commits stops the skill on another author or committer, or
   when it cannot run, pointing to `/autopilot:review`, which runs nothing of a change but its gate (until #0-389 the
   skill asked, and stopped on any answer but a plain yes). The
   diff's text is then the owner's own, so the first part of the rule of two (text someone else controls) is absent:
   this is the exception, and its only ground. Since #0-374 (below) it covers the diff alone.
2. The brief forbids any command that reaches the repository's remotes, `gh`, or sends the repository's content or a
   credential out; what the product's build and checks fetch themselves (pinned dependencies and images, a clone a
   named check makes) stays allowed, run as the product's `CLAUDE.md` gives it; a guard is tested by feeding its hook
   the call's JSON (as `test-hooks.sh` does), never by running the real command. Since #0-374 (below) it also limits what the subagent reads.
3. The brief is read from the base branch (`git show refs/remotes/origin/HEAD:…`), so a change does not set the brief
   it is reviewed by.
4. README "Infrastructure Hardening" names this as a known, accepted weakening, with this ADR.

## Alternatives considered

- **Run the challenger in the devcontainer** (its firewall's allow-list, `gh` as the bot without admin rights): it
  would isolate for real, but the owner reviews in the session on the host, and the review would need its own session
  in the container, the step #0-377 removed (the owner, 2026-12-10: a subagent, one step).
- **A read-only challenger:** no risk, and no edge: it would be one more reviewer of the panel's kind.
- **An agent type without the network tools:** Bash still reaches the network (`curl`, `gh`), so it would remove one
  path and suggest a safety it does not give.

## Consequences

- A branch someone else wrote never goes to `/autopilot:challenge`, however small; `/autopilot:review`'s "A branch
  you did not write" applies to it. A tree that mixes the owner's edits with outside text (a contributor's branch
  checked out and edited, content synced from another repository) is not the owner's own change.
- What still stands between an injected line and the owner's credentials is point 1 (since #0-389 the typed command
  and the author check), the brief's
  rule of point 2, Claude Code's permission prompt or auto-mode classifier on the subagent's commands, the session's
  settings denies (force pushes, tags, releases, `gh api` on refs and rulesets, the secret files' reads) and the
  plugin's hooks wired for the whole session (`guard-git-push.sh`, `profile-hook.sh`), as far as Claude Code applies
  them to a subagent's calls (not tested): none of them is to be weakened on the ground that this review is the
  owner's.
- The brief is read from the base branch, but `SKILL.md` itself loads from the plugin as the session has it, in this
  repository the working tree: a change could edit the instruction to read the base. Inherent to skills, and limited
  to the owner's own changes (point 1).
- FAC-S01 names a subagent a skill starts in the owner's session, and this exception, since #0-374 (AC5).
- The unattended challenger (#0-376) runs in the autopilot's session, under its guards and the devcontainer's
  firewall: this exception does not reach it.
- A reviewer recognises a violation as: the skill run without its author check, or going on after that check failed
  (#0-389), a brief that allows a remote command or lacks the reading limit (#0-374), or a brief read from the working tree when the base has one.

## Amendment (backlog #0-389, 2026-12-12): the typed command is the owner's statement, the branch's authors are checked

Point 1's question was answered by reflex at every use (the owner, 2026-12-12): it guarded only against the owner's
inattention, and only when read. Now the skill asks nothing. The owner typing `/autopilot:challenge` is the statement
that the change is theirs: no model starts the skill (`disable-model-invocation: true`), and the autopilot's session,
which has no one to type it, never runs it. What that word cannot see is checked instead, and silently in the usual
case: the author and the committer of each of the branch's commits since the base (`git log
refs/remotes/origin/HEAD..HEAD --format=%ae %ce`; a rebase or amend by someone else keeps the owner as author) against
the owner's address from `git var GIT_AUTHOR_IDENT` (git's own identity, the environment's `GIT_AUTHOR_EMAIL` first),
compared without regard to case; any other author, or any committer but GitHub's own (`noreply@github.com`, a merge made
on GitHub, whose author is checked), stops the skill before anything runs, naming them and pointing to
`/autopilot:review`; a check that cannot run (no `refs/remotes/origin/HEAD`, an identity without an address) stops it
too. The independent review of #0-389 found the committer and the environment's identity. Not caught, as the question did not catch them either: outside text pasted into the owner's uncommitted
change, and a branch whose commits name the owner as their author: a commit's author is what its writer declares, and
the owner's address is public, so the check catches someone else's branch checked out by mistake, not one forged to
pass it (a tracked `.mailmap` does not help a forger: `%ae` and `%ce` are the identities as written, tested
2026-12-12). The
exception still rests on the owner not running it on either.

## Amendment (backlog #0-374, 2026-12-31): the exception covers the diff alone, and the brief limits what the subagent reads

Point 1 said that the first part of the rule of two is absent because the diff is the owner's own. That holds for the
diff and for nothing else: a web page, a pull request, an issue or a mail the subagent opens is still text someone else
may have written, with the owner's account in reach. So FAC-S01 now says that the owner's own change takes the diff out
of the first part and nothing else, and the brief (point 2) limits the reading: the patch, the base commit's tracked
files and history, and the output of the checks the subagent runs. No web page or search, pull request, issue, other
branch, mail, shared document or connector; and a check that itself calls `gh`, or reads pull requests or issues, is
not run. It is an instruction, not a block, for the reason the network tools were not taken away (Alternatives): Bash
reaches the network anyway. No test shows that a subagent keeps to it.

## Amendment (backlog #0-424, 2026-12-31): a factory pull request, checked by what GitHub authenticates

`/autopilot:challenge factory#<n>` challenges a pull request of `profitbuild/factory`, commits in another repository,
which `scripts/factory-admin/challenge-factory-pr.sh` freezes in a clone of its own. Its commits are the factory's
app's (`profitbuild-factory-dev[bot]`), which commits for the owner's sessions from the owner's container, so the check
of #0-389 by the owner's git address would refuse every one; and commit authors are what a pusher writes, so a fork's
commit carrying the owner's public address would pass a check of authors alone (review round 1 of #0-424, security).
So the script decides on what GitHub authenticates: the pull request is from a branch of `profitbuild/factory`, not a
fork (`isCrossRepository`); its opener is the owner's `gh` login or the app; its head is the head the panel reviewed
(the newest `/autopilot:review factory#<n>`'s, passed in), so nothing pushed after the review runs unread; its target
is `main`, whose base the subagent's commands come from (the challenge of factory#82); and the gate that
`fetch-factory-pr.sh` wrote for that head has `status: pass` and a base from which the change starts where it starts now,
so a pull request reviewed on top of another branch and then retargeted to `main` is refused (the challenge of this
amendment's own change, 2027-01-01). The gate is written before the reviewers start: it shows a head fetched with its CI
green, and that the panel's verdict was clean is the skill's session's and the owner's to hold. The authors
and committers are a second line. Knowingly accepted: the app's push is the owner's on the app's word, so code that
reached the container could push a commit as it (#0-116); the review of that head, which must come first, is what
reads it.

**It holds only while the owner and the app alone can push to `profitbuild/factory`** (written here 2027-01-02, with the
pin that brings the mode; `FAC-S01` and the skill say the same). GitHub names who opened a pull request, not who pushed
its later commits, so another account, app or deploy key with write access there ends this exception until it is decided
again. No check holds this: `repository-settings.rb check` compares this repository's settings, not the factory's.

**What that acceptance means (the owner, 2026-12-31; the security finding of that day's panel on factory#82's fixes).**
The code of the pull request runs on the owner's host, as the owner, before it is merged. It was written by a session in
the container, which can read text others wrote on GitHub. What GitHub authenticates says who opened the pull request,
not where its content came from. The brief's limits and the session's denies bind the commands the subagent types, not
the processes a test starts: such a process can reach the owner's `gh` login, git's credential helper and the apps'
private keys, and so push to `main`, create a tag or send a key out. The panel's review of that head is the only thing
that reads the code first, and it is made of models reading the same diff. Accepted, because the challenge made by hand
before #0-424 had the same reach without the checks of the opener and the head. To be replaced by running the challenge
where the owner's credentials are absent (backlog #0-437).
