# The factory as the `autopilot` plugin (ADR-0070): steps, items, records

The session runner, `/backlog-autopilot`, made continuous on the owner's subscription (ADR-0066), becomes the factory's
target: the Claude Code plugin `autopilot`, for any Java and React product (ADR-0070). It is built first in this
repository, in `plugins/autopilot/`, then moved to `profitbuild/factory/plugins/autopilot/`. This file is its plan.
Each step is one pull request and keeps its record here: done, why, not done, why not.

**Rules of this plan:**
- Every step is `human-only`: it touches owner-only paths. The owner runs it in an interactive session, `/review`s it
  and ships it (`/myship`).
- Every step from 2 to 5 keeps the autopilot's behaviour. Factory guards shows it, and so does one real backlog item
  run through the autopilot after the merge, recorded under the step. The live items are small backend items made
  `ready` by `/ready`: two or three before step 2, more as they are used.
- Nothing is built to be thrown away: a file moves into the plugin, it is not copied.
- The paused dispatcher's code, pins and checks (`profitbuild/factory`'s root, `FACTORY_COMMIT`, ADR-0061's checks) are
  not touched by any step. `.factory/adapter.json` changes only the paths of the scripts steps 3 and 4a move, so a
  resumed dispatcher still finds them (ADR-0070 decision 3); step 8 decides what it names once the plugin leaves.

**The target layout:**

```
plugins/autopilot/
  .claude-plugin/plugin.json
  workflows/        backlog-autopilot, audit, seed-bugs, docs-audit, factory-unlock
  agents/           autopilot:<agent>, product-neutral
  skills/           review-procedure, ship-record, write-adr, autopilot-continuous, ready, plan-backlog, review,
                    accept, apply-audit
  hooks/            hooks.json and the guards, keyed on agent_type
  scripts/          today's scripts/factory/*
  profiles/         spring-boot/, react/
  rules/            the core rules
  templates/        the work files (.ai/work/_template)
  schemas/          autopilot.schema.json
  bin/              autopilot-settings
  tests/            the factory's tests
```

The product keeps:
- `.factory/autopilot.json`;
- `.claude/settings.autopilot.json` (written and checked by `bin/autopilot-settings`);
- its review dimensions' rules, its `CLAUDE.md`, its backlog and its devcontainer's image.

## Steps

| Step | Item | What |
|---|---|---|
| 1 | #0-332 | ADR-0070, this plan, the amendments, the items; the spike's record |
| 2 | #0-344 | `.factory/autopilot.json` and its schema; the scripts read from it what they hard-code; `queue`, `protectedPaths` and the gate's contract kept equal to `adapter.json` |
| 3 | #0-345 | the `spring-boot` profile: the Maven gate, the triggers, `guard-tests`, `guard-migrations`, `seed-compile` |
| 4a | #0-346 | the scripts and the hooks into the plugin; the guards keyed on `agent_type`; the scripts' path checked |
| 4b | #0-347 | the agents, the workflows and the skills into the plugin, as `autopilot:*`; the CI checks that name agents |
| 4c | #0-348 | product-neutral text; a neutrality test; the rules split into the core and the product's dimensions |
| 5 | #0-349 | `bin/autopilot-settings`, the plugin loaded in the devcontainer, the plugin's README for a new product |
| 6 | #0-350 | a second repository (a minimal Spring Boot project) runs one item through the plugin (#0-332 AC3) |
| 7 | #0-333 | the `react` profile, as architecture: implemented, tested thoroughly once the backend works |
| 8 | #0-351 | `git mv` to `profitbuild/factory/plugins/autopilot/`, its `marketplace.json`, its CI, its own pin |

After: #0-322 (a Claude Code bump in one command) and #0-312 (Anthropic's key watched), in the plugin.

## Step 1: the decision (#0-332)

**Record (2026-12-04, PR #742; the owner, in an interactive session: `/research 0-332`, a spike, a plan, two
review rounds):**
- **Done:**
  - ADR-0070 decides the runner, the place, the configuration, the boundary, the profiles and the steps. It amends
    ADR-0063 D1 and ADR-0066 points 5 and 6.
  - This plan is written.
  - `migration/interim.md` and `migration.md` point here.
  - The steps' items #0-344 to #0-351 are added, and #0-333's scope is narrowed.
- **The spike** (Claude Code 2.1.336, `claude -p --plugin-dir <dir> --permission-mode dontAsk`; a minimal plugin in a
  scratch directory; the allow rules passed on the command line, since an untrusted workspace's project settings are
  ignored):
  - a plugin workflow called a plugin agent by its namespaced type;
  - a plugin `PreToolUse` hook received `agent_type: '<plugin>:<agent>'` and refused the command with exit 2;
  - `skills:` preloaded the plugin's skill;
  - `${CLAUDE_PLUGIN_ROOT}` in an agent's definition became the plugin's absolute path. In a workflow's script it
    stayed literal, and the Bash environment does not have it;
  - `Bash(bash */plugin/scripts/*)` matched that path in `dontAsk`.
- **Why:** the owner wants one factory, complete for production work and attachable to any Java and React project, and
  the dispatcher only later.
- **Not done:** any code; the live items are made `ready` before step 2.

## Step 2: the configuration (#0-344)

**Record (2026-12-04; the owner, in an interactive session: a plan, then review):**
- **Done:**
  - `.factory/autopilot.json`, validated by `scripts/factory/_config.sh` (`config_load`: read from a ref, fail closed,
    every reason named) and described by `plugins/autopilot/schemas/autopilot.schema.json`, the plugin's first file.
  - Read from it now: the branch prefixes and the modules and areas (`next-item.sh`, `start-item.sh`, `check-queue.sh`,
    from the base commit), the base branch, the labels and the CI workflow (`preflight.sh`), the base branch's ref
    (`_common.sh` `base_ref`). `_backlog.sh` holds no table of its own any more.
  - `check-autopilot-config.sh` (Factory guards, after its cases): the file validates, the validator checks the
    schema's `required`, `adapter.json`'s queue, protected list and gate contract equal the configuration's, and the
    verifier's domains are the hook's.
  - `plugins/autopilot/` is Owner-only (`protected-paths.md`, with the settings' denies, the shell guard and
    `CODEOWNERS`).
- **Why:** the scripts held this product's names in their code; a second product would have edited them.
- **Not done, and where:** `modules_of`, `needs_all_modules`, `changed-paths.sh`'s own list of the modules (nothing
  compares it with the configuration's until then) and `docker info` are Maven's and Testcontainers' (step 3, the
  profile); the base branch in the hooks (`guard-git-push.sh`) and in agents' text (the shipper's `--base main`, its
  labels), the verifier's hook reading the configuration (steps 4a and 4c); the other fields ADR-0070 decision 3
  names, the review dimensions with their triggers (the profile's, step 3) and the product's rule files (the core's
  rules split from the product's, step 4c). **The validation, against ADR-0070
  decision 3:** the decision says `autopilot.schema.json` validates the file; here `_config.sh`'s jq program is
  binding and the schema describes it (the field set held equal by `check-autopilot-config.sh`), as a shell script has
  no JSON Schema validator without npm. The plugin validates against the schema when its scripts move (step 4a) or
  its settings generator comes (step 5), whichever first; until then the two are kept to the same rules by hand
  (review round 2).
- **Live test:** after the merge, `/backlog-autopilot 0-14` from the autopilot's clone; its result is recorded here.

