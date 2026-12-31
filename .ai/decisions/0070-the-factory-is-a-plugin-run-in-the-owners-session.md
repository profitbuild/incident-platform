# ADR-0070: The factory is the `autopilot` plugin, run in the owner's session, for any Java and React product

- **Status:** Accepted (the owner, 2026-12-04, on #0-346's pull request, review round 2); amended by #0-346 step 4a.2b
  (2026-12-04): the profile's guards run through `profile-hook.sh`, and its two exceptions (below); amended by #0-348
  step 4c.1 (2026-12-05): how the plugin's text names no product (below); amended by #0-348 step 4c.2 (2026-12-05): the
  core rules in the plugin, read from two places until step 8 (below); amended by #0-349 step 5a (2026-12-07): the
  session's settings written by the plugin's generator (below); amended by #0-349 step 5b (2026-12-07): a product runs a
  pinned copy of the plugin in its own tree (below); amended by #0-372 (2026-12-09): the plugin's behaviour reads the
  product, not this repository (below); amended by #0-372 part b1 (2026-12-11): the neutrality check over the code, the
  stack's words in the profile (below); amended by #0-372 part b2 (2026-12-12): the shell guard reads a path write as
  words (below); amended by #0-351 (2026-12-12): step 8, the plugin's source in `profitbuild/factory` and a pinned
  copy here (below); amended by #0-397 (2026-12-13): the owner's
  research skill is the plugin's, the ship skill follows (below); amended by #0-402 (2026-12-20): one queue for the
  owner's sessions and the autopilot (below); amended by #0-396 (2026-12-30): `guard-commit` in place of `guard-tests`
  (below)
- **Backlog:** #0-332 (its steps #0-344 to #0-351; #0-333 the `react` profile)
- **Date:** 2026-12-04
- **Author:** human (the owner's decisions of 2026-12-04, after `/research 0-332` and a spike, drafted in an interactive
  session)
- **Reversible:** yes — until step 8 the plugin is a directory of this repository; the old path's files move into it
  step by step, each step a `git revert`

## Context

- **What runs today.** The factory runs as `/backlog-autopilot`, made continuous, in the owner's Claude Code session
  on the owner's subscription (ADR-0066). The migration to ADR-0055's target (a dispatcher on a build VM calling
  agents in task containers through a credential proxy) is paused inside M2. ADR-0063 D1 removes the session runner at
  M4, and ADR-0066 point 5 has it designed for itself.
- **The owner's goal, 2026-12-04:** one factory to build at least one production application on, attachable to any
  Java and React project. Nothing built now should be thrown away. The dispatcher may come in two to four months.
- **What the session runner is made of:**
  - workflows: 1,696 lines, `backlog-autopilot.js` 1,039 of them;
  - 21 agents (1,322 lines) and the factory's skills;
  - hooks: 1,449 lines;
  - `scripts/factory/`: 2,540 lines;
  - the rules in `.ai/rules/`;
  - about 8,950 lines of CI tests in Factory guards.
- **What in it is this product's** (the inventory of #0-332's research):
  - the Maven gate (`run-tests.sh`, `modules_of`, `factory_mvn`);
  - `changed-paths.sh`'s triggers (Flyway, k8s, POM, Kafka/JPA);
  - `guard-tests.sh` and `guard-migrations.sh`;
  - `KNOWN_MODULES` and `BRANCH_PREFIX_OF`;
  - the verifier's domains;
  - the implementer's, architect's and shipper's text;
  - five review dimensions;
  - `preflight.sh`'s `ci.yml` and `docker info`;
  - `Bash(./mvnw *)`.

  It reads `.factory/adapter.json` nowhere.
- **`profitbuild/factory`** (`v0.1.6`, read on 2026-12-04):
  - Its root is the migration's plugin. The dispatcher mounts the whole root as `/opt/factory` and loads it with
    `--plugin-dir`.
  - `dispatcher/test/plugin.test.mjs` allows exactly three agents (`factory:architect`, `factory:implementer`,
    `factory:implementer-light`), and the init check refuses any other plugin agent (`dispatcher/src/flow/call.mjs`).
  - Those agents never commit and answer JSON through `StructuredOutput`. They read `/workspace/CLAUDE.md`.
  - `schemas/adapter.schema.json` is closed (`additionalProperties: false`).
  - This repository's CI ties the adapter's `factoryVersion` tag to `provision.sh`'s `FACTORY_COMMIT`.
- **Claude Code plugins** (its documentation, 2026-12-04):
  - What a plugin can ship: workflows, agents, skills, hooks and `bin/`.
  - What it cannot ship: settings or permission rules.
  - What its agents ignore: frontmatter `hooks`, `permissionMode` and `mcpServers`.
  - How a project gets it: each clone or devcontainer installs it (`claude plugin install … --scope project`), pinned
    by a marketplace `ref` or `sha`.
