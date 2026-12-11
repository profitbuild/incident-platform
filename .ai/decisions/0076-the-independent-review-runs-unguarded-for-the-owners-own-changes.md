# ADR-0076: The independent review runs the change in the owner's session, unguarded, for the owner's own changes only

- **Status:** Accepted (the owner, 2026-12-11: option A of the security review of #0-377)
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

1. The skill runs only on a change the owner made in their own session: before anything it asks, and on any answer
   but a plain yes it stops and points to `/autopilot:review`, which runs nothing of a change but its gate. The
   diff's text is then the owner's own, so the first part of the rule of two (text someone else controls) is absent:
   this is the exception, and its only ground.
2. The brief forbids any command that reaches the repository's remotes, `gh`, or sends the repository's content or a
   credential out; what the product's build and checks fetch themselves (pinned dependencies and images, a clone a
   named check makes) stays allowed, run as the product's `CLAUDE.md` gives it; a guard is tested by feeding its hook
   the call's JSON (as `test-hooks.sh` does), never by running the real command.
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
- What still stands between an injected line and the owner's credentials is the question of point 1, the brief's
  rule of point 2, Claude Code's permission prompt or auto-mode classifier on the subagent's commands, the session's
  settings denies (force pushes, tags, releases, `gh api` on refs and rulesets, the secret files' reads) and the
  plugin's hooks wired for the whole session (`guard-git-push.sh`, `profile-hook.sh`), as far as Claude Code applies
  them to a subagent's calls (not tested): none of them is to be weakened on the ground that this review is the
  owner's.
- The brief is read from the base branch, but `SKILL.md` itself loads from the plugin as the session has it, in this
  repository the working tree: a change could edit the instruction to read the base. Inherent to skills, and limited
  to the owner's own changes (point 1).
- FAC-S01 has no wording for a subagent a skill starts in the owner's session; the rule gap is #0-374 AC5.
- The unattended challenger (#0-376) runs in the autopilot's session, under its guards and the devcontainer's
  firewall: this exception does not reach it.
- A reviewer recognises a violation as: the skill run without its question, a brief that allows a remote command, or
  a brief read from the working tree when the base has one.
