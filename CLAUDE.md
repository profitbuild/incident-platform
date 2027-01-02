# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

<!-- agent-editable:start commands — the implementer may correct this block when a command changes; everything outside agent-editable blocks is human-owned (CODEOWNERS) -->

```bash
# The whole docker-compose stack: infrastructure, monitoring, the log pipeline (Loki, Alloy, a Docker socket proxy)
# and the services — needs docker/.env with the three passwords (see below). It builds the jars first
# (`make build`): the images only package <service>/target/*.jar and compile nothing (backlog #0-141, ADR-0030)
make dev-up                 # start        make dev-down   # stop
make dev-reset              # stop + wipe volumes (clean DB)

# Build / test
./mvnw clean install -DskipTests        # full build; required after changing `shared`
./mvnw test -pl incident-service        # one module
./mvnw test -pl incident-service -am -Dtest=IncidentFsmTest    # one class (-am: `shared` from the branch, not ~/.m2, backlog #0-222)
./mvnw test -pl incident-service -am -Dtest=IncidentFsmTest#methodName
./mvnw verify -pl shared,service-parent,auth-service,ingestion-service,incident-service,notification-service,escalation-service,postmortem-service,oncall-service
                                        # what CI runs (tests + JaCoCo)

# Run a service locally (needs `make dev-up` and application-local.yml first)
./mvnw spring-boot:run -pl incident-service -Dspring-boot.run.profiles=local
make run-incident           # same thing; run-ingestion / run-escalation / run-notification / run-postmortem also exist
                            # (no run-auth or run-oncall target — use ./mvnw spring-boot:run -pl <service> ...)

# Validate k8s manifests the way CI does: the Kubernetes version and the schemas' commit are read from the
# validate-k8s-manifests job's `env` in ci.yml (backlog #0-76; without them kubeconform validates against
# the newest Kubernetes, from a moving branch); CI renders with kubectl at that same version
kubectl kustomize k8s/overlays/dev | kubeconform -strict -summary \
  -kubernetes-version "$(sed -n 's/^ *KUBERNETES_VERSION: *//p' .github/workflows/ci.yml)" \
  -schema-location "$(sed -n 's/^ *KUBECONFORM_SCHEMA_LOCATION: *//p' .github/workflows/ci.yml)" -

# CI's Lint Workflows and Factory guards jobs on the working tree, in Docker (backlog #0-166): the workflows' own steps,
# on the Ruby of .ruby-version, the linters at ci.yml's pins (x86_64, run through emulation on an arm64 Mac), the rest native; one line per step, every
# step runs after a failure; --job lint-workflows|factory-guards, --step <text> (repeatable), --rebuild. The steps that
# need a GitHub token (check-pinned-tools.sh, repository-settings.rb check) are skipped: run them as below
.github/scripts/ci-local.sh
# Lint the workflows and scripts the way CI's lint-workflows job does (backlog #0-146, #0-147, #0-149): it matches CI
# only with the actionlint, shellcheck and zizmor versions that job pins; the first line prints them next to the ones on your PATH
grep -E '^ *(ACTIONLINT|SHELLCHECK|ZIZMOR)_VERSION:' .github/workflows/ci.yml; actionlint -version | head -1; shellcheck --version | sed -n 2p; zizmor --version
actionlint -shellcheck="$(command -v shellcheck)"; zizmor --offline --persona regular .
# shellcheck of every tracked .sh file and the composite actions' steps (new files count once `git add -N`), and no download
# outside install-pinned-tool.sh; a meant finding is disabled at its line with its reason, never by a .shellcheckrc;
# and every step that runs Ruby or Node comes after .github/actions/setup-ruby or setup-node, CI's pinned versions (backlog #0-166,
# ADR-0040; #0-163, ADR-0043);
# the .rb checks need the Ruby of .ruby-version on the host (rbenv/asdf/chruby read it; the macOS system Ruby is not supported)
ruby .github/scripts/check-shell.rb "$(command -v shellcheck)"; ruby .github/scripts/check-downloads.rb; ruby .github/scripts/check-runtime-setup.rb
# profitbuild/factory's copies of this repository's pins, scripts and denies against a clone of it (backlog #0-268,
# ADR-0061): as a push, so differences are warnings; CI fails a pull request only on a difference it brings
.github/scripts/test-check-factory-copies.sh; d=$(mktemp -d) && git clone -q --depth 1 https://github.com/profitbuild/factory.git "$d" && ruby .github/scripts/check-factory-copies.rb "$d"
# The test gate's answers against factory's own checkGateAnswer at the adapter's factoryVersion (backlog #0-280,
# ADR-0061 amended), and that version's expected Claude Code against .devcontainer/claude-code.pin (#0-301 AC6), as
# Lint Workflows runs them: the tag fetched and held to FACTORY_COMMIT first, by #0-278's step
.github/scripts/ci-local.sh --job lint-workflows --step "The adapter keeps" --step "The pinned factory expects" \
  --step "The test gate's answers"
# The autopilot plugin's own tests (its hooks, scripts and workflow, against a product they make up): profitbuild/factory's
# CI runs them on every change of the plugin, so CI here does not (backlog #0-393); needs git, jq, python3 and node
plugins/autopilot/tests/run.sh
# The approved queue as it stands (backlog #0-403): the next n open groups (default 1) of .ai/plan/queue.md on
# origin/main, each row done, in progress (a /0-N- branch, a profitbuild/factory pull request whose title names
# "backlog #0-N", or a clone beside this one whose branch names it; the directory too, which only an old clone named
# after its item does, #0-422), can start or waits, with
# why; a warning when two rows would write one file (a reason to look, not a ban). No model, writes
# nothing (`git fetch` first); the owner's command, typed with `!` in a session
plugins/autopilot/bin/autopilot-backlog [n]
# The checks of the plugin's structure, on the Ruby of .ruby-version (backlog #0-393 step 2): its hooks' wiring and every
# agent's guard, and its agents' commands, against this product's settings, as Factory guards runs them; their own cases,
# and that the plugin's text names no product (#0-348), run in profitbuild/factory's CI (checks/run.sh)
ruby plugins/autopilot/checks/check-hook-entries.rb; ruby plugins/autopilot/checks/check-agent-commands.rb
plugins/autopilot/checks/run.sh
# Secrets in the commits a branch adds, the way CI's secret-scan job does (backlog #0-109, ADR-0036): betterleaks at the
# BETTERLEAKS_VERSION in ci.yml (another version is refused); a line that holds no secret takes `gitleaks:allow: <reason>`.
# The commits' messages are scanned too, where no marker counts; `--text < <file>` scans a pull request's title and body (#0-436)
.github/scripts/secret-scan-local.sh "$(git merge-base origin/main HEAD)" HEAD
# The same scan before every commit (staged change) and push of this clone: on in the devcontainer, opt-in on a host
# (backlog #0-156, ADR-0075): two wrappers in .git/hooks, never `core.hooksPath .githooks` (it would run any hook a
# checked-out tree holds)
.github/scripts/install-git-hooks.sh
# The autopilot session's settings are generated (backlog #0-349): after changing an input (the plugin's
# settings/core.json, the profile's settings.json, .ai/rules/protected-paths.md, .factory/autopilot.json,
# .factory/settings.extra.json) or .claude/settings.json, write .claude/settings.autopilot.json; Factory guards runs --check
plugins/autopilot/bin/autopilot-settings
# The autopilot plugin is a copy of profitbuild/factory's at the commit .factory/plugin.pin names (backlog #0-351):
# run from main's copy of the scripts, as Factory guards does: the pin names factory's own URL and a state of its main
# (a commit on its first-parent line), and the copy is that commit's; `plugins/autopilot/bin/autopilot-vendor` (no
# option) rewrites the copy after a pin's move
git show origin/main:.github/scripts/check-plugin-pin.sh | bash -s -- .factory/plugin.pin https://github.com/profitbuild/factory.git
git show origin/main:plugins/autopilot/bin/autopilot-vendor | bash -s -- --check
# Every CI tool pin (`# renovate:` + *_VERSION + *_SHA256) against its publisher (ADR-0033); needs gh and jq, and gpg for Snyk's
.github/scripts/check-pinned-tools.sh
# GitHub's ruleset of main, environments, repository settings, admins and secrets against .github/repository-settings/,
# and every secret a job reads inside an environment that holds it (backlog #0-113, #0-154, ADR-0034, ADR-0035);
# with the owner's token it also compares what CI cannot see; `plan`, then `apply`, after changing a file (the owner's own
# commands: sessions are denied them)
ruby .github/scripts/repository-settings.rb check
```

`make test-unit` (`-Dgroups="unit"`) is in the Makefile but no test carries a JUnit `unit` tag — it runs nothing. Use `./mvnw test`.

**A test run in an autopilot session** (`dontAsk`; the plugin's agents name no product and read how to test here,
backlog #0-348): `./mvnw -q test -pl <module> -am -Dtest=<Class>`, or `./mvnw -q verify -pl <module> -am`, one command
as it is. Its output reaches the agent whole, a failing test's message included; for more, Read
`<module>/target/surefire-reports/<Class>.txt`. Never pipe or redirect Maven's output to cut it. Keep `-am`: without
it Maven takes `shared` from `~/.m2`, where the devcontainer has none and the owner's machine may hold an older one than
the branch (backlog #0-222). Under `-q` a passing run prints nothing; a misspelt class in a service fails, but in
`shared` (`-pl shared`) it runs no test and also prints nothing, so there check that its report file exists. What
a session may never do (skip the tests, add a build repository, plugin or dependency, edit an applied migration) is in
`plugins/autopilot/rules/implementation.md`, which no agent edits.
<!-- agent-editable:end commands -->

### Local run prerequisite

Every service needs `src/main/resources/application-local.yml` (gitignored, never committed). At minimum `jwt.secret` (≥64 chars — services refuse to start without it). auth-service also needs `mfa.encryption-key` and `slack.encryption-key` (two separate 32-byte keys), postmortem-service `gemini.api-key`, incident-service `websocket.allowed-origins`. Full templates in README "Step 2". Use ASCII hyphens only in these files — em dashes break Spring Boot's YAML loading.

`make dev-up` (and every `docker compose` command) also needs `docker/.env`: `cp docker/.env.example docker/.env`. `DB_PASSWORD` and `POSTGRES_ADMIN_PASSWORD` are required — compose refuses to start without them (backlog #0-78) — and so is `GRAFANA_ADMIN_PASSWORD`, empty in the template on purpose: Grafana reads every tenant's logs, listens on `127.0.0.1` only, and its password applies to a new `grafana_data` volume only (#0-94 step 2). A service run with `spring-boot:run` doesn't read that file: the six services with a database need `spring.datasource.password` in `application-local.yml` (or an exported `DB_PASSWORD`) — `application.yml` has no default (backlog #0-66), and a missing one shows up as `password authentication failed`, not as a placeholder error.

## Architecture

Maven multi-module: `shared` (library) + `service-parent` (POM-only) + 7 runnable Spring Boot services. Java 21, virtual threads enabled.

| Service | API | Mgmt | Role |
|---|---|---|---|
| auth-service | 8087 | 8097 | users, teams, API keys, MFA, integrations, tenant provisioning (modular monolith) |
| ingestion-service | 8081 | 8091 | alert normalization, Redis dedup, bucket4j rate limiting, Integration API key auth |
| incident-service | 8082 | 8092 | incident FSM, CQRS, WebSocket, central audit consumer |
| notification-service | 8083 | 8093 | Slack / email / SMS channels |
| escalation-service | 8084 | 8094 | `@Scheduled` + ShedLock escalation chain |
| postmortem-service | 8085 | 8095 | Gemini-generated postmortems |
| oncall-service | 8086 | 8096 | on-call schedules |

Event flow: `alerts.raw`/`alerts.resolved` (ingestion → incident) → `incidents.lifecycle` (incident → notification, escalation, postmortem; ingestion-service consumes nothing; escalation-service also publishes `IncidentEscalatedEvent` back onto it, which incident-service's `IncidentEscalationEventConsumer` reads to update `escalationLevel`) ; every service produces to `audit.events`, consumed only by incident-service's `AuditEventConsumer`. Each service that dead-letters has its own topic (`alerts.dead-letter`, `incidents.dead-letter`, `escalation.dead-letter`, `notification.dead-letter`, `postmortem.dead-letter`).

Details of `shared`, persistence and the decided patterns: `.ai/context/architecture.md`. Tenant
isolation and authentication: `.ai/context/security.md`. CI rules ("CI gotchas"): `.ai/context/infrastructure.md`.
Which service owns what: `.ai/context/project.md` ("Service Map").

## Invariants: the short version

Each line is a rule that has been broken before. The full rules, and why, are in the file named after
it — read that file before changing code in its area (`.ai/README.md` has the reading order per task).

- **A tenant comes from authentication**, travels in the data, and is never taken from a request body or
  an unsigned header. Every query is tenant-scoped. → `.ai/context/security.md`
- **Kafka**: send only through `TenantRecords.forTenant`; resolve the tenant **per record** with
  `TenantKafkaRecordResolver`; clear `TenantContext` in `finally`; acknowledge only once processed or
  dead-lettered (`DeadLetterPublisher.deadLetterThenAcknowledge`). → `security.md`, `architecture.md`
- **Async** work goes through `TenantAwareTaskDecorator`, never a plain executor. → `security.md`
- **Service-to-service HTTP**: `ServiceTokenProvider.getToken(tenantId, ServiceNames.<TARGET>)`, a
  connect/read timeout, and a fail-open fallback calls `ClientFallbackMetrics.record`. → `security.md`
- **A forked `SecurityFilterChain`** re-wires CORS and `PUBLIC_PATHS`, adds `ApiKeyAuthFilter` itself, and
  ends in `authenticatedExceptPurposeTokens()`. Prefer extending the shared chain. → `architecture.md`
- **Tenant content reaches only members of that tenant**; no platform-wide destination. → `security.md`
- **Changing `shared` changes all 7 services.** → `architecture.md`
- **Migrations**: number after the highest `V<n>` of that service only; `ddl-auto` is `validate`; no
  superuser rights; never edit a migration that is already on `main`. → `architecture.md`
- **Decided patterns**: outbox for `incidents.lifecycle` and audit events, ShedLock on every
  `@Scheduled` job that changes shared state (a per-replica job says why in its Javadoc), `@Version Long`
  left uninitialised, `clearAutomatically` always with `flushAutomatically`, deadline-bounded retries.
  → `architecture.md`, `.ai/decisions/`
- **Nothing under `src/main/resources`** carries a Spring profile or a literal secret. → `infrastructure.md`
- **Logs** are one ECS JSON object per line, set by `shared` (`StructuredLoggingDefaults`); nothing deployed
  changes the format, and no log line carries a token, secret, password, key or raw payload. → CLAUDE.md
  "Conventions" (Logs)
- **Before proposing an alternative** (Spring State Machine, Kafka Streams, full CQRS, RS256/Keycloak),
  read README "Design Decisions": they were rejected on purpose.

## AI factory

Work from `BACKLOG.md` can run unattended through the autopilot (`/autopilot:backlog-autopilot`, a dynamic
workflow in `plugins/autopilot/workflows/`), in the order of the approved queue `.ai/plan/queue.md`
(`/autopilot:plan-backlog` proposes it). Its agents, rules and limits are described in `.ai/README.md` and
`docs/ai-factory.md`. Four things matter in any session:

- `.ai/rules/` and `.ai/plan/` are human-owned: agents read them and never edit them (the planner only
  proposes, in a PR). Changes to them, to `.claude/` and to `.github/` go through the owner
  (CODEOWNERS; `/autopilot:apply-audit` for audit recommendations). The full list of paths no agent writes is
  `.ai/rules/protected-paths.md`; an item whose `**Touches:**` names one never reaches the autopilot.
- The factory is migrating to ADR-0055's target one step at a time (ADR-0063's M1–M12): `.ai/context/migration.md` maps
  each step to its backlog items and its plan file (`.ai/context/migration/m<N>.md`). Read it before any migration work;
  a PR that changes a step's items updates it and the step's file.
- The "Working style" below is for interactive sessions with the owner. An agent of the factory cannot ask:
  it follows its own definition (decide and record a reversible choice in an ADR, stop the item as BLOCKED on an
  irreversible or ambiguous one). That definition is the `autopilot` plugin's (`plugins/autopilot/agents/`, run as
  `autopilot:<agent>`; ADR-0070, `.ai/context/migration/plugin.md`, step 4b.1), or `factory`'s plugin's
  (`factory:<agent>`, ADR-0060 D5) on the dispatcher's path, which reads this product as below.
- What an earlier run or session wrote (`.ai/work/<item>/`, a BLOCKED item's status, a draft PR) says what was true
  then. Before you report it as the current state or build on it, check it against the code, the latest gate's artifact
  or the run's record, and say when it is stale (backlog #0-257: a session told the owner to resolve a cause that was
  already fixed).

### This product, for the factory's agents (`factory:*`)

The plugin's agents name no product (backlog #0-299); they read this file first, then the files below, at their
source. This part says where things are, not what they say. The task names the item and its own files.
- **The item:** its section in `BACKLOG.md` (until the queue moves to GitHub Issues, M5).
- **A task's record:** `.ai/work/<item>/`, each file from its template in `.ai/work/_template/`.
- **An ADR:** the procedure of `plugins/autopilot/skills/write-adr/SKILL.md`, read as a document and followed step by step (a
  plugin agent does not load it as a skill).
- **The rules your role reads:** `.ai/README.md` "Step 4", the row of your role (architect, implementer); for
  planning also `.ai/context/project.md` and the ADRs of the areas touched.
- **What stops an item, and what no agent writes:** `plugins/autopilot/rules/ready.md` (point 3), `plugins/autopilot/rules/implementation.md`
  and `.ai/rules/protected-paths.md`.
- **Commands:** the "Commands" block of this file. **The gate:** the `gate` of `.factory/adapter.json`.
- **The owner's ship step:** `/autopilot:ship`, the plugin's, the step after a review (backlog #0-397; `/myship` until
  then).
- **Commits:** on the dispatcher's path the dispatcher commits, from your answer's `commitMessage` (M2.4); you do not
  commit, whatever a rule file written for the old path says.

### The factory's general words, in this product (`autopilot:*` and `factory:*`)

The plugin's agents and rules name no product (backlog #0-348), so they speak in general words; this is what each is
here, for every agent of either plugin and for whoever readies an item:
- a **customer** is a tenant; a customer's data and content are its tenant id (a slug, `TenantIds`, often the
  customer's own name: never a UUID to look for), its users, and its alerts' and incidents' text; **data isolation
  between customers** is tenant isolation, and **the shared mechanism that keeps customers' data apart** is everything
  `.ai/context/security.md` "Multi-tenancy invariants" lists, among them `TenantContext`, `TenantIds` and
  `ReservedTenants`, `TenantRecords.forTenant`, `TenantKafkaRecordResolver` and the Kafka tenant interceptors,
  `TenantAwareTaskDecorator`, the service token's tenant claim, the tenant-scoped queries, and the tenant-only
  destinations of its content (notifications: no platform-wide or fallback destination, team scoping);
- the **operator** is the platform operator (`PlatformAccess`); **the operator's API** is its endpoints;
- **the shared security chains** are `shared`'s `SecurityFilterChain`, and a fork is a service's own chain (ARC-10,
  SEC-12);
- a **customer's status and its lifecycle** is `TenantStatus` (suspension, offboarding, #0-101);
- a **message**, its **contract** and its **consumer** are a Kafka event, its payload and a `@KafkaListener`;
- **a frozen architecture-test store** is ArchUnit's frozen store, in `architecture-tests/` once #0-108 adds it (none
  yet);
- **a shared module holding code** is `shared`; **a build-only parent** is `service-parent`;
- **the build's skip flags** are `-DskipTests`, `-Dmaven.test.skip`, `-DskipITs` and any other option that leaves a
  check out; `plugins/autopilot/profiles/spring-boot/hooks/guard-maven.sh` lets an agent run Maven in one form, which
  has none of them (backlog #0-423).

## Conventions

- **Comment culture**: classes and non-obvious decisions carry Javadoc explaining *why*, including the bug or backlog item that motivated them (`<h2>Fixed (backlog #75): ...</h2>`). Match this density — a change that reverses an earlier decision should say so where the old reasoning lived. Backlog items are referenced as `backlog #N` in Javadoc and config comments, and in a commit by its `Backlog: #0-N` trailer (backlog #0-396); open items are recorded in `BACKLOG.md`, finished ones in `BACKLOG-DONE.md` (new items are `backlog #0-1`, `#0-2`, ...; the older `backlog #1`–`#82` exist only as references in code). A `TODO` must cite an item — add it to `BACKLOG.md` first.
- **Commits**: Conventional Commits with a service scope — `fix(incident-service): ...`, `feat(oncall): ...`, `refactor: ...`. The message's format is `plugins/autopilot/rules/commit-format.md`, one file for the factory's agents, `/autopilot:ship` and this session (backlog #0-396): read it there, it is not repeated here; `/autopilot:ship` checks a message with `plugins/autopilot/bin/check-commit-message` before it commits. Branches: `fix/…`, `feat/…`, `refactor/…`, `docs/…`, `ci/…`, `perf/…` (an autopilot item's is `factory/<item>-<slug>` whatever its Type, the one prefix its GitHub App may push, backlog #0-330; its commits and PR title still take the Conventional type from the Type); work lands on `main` via PR.
- **Branch names**: `<prefix>/<item>-<short-name>`, for example `fix/0-226-scope-record`. A branch always names the
  backlog item it works on, right after the prefix, and every one of them when there are several:
  `fix/0-226-0-228-scope-record`. The same holds in a clone of profitbuild/factory. Name it before the first edit; when
  the work takes in another item, rename the branch before it is pushed (`git branch -m <new name>`). Only work with no
  backlog item has a name without one (`docs/runbook-typo`). The name is how the owner and the other sessions see that
  an item is taken (backlog #0-422). `/autopilot:ready` and `/autopilot:plan-backlog` name their own branches, which
  prepare items and take none.
- **Tests**: `<Class>Test` next to its package under `src/test/java`; Mockito for unit tests, Testcontainers (`postgres:16-alpine`) for repository integration tests, and `apache/kafka` (the compose tag) where only a real broker shows the behaviour (`DeadLetterPublisherKafkaIntegrationTest`, backlog #0-96) — those need Docker running. Coverage is enforced twice (backlog #0-57): `jacoco:check` needs 60% LINE per module in `verify`, and on a PR `diff-cover` needs 60% of the changed Java lines covered, summed over the whole diff (excluded: `*Config`, `*Application`, `dto`, domain events). The madrapps coverage report is informational only and goes to the job summary, not a PR comment (the workflow's `permissions:` keeps the token read-only, backlog #0-59). JaCoCo counts only a module's own tests, so a change to `shared` needs tests in `shared`. Surefire's `<argLine>` must keep `@{argLine}` first, or the JaCoCo agent is dropped and both checks silently skip.
- **Logs**: every service logs one JSON object per line in ECS (`shared`'s `StructuredLoggingDefaults`, backlog #0-94); a service whose logs would not be ECS refuses to start (`StructuredLoggingGuard`: a format other than `ecs`, a Logback file, a reshaped `logging.structured.json.*`), so nothing deployed sets any of them. The one way past it is `platform.logging.plain-text: true` (with an empty console format, for plain text): meant for a developer's gitignored `application-local.yml` (README "Step 2"); the guard cannot tell where it came from, so set elsewhere (a deployment's environment) it works too and is logged as a WARN at every start, and only CI's sixth structural rule keeps it out of tracked files. The encoder escapes every value, so a log line can carry a value from outside; what it must not carry is a token, a secret, a password, a key or a raw payload (a provider's text goes to the log only, never to a tenant-readable record: #0-93). In docker-compose, Alloy ships every `incident-*` container's lines to Loki, read in Grafana (#0-94 step 2): its labels, networks and limits are in `.ai/context/infrastructure.md` "Log pipeline"; read it before changing `docker/` or a log label. Nothing in k8s (#0-106). Trace ids are #0-94's step 3.
- **Security inventory**: README "Infrastructure Hardening" lists every platform security control by area and every known gap with its backlog item (first written from the 2026-09-30 audit). A change that adds, removes or weakens a control, or closes a gap, updates that section in the same PR.
- **`.ai/`**: project knowledge for AI assistants and the rules the AI factory works by (`.ai/README.md` is the map and the file contract). Its stated rule: if a change introduces knowledge not inferable from source, update `.ai/` as part of the change; a new decision is an ADR in `.ai/decisions/`.

## Working style (read before implementing anything)

> Applies to interactive sessions with the owner. The factory's agents follow their own definitions (the `autopilot`
> plugin's `plugins/autopilot/agents/<name>.md`, or `factory`'s plugin's `factory:<name>`) and `.ai/rules/` instead (see
> "AI factory" above).

- **Analysis before code.** For anything beyond a trivial one-line fix:
    1. Describe the current state and its impact on the rest of the system.
    2. Note how this class of problem is typically handled in production systems
       (current best practices, not what's "trendy").
    3. Check whether a similar problem is already solved elsewhere in this codebase —
       decide whether to align with that existing solution for consistency, or whether
       fixing this one thing should also touch the related parts for consistency.
    4. Present each reasonable option with pros/cons — don't silently pick one.
    5. State your recommended approach and why: the simplest one that meets the requirement ("Simple systems",
       below), with what each added part buys.
- **No shortcuts.** Production-correct over convenient. Don't suggest
  `validate-on-migrate: false`, disabling a check, or a quick workaround to make
  something pass — fix the actual cause. If a proper fix is significantly more work
  than a shortcut, say so explicitly and let me decide, don't default to the easy path.
- **Simple systems.** Safe and fast systems are simple ones: every added part (a layer, a mechanism, a
  configuration field, an option, a second copy of a safeguard) is more surface to fail, to review and to keep
  in step. Before adding one, show the simplest design that meets the requirement and say what it lacks; prefer
  reusing or deleting to adding; a safeguard that already holds (a preflight, a check, a hook) is relied on, not
  doubled, unless a rule or an ADR asks for the layer (defence in depth: the copies of the protected-path list,
  deny rules beside the hooks, fail-closed exits), which is kept. Simple is not a shortcut: it is the fewest parts that are still production-correct. The owner,
  2026-12-07 (the analysis of #0-349 proposed new configuration fields, a schema change, an image seed and a
  spike where one script and one file were enough).
- **The owner's workflow: one session, one clone, a branch per item** (the owner, 2027-01-01). The owner takes an item
  from its analysis to its pull request in one terminal and one session, and the session works where it was started:
    1. `/autopilot:research #0-N`; the owner accepts the approach.
    2. **Branch first:** the session switches to `main`, clean and brought up to `origin/main`, and creates the item's
       branch in this same clone before the first edit (`git switch -c <prefix>/<item>-<name>`, named as "Conventions"
       says). It implements and tests there, commits nothing, and ends with the exact review command.
    3. `/autopilot:review <digits>`, as many rounds as the owner wants, the fixes agreed between them.
    4. `/autopilot:challenge` for a change of the factory's code, then its fixes.
    5. `/autopilot:ship`: the commit, the gate, the push and the pull request, from the branch it finds.
    6. After the merge: back to `main`, the branch deleted (below), and the next item is a new branch in the same clone.

  Steps 3 to 5 act on the directory the session was started in, so **an item never gets a second clone**: for #0-116 it
  did, and the owner had to open another session to review it. Only an item's part in `profitbuild/factory` is written in
  a clone of that repository; its pull request is reviewed from this session, `/autopilot:review factory#<n> <digits>`.
  `main` stays equal to `origin/main`.
  `/autopilot:ready` and `/autopilot:plan-backlog` create their own branches (2026-12-03).
- **A clone of its own.** The clone is one session's alone. A session beside it, for an item at the same time, is another
  terminal with its own standing clone (`git clone https://github.com/profitbuild/incident-platform.git <a new
  directory>`, then the pinned Claude Code started in it, below; not a worktree). No session switches the branch of
  another's checkout, edits its files or stashes its changes: Claude Code shows the files that changed in the session's
  directory after each command as that command's edits, and the autopilot plugin's hooks and agents load live from that
  directory's `plugins/`, so in a shared checkout another session's uncommitted work shows up as this session's and runs
  as its guards (the owner, 2026-12-25: a read-only `gh` command was shown editing `.factory/plugin.pin` and the plugin,
  written by the session preparing #0-415's pin). A session started in the wrong directory finds this out before its
  first edit: it says so and names the clone to start in. `/cd` does not move it, since the plugin's hooks stay the old
  directory's (measured 2027-01-01, Claude Code 2.1.358).
  **The clones are numbered seats, not items** (the owner, 2027-01-01: clones named after their items, 52 of them at
  once, said nothing of which session worked where). Seat `sN` is one session and its two standing clones beside this
  one: `incident-platform-sN`, where the session starts (the pinned Claude Code in it, the tab named `/rename sN`), and
  `factory-sN`, where it writes an item's part in `profitbuild/factory`; an item that changes no factory code leaves
  that clone alone. Every item, and every pin, is a new branch in the seat's clones, which stay when it merges. A new
  seat, the next number, is made only for a session that runs beside the others, so three sessions at once are `s1` to
  `s3`. No clone is named after an item any more; the ones that are go once their work merges.
  **A session starts on the pinned Claude Code, not with the everyday `claude`**, which updates itself: on another
  version `/autopilot:review`, `accept`, `ready` and `plan-backlog` refuse to run (backlog #0-365). The install and the
  start command are in `docs/ai-factory.md`, "The pinned Claude Code on the owner's host"; with `--resume` the same
  command takes an open conversation over from another version.
- **Git commands ready to paste, when I ask for them.** In the workflow above `/autopilot:ship` makes the commit, so a
  finished change ends with the next command of the workflow, not with git commands. When I ask to commit by hand, give
  me the exact `git add` / `git commit` / branch commands to run — Conventional Commits, scoped
  per service, the message in the format of "Conventions" — not just a description of what to do.
- **Name the owner's next command.** When a session waits only for a command that only the owner may type (a skill
  with `disable-model-invocation`, such as the ship step or `/autopilot:challenge`; `/autopilot:review …`; a merge
  with `--admin`), it ends its turn with that command, exact and on a line of its own, and says in which session or clone
  it is typed, so the owner who opens that session sees the next step at once (the owner, 2026-12-31). A change of the
  factory's code is challenged after its clean review: `/autopilot:challenge` is then that command (backlog #0-424).
- **The plan's scope is frozen.** The factory's plan "Before a new product" (`.ai/plan/queue.md`, the factory's rows)
  takes no new row by default: a new item goes to "Not queued", after the product. It enters the plan only by the
  owner's decision, and only if it is a security gap something really passes through, or it blocks another item of
  the plan (the owner, 2027-01-01: the plan grew about as fast as it was done). A non-blocking finding of a review or a
  challenge that can be closed in about an hour is fixed in the same pull request; otherwise it is a note in the pull
  request's description ("considered, not done, because …"), and a new backlog item only when it is important and large.
- **Production-grade code quality bar** applies to every change in this repo,
  including learning/throwaway experiments unless I explicitly say otherwise:
  proper error handling, no swallowed exceptions, tests for new logic, no
  `TODO`/`FIXME` left without a backlog reference.
- **Don't guess silently on ambiguity.** If a request could reasonably mean two
  different things (which service, which layer, whether to touch the DB schema),
  ask rather than assuming the simpler interpretation.
- **Delete the branch after every merge.** Once a PR is merged, GitHub deletes its
  branch on `origin` (`delete_branch_on_merge`, backlog #0-113); delete it locally
  (`git branch -d <branch>`) after switching back to `main` and pulling, and check
  that `git ls-remote --heads origin <branch>` prints nothing (if it does,
  `git push origin --delete <branch>`). Don't let merged branches accumulate.
  A PR that needs the bypass of the ruleset of `main` (the owner's own PR touching
  a code owner's path, or one whose CI is red for an outside reason) is merged by
  the owner, typing `! gh pr merge <n> --merge --admin --match-head-commit <sha>`:
  sessions are denied the bypass (`.claude/settings.json`, ADR-0034). On "zmerguj"
  for such a PR, give the owner that command with the head SHA of the commit
  reviewed (the bypass skips the review of the last push, so a commit pushed onto
  the branch after the review would merge unread, #0-131). Give it only once
  `gh pr checks <n>` is green, or name the red job and the outside reason it is red
  for: the bypass skips the required checks too, and an "Enforced by" in
  `factory.md`, should one be added, would rest on this (backlog #0-115). Changing
  the settings
  (`repository-settings.rb plan`/`apply`, `gh api` on the rulesets, `gh repo edit`)
  and approving a PR (`gh pr review`) are the owner's commands too.