- **The spike of 2026-12-04** (Claude Code 2.1.336, `claude -p --plugin-dir <dir> --permission-mode dontAsk`, a
  minimal plugin in a scratch directory):
  - A plugin workflow calls a plugin agent by its namespaced type (`agentType: '<plugin>:<agent>'`).
  - A plugin `PreToolUse` hook fires for that agent's Bash and receives `agent_type: '<plugin>:<agent>'`; its exit 2
    refuses the command, and the agent sees the refusal.
  - `skills:` in a plugin agent preloads the plugin's skill.
  - `${CLAUDE_PLUGIN_ROOT}` in an agent's definition is replaced by the plugin's absolute path, so the agent runs the
    plugin's scripts. It is not replaced in a workflow's script, and it is not in the Bash environment.
  - An allow rule with a path pattern (`Bash(bash */plugin/scripts/*)`) matches that absolute path in `dontAsk`.

## Decision

1. **The session runner is the factory's target runner.** It is the Claude Code plugin `autopilot`: its agents are
   `autopilot:<agent>`, its workflows `/autopilot:<workflow>`. It runs in the owner's session on the owner's
   subscription, as ADR-0066 point 1 says, and is complete, efficient and safe for building production systems. The
   dispatcher of ADR-0055 and ADR-0060 is optional, for later. This amends ADR-0063 D1 (nothing removes it at M4) and
   ADR-0066 points 5 and 6 (it is not interim). ADR-0055's target stands for the dispatcher when it resumes.
2. **Where it lives.**
   - It is first built in this repository, in `plugins/autopilot/` (its own `.claude-plugin/plugin.json`), step by
     step, each step tested by Factory guards and by a real backlog item.
   - Then it moves by `git mv` to `profitbuild/factory/plugins/autopilot/`, with a `marketplace.json` entry: a second
     plugin of that repository, never its root, which is the dispatcher's plugin.
   - It is pinned apart from the dispatcher, by the marketplace's `ref` or `sha`, never by the adapter's
     `factoryVersion` (tied to `FACTORY_COMMIT`).
   - The migration's `agents/`, `schemas/` and `dispatcher/` stay untouched.
3. **The product's configuration** is one self-contained file, `.factory/autopilot.json`, validated by
   `autopilot.schema.json` in the plugin. It holds:
   - the profile, and the gate, `changedPaths`, `protectedPaths` and `queue`;
   - the modules and their pattern, the branch prefix of each type, and the labels;
   - the review dimensions and their triggers, and the product's rule files;
   - the verifier's domains, the CI workflow the preflight reads, and the base branch.

   *Amended by step 3 (backlog #0-345, review round 1):* the review dimensions' triggers, like the gate and
   `changedPaths`, are the profile's (`plugins/autopilot/profiles/<profile>/`, its `paths` script), not the
   configuration's: a trigger reads the stack's files (a Flyway migration, a POM). The dimensions a profile may add are
   the ones the workflow runs a reviewer for (`PANEL_ON_DEMAND`), and its `profile.json` names them
   (`plugins/autopilot/schemas/profile.schema.json`). The configuration names the modules, with `sharedModules` for those
   every other one builds on. The profile's contract (its four scripts, their arguments and answers) is in
   `.ai/context/migration/plugin.md`, "The profile's contract"; the decisions of that step (D1–D5) in its step 3 record.

   The gate and `changedPaths` are named by the profile, not by a path: once the scripts are the plugin's, the
   session runner reaches them through `autopilot:factory-ops`, and no path of the product can name them (the
   spike). `.factory/adapter.json` stays only for the paused dispatcher. Where both exist, a check keeps `queue`,
   `protectedPaths` and the gate's contract equal (review round 1 of #0-332: the commands cannot be compared once
   the scripts move). The gate's answer keeps the dispatcher's contract, `gate.schema.json`, so both runners read one
   shape.
   **`adapter.json` follows the moved scripts.** Steps 3 and 4a change its `gate.command`, `changedPaths.command` and
   `trustedPaths` to the scripts' new paths under `plugins/autopilot/`, which stays in this repository until step 8,
   so a resumed dispatcher still finds them in `/workspace`. That is the one change the steps make to the
   dispatcher's files, still checked by ADR-0061's schema check at `v0.1.6`. Step 8 decides what `adapter.json`
   names once the plugin leaves this repository (thin scripts in the product, or the dispatcher's resumption).
4. **The boundary.**
   - **The plugin holds:**
     - the workflows and the agents;
     - the factory's skills (`review-procedure`, `ship-record`, `write-adr`, `autopilot-continuous`, `ready`,
       `plan-backlog`, `review`, `accept`, `apply-audit`);
     - the hooks, the scripts and the profiles;
     - the core rules (`implementation`, `ready`, `planning`, `acceptance`, `audit`, `review/_common`, `review/factory`,
       the protected-path format);
     - the work templates, the schema, `bin/` and the tests.
   - **The product holds:**
     - `.factory/autopilot.json`;
     - `.claude/settings.autopilot.json`, which a plugin cannot ship; `bin/autopilot-settings` writes and checks it
       from the configuration;
     - the review dimensions' rules (`.ai/rules/review/<dimension>.md`), `CLAUDE.md` and the backlog;
     - its devcontainer's image.
   - The owner's own skills (`myship`, `research`) are no part of it. (Reversed by the amendment of #0-397 below.)
