# ADR-0078: The shell guards read a command's words, and the Read denies are the one list of secret files

- **Status:** Accepted (the owner, 2026-12-31: option C of the `/autopilot:research` of the three items)
- **Backlog:** #0-167, #0-211 (researched together with #0-225, which stays open: no rule names the Grep and Glob tools
  yet)
- **Date:** 2027-01-01
- **Author:** the owner's session
- **Reversible:** yes

## Context

The autopilot's and the reviewers' Bash guards matched a command's text, while bash runs its words: a token's path with
quotes inside a word passed as the file of `gh pr create --body-file`, and `git blame --contents <file>` printed any file.
The secret files were named twice by hand, in the `Read(...)` denies and in a regex of `guard-protected-bash.sh`, and the two had drifted.
`git diff HEAD:<tracked file> <ignored file>` prints the second with no option a list could refuse: three rounds of the
panel passed it, and the independent review found it (`factory`'s `docs/security-findings.md`, SF-2026-08).

## Decision

1. **One plain command per call.** `command_unsafe` (`plugins/autopilot/hooks/_lib.sh`, both guards) reads the words bash
   passes, and a command it cannot read (a chain, a pipe, a redirect, an expansion) is refused whole, no longer part by part.
2. **What git may read is held by closed forms, by where a path leads and by git's own answer** on what a word names
   (`git blame` and `git cat-file` take four options each; `git diff` takes no path outside the repository and no blob),
   not by a list of bad options alone.
3. **The `Read(...)` denies are the one list of secret files.** `autopilot-settings` writes them as one pattern,
   `env.FACTORY_SECRET_RE`, which `secret_unsafe` matches on the words; without it every command is refused. A new secret is
   a Read deny: of the product in `.factory/settings.extra.json`, of the stack in its profile.
4. **`--body-file` of `gh pr` and `gh issue` (`create`, `new`, `edit`) takes a file under `.ai/runs/` only.**

## Alternatives considered

- **More refused options and paths in the text patterns.** Each review since #0-131 found another spelling, and the blob
  form needs no option.
- **A chain read part by part, each judged alone.** It keeps `a && b`, which every agent's definition already forbids, and
  keeps the splitting that quotes could fool.
- **A check that compares the two lists of secrets** (#0-211 AC2 as drafted). It keeps both lists; writing one from the
  other leaves nothing to compare but the generator's own `--check`.

## Consequences

- A Read deny the pattern cannot express (`a/**/b`, a brace) fails the generator, not the guard.
- The pattern is narrower than the regex it replaces: of the `.credentials` files it names only
  `~/.claude/.credentials.json`, and `config/gh` is now `.config/gh`, `factory-token` `run/factory-token`, and
  `settings-security.xml` only the one in `.m2/`. Nor does a name match as a prefix any more: `.env.local` and
  `~/.claude.json.backup` have denies of their own in `.factory/settings.extra.json` (found by the challenge, 2027-01-01).
  Another such file needs a Read deny of its own; a copy beside a secret (`docker/.env.bak`) has none.
- A deny from the root (`./x`) is matched only where a word's path begins, so another spelling of the clone's path
  (`/proc/self/cwd/x`) passes the guard. The product's secret files are therefore denied as `**/x`, which has no such
  place (found by the review, 2027-01-01).
- A check that runs the hook exports `FACTORY_SECRET_RE` and has a command that must pass, or its refusals prove
  nothing (`check-protected-paths.sh`).
- Left open: code the build runs reads what the container holds (#0-116); what the guard does not see is listed at
  `secret_unsafe`; the time of a command of many words (#0-430); the owner's session has no such guard, and a check that
  no skill pre-approves a git command with a wildcard is #0-431's.
- A violation: a second list of secret files, or a guard that matches the command's text where the words are at hand.
