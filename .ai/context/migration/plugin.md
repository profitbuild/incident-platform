# The factory as the `autopilot` plugin (ADR-0070): steps, items, records

The session runner, `/backlog-autopilot`, made continuous on the owner's subscription (ADR-0066), becomes the factory's
target: the Claude Code plugin `autopilot`, for any Java and React product (ADR-0070). It is built first in this
repository, in `plugins/autopilot/`, then moved to `profitbuild/factory/plugins/autopilot/`. This file is its plan.
Each step is one pull request and keeps its record here: done, why, not done, why not.

**Rules of this plan:**
- Every step is `human-only`: it touches owner-only paths. The owner runs it in an interactive session, `/review`s it
  and ships it (`/autopilot:ship`; `/myship` until #0-397).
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
  scripts/          the scripts, `scripts/factory/*` before #0-346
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
| 8 | #0-351 | the plugin's source, `marketplace.json` and CI in `profitbuild/factory`; this product runs a pinned copy (option C; the marketplace install is #0-392, deferred 2026-12-13) |

**Between the steps (the owner's order, 2026-12-07).** The factory is built only in interactive sessions and the
autopilot works only on the product (PR #780), so the items about a second, independent reviewer take these places:
1. **#0-377** (`/autopilot:challenge`) after 5a, before 5b ("Step 5" below): every step after it is a change of the
   factory, and that command is the only independent review one gets (5a's was again a second session briefed by
   hand).
2. **#0-210** (the deny rules that match nothing, #0-380 folded in) after step 5: one rule of the core and the
   generator's output, once 5b has settled the settings.
3. **#0-376** (`review-challenger`, for product changes) after step 6, before step 7: step 6 shows the workflow running
   in a second repository first, and the challenger then moves with the plugin at step 8.
   **Where it stands (2026-12-10):** #0-377 came late, after 5b, step 6 and #0-372 part a, where a second session
   briefed by hand again found what four panel rounds had passed; done in the PR that closes it. The order from here:
   #0-210, #0-376, then step 7.
4. **#0-374** (the panel's rules for a new check and a moved rule) judged again after #0-377's first uses (the first:
   its own pull request, 2026-12-10): #0-377's brief asks its subagent for the same and lets it run the check, so it is
   narrowed (a moved rule or file, AC2 and the third case) or closed as covered.
   **Done (2026-12-31, profitbuild/factory#77):** two rules, `FAC-A08` (a moved rule) and `FAC-A09` (a check as tight as
   it says), and a limit on what the challenge's subagent reads (ADR-0076, amended); the rest of its draft was dropped.

After: #0-322 (a Claude Code bump in one command), in the plugin. #0-312 (Anthropic's key watched) and #0-365 (the owner's
host on the pinned Claude Code) came with the pin of profitbuild/factory#79 (2027-01-01).
**Since 2026-12-13** the order of everything still open is the factory's plan, "Before a new product" below; since
2026-12-20 it is kept in `.ai/plan/queue.md`, one `Group` per package (backlog #0-402).

**Track (the owner, 2026-12-09).** Every open step and follow-up of this plan carries `**Track:** Factory – migracja
kompromisowa` under its heading in `BACKLOG.md` (its "Conventions", "Track"); an item this plan gains gets it in the PR
that names it here. An improvement of the factory outside this plan is `Factory – ulepszenia`, a fault in what it already
does `Factory – bug naprawa`, and what it measures about itself `Factory – pomiary i audyt` (both since 2026-12-13).

## Before a new product

**Decided with the owner on 2026-12-13:** the factory is finished before it works on a new product, so that building the
product does not stop on the factory's own faults. These 63 items (#0-332 in package 0, 58 in
packages 1 to 35 with 4a, and the four that #0-396 and #0-395 take in; #0-413 added as 4b on 2026-12-20) come first; their
order, kept in `.ai/plan/queue.md` since 2026-12-20, replaces the order of
"Between the steps" for what is still open. An item's state is `BACKLOG.md`'s. One package is usually one `/autopilot:research`, which settles its
scope and criteria; the large ones take several pull requests. Complexity is the highest of the package's
items; `~` marks an estimate where an item gives none, and for #0-332 what is left of it. A dependency an item still has on a paused step of the dispatcher (#0-259, #0-260, #0-263, #0-322) is
settled again at its analysis.

**The order is in `.ai/plan/queue.md` since 2026-12-20** (backlog #0-402, ADR-0070 amended): one queue for the owner's
sessions and the autopilot, each package a `Group` of `human-only` rows, with its importance and complexity; this
section keeps the reasons. Done before the move:
- 0: #0-332, 2026-12-13;
- 1: #0-393, 2026-12-14;
- 2: #0-401 and #0-400, 2026-12-18;
- 3: #0-362, #0-370 and #0-385, 2026-12-15;
- 4: #0-335 and #0-201, 2026-12-17;
- 5: #0-384, 2026-12-20;
- 4a: #0-402 (with this move); #0-403, 2026-12-25: `plugins/autopilot/bin/autopilot-backlog`, the queue as it
  stands (profitbuild/factory#55, its review two rounds: the view had copied part of `check-queue.sh` and now runs it).

Package 17, #0-204 with #0-212 (2026-12-31, ADR-0077), in two parts, each a pull request of `profitbuild/factory`:
- **Done, part 1** (profitbuild/factory#72): each run leaves its trace in the clone, made by a script from the
  transcripts; `run-summary.sh` and its test are the plugin's. Why there: a run is a script that sees neither its own cost
  nor its `wf_<id>`.
- **Done, part 2** (profitbuild/factory#75, pinned with factory#80): the audit reads the traces (AC6), and compares the
  period with the one of the same length before it.
- **Not done, on purpose:** the trace in the pull request, and the `Factory-Run`/`Factory-Agent` trailers (#0-212), which
  nothing would read; `seed-scan.sh` stays here, with the benchmark it serves.

Changed at the move, with the owner:
- #0-413, the factory's CI in parallel, is package 4b;
- #0-212 moved from package 8 to 17, after #0-204, its dependency;
- #0-322 is not queued until its narrowing drops its dependency on the paused #0-313;
- the "After" links are the order of the rows, not `**Depends on:**` lines.

- **The measures (4) come before the quality changes (5)**, which change the panel: without a measure from before, nobody
  can say whether it got better, or what it costs. Packages 20, 26 and 32 are real model runs, on the subscription's limit;
  #0-259 also sends code to another company, a decision of its own.
- **`autopilot-init` (30) comes late** because it writes the container, the token, the hooks and the settings that the
  packages before it change. Whether Gradle is needed (34) is best known before it: it writes the profile's starter files.
- **Sessions at once, as many as have separate work** (the owner, 2026-12-27: the limit of two written here on
  2026-12-13 was a choice, not a need). Two items do not run at once when they change the same behaviour, or when one
  changes what the other builds on (a method of `shared`, an event, a table, a hook's library), even in different
  files: git reports no conflict there. Sharing a file is fine when the edits are independent and a conflict would be
  resolved without rethinking either change (`BACKLOG.md`, an index, separate sections of a document). In doubt, one
  after another. The one that merges second takes in `main`, runs its checks again and checks that its migration, ADR
  and backlog numbers are still free: the ruleset of `main` does not ask for an up-to-date branch. A warning of
  `plugins/autopilot/bin/autopilot-backlog` (two rows whose `**Touches:**` name one file) is a reason to look, not a ban.
  `plugins/autopilot/rules/planning.md`, "Touches", says the same for any product.
  - One after another: 3, 6, 7, 17, 18, 23, 25, 31 (the autopilot's workflow and its tests); 2, 6, 8, 10, 12, 13, 18, 23,
    29, 30 (the hooks and their tests). Read from the items' `**Touches:**` on 2026-12-13: a package's analysis looks
    again.
  - The pull requests that move `.factory/plugin.pin` merge one at a time: the plugin's copy is that of one commit, so
    two of them are not merged by hand.
- **#0-116 right after 11** (the owner, 2026-12-15): the autopilot's devcontainer inside a VM of its own, still on the
  owner's subscription (the owner signs in to the unmodified Claude Code there, as ADR-0066 reads the terms). Docker
  Desktop cannot give the tests Docker and keep a shared directory from them: narrowing its file sharing (#0-330,
  `docs/ai-factory.md` Setup 1) keeps the keys and `~/.ssh` out, not what Docker itself holds (the shared directories,
  the named volumes, the images, the SSH agent); until #0-116 the autopilot runs only under the owner's watch.
  Decided 2027-01-01 (ADR-0079): the build VM's scripts in a second role, instance `autopilot`. Built and tried that day
  with a dummy token; left: the line in the plugin's `factory.md` that a secret mounted into the container is readable by the
  code the agents run (AC4; a pull request in `profitbuild/factory`, then the pin), a real item from pick to pull request
  (AC5), then the documents switched to the VM (AC6).
- **Left out on purpose:** what waits for auto-merge or Issues (#0-153, #0-264, #0-265,
  #0-331); #0-392, deferred; this repository's own CI, rules and tests (#0-112, #0-214, #0-224, #0-230 to #0-232, #0-255,
  #0-256, #0-316, #0-337, #0-371, #0-375); the dispatcher and its VM, with #0-311 and #0-399; #0-334, #0-355 and
  #0-418, deferred (below).

Changed after the move, with the owner (2026-12-21, the analysis of package 6):
- package 6 is #0-415: before a claim the verifier cannot settle ships as the owner's decision, the implementer tries to
  settle it by a test; no new network. Narrowed by its `/autopilot:research` (2026-12-22): a dependency's sources
  (#0-355's option B) are #0-418, Low, out of the queue until #0-415's counts show a claim a test did not settle.
  Done in three factory pull requests (#56, #59, #61; closed 2026-12-31);
- #0-356 closed: since #0-367 a reworded claim no longer stops a resume, it reaches the PR's decision;
- #0-369 folded into #0-415 (package 23 keeps #0-376): one round turns a claim into a test, not two mechanisms;
- #0-334 deferred, Low, out of the queue: it comes back when a third `needs-decision` PR needs a change, or when a new
  product starts.

Changed with the owner on 2026-12-29 (the `/autopilot:research` of package 14):
- package 14 is #0-358 alone, smaller than written: the configuration's validator refuses a whole host, and no second
  check repeats it (its AC2 dropped). Done in profitbuild/factory#64;
- #0-355 deferred, Low, out of the queue: none of the 14 claims left unsettled so far was about what it would add
  (Docker, the JDK, Maven's plugins). It comes back at the first claim #0-415's test does not settle and a reference
  page would.

## The profile's contract

A profile is a directory, `plugins/autopilot/profiles/<name>/`, named by the configuration's `profile` and described
by its `profile.json` (`plugins/autopilot/schemas/profile.schema.json`, checked by `check-autopilot-config.sh`). The
core (`plugins/autopilot/scripts/`, `scripts/factory/` before #0-346) loads it with `_config.sh`'s `profile_load` (the configuration of the run's base commit; fail
closed) and runs its scripts with `profile_run`: `bash <script>`, from the repository's root, with the configuration in
`AUTOPILOT_CONFIG`. A script reads its own files beside itself, never by a path relative to the clone. Its answer is
one JSON object on stdout, and the core refuses (stops the gate, errors the path gate, refuses the compile) an answer
not of this shape:

| Script | Arguments | Answer |
|---|---|---|
| `build` | `<modules, comma-separated> <log> <dependency-tree file> <marker file> [clean]` | `{status: pass\|fixable\|stop, exitCode, summary: [lines], tests: {<module>: {suites, tests, failures, errors, skipped}}, coverage: {<module>: {lineMissed, lineCovered, ratio}}}`; `pass` only with `exitCode` 0 |
| `paths modules` | the files on stdin | `{modules: [...], allModules: bool, unknownModules: [...]}` |
| `paths diff <base> <merge base>` | the branch's files on stdin | `{modules, allModules, dimensions: [...], ruleFiles: [...], docs: [...], humanReasons: [...], details: {...}}` |
| `compile` | `<change head> <folded head> <log>` | `{ok: true, compiled: bool, modules, reason?}` or `{ok: false, reason}` |
| `preflight` | none | one reason per line, nothing when the machine is ready |

`clean` (run-tests.sh --clean, the first gate after the claim-settling round is taken back, backlog #0-415): the build
starts from nothing it built before, over every configured module. A build script must honour it or answer `stop`
(spring-boot's honours it and refuses any other fifth word). The core does not check this: a profile written for four
arguments would ignore the word and could pass on stale output, so a new profile (`react`, #0-333) has to handle it.

The core keeps what is the run's: the tree before and after a build, the gate's answer and artifact, the stack-neutral
paths (protected, CLAUDE.md, the ready flag, areas), the run's refusals. `dimensions` must be among the profile's own
`dimensions`, themselves among the workflow's `PANEL_ON_DEMAND`; `humanReasons` reach the item's stop word for word.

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
- **Live test (2026-12-04, #0-14, run `20261204-121607`, PR #745, merged as `170c9f6d`):** a clean run with the
  configuration of the base commit: one review round, the five dimensions APPROVE, the gate green (oncall-service, 161
  tests), the four acceptance criteria met; the branch `refactor/…` from the configuration's `tech-debt` prefix, the
  labels `autopilot`, `shadow`, `risk-high` from its `labels`. The behaviour is unchanged (AC1 of #0-344): the item is
  closed.
- **A field added later (2026-12-04, #0-156, ADR-0075):** `secretScan.command`, required, a bash script's path in the
  product, run by the core's gate (`run-tests.sh`, on `<base>..HEAD`) and push guard (`guard-git-push.sh`, from the
  lock's base commit): exit 0 nothing, 1 a finding, 2 no scan, and any exit but 0 stops either. Every product of the
  plugin names one; this product's is `.github/scripts/secret-scan-local.sh` (betterleaks at CI's version), with the
  product's own pre-commit and pre-push hooks the primary control.
- **A profile field added later (2026-12-25, #0-415 part a, factory#56):** `testPaths` in `profile.json`, required by
  `profile.schema.json` and by `.github/scripts/check-autopilot-config.sh` here: one pattern for the profile's test code,
  anchored at a module's root (spring-boot's `^([^/]+/)?src/test/java/`). `changed-paths.sh`, given a previous commit,
  lists as `deltaOutsideTests` every file the delta changes or deletes and every one it adds outside it (null without a
  previous commit): the claim-settling round of #0-415's part b may only add test code. Part a also brought
  `scripts/rewind-branch.sh`, which takes the run's branch back to a commit of its own (never the lock's base or older,
  never past what origin holds), for that round when it fails; part b2 (factory#61, pinned 2026-12-30) calls it.

## Step 3: the spring-boot profile (#0-345)

**Record (2026-12-04; the owner, in an interactive session: a plan with decisions D1–D5, then review):**
- **Done:**
  - `plugins/autopilot/profiles/spring-boot/`: `profile.json` (its scripts, the dimensions it may
    add), `lib.sh` (the modules from the configuration, `factory_mvn`, `MAVEN_ENV_ERRORS`), `build.sh` (`mvnw verify`,
    Surefire and JaCoCo read, `dependency:tree`), `paths.sh` (modules; Flyway, entity, k8s, POM, deleted-test and
    `@Disabled` triggers and reasons; performance and docs rule files), `compile.sh` (a plant's `test-compile`),
    `preflight.sh` (Docker), and `maven-settings.xml` moved here. D1: scripts with a JSON contract, not a sourced
    library: a profile may be written in another language, and it cannot change the core's variables.
  - The core runs the configured profile (`_config.sh` `profile_load`/`profile_run`, the profile of the base commit's
    configuration, fail closed): `run-tests.sh` keeps the tree checks, the answer and the artifact; `changed-paths.sh`
    keeps the stack-neutral fields and adds the profile's `dimensions`, `humanReasons` and `details` (D2); the workflow
    reads those names, and refuses a dimension no reviewer runs for; `seed-compile.sh` keeps the run's refusals; the
    preflight adds the profile's needs.
  - The modules are the configuration's, with a new field `sharedModules` (D4): `changed-paths.sh`'s own list is gone,
    and a top-level directory with a `pom.xml` the configuration does not name stops the item for the owner.
  - `adapter.json`'s `trustedPaths` hold `plugins/autopilot/` (D5): the gate runs the profile's scripts, so the
    dispatcher hands over the base's copy; its commands stay where they are until step 4a. The session's guard
    (`factory_scripts_intact`, and `resume-item.sh`'s twin) holds `plugins/autopilot/` to the base as it holds
    `scripts/factory/`.
  - `changed-paths.sh --working-tree` and `run-tests.sh --working-tree` read the configuration of the working tree: the
    manual `/review` of a change to the configuration itself (refused under a run's lock, as before).
- **Why:** the Maven gate, the triggers and the Flyway and Maven reasons were written into the core: another stack would
  have edited it.
- **Not done, and where (as of 4a.1; 4a.2 since moved the hooks):** the guards (`guard-tests.sh`'s Maven patterns,
  `guard-migrations.sh`) stayed in `.claude/hooks/` until the hooks moved into the plugin (step 4a, the owner's decision of 2026-12-04): the checks of
  the hooks (`check-hook-entries.rb`'s path rule and `REQUIRED`, `test-hooks.sh`'s `FAILS_CLOSED` table over
  `.claude/hooks/*.sh`, `test-hook-entries.sh`) assumed that directory, and step 4a rewrote them once for the plugin's
  `hooks.json`; moving two guards now would have rewritten them twice; the path-to-area
  mapping (`docs/`, `k8s/`, `.github/`) and `/review`'s gates 4 and 5 are the product's and the skills', step 4c and 4b.
- **Live test (2026-12-04, #0-46, run `20261204-132539`, PR #747, merged as `94d485aa`):** the first run through the
  profile: one review round, the five dimensions APPROVE, the profile's gate green (auth-service, 1053 tests), Touches,
  plan and diff the same reach (`auth-service`, `root`), the architect's ADR-0071; no reason of the profile's stopped it.
  The behaviour is unchanged (AC2 of #0-345): the item is closed.

## Step 4a: the scripts and the hooks into the plugin (#0-346)

**Spike 4a.0 (2026-12-04, Claude Code 2.1.336, a scratch repository; the registration it made was removed after):**
- A marketplace of `source: directory` named in `extraKnownMarketplaces`, with the plugin in `enabledPlugins`, loads the
  plugin's hooks **only from the project's `.claude/settings.json`**: from a `--settings` file (as
  `settings.autopilot.json` is passed) the marketplace registers but the plugin stays disabled.
- A directory marketplace is read **live** from its source directory: no copy in `~/.claude/plugins/cache`, an edit
  applies at the next session. The plugin is guarded as `.claude/hooks/` was then (denies, the shell guard,
  CODEOWNERS, `factory_scripts_intact`); 4a.2 made that true for `plugins/`.
- `${CLAUDE_PLUGIN_ROOT}` is set in a hook's command and in its environment; `onFailure: "block"` works in the plugin's
  `hooks.json` (a missing script blocks the call, as in the settings); exit 2 blocks; a plugin hook fires for a project
  agent (Agent tool) with its plain `agent_type`.
- **A risk:** a marketplace's name is the user's, not the project's: with two clones registering the same name, each
  session ran the other clone's hooks. Step 4a.2 makes every hook of the plugin refuse unless `CLAUDE_PLUGIN_ROOT` is
  `$CLAUDE_PROJECT_DIR/plugins/autopilot`, the preflight check it, and the marketplace a name of its own.

**4a.1, the scripts (2026-12-04; the owner: D1–D4 of the plan):**
- **Done:** `scripts/factory/` moved to `plugins/autopilot/scripts/` (`git mv`), every reference with it (the hooks,
  the agents, the skills, the workflows, the settings' allow rule, `adapter.json`'s commands and trusted paths, the
  tests, CI, the docs; the history, ADRs and step records, keeps the old path). The workflows name the script only
  (`Run the factory script: <name> <arguments>`), and `factory-ops` says where the scripts live, once (D2: in step 4b
  its body says `${CLAUDE_PLUGIN_ROOT}/scripts/`, and no workflow changes). `factory-ops-bash.sh` refuses a script
  that does not resolve to a file directly in the scripts directory, a symlink or a subdirectory (AC2);
  `guard-factory-scripts.sh` covers the whole plugin, the profiles' scripts too; `factory_scripts_intact` and
  `resume-item.sh` compare `plugins/autopilot` only. The plugin's directory is the one above its scripts
  (`profile_load`). `scripts/factory/` leaves the Owner-only list, covered by `plugins/autopilot/`.
- **Not done, and where:** the hooks, the marketplace in `settings.json` and the root check (4a.2, with the profile's
  guards, AC5); `scripts/factory-admin/` stays in the product until step 8 (D4: the owner's tools, not the plugin's
  runtime).
- **Live test (2026-12-04, #0-28, run `20261204-144638`, PR #749, merged as `29065330`):** the first run with the
  scripts in the plugin: the workflow named the scripts only and `factory-ops` ran them from `plugins/autopilot/scripts/`
  (D2), the guards let them through; one review round, the five dimensions APPROVE, the profile's gate green
  (notification-service, 433 tests), the architect's ADR-0072. 4a.1 holds.

**Spike 4a.2.0 (2026-12-04, Claude Code 2.1.336, a scratch repository; its registration removed after):**
- The `env` of a `--settings` file (`FACTORY_SESSION`, `FACTORY_SETTINGS_SHA256`) reaches a plugin hook's process; the
  hook's input carries `permission_mode` (`dontAsk` in the autopilot's session, `default` in a plain one, where the env
  is unset): the two tell the autopilot's session from the owner's.
- A plugin hook fires with `agent_type` for a project agent of the Agent tool and for one a `Workflow` spawned
  (`agent(…, {agentType})`): the plugin's `hooks.json` covers both, and the frontmatter layer can go (ADR-0041 amended).
- In `-p`, the project's `settings.json` alone did not register the marketplace; `extraKnownMarketplaces` in the
  `--settings` file did, and the plugin was enabled from the project's settings. The session that installs the plugin
  runs **without** its hooks; they load from the next session. (In `-p`: the live test of 4a.2a found the
  devcontainer's first interactive session with them, below.)

**4a.2a, the hooks (2026-12-04; the owner: D1–D6 of the plan, after the spike):**
- **Done:** `.claude/hooks/` moved to `plugins/autopilot/hooks/`, wired once in its `hooks.json` (the entries of both
  settings files, `"${CLAUDE_PLUGIN_ROOT}"/hooks/…`, `onFailure: block`); the plugin's manifests
  (`plugins/.claude-plugin/marketplace.json`, `incident-platform`; `plugins/autopilot/.claude-plugin/plugin.json`);
  `.claude/settings.json` registers and enables it, `settings.autopilot.json` registers it and sets
  `FACTORY_SESSION=autopilot`, neither carries hooks. The guards of the autopilot's own session return in the owner's
  (`autopilot_only`, D1); `webfetch-allowlist.sh` takes the strict rule there and `--interactive`'s in the owner's. No
  agent or skill declares hooks (D2, ADR-0041 amended). Every hook refuses a plugin that is not this repository's
  (`plugin_root_checked`, D4: the spike of 4a.0's risk). The preflight refuses a session whose plugin hooks no hook saw
  (`factory-ops-bash.sh` records the time it let the preflight through) and one without `FACTORY_SESSION`.
  `check-hook-entries.rb`, `check-web-access.sh` and `check-agent-commands.rb` read `hooks.json`.
  Review round 1 (two blocking findings of security, one of architecture, 2026-12-04, the owner: option A): every guard
  now rests on the plugin being loaded, so every entry point that starts agents (`/review`, `/accept`, `/ready`,
  `/plan-backlog`, `/audit`, `/docs-audit`, `/seed-bugs`; not `/factory-unlock`, whose one factory-ops call is the
  workflow's own `state.sh` command) first runs `plugin-live.sh`, answered only when the plugin's
  `plugin-probe.sh` hook saw its call, and stops without it, as the preflight does on `factory-ops-bash.sh`'s record;
  all of `plugins/` is Owner-only (the marketplace manifest decides where the plugin and its hooks load from), the
  guard of factory scripts compares it whole, and `check-hook-entries.rb` holds the manifest to exactly one entry.
- **Not done, and where:** the profile's guards and the hooks reading the configuration (4a.2b: AC5, `guard-git-push`'s
  base branch, `webfetch-allowlist`'s domains); the `--agent` keys of `hooks.json` are the agents' plain names and
  become `autopilot:<agent>` in step 4b, with the agents (ADR-0070 decision 6; review round 3); the record that the
  hooks are live tied to one call, and its one writer (#0-353; done, profitbuild/factory#68: tied to the session, with
  #0-236, which moved the run's state to `.git/autopilot/`); `git rm`/`git mv` of a protected directory (#0-354).
- **Live test (2026-12-04, #0-86, run `20261204-175401`, Claude Code 2.1.328 in the devcontainer, after PR #751, merged
  as `b2ebf393`):** the **first** interactive session after the merge already had the plugin's hooks (spike 4a.2.0's
  "the installing session runs without them" held in `-p` only): the preflight passed on `factory-ops-bash.sh`'s record,
  which a hook writes only where `FACTORY_SESSION` reached it; the isolation record (`-> review-general`) and the 17
  marks of factory-ops' calls are the plugin's hooks' own. The run went through the plan (ADR-0073), the
  implementation, the gate (auth-service, 1055 tests), five APPROVE and the verifier, and stopped BLOCKED on two claims
  no source settled, a gate as designed (draft PR #753; the owner checked both: a `javap` of Spring Boot's
  `AutoConfigurationExcludeFilter`, and the new test run on main's code, 154 tests, 1 failure, as the handoff said).
  The session also printed #0-210's warnings (dead deny rules; unblocked by PR #752). The behaviour of 4a.2a holds.

**4a.2b, the profile's guards and the configuration in the hooks (2026-12-04; the owner: D3 and D5 of 4a.2's plan; a
failure mode and a source decided in the session):**
- **Done:**
  - AC5: the stack's guards are the spring-boot profile's (`plugins/autopilot/profiles/spring-boot/hooks/`):
    `guard-maven.sh` (Maven's and Surefire's skips, `exec:`/`antrun:`/`groovy:`, another `settings.xml`, an extension
    class path; they were `guard-tests.sh`'s; since #0-423, factory#78 and #85, one allowed form of `./mvnw` in place of that
    list) and `guard-migrations.sh` (moved). The core's `guard-tests.sh` keeps the
    stack-neutral ones (`--no-verify`, `git commit -n`). Since 2026-12-30 (#0-396, factory#60) it is
    `guard-commit.sh`: one allowed form of `git commit`; since 2026-12-31 (factory#63) it also holds the message to
    `plugins/autopilot/rules/commit-format.md`, and `check-agent-commands.rb` rule 5 holds the allow rules.
  - `profile-hook.sh Bash|Edit`, wired in `hooks.json`, runs the hooks the configured profile's `profile.json` names
    (`hooks`, in `profile.schema.json`). The profile is read from the configuration of the base (`base_config` in
    `_lib.sh`, through `_config.sh`'s `config_load`, the one validator), at every call (the owner: not the working
    tree). It fails closed, with two exceptions in the owner's session only: no `jq`, and a configuration on the base
    that cannot be read (a base that does not exist, a file missing, malformed or refused by the validator; the owner,
    after review round 1: warn, so a branch that tightens `_config.sh` or a product without the file does not lock its
    own session out of Bash and Edit). Whose session it is, is decided before `jq` is needed, `dontAsk` included
    (review round 1, sec-5a1c). The `jq` exception is wider than guard-migrations' was (without `jq` and `python3`):
    `config_load` is jq's; ADR-0070's amendment records it (review round 1, arc-5a17).
  - `guard-git-push.sh` reads the base branch, and `webfetch-allowlist.sh` the verifier's domains, from the same
    configuration (no `--list`, no copy: `check-autopilot-config.sh`'s comparison is gone, and `check-web-access.sh`
    holds the settings, the verifier's definition and the firewall to the configuration).
  - `check-hook-entries.rb` requires `profile-hook.sh` on both matchers with its argument, and holds every profile's
    hooks to files of its `hooks/` with a row in `test-hooks.sh`'s `PROFILE_FAILS_CLOSED` (and nothing else there);
    `check-agent-commands.rb` runs the agents' commands on a base that holds the configuration.
  - The docs stop saying the installing session always runs without the hooks (`docs/ai-factory.md`, the skills, the
    scripts' messages).
- **Why:** a second stack would have edited the core's guards; the base branch and the domains were copies of the
  configuration's.
- **Found on the way:** a hook moved or renamed takes effect at the next session. The session that made this change
  kept the old `hooks.json` and refused every Edit and Write (the moved `guard-migrations.sh` could not start,
  `onFailure: block`), as designed; the rest of the change was written through Bash.
- **Not done, and where:** the `--agent` keys in step 4b (#0-347); #0-353 (done with #0-236, profitbuild/factory#68), #0-354, #0-210; from the review's rounds 1
  and 2 (non-blocking, the owner: to the backlog): #0-357 (one profile resolver, one hook-name rule), #0-358 (a whole
  host in `verifierDomains`; done, profitbuild/factory#64), #0-359 (the profile's hook list without an
  integrity check; closed with no code, left to #0-116's isolation).
- **Live test (2026-12-04, #0-73, run `20261204-194452`, PR #755, merged as `f1bc97b1`):** the first run with the
  profile's guards: the preflight passed, the implementer's edits and Maven calls went through `profile-hook.sh` to the
  spring-boot profile's hooks, the gate green (1059 tests), the six dimensions APPROVE, the architect's ADR-0074. The
  run stopped BLOCKED on four claims about rendered k8s manifests the verifier has no source for (#0-355); the owner
  rendered them (all hold) and took the draft over. CI's Secret Scan then failed on dev-only test keys in the
  implementer's commit (#0-156): the allow comments were folded into that commit and the owner force-pushed. 4a.2b
  holds. This record closes #0-346: the PR that carries it moves the item to `BACKLOG-DONE.md`.

## Step 4b: the agents, the workflows and the skills into the plugin (#0-347)

**Spike 4b.0 (2026-12-04; `claude -p --plugin-dir <dir> --permission-mode dontAsk`, a minimal plugin `autopilot` and a
scratch repository, no marketplace registered; run on the owner's Mac (2.1.337) and again in the devcontainer on the
pinned 2.1.328, the same results in both):**
- A plugin agent is `autopilot:<name>` for the Agent tool and for a workflow's `agent(…, {agentType})`. A project agent
  of the same bare name lives beside it: `probe` is the project's, `autopilot:probe` the plugin's. With no project agent,
  the bare name is refused ("the session only knows `autopilot:probe`"): every caller must name the prefix.
- A plugin hook gets `agent_type: "autopilot:<name>"` for the plugin agent's calls (Agent tool and Workflow), and exit 2
  blocks them. A project agent's calls carry its bare name. So every `--agent` key of `hooks.json` must become
  `autopilot:<name>` together with its agent, and `applies_to_agent`'s name check (`[a-z0-9,-]`) must admit the `:`.
- A plugin agent's `tools:` is enforced (no Read for a Bash-only agent). `skills:` preloads a plugin skill by its bare
  name and by `autopilot:<skill>`.
- A plugin workflow (`workflows/<name>.js`) is the command `/autopilot:<name>` (loaded through the Skill tool, then
  Workflow). In `dontAsk`, `Workflow(autopilot:<name>)` in the allow list was enough; a bare `Workflow` allow was not
  (the Skill load was denied).
- A plugin skill is `/autopilot:<name>`; `/<name>` stays the project's skill of that name. Its `allowed-tools` holds in
  `dontAsk` as a project skill's does (`touch` allowed ran, the other was denied).
- A plugin agent preloads a **project** skill by `skills:` too (`skills: proj-preload` in `autopilot:probe3`; checked on
  both versions while writing 4b.1): the agents can move before the skills they preload (4b.2).
- **A rule from it (the owner, 2026-12-04):** a spike that decides a step's design runs in the devcontainer, on the
  pinned Claude Code, not only on the host, whose Claude Code updates itself (#0-365). The earlier spikes (1, 4a.0,
  4a.2.0) ran on the host, newer than the pin; their findings held in the live tests on the pin.

**The plan (the owner, 2026-12-04, after the spike):**
- **D1, two pull requests by risk.** 4b.1 moves the agents to `plugins/autopilot/agents/` as `autopilot:<agent>`, with
  everything that names an agent: every `--agent` key of `hooks.json`, `applies_to_agent`'s name check (a `:`), the
  verifier's name in `webfetch-allowlist.sh`, the isolation probe's record, the workflows' `agentType`, the skills'
  calls of the Agent tool and the checks and tests that read `.claude/agents/`. 4b.2 moves the workflows and the
  factory's skills (`review-procedure`, `ship-record`, `write-adr`, `autopilot-continuous`, `ready`, `plan-backlog`,
  `review`, `accept`, `apply-audit`; ADR-0070 decision 4) to the plugin. Each with its review and a live item.
- **D2, the new names only.** The owner's commands become `/autopilot:<name>` (`/autopilot:review`,
  `/autopilot:backlog-autopilot`, …); no alias is kept under the old names (a second entry would drift). The owner's
  own skills (`myship`, `research`) stay the product's. (Reversed by #0-397,
  2026-12-13: `research` is the plugin's, and so is `ship`, in place of `myship`; ADR-0070.)

**4b.1, the agents (2026-12-04; the owner: D1, D2):**
- **Done:**
  - The 21 agents moved to `plugins/autopilot/agents/` (`git mv`; `agents/` is now one of the plugin root's entries
    `check-hook-entries.rb` allows). Claude Code runs them as `autopilot:<agent>`.
  - Every `--agent` key of `hooks.json` names `autopilot:<agent>`. `applies_to_agent` takes `<agent>` or
    `<plugin>:<agent>`, matched in the C locale (a `case` range took `Autopilot:x` as lowercase on the owner's Mac);
    `check-hook-entries.rb`'s argument pattern admits the `:`. `guard-factory-scripts.sh` keys on
    `autopilot:factory-ops`, `webfetch-allowlist.sh` on `autopilot:verifier`.
  - The isolation check expects `autopilot:review-general`; `isolation-probe.sh` and `isolation.sh` take a record of
    one `:` at most (ADR-0058 amended).
  - The workflows pass `${AGENT_PLUGIN}:<agent>` (`AGENT_PLUGIN = 'autopilot'`, one per workflow); their calls still
    name the agent. `as()`'s preamble points at `plugins/autopilot/agents/<agent>.md`.
  - The skills invoke `autopilot:<agent>` (`/review`, `/ready`, `/plan-backlog`, `/accept`).
  - `/review`'s pre-read of a branch someone else wrote lists `plugins/` too, since the reviewers and the verifier
    now load from there, live from the working tree (ADR-0042 amended; round 1 of the manual review, arc-4b21).
    `scripts/factory-admin/local-implement.sh` runs `--agent autopilot:implementer`.
  - The checks read the plugin's agents: `check-hook-entries.rb` (as `autopilot:<name>`, a product's own in
    `.claude/agents/` by its bare name; `UNGUARDED` keyed `autopilot:`), `check-web-access.sh` (a product's own agent
    held to rule 1, never the verifier), `check-agent-commands.rb` (its hooks get `autopilot:<name>`).
  - Tests: the workflows' fake agent refuses a call without the prefix, and a test holds every workflow to
    `AGENT_PLUGIN`; `test-hooks.sh` (plugin names in `--agent`, malformed ones refused, a bare `verifier` and a bare
    `factory-ops` refused, the isolation record), `test-hook-entries.sh`, `test-web-access.sh`, `test-factory-state.sh`.
- **Why:** ADR-0070 decision 1; a plugin agent ignores frontmatter hooks, and its guards match only by the type Claude
  Code gives it.
- **Not done, and where:** the workflows and the skills (4b.2). `factory-ops` still runs `plugins/autopilot/scripts/`
  by the product's path, not `${CLAUDE_PLUGIN_ROOT}/scripts/` (4a.1's D2): that needs the allow rule and
  `factory-ops-bash.sh` to take the plugin's absolute path, which matters only once the plugin leaves this repository
  (step 8).
- **Live test (2026-12-05, #0-361, run `20261205-083156`, after PR #758 merged as `4f33d990`; PR #761, merged as
  `c0c85206`):** the first run with the agents in the plugin, in a new devcontainer session on the pinned Claude Code
  (the preflight refuses any other). The isolation record is `20261205-083156 -> autopilot:review-general`: a Workflow's
  `agent()` with `agentType: "autopilot:review-general"` starts the plugin's agent and its hooks get that `agent_type`,
  the claim the manual review of 4b.1 could not verify. The run went through the plan, the implementation, the gate
  (round 2: auth-service and shared, 1627 tests, 0 failures), the panel of five dimensions in two rounds
  (general's blocking gen-3c71 in round 1, a copy of the two values left in `AesEncryptionServiceTest`, resolved in
  round 2), the verifier (two claims unverifiable, the owner checked both: Secret Scan on the PR green, a class's own
  `@TestPropertySource` wins over `@AuthTestKeys`) and the shipper, `shipped` at 08:41. CI green, Secret Scan
  included, with no force-push this time (#0-73's run needed one). 4b.1 holds. Not exercised: `claude -p --agent
  autopilot:implementer` (`scripts/factory-admin/local-implement.sh`), which no run of the workflow uses.

**Spike 4b.2.0 (2026-12-05; an interactive session in the devcontainer, `claude --plugin-dir <dir> --permission-mode
default`, Claude Code 2.1.328, the pin; a minimal plugin `autopilot` with one skill and one agent, a scratch repository
in `/tmp`):** the question 4b.0 left open, whether a plugin skill's exact `allowed-tools` holds in the owner's
interactive session as a project skill's does: `/autopilot:review`'s protection rests on it (ADR-0042, #0-165: only the
exact commands of the list run unasked, every other asks the owner).
- A command of the skill's `allowed-tools`, exactly (`rm -f allowed.txt`), ran without a prompt; one outside it
  (`rm -f other.txt`) asked, in both runs. The list holds for a plugin skill as for a project skill.
- The plugin skill started the plugin's agent `autopilot:probe` with the Agent tool (its answer came back).
- `/probe-skill`, the bare name, started the plugin's skill: with no project skill of that name, the bare name finds
  the plugin's (4b.0 saw the other case: a project skill of the name wins). So `/review` still starts
  `/autopilot:review` once the project's is gone; the docs name the full form (D2), since a project skill added later
  under the same name would take the bare name without a word.
- **A trap of the spike, kept for the next one:** read-only commands (`git status`, `git log …`) and `touch` in the
  working directory ran unasked outside any `allowed-tools` too: Claude Code passes them by itself, so they cannot tell
  a list that holds from one that does not; the first two attempts used them and showed nothing. A probe of
  `allowed-tools` needs a command that always asks (`rm`). 4b.0 saw the difference with `touch` only because `dontAsk`
  denies, where the default mode would have allowed.

**4b.2, the workflows and the skills (2026-12-05; the owner: D1, D2, and Q1–Q3 of the analysis):**
- **Done:** `git mv` of the five workflows to `plugins/autopilot/workflows/` and the nine factory skills to
  `plugins/autopilot/skills/` (`/autopilot:<name>`); the owner's `myship` and `research` stayed in `.claude/skills/`. (Until #0-397, as above.)
  `settings.autopilot.json` allows `Workflow(autopilot:<name>)` (4b.0: a bare name is not the plugin's workflow), and
  its hash is recomputed (ADR-0052). `/autopilot:autopilot-continuous` runs `autopilot:backlog-autopilot`. Every path
  that named `.claude/workflows/`, `.claude/skills/<factory skill>` or `.claude/scripts/` now names the plugin's; the
  commands the owner types and the scripts' and workflows' messages that name one say `/autopilot:<name>` (D2).
  History (`BACKLOG*.md`, the ADRs, `.ai/audit/`, these migration records) keeps the names of its day, open items'
  `**Touches:**` lines included, as after #0-346 and 4b.1 (`scripts/factory/`, `.claude/agents/`): a path there is
  read as the file it named, now under `plugins/autopilot/`, and both trees are Owner-only.
- **Q1, `wait-merge.sh` into the plugin** (`plugins/autopilot/scripts/`; it was `.claude/scripts/`): it lived there
  because `guard-factory-scripts.sh` refuses every command naming the plugin to anything but `autopilot:factory-ops`,
  and the continuous session's main session runs it. Found while moving it (the analysis had missed it); the owner
  chose the move with a narrow exception: the main session (no `agent_type`) runs exactly
  `plugins/autopilot/scripts/wait-merge.sh <1-7 digits> [--last]`, nothing chained, no other spelling, with the plugin
  as on the base (`factory_scripts_intact`); every agent is still refused, and so is any other form
  (`test-hooks.sh`). Left in `.claude/`, the plugin's skill would have called a script of the product, which step 8
  could not move.
- **The checks:** `check-hook-entries.rb` admits `skills/` and `workflows/` at the plugin's root and reads the plugin's
  skills for frontmatter hooks as the product's (rule 3; a plugin with no skill fails); `check-agent-commands.rb` reads
  a preloaded skill from the plugin (by its bare name or `autopilot:<skill>`, 4b.0); the tests that build a scratch
  layout (`test-agent-commands.sh`, `test-hook-entries.sh`, `test-check-autopilot-config.sh`, `test-wait-merge.sh`,
  `test-autopilot-workflow.mjs`) copy or read the new paths. Factory guards (36 steps) and Lint Workflows (13) green
  in `ci-local.sh`.
- **Not done, and where:** the skills' and agents' text still names this product's paths and modules (4c, #0-348).
  `factory-ops` still runs the scripts by the product's path, not `${CLAUDE_PLUGIN_ROOT}` (step 8).
- **Live test (2026-12-05, #0-360, after PR #764 merged as `e8f0c71e`), in two parts, each in a new session:**
  - **The owner's skills, on the host:** `/autopilot:ready #0-360` (`plugin-live.sh` live; `autopilot:ready-checker`
    ran from the plugin), `/autopilot:review 16` (the plugin's `review-general`, `review-docs` and `verifier`, two
    approvals), `/myship`: PR #766, merged as `94316fb2`. A first session in the clone that had moved the files
    (`incident-platform-4b1`) said "Unknown command: /autopilot:review": its working tree's `.claude/settings.json` had
    been written back with an empty `enabledPlugins` and `extraKnownMarketplaces`, so no plugin loaded (neither the
    skills nor the hooks). `git restore` of the file and a new session fixed it; what wrote it is not known.
  - **The workflow, in the devcontainer** (`claude --settings .claude/settings.autopilot.json`, the pinned Claude Code):
    `/autopilot:backlog-autopilot #0-360`, run `20261205-122951`, from the plugin's workflow through every stage: the
    plan, `autopilot:implementer-light`, the gate (all modules, 2961 tests, 0 failures), the panel of five dimensions
    in one round (5× APPROVE), the verifier (three claims verified from the jars in the gate's artifact, one
    unverifiable), acceptance and the shipper. PR #767, merged as `161f1c4b`, CI green (the Docker Compose smoke
    test included). The first live run of #0-367: the unverifiable claim (`ver-65689f6d`, Spring Boot's listener
    order) no longer stopped the run; the PR shipped ready, `needs-decision`, the claim and the verifier's reason
    quoted first under "Decision needed", and was not merged by the workflow (`risk-high` too).
  4b.2 holds; #0-347 is closed by the PR that records this. Not exercised: `/autopilot:autopilot-continuous`
  (`wait-merge.sh`'s exception in the main session), `/autopilot:audit`, `/autopilot:docs-audit`,
  `/autopilot:seed-bugs`, `/autopilot:factory-unlock`, `/autopilot:accept`, `/autopilot:apply-audit`, which no run
  of this test needed.

## Step 4c: product-neutral text and the core rules (#0-348)

**The plan (the owner, 2026-12-05, `/research` of #0-348), its decisions D1–D4 in the item:**
- **4c.1:** the agents', skills' and workflows' text product-neutral; what it named of this product goes to
  `CLAUDE.md` "Commands" (the domain and the stack, read as `factory`'s plugin does, #0-299) or `.factory/autopilot.json`
  (the base branch, the labels); a neutrality test refuses this product's module, stack and domain names in
  `plugins/autopilot/`, history (`backlog #`, `ADR-`, `.ai/` paths) allowed until step 8. The implementer's command
  list stays in its definition with made-up examples (`orders-service`), the stack's names allowed only there, so
  `check-agent-commands.rb` keeps checking it unchanged (D4).
- **4c.2:** the core rules move to `plugins/autopilot/rules/`; the product's review dimensions stay in `.ai/rules/`.
- **Rejected:** a profile text file for the agents (an ADR-0070 amendment), a baseline or ratchet of occurrences, three
  pull requests: configuration before step 6 shows a second product needs it.
- **Not done:** nothing; 4c.2 is recorded below.

**4c.1, the text (2026-12-05; the owner: Q1–Q4 of the analysis):**
- **Done:** the agents, skills and workflows name none of this product's modules, stack or domain. What the implementer
  was told about a test run (`-am`, `-q`, the report file, `shared` under `-q`) is in `CLAUDE.md` "Commands", which it
  now reads for it; what a session may never do stays in `.ai/rules/implementation.md` (`plugins/autopilot/rules/` since 4c.2), which no agent edits (review
  round 1: in the `agent-editable` block an implementer could have weakened it unseen); the
  examples are made up (`orders-service`, `OrderTest`, D4), the review dimensions' descriptions general (their criteria
  are the product's rules), and `/autopilot:review`'s gates 4 and 5 read the profile's `paths.sh` patterns instead of
  copying them. Q4: the preflight returns the base commit's `baseBranch` and `labels`, the workflow refuses to start
  without them and gives both to the shipper (ship and blocked modes), whose definition uses the task's names; the
  command examples keep this repository's (`--base main`) for `check-agent-commands.rb`. `check-plugin-neutral.rb`
  (Factory guards, with `test-check-plugin-neutral.sh`): modules from `.factory/autopilot.json`, the stack by the
  configured profile, the domain as a list; the stack allowed inside an agent's one command list only; history references (`backlog #`, `ADR-`, `.ai/`
  paths) pass only because they name none of these words, and a sentence of history naming a module or the stack fails.
- **Why:** ADR-0070 decision 4 (the plugin's core names no product); a second product (step 6) must not be told about
  this one. No new configuration (D2): the product's `CLAUDE.md` and `autopilot.json` already had a place for it all.
- **Not done, and where:** the hooks and the scripts (code; `guard-protected-bash.sh`'s own `mvnw` pattern,
  `run-tests.sh`'s "Maven module", `_lib.sh`'s own list of the labels the shipper may set, comments): #0-372 (Q1).
  `profitbuild/factory` stays named by the `/autopilot:review factory#<n>` mode, the plugin's future home (Q3, step 8).
  The core rules: 4c.2. The decisions are ADR-0070's amendment of 2026-12-05.
- **Reviewed:** `/autopilot:review 1267` in two rounds, then an independent review by a second session (2026-12-05),
  then a third round after its fixes; the second session
  found the check honouring a command list anywhere (now only an agent's first one, another one or an unclosed
  one fails), its stack words matched in one case only and missing some (`dependency:tree`, `ddl-auto`, `-pl`…), its
  description claiming a history exemption the code does not make (now described as it is), the implementer's ban on a
  new dependency made conditional by a pointer to `implementation.md` (restored), the workflow not requiring the
  labels' roles (now it does), and the skills' own `main` (#0-372 AC6). What the panel missed, and why: #0-374.
- **Not exercised:** a product whose base branch or labels differ from this repository's (`trunk`): the workflow's
  tests pass them to the shipper's prompt, but only step 6 (#0-350) shows a shipper using them.
- **Live test (2026-12-05, #0-246, run `20261205-164026`, after PR #769 merged as `a6f7f480`; the item readied in PR
  #771; PR #772, merged as `1080fed4`):** a new devcontainer session (`claude --settings .claude/settings.autopilot.json`,
  the pinned Claude Code), `plugin-live.sh` live, `/autopilot:backlog-autopilot #0-246`: the plan, `implementer-light`,
  the gate (incident-service 287 tests and `shared` 575, 0 failures, the module's lines 92.7%), five dimensions approving
  in round 1, nothing for the verifier, acceptance (AC1–AC5) and the shipper; CI green, the Docker Compose smoke test
  included. What 4c.1 changed, seen in the implementer's transcript: it ran its tests in the form `CLAUDE.md`
  "Commands" gives (`./mvnw -q test -pl incident-service -am -Dtest=<Class>`, then `./mvnw -q verify -pl
  incident-service -am`), none of them refused; and the PR went to `main` with `autopilot` and `shadow`, the names the
  shipper took from its task, which `_lib.sh`'s own list let through (#0-372 AC4 for another product's). Two of its 55
  calls were refused: `git grep --no-index` on surefire's XML report, to count the test cases (a read outside the
  repository's history, which `guard-protected-bash.sh` refuses; the definition says to Read the report, as before
  4c.1). The owner's check on `main`: both classes 36/36 and 13/13 lines, the merge's diff only under
  `incident-service/src/test` and the backlog. 4c.1 holds.

**4c.2, the core rules (2026-12-05; the owner: Q1–Q4 of the analysis):**
- **Done:** `git mv` of the seven core rules (ADR-0070 decision 4) to `plugins/autopilot/rules/`: `implementation`,
  `ready`, `planning`, `acceptance`, `audit`, and `review/_common.md`, `review/factory.md`; the review dimensions stay
  the product's in `.ai/rules/review/`. Every live reference names the new path (the plugin's agents, skills,
  workflows, scripts and hooks, `CLAUDE.md`, `.ai/README.md`, `docs/`, `README.md`, the templates); history keeps its
  day's names, as after 4a and 4b. Q1: `protected-paths.md` stays the product's (its list, named by
  `protectedPaths.file`); its format is the plugin's, `rules/protected-paths-format.md`. Q2: the moved rules say what
  they said in general terms (data isolation between customers, message contracts, database migrations, the build's
  repository or plugin, the profile's `paths.sh` for the migration and k8s dimensions), meaning unchanged.
  `ready.md` point 3 took three tries: a first wording leaned on `security.md` alone and was narrower (its only status
  rule is about suspension, so offboarding, #0-101, fell out; review round 1, arc-3c1e); the next added authorization
  and "any other control `security.md` guards", which made nearly every backend item `Risk: high` (SEC-06's scoping,
  SEC-10's callers, SEC-21's validation are such controls; the second independent review). It now names the old list
  in general words (authentication, the shared security chains and their forks, the shared mechanism that keeps
  customers' data apart, the operator's API, a customer's status and its lifecycle), a change to the control itself,
  not to code that applies it. `check-plugin-neutral.rb` reads `rules/` too. Q4: a reviewer reads `_common.md` and `factory.md` from main under
  `plugins/autopilot/rules/review/`, and under `.ai/rules/review/` when main does not have them there yet (both
  main's; the fallback goes at step 8). `check-rule-claims.rb` reads both directories and refuses a rule file in both;
  `check-hook-entries.rb` allows `rules/` at the plugin's root (no component Claude Code loads: a plugin's layout has
  no `rules/`).
- **Why:** ADR-0070 decision 4; step 6 (#0-350) needs the core rules in the plugin, not copied.
- **Not done, and where:** Q3, how an agent finds the plugin's files once the plugin is no longer in the product's
  tree (step 8; relative paths until then, as the scripts'), and `_protected.sh`'s own path of the list instead of
  `protectedPaths.file`: #0-372 AC6.
- **Reviewed:** `/autopilot:review` in five rounds (1267 three times, then 267 and 27; round 1: two stale plan paths in `m2.md`/`m6.md`, no test of
  the check on `rules/`, and `ready.md` point 3 narrower than before; the old-path readers `_common.md` and
  `seed-scan.sh` and the agents' pointers to `_common.md`), then an independent review by a second session, which found
  more: `ready.md` points 3, 4 and 10 still off their old meaning (the operator's API, one shared module, alert text,
  a customer named as the product names it: `CLAUDE.md` now says what the plugin's general words mean here); the check
  passing `-Dmaven.test.skip`, `MAVEN_OPTS`, `springframework`, `@Version`, `tenant_id`, `multi-tenancy`, `incidentId`
  and `alerts.raw` (it matches inside words now, with a case each); an old core rule back under `.ai/rules/` not
  refused (`check-rule-claims.rb` refuses it now); history rewritten to the new path (`audit.md`); and
  `local-review.sh` reading its rules from the branch's tree, against #0-165 (from the base commit now). The fallback
  of Q4 was used by some reviewers and not by one (docs, round 2), which applied no `_common.md` rather than the old
  path's: harmless here, and gone once main has the new path. Rounds 3-5 and a second independent review found the
  rest: two live files under `.ai/decisions/` (the ADR template) still naming `ready.md`'s old path; `ready.md` point 3
  made wider than main by its fix ("any other control `security.md` guards" made nearly every backend item `Risk: high`),
  then restored to main's list with the qualifier "the control itself, not code that applies it unchanged"; the
  glossary calling a tenant id a UUID (it is a slug, `TenantIds`: blocking, sec-4e21, since point 10 leans on it to keep
  a customer's name out of the public backlog) and naming too little of tenant isolation (now everything `security.md`
  "Multi-tenancy invariants" lists); point 4 letting a build-only parent count as the one module; `local-review.sh`
  taking an unchecked base into `git show`. PR #775, merged as `06b0b19f` (2026-12-06).
- **Live test (2026-12-06, #0-378, run `20261206-184052`, after PR #775 merged as `06b0b19f`; the item readied in PR
  #776, merged as `e4d9edc7`; PR #777, merged as `cbcb8610`), in two parts:** first `/autopilot:ready #0-378` in the
  owner's session, narrowed to postmortem-service's `GeminiClientImpl` (the rest to #0-379): the checker read
  `plugins/autopilot/rules/ready.md`, and its point 3 gave the tests-only item `Risk: low`, the reading rounds 4-5 meant;
  `/autopilot:review 16` on that diff, both reviewers naming `refs/remotes/origin/main:plugins/autopilot/rules/review/
  _common.md` as what they read, the new path, no fallback. Then a new devcontainer session (`claude --settings
  .claude/settings.autopilot.json`), `/autopilot:backlog-autopilot #0-378`: the plan, `implementer-light` (ten tests,
  AC5's empty-body half kept, this Jackson throws), the gate (postmortem-service 146 tests and `shared` 575, 0
  failures, the module's lines 98.5%), five dimensions approving in round 1, nothing for the verifier, acceptance
  (AC1-AC7, ACCEPT) and the shipper, the backlog moved; CI green, the Docker Compose smoke test included. One
  non-blocking finding (SEC-31, existing code: a `GeminiException` message quotes up to 500 characters of the provider's
  body). On the way: `plugin-live.sh` run as `! …` in the session gives `live: false` by design (a `!` command is the
  owner's shell, no tool call, so no hook sees it); the workflow's preflight runs the probe itself. And Claude Code's
  start warns that two deny rules of `settings.autopilot.json` (`Bash(gh pr edit *human:*)`, `Bash(gh pr create
  *human:*)`) read their `*` literally, so they match nothing; the guard `guard-protected-bash.sh` is what refuses a
  `human:` label (#0-210, where the duplicate #0-380 was folded). 4c.2 holds, and with it step 4c: #0-348 is done.

## Step 5: the settings and the install (#0-349)

Decided with the owner on 2026-12-07 (`/research` of #0-349, twice; the second under CLAUDE.md "Simple systems",
written down that day for this): **5a** the generator, a pure equivalence; **5b** a product installs the plugin (a
marketplace with a commit `ref` in its own settings part; replaced: a pinned copy, 5b below and ADR-0070's amendment),
and the plugin's README. Considered and left: fields in
`autopilot.json` and `profile.json` (two schemas and their validator changed for a convenience), a checker of a
copied template (every rule of the assembly coded twice), managed settings in the image (ADR-0064's form: it would
bind the owner's own sessions in that container too), a plugin seeded into the image (for 5b, only if the live run of
step 6 shows the session starting before the plugin is loaded; the preflight refuses then, as it does today).

**5a, the settings generator (2026-12-07):**
- **Done:** `plugins/autopilot/bin/autopilot-settings` (bash and jq) writes `.claude/settings.autopilot.json` from the
  plugin's `settings/core.json` (`{baseBranch}` in the push rules), the profile's `settings.json`, an Edit and a Write
  deny (an Edit deny alone since #0-210) for every entry of the three protected-path lists (`_protected.sh`), a WebFetch allow per `verifierDomains`
  host, the product's `.factory/settings.extra.json` (its own secrets, the owner's admin scripts, the marketplace) and
  the hash `settings-hash.sh` gives; a rule given twice is written once; a missing input, a key an input may not
  hold (each input has a short list: the product's part may add rules, the three limits of `env` and its marketplace,
  never `hooks` nor another variable), or a core without its denies, `dontAsk` or `env`, or a rule that is not a string,
  fails, writing nothing. `--check` compares the JSON (`jq -cS`), not the bytes.
  `--check` (write again, compare) is Factory guards' "Autopilot settings are generated", which replaced
  `check-settings-hash.sh` (a subset of it; the preflight's comparison, ADR-0052, is unchanged). The file's 51 allow and
  89 deny rules are the same sets as the hand-written file's (checked sorted, once); only their order and so the hash
  changed. `check-hook-entries.rb` allows `bin/` and `settings/` at the plugin's root. `test-autopilot-settings.sh`
  (38 cases) is in Factory guards' parallel step.
- **Why:** ADR-0070 decision 4: a plugin cannot ship settings, so the product keeps the file; written by hand, a new
  product would copy 140 rules and keep them in step with its lists by hand (the drift #0-168 and #0-211 record).
- **Not done, and where:** the plugin installed from outside this repository, `enabledPlugins` in the generated file
  and the README (5b); #0-210 (the dead `Write(…)` denies and the label rules: now one line of the generator and one
  of the core; done 2026-12-11), and #0-211 (one list of secret paths for the rules and the hook), its own item (done with #0-167, ADR-0078); the core still
  names `plugins/autopilot/scripts/*` by the path it has in this repository (#0-372 AC6, with 5b).

- **Reviewed:** `/autopilot:review 1267`, one round, no blocking finding: the core's `$comment` described the output, not
  the core; inputs' unknown keys were dropped or copied unseen (now refused, by a list per input); no case for a file
  without its hash. Then an independent review by a second session, with hostile inputs on a copy, which found what the
  panel had not: a core missing `permissions.deny` (or `defaultMode`, or `env`) still wrote a file, exit 0, a session
  with none of the core's denies; values that are not strings passed; the product's `env` could add any variable
  (`GIT_CONFIG_*` would turn a denied `git config` back on); `--check` compared bytes, so another jq's printing would
  fail it. All fixed in the generator, the written file unchanged.

**5b, a product runs a pinned copy of the plugin (2026-12-07; the owner: option V of the `/research`):**
- **Done:** `plugins/autopilot/bin/autopilot-vendor` (bash and git): with the product's `.factory/plugin.pin`
  (`PLUGIN_SOURCE`, an https URL; `PLUGIN_COMMIT`, a full commit id) it fetches that commit into a throwaway bare
  repository and writes its `plugins/autopilot/` into the product (`git archive`: file modes kept, files the source
  dropped gone, the product's marketplace untouched); `--check` compares the committed tree with the pinned one by git
  tree id. A missing or malformed pin, a commit the source lacks or one without the plugin fail, writing nothing; the
  copy is written aside and hashed first, so an archive that is not the pinned tree (a source's `export-ignore`) fails
  and the old copy stays. A product's CI runs the check from its base branch's copy of the script (review round 1:
  the copy a pull request brings could check itself); the hooks' messages name no marketplace of this product.
  `test-autopilot-vendor.sh` (19 cases, local repositories only) is in Factory guards' parallel step; a fetch by commit
  from GitHub gave this repository's tree id (checked once, 2026-12-07). The plugin's `README.md` says how a new product
  starts, its architectural principles' place included (#0-383's second half); `check-hook-entries.rb` allows it at the
  plugin's root.
- **Why:** the marketplace install the plan named would have every hook refuse the plugin (`plugin_root_checked`) and
  every agent miss the plugin's files (114 paths in the product's tree): a pinned copy keeps both, and the code a
  session runs is what the product's pull requests showed (ADR-0070's amendment).
- **Not done, and where:** the marketplace install (step 8, #0-372 AC6); this repository has no pin, being the source;
  the first product with a pin is step 6's (#0-350), whose run is 5b's live test.
- **Live test of 5a (2026-12-08, #0-379, run `20261208-183436`, after PRs #781 and #785; the item readied in PR #784
  and queued in #783; PR #788, merged as `8f29599e`):** a new devcontainer session (`claude --settings
  .claude/settings.autopilot.json`, the settings the generator wrote): the preflight took their hash, and the run went
  from pick to PR on them: the plan, `implementer-light`, the gate (notification-service 442 tests, 0 failures, the
  module's lines 96.1%), five dimensions approving in round 1, nothing for the verifier, acceptance (AC1-AC6) and the
  shipper; CI green, the Docker Compose smoke test included. On the way: the first start stopped at "audit due" (10
  items since 2026-11-11), the preflight's only reason, so the settings' hash had already passed; the audit of
  2026-12-08 ran and was applied (PRs #786, #787) before the run. And a session of the owner's clone ran under the
  autopilot clone's plugin once (the clone had been started on the host, re-registering the marketplace): the guard
  refused every call until `/plugin marketplace update` and a reload, as it should. 5a holds; 5b's live test is step
  6's.

## Step 6: a second repository runs an item through the plugin (#0-350)

Decided with the owner on 2026-12-08 (`/research` of #0-350): a new minimal fixture rather than one of the owner's
repositories (the recent ones build with Gradle, #0-387; the Maven ones are single-module, or Spring Boot 2 on Java 11,
and the profile needs modules in subdirectories and a JaCoCo report per module), public on the owner's account.

**6a-6c, the fixture and its first run (2026-12-08 to 2026-12-09):**
- **Done:** `lukaszplawiak/autopilot-fixture-spring`: Maven, `core` (the shared module, plain Java) and `api` (Spring
  Boot 3.5.16, `POST /quotes`), Java 21, JaCoCo's report and check per module; the product files of the plugin's
  README; the plugin as a pinned copy of this repository at `c599f13b` (`autopilot-vendor`), its own marketplace,
  the settings generated; CI building, checking the copy with the base branch's script and the settings (6a, `ef035f1`).
  The devcontainer copied without `task.json`, its own Claude volume; `repository-settings/repository.json`; the
  secret scan and the git hooks; the autopilot's labels; the bot as a collaborator (6b, `3d6d50c`, `ac17558`). Then,
  in the fixture's own sessions: `/autopilot:ready #0-1` (its PR #1, by the bot), and the run `20261209-172937` on
  #0-1, a discount outside 0 to 100 percent: pick to PR, `implementer-light`, the gate (core 10 tests, api 5),
  five dimensions approving in round 1, acceptance (AC1-AC6), CI green; its PR #2, merged as `45f4943a`. It shipped
  as needs-decision on one claim, Spring's handler catching the domain's exception, which the reviewers' calibration
  of 2026-12-08 (R-2026-12-08-02, modified) keeps unverified as a framework behaviour: the owner read the tests that
  assert it and merged. So 5b is live-tested too: a product runs the plugin from a pinned copy.
- **What the first product found** (each recorded where it is fixed):
  - `.factory/autopilot.json` refuses a `$comment` (the plugin's README says so now);
  - the plugin reads product files its README did not name: `.devcontainer/claude-code.pin`,
    `.github/repository-settings/repository.json`, the secret scan and what it calls, `.githooks/*`, the labels, and a
    bot whose token reaches the repository (the README's step 10 now);
  - `secret-scan.sh`, added to a repository whole, failed its own rule on one of its messages (an allow marker
    written without its colon, older than the rule here, so harmless in this repository's history): fixed in the
    fixture; here with its copy in `profitbuild/factory` (#0-268), #0-372 AC8;
  - the skills `ready` and `plan-backlog` end with `/myship`, this product's own skill, and the factory's commits are
    scoped `factory`, this product's word (#0-372 AC7; the README's step 11 says how a product ships meanwhile). (Since #0-397 they end with
    `/autopilot:ship`, the plugin's.)
- **Why:** ADR-0070 step 6, the plugin's neutrality proven outside the repository it is made in, before step 8 moves it.
- **Not done, and where:** a Gradle product (#0-387); the plugin installed from a marketplace (step 8, #0-372 AC6).
- **The fixture's pin, 2026-12-31 (#0-397 AC7):** `13ca70a` of `profitbuild/factory`, from `c599f13b` of this repository
  (its PR #3, shipped there by `/autopilot:ship`); its settings generated again, and its `CLAUDE.md` names the owner's
  branch prefixes, which that skill reads. No run of the autopilot on it: that waits for the fixture's token (#0-405).

**#0-372 part a, after step 6 (2026-12-09):**
- **Done:** what broke another product's run, from the fixture's findings: the shell-write guard's paths written by
  the generator from the product's lists (AC1, the owner's option 1: the copy stays static, `--check` holds it), the
  labels from the configuration (AC4), the base branch as `refs/remotes/origin/HEAD` in the skills and reviewers and
  `protectedPaths.file` fixed to its one path (AC6), the owner's ship step named by the product's `CLAUDE.md` and the
  factory's commits scoped `autopilot` (AC7); ADR-0070 amended.
- **Why first:** step 7 (#0-333, a second stack) and step 8 would hit each of them; the fixes follow precedents
  already in the code (`base_config`, the generated denies, `origin/HEAD`).
- **Not done, and where:** the text and the neutrality check over `hooks/` and `scripts/` (#0-372 part b); the
  plugin's paths, a product's calibration and the secret scan's copy (#0-351 AC4–AC6). The fixture takes part a at its
  next pin bump, with a line in its `CLAUDE.md` that it has no ship command.

**#0-372 part b1 (2026-12-11):**
- **Done:** the plugin's code names no stack: 57 findings on 33 lines of comments and messages in its hooks, scripts and generator
  (`run-tests.sh`'s "no module changed", `foreground-bash.sh`'s hint to narrow a test run as the product's `CLAUDE.md`
  says) (AC2); `check-plugin-neutral.rb` reads `hooks`, `scripts`, `bin`, `settings` and `schemas` too, with
  `test-hooks.sh`'s fixtures the named exception (AC3); the stack's words are the profile's (`stackWords` in
  `profile.json`, its schema and the configuration check), and a verifier host is taken out without the rest of its
  URL, which showed `verifier.md` naming a registry's file, and the command-list markers in one file,
  `.github/scripts/command-list.rb`, which both checks load (AC5); a configured label name may not start with `human:`
  or hold a comma (AC10).
- **Why:** step 8 moves the plugin; a second profile (step 7, #0-387) brings its own words.
- **Not done, and where:** the shell write read as words (AC9, part b2, with #0-354).

**#0-372 part b2, with #0-354 (2026-12-12, PR #799):**
- **Done:** the shell guard reads a path write as words (AC9): `git_path_unsafe` (was `git_runtime_unsafe`) resolves
  each path of `git add|rm|mv|checkout|restore` and `mkdir` and compares it with `env.FACTORY_PROTECTED_ENTRIES`, a
  third generated field; for a write that changes the tree, an ancestor too (`git mv x plugins`, #0-354);
  `redirect_unsafe` refuses every output redirection to a file, `tee` and git's `--output`; a command over lines
  passes only as one command with its newlines in quotes. Four review rounds and the challenge closed five ways past
  it (ANSI-C quoting, `>&1name`, an abbreviated `--pathspec-from-file`, a comment hiding a redirect, a backslash in
  git's pathspec); ADR-0070 amended; #0-372 and #0-354 closed.
- **Why:** part a's review took three rounds of shell spellings; text cannot be told from a path, words can.
- **Not done, and where:** a new branch from an old commit and `--orphan` swap or empty the live hooks (#0-391; closed
  2026-12-13, PR #804).

## Step 8: the plugin in profitbuild/factory (#0-351)

The `/research` of 2026-12-12 (the owner: as recommended, option C): the plugin's source, marketplace and CI move to
`profitbuild/factory`, and this product runs a pinned copy (`autopilot-vendor`), as the fixture of step 6 does; the
install from a `github` marketplace, which takes the copy out of the tree, is #0-392. In three pull requests:

**8.0, AC7 (2026-12-12, PR #800):**
- **Done:** `hooks/test-hooks.sh` builds its own product (`fixture_config`, `fixture_protected_list`) and runs the
  plugin's generator in it, so it reads no file outside the plugin; it passes from a copy of the plugin with no
  product around it.
- **Why:** 8a runs the plugin's tests in `profitbuild/factory`'s CI, which has no product.
- **Not done, and where:** 8a (AC1, the move), 8b (AC2, AC3, AC5, AC6 and the plugin's checks moved); #0-392 (AC4, AC8; AC8 is
  #0-395's since 2026-12-13).

**8a (2026-12-12):**
- **Done:** factory PR #32, `plugins/autopilot/` as this repository's at `61bcf4e0` (the same git tree, `a02f1483`), its
  `.claude-plugin/marketplace.json` (the dispatcher's plugin at the root, the autopilot at `./plugins/autopilot`) and
  the texts that said where the plugin lives, merged as `91f3ba72`; factory PR #33, the owner's, `test-hooks.sh` a
  step of the required `Test` (41 s, 990 cases), merged as `cdbe1cdc` (AC1). Code by the app's session in the
  container, from a patch made on the host; the workflow by the owner on the host's clone (factory's CONTRIBUTING).
- **Why:** the plugin's source, marketplace and CI where it is made, before this product pins it.
- **Not done, and where:** the plugin's other tests (#0-393, done 2026-12-13: below).

**8b (2026-12-12):**
- **Done:** factory PR #34 (merged as `d41de7ec`) and #35 (`af33d40b`, its six backlog references made neutral: this
  product's `check-plugin-neutral.rb` refused the product's name in them): a product's calibration for every review dimension is its own
  `.ai/rules/review/_calibration.md`, read from the base, and `/autopilot:apply-audit` changes nothing in a product's
  pinned copy (AC5); the secret scan's warning no longer names the marker bare (AC6). Here: `.factory/plugin.pin`
  names `af33d40b`, `plugins/autopilot/` is its copy (`autopilot-vendor`, tree `2425bc59`) and Factory guards checks
  both from the base's scripts (`check-plugin-pin.sh`: factory's URL once and a commit on the first-parent line of
  its main, so not a pull request's commit before its review's fixes; `autopilot-vendor --check`: the copy); `_calibration.md` holds the line `_common.md` held; the same scan fix and its test; the
  adapter unchanged (AC3); ADR-0070 amended; #0-351 closed.
- **Why:** option C of the `/research` of 2026-12-12: a pinned copy keeps every path of the plugin, and the guard
  that refuses a plugin outside the tree, as they are.
- **Not done, and where:** the install from the marketplace (#0-392, with #0-391's gap, closed
  2026-12-13 by PR #804); the plugin's other tests in
  factory (#0-393, with what 8b left of the reviews of factory PRs #32 and #33: AC4); the core rules' calibration
  (#0-394, with `review/factory.md`'s and the review agents' mention of `_calibration.md`); `apply-audit`'s intro still says it "changes agents and
  rules" (factory, with #0-394).

## After step 8: the plugin's tests in profitbuild/factory (#0-393)

**Step 1 (2026-12-13), the tests of its code:**
- **Done:** fifteen shell tests and the workflow's, about 5900 lines, moved from `.github/scripts/` to the plugin's
  `tests/`, with `check-gate-answers.mjs` and the item lock's cases. `tests/_product.sh` makes up the product they run
  against (its configuration and list were `test-hooks.sh`'s), and `tests/run.sh` runs every one, found by name.
  `factory`'s CI runs it in `Test` and, as an ordinary user, in `Test (git 2.43)`. Here Factory guards runs none of them
  but `test-changed-paths.sh`, given `check-factory-guards.sh` to compare with, and Lint Workflows `test-run-tests.sh`,
  given the dispatcher's version the VM runs.
- **Why:** a change of the plugin was tested only once a product moved its pin, after its merge there: factory PR #34
  needed #35 for what this repository's CI alone saw.
- **Measured before:** 15 of the 16 passed unchanged in a repository with none of this product's files but a made-up
  configuration; the last needed the work templates. After: the same cases pass, but the six that compare with
  `check-factory-guards.sh`, which run here.
- **The pin** names the merge of factory's pull request that runs `tests/run.sh` in its CI (`ci.yml`), not the one that
  moved the files: at that one the moved tests had run in neither CI (the review of factory PR #39, round 1).
- **Left for step 2:** the checks of the plugin's structure and AC3: they needed Ruby in `factory`'s CI.

**Step 2 (2026-12-13), the checks of its structure:**
- **Done:** `check-hook-entries.rb`, `check-agent-commands.rb`, `check-plugin-neutral.rb`, their helper and their cases moved to
  the plugin's `checks/`, and `checks/run.sh` runs every case file, the first case of each on the whole made-up product.
  `factory`'s CI runs it in `Test`, on a pinned Ruby (copies of `.ruby-version` and `setup-ruby`, compared from here).
  Factory guards runs the first two on this product, from the pinned copy. Gone here: their cases, the selector of #0-241
  with its test, and the one exemption of `test-scripts-exempt.txt`.
- **Changed on the way:** the marketplace's name is read from the product's manifest (it was this product's, a constant);
  the two checks that failed with an exception where no locale is set read UTF-8; the neutrality check reads the README
  and the manifest (AC3), where AC4's references, in one exact form, and a profile's name pass.
- **Measured:** nine ways to break the plugin (a hook without `onFailure`, a reviewer with the web, a pipe in a command
  list, `rm` allowed, a domain word in a script, the product's name in the README, a skill with WebFetch, an unknown
  directory, the cases deleted) each fail `checks/run.sh`; about half a minute on ten processors.
- **Claude Code's own `claude plugin validate`** (2.1.346) is no substitute: it passed a hook without `onFailure: "block"`,
  most guards removed, a reviewer with the web and a frontmatter that is no YAML.
- **After the review of factory PR #42:** a check without its cases fails `checks/run.sh`; one runner behind both `run.sh`;
  one way to print a finding; the base branch and the secret scan's place read from the product's configuration.
- **After the independent review:** a case of `test-agent-commands.sh` changed a skill of this product that the made-up one
  has not, so its setup failed and the case passed testing nothing: it writes the skill itself now, and a setup that fails
  fails the file. The runner and the rule that a check has a file of cases have cases (`tests/test-runners.sh`).
- **Not done, and where (#0-333, its last paragraph):** what `check-agent-commands.rb` still takes from this product: the
  exemption of `./mvnw`, the shipper's `main`, no place for a product's own allow rules.

## After step 8: the autopilot's own GitHub App (#0-330)

**Three pull requests (2026-12-13 to 2026-12-15):**
- **Done:** the app `profitbuild-autopilot` and the ruleset `factory` naming it (PR #813); in `factory` (PR #43) its token
  from `dev-token.mjs --app autopilot`, the preflight's refusals (a token not an installation's or reaching a second
  repository, a login `gh` keeps, no stop issue visible in any state) and the shipper's type from **Type:**; here the pin
  at its merge, the devcontainer mounting the token read-only at `/run/factory-token` with no `gh` login, the app's bot
  as the identity, `factory` as every Type's branch prefix, and two checks: no mount of a key's directory or of `gh`'s
  login (`check-autopilot-config.sh`), the app's permissions equal on both sides (`check-factory-copies.rb`, AC6).
- **Why:** the bot's classic PAT lay in the container for 90 days and reached the owner's branches; the app's token lives
  an hour and pushes `factory/**` alone.
- **Measured:** the app's token answered 27 read questions as the owner's login did; it pushed a `factory/**` branch and
  was refused a `fix/` branch and a tag (PR #815); a real classic PAT gets HTTP 403 from `installation/repositories`
  (2026-12-15), so the preflight refuses it. The first probe of writing pushed as the owner through the Mac's keychain
  and left the tag `0-330-write-probe` for good (ADR-0034, "Amendment (#0-330)").
- **Changed on the way:** builder-app was the first choice and was dropped: its token gets an empty list of stop issues
  and no error. A renewal of the token after the Mac slept came late (one timer of 50 minutes); `--watch` now looks at
  the clock every minute.
- **Done after them:** AC2, a run on the new token (PR #826, 2026-12-21, opened by the app, its CI green, merged by the
  owner); AC5, the bot's PAT revoked and its Write removed (2026-12-31).
- **Not done, and where:** the review's notes on `factory` PR #43: #0-404 (the
  Type to commit-type table as prose, and three small texts), #0-211 (the secret paths kept twice, and matched before
  quote removal; done, profitbuild/factory#84, below); the fixture product, #0-405; Docker's reach to the token, #0-116.
  Done since, by #0-373 (profitbuild/factory#73): an empty answer of the CI read stops the preflight unless the workflow
  shows a run of some branch, and FAC-A01 covers a hand copy of `factory`'s scripts.

## After step 8: the shell guards read words (#0-167, #0-211)

- **Done:** in `factory` (PR #84) both Bash guards read a command's words, one plain command per call, and the guard's
  pattern of the secret files is written from the `Read(...)` denies; here the pin at its merge, the settings written
  again, and `check-protected-paths.sh` with the new pattern and two commands that must pass (ADR-0078).
- **Why:** the guards matched text, so a quoted path or a git form no list named reached a secret file, and the files were
  named in two lists that had drifted.
- **Changed on the way:** the first independent review found `git diff` of a blob, after three clean rounds of the panel.
- **Not done, and where:** a check that no skill pre-approves a git command with a wildcard, #0-431; code the build runs,
  #0-116; the time of a command of many words, #0-430; that Claude Code runs a hook in the shell's current directory, on
  which the refusal outside the repository's root rests, is to be seen in the first autopilot session on this pin.

## After step 8: the install from a marketplace (#0-392), deferred

**Spike #0-392 AC1 (2026-12-13; the devcontainer of the fixture's run clone, Claude Code 2.1.328, the pin; `claude -p
--permission-mode dontAsk --settings <file>` and interactive sessions; a minimal plugin `spike` in a scratch git
repository under `/tmp`, laid out as `profitbuild/factory`, loaded by `file://`; its registrations removed after):** can
an agent run a script of a plugin installed from a marketplace, outside the product's tree? **Yes, on conditions.**
- **The rule.** A workflow's plugin agent ran `${CLAUDE_PLUGIN_ROOT}/scripts/<script>` under an allow rule with the
  script's full path, and under `Bash(<root>/scripts/*)`; with no rule, or one naming another commit's directory, every
  call was denied. So Claude Code does not refuse an absolute path whatever a rule says (the comment of #0-207 in
  `factory-guards.yml`). `Bash(<root>/scripts/*)` refused `bash <script>`, `scripts/../other/<script>` and
  `<script> && <other>`. A rule starting with `~` matched nothing; one starting with `*` let `bash` and `..` through.
- **The place.** `~/.claude/plugins/cache/<marketplace>/<plugin>/<version>`, the version being the commit's first 12
  characters when the manifest has no `version`; for a `git-subdir` source, `-` and 8 characters follow (the first 8 of
  the SHA-256 of `plugins/spike`, the path). It is known before a session and changes with the pin.
- **The pin.** Two forms hold a commit: the marketplace's `git` source with a full id in `ref`, and the plugin's
  `git-subdir` source with `sha`, in a marketplace the product owns. Two products with different commits each ran their
  own, in turn, in both forms (with `CLAUDE_CODE_SYNC_PLUGIN_INSTALL=1`).
- **A moved pin is not applied by itself.** The first session after the move had no plugin, and so no hooks; the next
  ones ran the old commit without a word. `claude plugin update` applied it. `CLAUDE_CODE_SYNC_PLUGIN_INSTALL=1` did
  when it was set in the first session after the move; in the `git-subdir` form it did not once a plain session had run.
- **A manifest `version` breaks the pin:** two commits with `0.1.0` shared one cache directory, the old code ran, and
  `plugin update` said "already at the latest version". `autopilot` has `0.1.0` today: harmless for a copy, it must go
  before any install.
- **It fails open.** A commit that does not exist gave a session without the plugin, exit 0. The session that installs
  the plugin runs without its hooks, in `-p` and interactive, 40 seconds after its start too (4a.2a saw them in a first
  interactive session, with a directory marketplace). Installed by the CLI first, they were live in the first session.
- **Reading.** An agent and a skill read the plugin's files with `Read` allowed, or `Read(~/.claude/plugins/cache/
  <marketplace>/**)`; denied without. `${CLAUDE_PLUGIN_ROOT}` resolves in a skill's body and in its `allowed-tools`.
- **Writing.** With `core.json`'s kind of allow list (bare `Edit` and `Write`), Edit, Write and a redirection into the
  cache were denied even without a deny rule. `git diff --output=` and `git log --output=` wrote there, also under
  `Edit(~/.claude/plugins/**)`; `Bash(git * --output*)` closed it (`guard-protected-bash.sh` refuses it already).
- **What proves the version.** A hook gets `CLAUDE_PLUGIN_ROOT` and no commit; `installed_plugins.json` has
  `gitCommitSha` after a CLI install or update, not after a session's own install of a `git-subdir` source. Neither
  sees a changed file, and `plugin update` does not repair one. The git tree id of the directory (without `.in_use` and
  `.orphaned_at`) equals the commit's `<commit>:plugins/<name>`, and differs after one edit.
- **Not checked:** a `github` source over the network, two sessions at once, `autopilot` itself, a write by code that
  `./mvnw` runs (no permission rule sees it, #0-116), a change of `~/.claude/settings.json`, where CI and the gate
  would take the scripts from.

**Decided (the owner, 2026-12-13): deferred, the pinned copy stays.** The install fails open and the copy fails closed in
CI; #0-391, the main reason for the install, is closed without it. What would bring it back, and what it then needs, is
in the item; #0-395 (a product's start) is built for the copy.