5. **Profiles.**
   - `profiles/spring-boot/`: the Maven gate, the module pattern, the migration, k8s and POM triggers, `guard-maven`
     (Maven's skips, the part of `guard-tests` that is the stack's; amended by step 4a.2b, below), `guard-migrations`
     and `seed-compile`.
   - `profiles/react/` (#0-333): the same shape (gate: lint, type check, unit, end-to-end smoke; triggers; guards; the
     frontend review rules). It is built as architecture, its functions implemented, and tested thoroughly only once
     the backend works through the plugin.
6. **What the spike fixes:**
   - **Scripts.** A script is run by `autopilot:factory-ops`, whose definition names `${CLAUDE_PLUGIN_ROOT}/scripts/`.
     The workflow names the script, never a path.
   - **Guards.** Each agent's guards move from its frontmatter into the plugin's `hooks/hooks.json`, keyed on
     `agent_type` `autopilot:<agent>`, as the `--agent` twins of the settings files already are. Until the agents
     themselves move into the plugin (step 4b) their `agent_type` is the project's plain name, so step 4a.2 (#0-346)
     keys `hooks.json` on it (`--agent factory-ops`); step 4b renames every `--agent` key with the agents, or every
     guard silently stops matching them (review round 3 of #0-346).
   - **The scripts' guard.** The allow rule for the plugin's scripts is a path pattern, so it is wide.
     `guard-factory-scripts` refuses a script whose resolved path is not under the pinned plugin's own directory.
   - **CI checks.** Every check that names agents (`check-hook-entries.rb`, `check-agent-commands.rb`,
     `check-web-access.sh`, the isolation probe, `isolation.sh`) moves to `autopilot:<agent>` with them.
7. **The steps** are `.ai/context/migration/plugin.md`'s, each a pull request with its record:
   1. this decision;
   2. the configuration;
   3. the `spring-boot` profile;
   4. the move into the plugin:
      - 4a: scripts and hooks;
      - 4b: agents, workflows and skills;
      - 4c: product-neutral text;
   5. the settings, the install and the docs;
   6. a second repository;
   7. the `react` profile;
   8. the move to `profitbuild/factory`.

   After each of steps 2 to 5, one backlog item goes through the autopilot.

## Alternatives considered

- **Straight into `profitbuild/factory`.** Every change of the factory would be written from that repository's
  devcontainer with its dev app's token and reviewed as `factory#<n>`. The repository's CI tests no bash or Ruby, and
  only the owner may change its workflows. Each live test would need a new pin. The boundary would be drawn without
  the working runner beside it. It is kept as step 8, once the boundary is proven.
- **Merged into the migration's plugin, the root of `profitbuild/factory`.** That plugin allows exactly three agents,
  and the dispatcher's init check refuses any other. Its agents never commit and answer JSON. C's hooks would load
  into every dispatcher call. It would break the paused dispatcher and mix two contracts.
- **A new repository for the plugin.** It is clean, but it is a second factory repository with its own ruleset, CI,
  apps and pins, which would have to merge with `profitbuild/factory` later. The owner wants one factory repository.
- **The configuration as `adapter.json` plus `autopilot.json`.** Every product would fill the dispatcher's
  `repository`, `trustedPaths`, `taskImage` and `factoryVersion`, which mean nothing to the session runner. Its
  configuration would be split over two schemas in two plugins, and a shared field could change only with a
  dispatcher release.
- **`adapter.json` widened in the dispatcher's schema.** A new `factory` tag would move the frozen `FACTORY_COMMIT`
  (this repository's CI ties them), and every change of the session runner's configuration would be a release of the
  dispatcher.
- **One `adapter.json` validated by the plugin's schema, the dispatcher's check off while it sleeps.** It removes a
  working control (ADR-0061's "The adapter keeps its factory version's schema"), and `v0.1.6` could no longer read the
  file the dispatcher would resume with.
- **The plugin agents shared with the dispatcher (`factory:*`).** The contracts differ:
  - who commits (the agent here, the runner there);
  - the answer (a schema-bound object here, `StructuredOutput` there);
  - where the repository is (the session's directory here, `/workspace` there);
  - the frontmatter keys the dispatcher's test allows.

  The two converge, or not, when the dispatcher resumes; that is that decision's question, not this one's.

## Consequences

- **The old path's files move into `plugins/autopilot/` over steps 3 to 4c.** In between, each step keeps the
  autopilot's behaviour, and Factory guards and one live item show it.
- **A product starts with:** `.factory/autopilot.json`, the generated settings, its review dimensions' rules, its
  `CLAUDE.md`, a backlog and the plugin installed in its devcontainer (`plugin.md`, step 5).
- **The paused dispatcher keeps its plugin, schemas, pins and checks** (`FACTORY_COMMIT`, ADR-0061's copies and
  checks); `adapter.json` changes only the paths of the scripts that move (decision 3). Its resumption is a new
  decision, which reads this plugin.
- **Phase 3 of `migration/interim.md`** (#0-236, #0-316, #0-212, #0-330, #0-331, #0-263, #0-264) is done in the
  plugin's form only. Phase 4 is `plugin.md`. Phase 2's exit, the owner's week, gives way to a live item after each
  step.
- **Left open:**
  - the agents' contracts converging with the dispatcher's;
  - `adapter.json`'s future once the dispatcher resumes;
  - the plugin's own CI in `profitbuild/factory` (step 8).
- **A reviewer recognises a violation as:**
  - an agent, skill or hook of this plugin at the root of `profitbuild/factory`;
  - a field of the session runner in `adapter.json`;
  - the plugin pinned through `factoryVersion`;
  - a per-agent guard only in an agent's frontmatter, which a plugin agent ignores;
  - a product's name, module or stack in the plugin's core rather than in a profile or the product's configuration;
  - a script run from a path outside the pinned plugin.

## Amendment (backlog #0-346 step 4a.2b, 2026-12-04): the profile's guards, and their two exceptions

**What changed.**
- `guard-tests` is split, not moved whole (decision 5 named it the profile's): git's own skips (`--no-verify`,
  `git commit -n`) are no stack's and stay the core's `guard-tests.sh`; Maven's skips, `exec:` goals and another
  `settings.xml` are the spring-boot profile's `guard-maven.sh`. `guard-migrations.sh` moves to the profile whole.
- The core's `hooks.json` cannot name a profile, so it runs `profile-hook.sh Bash|Edit` on both matchers. That hook
  reads `profile` from `.factory/autopilot.json` as the base records it (`base_config`), at every call, never from the
  working tree (the owner), and runs the hooks the profile's `profile.json` names (`hooks`) on the call. Only the
  profile's name comes from the base: its `profile.json` and its hooks are the plugin's own files, run from the
  plugin's directory like every hook of `hooks.json` (the working tree's `plugins/`, an Owner-only path the autopilot's
  denies and guards keep its agents from writing; review round 2).
  `guard-git-push.sh` (`baseBranch`) and `webfetch-allowlist.sh` (`verifierDomains`) read the same configuration the
  same way: the list and the branch have one source (FAC-A01).

**Its two exceptions, the owner's session only** (FAC-S04 asks that a weaker control be named; the autopilot's session
refuses both):
- **No `jq`.** `config_load` is jq's, so without `jq` no profile can be read and none of its hooks runs; the call goes
  through with a warning. This is wider than `guard-migrations.sh`'s own exception was (without `jq` *and* `python3`):
  on an owner's machine with `python3` but no `jq`, an edit of a migration already on the base is no longer refused
  at the edit, only by CI's edited-migration check on the PR (review round 1, arc-5a17). Accepted: the owner's session
  is guarded for convenience, not as a boundary, and the devcontainer, the autopilot's, has `jq`.
- **A configuration on the base that cannot be read**: a base that does not exist (a clone without main or origin),
  or a file missing, malformed or refused by the validator. The validator is the working tree's `_config.sh`, so a
  branch that tightens it, or a product adopting the plugin before its `.factory/autopilot.json` is on main, would
  otherwise lock its own session out of Bash and Edit (review round 1; the owner: warn).

**Whose session, first.** `profile-hook.sh` decides it before anything needs `jq`, by `autopilot_only`'s rule
(`FACTORY_SESSION=autopilot` or a call in `dontAsk` mode), through `json_get`'s `python3` fallback, or with neither
parser a raw match of the call's `permission_mode`. A `dontAsk` session that lost its marker is the autopilot's, so the
`jq` exception never reaches it (review round 1, sec-5a1c). Backed by `test-hooks.sh` (the `profile-hook` cases with no
`jq`, with and without `python3`) and `check-hook-entries.rb` (rule 4: `profile-hook.sh` on both matchers, the
profiles' hooks with rows in `PROFILE_FAILS_CLOSED`).

## Amendment (backlog #0-348 step 4c.1, 2026-12-05): the plugin's text names no product

Decision 4 puts the product's name, modules and stack outside the plugin's core. Step 4c.1 does it for the agents,
skills and workflows by the owner's decisions D1–D4 of #0-348 (the item has them in full): two pull requests, the text
(4c.1) and the core rules (4c.2); no new configuration, so what the text said of this product goes to its `CLAUDE.md`
"Commands" (the domain and how to build and test, read as `factory`'s plugin reads it, #0-299) and its
`.factory/autopilot.json` (the base branch and the labels, which the preflight passes to the shipper); history
references stay until step 8; and an agent's command list keeps real command forms with made-up modules, the stack's
names allowed only there, so `check-agent-commands.rb` still holds them against the hooks (#0-207, ADR-0050).
`check-plugin-neutral.rb` (Factory guards) holds the rest. Not yet: the hooks and the scripts, whose code still names
the stack and the labels (#0-372), and the stack's word list, which lives in the product's check until step 8 or the
`react` profile (#0-333) shows where it belongs.

## Amendment (backlog #0-348 step 4c.2, 2026-12-05): the core rules are the plugin's

Decision 4's core rules moved to `plugins/autopilot/rules/` (`implementation`, `ready`, `planning`, `acceptance`,
`audit`, `review/_common.md`, `review/factory.md`); the review dimensions stay the product's in `.ai/rules/review/`,
and so does the protected-path list (`.ai/rules/protected-paths.md`, named by `protectedPaths.file`), whose format is
the plugin's (`rules/protected-paths-format.md`). The owner's decisions Q1–Q4 of #0-348's analysis:
- Reviewers still read their rules from main, never from the branch (#0-165). Until step 8 a reviewer reads the core
  ones under `plugins/autopilot/rules/review/` and, when main does not have them there yet, under `.ai/rules/review/`:
  both are main's, so the branch still sets nothing; the fallback goes when the plugin leaves this repository.
- `check-rule-claims.rb` reads both directories and refuses a rule file of one name in both, so an old copy cannot
  shadow the plugin's.
- `rules/` is a directory of the plugin's root that Claude Code does not load (a plugin's layout has no `rules/`):
  agents read it by path, relative to the product's tree until step 8 settles how a plugin's files are addressed
  once the plugin is not in it (#0-372 AC6).
- The moved rules name no product (`check-plugin-neutral.rb` reads `rules/`), their meaning kept; where a rule named
  this product's controls (`ready.md` point 3), it names the same ones in general words, nothing dropped, and the
  product's `CLAUDE.md` says what each general word is here. Two things are new text: "a change to the control itself,
  not to code that applies it unchanged" writes down the practice (#0-25, a tenant-scoped update that applied the control unchanged, was `Risk: low`), with a change to
  how one place applies a control counted as a change to it; and "any new state or transition" of a customer's status
  widens it slightly.

## Amendment (backlog #0-349 step 5a, 2026-12-07): the session's settings are written by the plugin's generator

Decision 4 left `.claude/settings.autopilot.json` with the product, "written and checked by `bin/autopilot-settings`".
How, chosen under CLAUDE.md "Simple systems":
- **Plain JSON parts, no new schema field.** The plugin's `settings/core.json`, the profile's `settings.json` beside its
  `profile.json`, and the product's `.factory/settings.extra.json` (an Owner-only path already). Neither
  `autopilot.json`'s schema nor `profile.json`'s changes, nor `_config.sh`'s validator.
- **Derived, not copied:** an Edit deny for every entry of the product's protected-path lists (a Write twin until
  #0-210: Claude Code checks file tools against Edit rules only; since then the generator refuses, in its inputs and
  in the project's `.claude/settings.json`, a `Write(path)` rule and a rule mixing `*` with a trailing `:*`, the two
  forms Claude Code never matches), a WebFetch
  allow for every host of `verifierDomains`, the base branch in the core's push rules, and the hash the preflight
  compares (ADR-0052).
- **The check is "write it again and compare"** (`--check`, Factory guards), so no rule of the assembly is coded twice;
  it replaced `check-settings-hash.sh`, which it covers. The checks that read the file (protected paths, web access,
  agent commands, hook entries) still read it: they also check what the generator does not write (the hook's
  regex, CODEOWNERS, the agents' tools).
- **Each input may hold only its own keys** (review round 1): a key not on its list fails the run, so nothing is
  dropped unseen and the product's part cannot add `hooks` or turn them off; a new key (5b's `enabledPlugins`) is
  added to the list on purpose. The core must hold its denies, `dontAsk` and its `env`, every rule and env value a
  string, or the run fails (the independent review: a core missing `deny` wrote a session with no deny). The product's
  `env` may set only the three limits (`FACTORY_AUDIT_EVERY`, `FACTORY_MAX_BLOCKED`, `FACTORY_MAX_MERGES_PER_DAY`): any
  other variable, a `GIT_CONFIG_*` turning a denied `git config` back on, is refused.
- **By design, the product's part may widen:** its `allow` may hold any rule (a deny of the core still wins, Claude
  Code's order), and its marketplace may point anywhere (5b points it at the plugin's repository): it is the owner's
  file (`.factory/` is Owner-only), and the generated file's diff shows every such change in review. A key given twice
  in one input is read as JSON parsers do, the last one; not detected (it would need a parser beside jq).
- **`--check` compares the JSON, not its bytes** (`jq -cS`), so two versions of jq that print a value differently
  agree.
- **Not chosen:** managed settings in the image (ADR-0064's form for the dispatcher), which would also bind the owner's
  interactive sessions in that container; revisited with the dispatcher.

## Amendment (backlog #0-349 step 5b, 2026-12-07): a product runs a pinned copy of the plugin in its own tree

The plan said a product installs the plugin in its devcontainer from the marketplace. It cannot yet: every hook refuses
a plugin that is not the project's own `plugins/autopilot` (`_lib.sh`'s `plugin_root_checked`, #0-346: a session never
runs under another tree's hooks), and the agents, skills, workflows and rules name the plugin's files by their path in
the product (114 places), while Claude Code gives `${CLAUDE_PLUGIN_ROOT}` to no Bash command. So, under CLAUDE.md
"Simple systems":
- **A product keeps a copy of `plugins/autopilot/`**, pinned in its `.factory/plugin.pin` (the source repository and a
  full commit id), written by `plugins/autopilot/bin/autopilot-vendor` and checked by its `--check` in the product's
  CI: the committed tree must be the pinned commit's, to the git tree id. The product's CI runs the check from its
  base branch's copy of the script, not from the copy a pull request brings (which could check itself); a pin's
  pull request names the commit on the source's main branch, as its id alone does not show where it was made. The code its sessions run is then what its
  pull requests showed; the guard and the paths stay as they are. The precedent is ADR-0061's copies, checked the
  other way.
- **The marketplace stays the product's**, under its own name (two clones of one name would run each other's hooks),
  with `directory ./plugins` as here; `enabledPlugins` stays in its `settings.json`.
- **The plugin's README** says how a new product starts, its architectural principles' place among it (#0-383).
- **Not chosen now:** the marketplace's `github` source pinned to a commit (re-addressing the plugin's files and
  replacing the same-tree guard: #0-372 AC6 and step 8), and waiting for step 8 (step 6 would wait too).

## Amendment (backlog #0-372, 2026-12-09): the plugin's behaviour reads the product, not this repository

The first product (#0-350) ran on names and paths of this repository that the plugin's code held. What each now reads:

- **The shell-write guard's paths (AC1).** `guard-protected-bash.sh` held this repository's protected list as a literal
  regex, and a pattern of its own for `mvnw`: a product's own entries and its build wrapper went unguarded. The copy
  stays, as `.ai/rules/protected-paths.md` asks (the last line does not parse that file), but the generator writes it:
  `env.FACTORY_PROTECTED_RE` (every entry, a directory as itself or under it: its name followed by `/` or any
  character that ends a shell word, not right after `<` or `</`, an XML tag) and `env.FACTORY_PROTECTED_RUN_RE` (the
  entries the session's allow rules run, `Bash(./<entry> *)`, `Bash(./<entry>)` or `Bash(<entry> *)`, matched only as
  the target of a write) in
  `settings.autopilot.json`, held to the lists by `--check`. A session without the first refuses every shell command.
  An entry counts as run only by those exact spellings of its allow rule; spelled otherwise, it stays in the first
  pattern, which refuses more, never less.
  That settings `env` reaches a command hook was tested on 2026-12-09 (`claude -p --settings`, a probe hook); the
  docs do not say it.
- **The labels (AC4).** The hook's allow-list is the configuration's names, read from the base (`base_config`).
- **The base branch (AC6).** The skills and the reviewers read the base as `refs/remotes/origin/HEAD`, the ref the
  hooks read and the preflight holds to `baseBranch`; `protectedPaths.file` is fixed to `.ai/rules/protected-paths.md`
  by its schema and validator, the path every reader uses (a key no code read was a choice that changed nothing).
- **The owner's ship step and the factory's commits (AC7).** The skills name the ship step the product's `CLAUDE.md`
  names (this repository's: `/myship`; since #0-397 the plugin's own `/autopilot:ship`, unless a product names
  another); the factory's own commits are scoped `autopilot`, the plugin's name.
- **Not here:** the text that still names a stack and the neutrality check over `hooks/` and `scripts/` (#0-372's
  second part); the plugin's paths in the product, a product's own calibration and the secret scan's copy, which
  step 8 decides (#0-351).

## Amendment (backlog #0-372 part b1, 2026-12-11): the neutrality check reads the code, and the stack's words are the profile's

The 4c.1 amendment above left two points open: the hooks and the scripts unchecked, and the stack's word list in the
product's check "until step 8 or the `react` profile shows where it belongs". Settled before step 8, so the plugin
moves with them:
- `check-plugin-neutral.rb` reads the plugin's hooks, scripts, generator, core settings and schemas too, not its
  profiles (the stack's on purpose); the whole of `hooks/test-hooks.sh` is the one exception, for its fixtures, a
  product's calls (and `tests/`, not read either, for the same reason, since #0-393).
- The stack's words are the profile's own: `stackWords` in `profiles/<profile>/profile.json` (Ruby patterns, any case
  unless a part is wrapped in `(?-i:…)`), described by `profile.schema.json` and checked by the configuration's
  check; a new profile brings its own, and the check holds none. The command-list markers have one file both checks
  load (`.github/scripts/command-list.rb`).
- A configured label name may not start with `human:` or hold a comma (`_config.sh`).

## Amendment (backlog #0-372 part b2, 2026-12-12): the shell guard reads a path write as words

- The generator writes a third field beside the two patterns: `env.FACTORY_PROTECTED_ENTRIES`, the entries of the
  three lists as they are written, separated by `:` (no entry holds one; a newline might not reach a hook intact,
  which was not tested). A field, not a pattern read back: whether a path holds an entry (`.ai` holds `.ai/rules/`)
  and a comparison without regard to case cannot be derived from the regex. It is checked like the patterns
  (`--check`; `check-protected-paths.sh` probes every entry spelt past the text, `A''GENTS.md`).
- `guard-protected-bash.sh` reads `git add|rm|mv|checkout|restore` and `mkdir` as words (`git_path_unsafe`, which was
  `git_runtime_unsafe`), resolves each path and compares it with the entries; for a write that changes the tree, an
  ancestor of an entry too; and refuses every output redirection to a file and git's `--output` (`redirect_unsafe`),
  ANSI-C and locale quoting, a path holding a byte other than printable ASCII, and every abbreviation of
  `--pathspec-from-file`. The text patterns stay as the second line. Without the field, or with one that is not paths
  separated by `:`, every path write is refused, so a product that updates the plugin regenerates its settings.

## Amendment (backlog #0-351, 2026-12-12): step 8, the plugin's source in profitbuild/factory, a pinned copy here

Point 2 said this product installs the plugin from `profitbuild/factory`'s marketplace, pinned by its `ref` or `sha`.
The `/research` of 2026-12-12 (the owner: option C) chose otherwise for step 8: the plugin's source, its marketplace
(`.claude-plugin/marketplace.json`, the dispatcher's plugin at the root beside it, never in its place) and the CI of
its hook tests are `profitbuild/factory`'s (factory PRs #32 to #35), and this product runs a copy of
`plugins/autopilot/`, pinned to a commit of that repository by `.factory/plugin.pin` and written by
`plugins/autopilot/bin/autopilot-vendor` (the 5b amendment above, the fixture's way since step 6). Factory guards runs,
from the base's copy of each script, `.github/scripts/check-plugin-pin.sh` (the pin names that repository once and a
state of its `main`, a commit on its first-parent line: a pull request's own commit, which a merge commit also makes
reachable from `main`, was never reviewed as a whole; the independent review of 8b) and `autopilot-vendor --check`
(the copy is that commit's). Why not the marketplace install: the plugin addresses
its own files by the product's path, its agents run its scripts by allow rules on that path, and
`plugin_root_checked` refuses a plugin outside the project's tree on purpose; changing all three is #0-392, with a
spike first (run on 2026-12-13: it works and fails open, so the owner deferred it; `plugin.md`, "After step 8").

- **A change of the plugin** is a pull request in `profitbuild/factory`, then one here that moves the pin; the copy
  here is changed by no other way (`--check`), and `/autopilot:apply-audit` changes nothing under it (an accepted
  recommendation for the plugin becomes a draft backlog item).
- **The product's own adjustments stay the product's** (AC5): a calibration for every review dimension is
  `.ai/rules/review/_calibration.md`, read from the base beside `_common.md`, which is the same for every product; a
  product's place for the core rules' calibration is #0-394.
- **The adapter (AC3)** is unchanged: the gate's and `changedPaths`' scripts stay at `plugins/autopilot/scripts/`, in
  the copy, under `trustedPaths`.
- **The secret scan (AC6)** stays the product's script, with its copy in `profitbuild/factory` (#0-268); its warning
  no longer names the marker bare, and its test scans the script itself.
- **Not here:** the install from the marketplace, which takes the copy out of the tree (#0-392, deferred 2026-12-13;
  #0-391's gap was closed without it, PR #804), and the plugin's other tests in `profitbuild/factory`'s CI (#0-393: done 2026-12-13,
  the checks of its structure with them: below).

## Amendment (backlog #0-397, 2026-12-13): the owner's research and ship skills are the plugin's

Decision 4 left the owner's own skills, `myship` and `research`, to the product. The owner decided otherwise
(2026-12-13):
- **`research` is the plugin's**, `/autopilot:research` (factory PR #38): what the product is and what it rejected are
  read from the files its `CLAUDE.md` names. `.claude/skills/research/` is gone.
- **`ship` follows** as `/autopilot:ship`, after #0-396, whose commit format it writes; `myship` stays the product's until
  then. (Done, `profitbuild/factory`#71: `.claude/skills/myship/` is gone. As the owner decided on 2026-12-30, it
  commits first, then runs the gate on the clean tree, then pushes, since the secret scan reads commits: a gate before
  the commit passed over a secret. It pre-approves nothing, not even the commit: a rule with a wildcard also ran
  `--no-verify` unasked. A branch's prefix comes from the product's `CLAUDE.md`, not from the configuration's
  `branchPrefixes`, which are the autopilot's.)
- **Why:** the owner's way of working begins with one and ends with the other, so a new product had a middle without its
  ends, or copies made by hand, which #0-395 is there to end. The rest of the boundary stands: the product keeps its
  configuration, its rules, `CLAUDE.md`, its backlog and its devcontainer.
- **Not chosen:** a copy in each product; a script that commits and opens the pull request (the text of both is the
  model's); the owner's `~/.claude/skills/` (no version, no review, not in the devcontainer).

## Amendment (backlog #0-393, 2026-12-13): the checks of the plugin's structure are the plugin's

The plugin's tests moved to where it is made, and then the three checks of its structure, to `plugins/autopilot/checks/`:
- **`check-hook-entries.rb` and `check-agent-commands.rb`** read a product's root: `profitbuild/factory`'s CI gives them a
  made-up product, a product's CI itself. One script, two places, as `test-run-tests.sh` is. The marketplace's name, a
  constant before, is read from the product's manifest, and both settings files must use it.
- **`check-plugin-neutral.rb`** runs only in factory: the made-up product has this one's module names, and the words of
  its domain are in the check. It reads the plugin's README and manifest too, where a reference to this backlog, in one
  exact form, and a profile's name are allowed.
- **Weaker, knowingly:** one pull request in factory can change a check and what it checks. That was true here before it
  moved; what holds it is the code owner's review there. And the neutrality check reads the made-up product's list of
  modules, kept by hand, and its one profile's words, no longer this product's own configuration: a module this product adds
  later can be named in the plugin's text and pass in both CIs, until it is added to `tests/_product.sh` (the review of
  factory PR #42).
- **Not chosen:** copies kept in factory (about a thousand lines twice, each change two pull requests); moving only the two
  that needed no change, which leaves out the one that holds the guards.
- **Left for a second profile (#0-333):** `check-agent-commands.rb` exempts `Bash(./mvnw *)` by name, and fails as stale
  where no rule holds it, so a product of another stack needs that exemption to be its profile's. The check reads the base
  branch from the configuration, but the shipper's definition says `git switch main`, so a product with another base branch
  fails it until the definition does not.

## Amendment (backlog #0-402, 2026-12-20): one queue for the owner's sessions and the autopilot

`check-queue.sh` refused a `human-only` row, and 120 of the 129 items with an `**Autopilot:**` line were `human-only` on
2026-12-13, so the factory's own order lived in a table written by hand (`migration/plugin.md` "Before a new product"),
which no script checked. Decided with the owner (2026-12-13, its research's option B; profitbuild/factory#50):
- **One queue, `.ai/plan/queue.md`, in a product and in the factory.**
  - A `human-only` row is the owner's work, of any type and Touches. The checks that keep the autopilot within bounds
    (type `design`, a protected path, a Touches it can read) hold for every other row.
  - Every row's dependencies are checked both ways.
  - `next-item.sh` passes over a `human-only` row, names it in its `skipped`, and never starts one. An item named by
    hand still goes through `why()`, which wants `ready`.
- **Only a `**Depends on:**` makes the autopilot wait for an owner's item.** The order of the rows does not, since the
  autopilot passes over the owner's rows. The order comes from the dependencies, then from what matters most. Touches is
  a forecast that orders nothing and blocks nothing.
- **An optional `Group` column names the rows of one plan.** A new proposal keeps a group, its done rows too, until its
  last row is done. The planner's own rows come after the groups. That a proposal keeps them is the planner's rule and
  the owner's merge of the proposal: `check-queue.sh` checks only that a group's rows stand together, as it cannot know
  which groups the last queue had.
- **The table is read only as GitHub shows it to the owner who approves it.** Five review rounds and an independent
  review found that the scripts could read another item, or another order, than the rendered table. `check-queue.sh`
  refuses each of these, and `next-item.sh` starts nothing on a queue it refuses:
  - a header row after the first;
  - a column named twice;
  - a row of another cell count;
  - a line between the markers holding an escaped pipe, or one that is not a table row;
  - an Item cell that is not exactly the id.
- **Weaker, knowingly:** a `human-only` row's Touches is not checked. No autopilot runs on it, and an item of work in
  another repository names that repository there. Nothing warns when a row the autopilot takes touches what an owner's
  item does: a `**Depends on:**` is the way to keep it off.
- **Not chosen:**
  - a second command that orders items;
  - the plan's "After" links as `**Depends on:**` lines: every one points to an earlier package, so the order of the rows
    keeps it. The owner chose this at the move (2026-12-20), and a real dependency is still written as one;
  - Touches as files, which is #0-403's, its only user.

## Amendment (backlog #0-396, 2026-12-30): `guard-commit` in place of `guard-tests`

The core's half of the split of step 4a.2b, `guard-tests.sh`, is `guard-commit.sh`: it allows one form of `git commit`
instead of refusing two spellings of `--no-verify`. The profile's half, `guard-maven.sh`, is unchanged. What the new guard
refuses, and what is weaker, is ADR-0075's amendment.
