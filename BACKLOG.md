# Backlog

Known work that is not done yet: defects, design decisions still to be made, and tech debt.
Code, Javadoc, config comments and commits reference items as `backlog #N`.

## Conventions

- **Numbering:** new items are numbered `0-1`, `0-2`, `0-3`, ... in order of creation and are
  referenced as `backlog #0-N` (always with the word `backlog`). Never reuse a number. The `0-`
  prefix keeps them apart from the legacy references `backlog #1`–`#82` that already exist in code
  and commit history (those items were never recorded in a file and are not backfilled here) and
  from GitHub issue/PR numbers, which use the same `#N` form.
- **Every `TODO`/`FIXME` in code must reference an item** (`TODO (backlog #N)`), per CLAUDE.md.
  Add the item here first, then reference it.
- **Status:** `Open` · `In progress` · `Blocked` · `Done`. A finished item leaves this file: its row moves to
  [`BACKLOG-DONE.md`](BACKLOG-DONE.md) with the PR, so references in code stay resolvable, and its whole section moves
  with it, unchanged apart from its status (`Done, PR #N (<date>)`), to the end of that file's "Details": the history of
  a decision is kept there, not here, because every agent that picks work reads this file. `Blocked` names its reason
  in one line (`**Status:** Blocked — <reason> (autopilot run <id>)`); an item the owner freezes because a later
  change replaces it reads `**Status:** Blocked — superseded by <what> (ADR-NNNN, <date>); was <old status>`, and its
  index row `Blocked (superseded, ADR-NNNN)`.
- **Type:** `bug` · `security` · `design` (a decision is needed before implementation) · `tech-debt` ·
  `performance` · `ci` · `docs`. The type gives an autopilot item's branch prefix; the table is `BRANCH_PREFIX_OF` in
  `.factory/autopilot.json` (`branchPrefixes`, read by `plugins/autopilot/scripts/_backlog.sh`'s callers), and an item of a type it does not list is never chosen (backlog #0-195).
- **Track** (optional, the owner's grouping of factory work, 2026-12-09): a line `**Track:** <track>` right under the
  item's heading. `Factory – migracja kompromisowa`: the open steps and follow-ups of the plugin plan (ADR-0070,
  `.ai/context/migration/plugin.md`). `Factory – ulepszenia`: improvements to the factory outside that plan (the first
  ones from the analysis of 100x-engineer-skill, 2026-12-09). Since 2026-12-13 also `Factory – bug naprawa`, a fault in
  what the factory already does, and `Factory – pomiary i audyt`, what the factory measures about itself and what its
  audits read. Since 2026-12-21 also `Factory – bezpieczeństwo`: the factory's own security (its guards, what an agent
  can reach, what a run can leak), each one recorded in the factory's log of security findings (backlog #0-417).
  The order in which they are done before a new product starts is `.ai/plan/queue.md`, one `Group` per package of the
  plan (backlog #0-402; its reasons in `.ai/context/migration/plugin.md` "Before a new product"). No script reads the
  Track; `grep -n '^\*\*Track:\*\*' BACKLOG.md` lists them.
- **Autopilot fields** (optional; an item without them is never picked by the autopilot). A second
  line under the Type/Priority/Status line, and a third with the predicted reach:
  `**Autopilot:** ready | proposed | not-ready | human-only · **Risk:** low | high · **Complexity:** low | medium | high · **Depends on:** #0-N, …`
  `**Touches:** <module> (<packages>), …` — the modules the change is expected to reach (vocabulary and
  rules: `plugins/autopilot/rules/planning.md`, "Touches").
  - `ready` is set **only by the owner**, after `plugins/autopilot/rules/ready.md` holds (the `/autopilot:ready` skill drafts it);
    the autopilot takes only `ready` items whose dependencies are `Done`, in the order of the approved
    queue `.ai/plan/queue.md` (`/plan-backlog` proposes it; without a queue, by priority).
  - `proposed` marks a follow-up the autopilot created from an implementer's "Follow-up needed"; it also
    carries `**Follow-up of:** #0-N` on the same line. It waits for `/ready` like any draft. Once `ready`
    and its parent is done, the autopilot takes it before the next queue row.
  - `Risk: high` means the owner merges it, whatever the reviewers say. `Complexity: low` allows the
    optional local-model implementer (`docs/ai-factory.md`).
  - An item that a reviewer or the audit later traces back to an escaped defect gets
    `**Fixes:** #0-N · **Escaped from:** <stage>` on the same line, where `<stage>` is `review-<dimension>` when
    the panel missed it, or the pipeline stage that let it in (`ready`, `queue`, `pick`, `plan`, `implement`,
    `acceptance`, `ship`); the audits count these (the pipeline audit, backlog #0-121, by the date the marker
    was added), but only a marker that reached `main` in a PR the owner opened (backlog #0-129). Factory guards
    fails a line with `**Escaped from:** <stage>` and no `**Fixes:** #0-<digits>` before it (backlog #0-128).
- **Acceptance criteria** for an autopilot item are numbered (`AC1.`, `AC2.`, …), each one checkable by a
  test or a CI check script (not a command run by hand), so that `acceptance-reviewer` can map each to evidence. Prose `**Acceptance.**`
  paragraphs stay valid for items done by hand.
- **Priority:** `High` (breaks a core promise or lets a known failure recur) · `Medium` ·
  `Low`.
- Changing what an item says about the code is a docs change: keep README, `CLAUDE.md` and
  `.ai/` in sync (see `.ai/README.md`).

## Open items

| # | Title | Type | Priority | Status |
|---|---|---|---|---|
| [0-2](#0-2-make-the-docker-compose-smoke-test-a-required-check-and-add-context-boot-tests) | Make the compose smoke test a required check; add context-boot tests | ci | High | Open |
| [0-3](#0-3-decide-token-revocation-coverage-across-services) | Decide token-revocation coverage across services | design | Medium | Open |
| [0-4](#0-4-escalation-event-is-published-at-most-once) | Escalation event is published at-most-once | tech-debt | Medium | Open |
| [0-5](#0-5-testcontainers-and-kafka-test-jars-ship-in-every-service-jar) | Testcontainers and Kafka test jars ship in every service jar | tech-debt | Medium | Open |
| [0-6](#0-6-untracked-todos-need-a-backlog-reference) | Untracked `TODO`s need a backlog reference | tech-debt | Low | Open |
| [0-13](#0-13-asymmetric-service-tokens-or-mtls-for-service-identity) | Asymmetric service tokens or mTLS for service identity | design | Medium | Open |
| [0-15](#0-15-incidentackclient-is-not-authorized-on-the-status-endpoint) | `IncidentAckClient` is not authorized on the status endpoint | bug | Medium | Open |
| [0-17](#0-17-alert-on-service_client_fallback_totalreasonauth) | Alert on `service_client_fallback_total{reason="auth"}` | tech-debt | Medium | Open |
| [0-20](#0-20-tenant-owned-fallback-contact) | Tenant-owned fallback contact | design | Medium | Open |
| [0-22](#0-22-the-operator-alert-is-email-only) | The operator alert is email only | tech-debt | Low | Open |
| [0-24](#0-24-on-call-contacts-are-not-verified-against-tenant-membership) | On-call contacts are not verified against tenant membership | design | Medium | Open |
| [0-31](#0-31-auth-service-identityconfig-split-evaluated-and-deferred) | auth-service identity/config split — evaluated and deferred | design | Low | Open |
| [0-32](#0-32-no-notification-channel-is-retried-after-a-failed-send) | No notification channel is retried after a failed send | design | Medium | Open |
| [0-33](#0-33-unify-caching-on-caffeine-once-a-third-cache-appears) | Unify caching on Caffeine once a third cache appears | tech-debt | Low | Open |
| [0-35](#0-35-slack-install-via-oauth-add-to-slack-brings-back-ack-via-slack) | Slack install via OAuth ("Add to Slack") brings back ACK via Slack | design | Medium | Open |
| [0-37](#0-37-ingest-rate-limiter-answers-429-which-alertmanager-drops-without-retry) | Ingest rate limiter answers 429, which Alertmanager drops without retry | design | Medium | Open |
| [0-38](#0-38-integration-key-format-has-no-checksum-and-a-separator-inside-its-alphabet) | Integration key format has no checksum and a separator inside its alphabet | tech-debt | Low | Open |
| [0-40](#0-40-dead-letter-topics-have-no-consumer-or-replay-tooling) | Dead-letter topics have no consumer or replay tooling | design | Medium | Open |
| [0-41](#0-41-teamid-from-event-payloads-is-not-validated-against-the-tenants-teams) | `teamId` from event payloads is not validated against the tenant's teams | design | Low | Open |
| [0-43](#0-43-api-key-introspection-can-be-amplified-from-many-ips) | API key introspection can be amplified from many IPs | design | Low | Open |
| [0-44](#0-44-concurrent-cache-misses-for-one-api-key-each-call-auth-service) | Concurrent cache misses for one API key each call auth-service | tech-debt | Low | Open |
| [0-45](#0-45-api-key-usage-write-holds-a-second-auth-service-db-connection) | API key usage write holds a second auth-service DB connection | tech-debt | Low | Open |
| [0-48](#0-48-user-pii-lives-on-the-users-row-erasure-is-in-place-anonymization) | User PII lives on the `users` row; erasure is in-place anonymization | design | Low | Open |
| [0-55](#0-55-auth-email-failures-do-not-tell-an-smtp-outage-from-a-rejected-address) | Auth email failures do not tell an SMTP outage from a rejected address | design | Low | Open |
| [0-56](#0-56-forgot-password-leaks-whether-an-account-exists-through-response-time) | forgot-password leaks whether an account exists through response time | design | Medium | Open |
| [0-62](#0-62-any-github-action-from-the-marketplace-is-allowed-to-run) | Any GitHub Action from the Marketplace is allowed to run | ci | Low | Open |
| [0-64](#0-64-kubernetes-pods-run-without-a-securitycontext) | Kubernetes pods run without a `securityContext` | design | Medium | Open |
| [0-65](#0-65-no-networkpolicy-every-pod-can-reach-every-other-pod) | No NetworkPolicy: every pod can reach every other pod | design | Medium | Open |
| [0-66](#0-66-redis-and-kafka-in-kubernetes-have-no-authentication-and-no-data-store-uses-tls) | Redis and Kafka in Kubernetes have no authentication, and no data store uses TLS | design | Medium | Open |
| [0-67](#0-67-all-seven-services-share-one-database-role) | All seven services share one database role | design | Medium | Open |
| [0-68](#0-68-sast-has-never-run-snyk-code-is-not-enabled-and-codeql-is-not-set-up) | SAST has never run: Snyk Code is not enabled, and CodeQL is not set up | ci | Medium | Open |
| [0-69](#0-69-the-snyk-dependency-scan-fails-on-every-run-so-a-new-finding-changes-nothing) | The Snyk dependency scan fails on every run, so a new finding changes nothing | ci | High | Open |
| [0-70](#0-70-built-images-are-not-scanned-and-no-sbom-is-produced) | Built images are not scanned, and no SBOM is produced | ci | Low | Open |
| [0-71](#0-71-kubernetes-and-compose-images-use-mutable-tags-and-some-are-not-tracked-by-renovate) | Kubernetes and compose images use mutable tags, and some are not tracked by Renovate | tech-debt | Low | Open |
| [0-72](#0-72-docker-compose-publishes-every-port-on-all-interfaces-with-default-credentials) | docker-compose publishes every port on all interfaces, with default credentials | tech-debt | Low | Open |
| [0-74](#0-74-no-way-to-report-a-vulnerability-privately) | No way to report a vulnerability privately | docs | Low | Open |
| [0-75](#0-75-the-ingress-has-no-tls) | The Ingress has no TLS | design | Low | Open |
| [0-77](#0-77-should-devtoken-require-an-explicit-switch-as-well-as-the-dev-profile) | Should `/dev/token` require an explicit switch as well as the dev profile? | design | Low | Open |
| [0-79](#0-79-at-hpa-maxima-during-a-rolling-update-the-connection-pools-exceed-what-postgres-allows) | At HPA maxima during a rolling update, the connection pools exceed what Postgres allows | design | Medium | Open |
| [0-85](#0-85-a-tenant-id-with-data-in-other-services-but-no-user-can-be-provisioned) | A tenant id with data in other services but no user can be provisioned | design | Low | Open |
| [0-87](#0-87-operator-mfa-enrolment-is-not-bound-to-the-invite) | Operator MFA enrolment is not bound to the invite | design | Low | Open |
| [0-94](#0-94-logs-are-plain-text-with-no-structure-escaping-or-collection) | Logs are plain text, with no structure, escaping or collection | design | Medium | Open (steps 1, 2 done: JSON, collection) |
| [0-95](#0-95-kafka-messages-have-no-envelope-correlation-id-schema-version-producer) | Kafka messages have no envelope (correlation id, schema version, producer) | design | Low | Open |
| [0-97](#0-97-kafka-consumers-on-defaulterrorhandler-and-a-dead-letter-replay) | Kafka consumers on `DefaultErrorHandler`, and a dead-letter replay | design | Low | Open |
| [0-98](#0-98-mfa-recovery-verifies-the-person-by-procedure-only) | MFA recovery verifies the person by procedure only | design | Low | Open |
| [0-99](#0-99-public-token-endpoints-have-no-request-limit) | Public token endpoints have no request limit | security | Low | Open |
| [0-101](#0-101-offboard-a-tenant) | Offboard a tenant | design | Medium | Open |
| [0-102](#0-102-the-pause-of-suspended-tenants-background-work-at-scale) | The pause of suspended tenants' background work at scale | performance | Low | Open |
| [0-105](#0-105-the-email-channels-worst-case-send-is-not-checked-against-the-scheduler-lock) | The email channel's worst-case send is not checked against the scheduler lock | performance | Low | Open |
| [0-106](#0-106-kubernetes-has-no-observability-stack) | Kubernetes has no observability stack | design | Medium | Open |
| [0-107](#0-107-no-alert-reads-log-content) | No alert reads log content | design | Low | Open |
| [0-108](#0-108-architecture-tests-archunit-for-the-decided-patterns) | Architecture tests (ArchUnit) for the decided patterns | ci | Medium | Open |
| [0-110](#0-110-maven-enforcer-allowed-repositories-and-pinned-plugin-versions) | Maven Enforcer: allowed repositories and pinned plugin versions | ci | Low | Open |
| [0-111](#0-111-openapi-contract-diff-on-pull-requests) | OpenAPI contract diff on pull requests | ci | Low | Open |
| [0-112](#0-112-mutation-testing-on-the-classes-a-pr-changes) | Mutation testing on the classes a PR changes | ci | Low | Open |
| [0-116](#0-116-the-devcontainer-firewall-does-not-bind-code-an-agent-runs) | The devcontainer firewall does not bind code an agent runs | design | High | Open |
| [0-171](#0-171-a-seed-bugs-run-that-measured-nothing-leaves-no-record) | A `/seed-bugs` run that measured nothing leaves no record | ci | Low | Open |
| [0-178](#0-178-a-real-defect-the-panel-missed-never-becomes-a-seeded-pattern) | A real defect the panel missed never becomes a seeded pattern | design | Medium | Open |
| [0-183](#0-183-the-k8s-reviewer-could-render-a-tracked-only-snapshot-with-no-network) | The k8s reviewer could render a tracked-only snapshot with no network | security | Low | Blocked (superseded, ADR-0055) |
| [0-188](#0-188-a-logged-exceptions-message-reaches-the-log-as-the-library-wrote-it) | A logged exception's message reaches the log as the library wrote it | security | Medium | Open |
| [0-190](#0-190-a-failed-seed-bugs-run-leaves-the-tree-on-its-branch-once-the-seeder-has-edited) | A failed `/seed-bugs` run leaves the tree on its branch once the seeder has edited | ci | Low | Open |
| [0-193](#0-193-four-forked-security-chains-do-not-add-apikeyauthfilter-as-sec-12-says-they-do) | Four forked security chains do not add `ApiKeyAuthFilter`, as SEC-12 says they do | security | Medium | Open |
| [0-202](#0-202-the-owner-and-the-bot-share-one-working-tree) | The owner and the bot share one working tree | design | Low | Open |
| [0-204](#0-204-a-runs-record-keeps-no-run-id-no-agent-calls-and-no-stage-of-each-commit) | A run's record keeps no run id, no agent calls and no stage of each commit | ci | Low | Open |
| [0-208](#0-208-five-route-walks-hold-five-copies-of-isexempt) | Five route walks hold five copies of `isExempt` | tech-debt | Low | Open |
| [0-211](#0-211-two-lists-of-secret-paths-and-nothing-keeps-them-equal) | Two lists of secret paths, and nothing keeps them equal | ci | Medium | Open |
| [0-212](#0-212-a-factory-commit-does-not-say-which-run-and-which-agent-wrote-it) | A factory commit does not say which run and which agent wrote it | ci | Low | Blocked (superseded, #0-396) |
| [0-214](#0-214-the-agents-command-lists-are-not-run-through-claude-codes-own-permission-check) | The agents' command lists are not run through Claude Code's own permission check | ci | Low | Blocked (superseded, ADR-0055) |
| [0-217](#0-217-start-itemsh-copies-the-work-template-without-checking-it-for-symlinks) | start-item.sh copies the work template without checking it for symlinks | ci | Low | Blocked (superseded, #0-395) |
| [0-218](#0-218-no-seeded-pattern-measures-security-on-a-weakened-forked-chain-or-an-idor) | No seeded pattern measures security on a weakened forked chain or an IDOR | ci | Low | Open |
| [0-219](#0-219-performances-seeded-results-predate-the-blind-panel-and-no-clean-run-measures-its-false-alarms) | performance's seeded results predate the blind panel, and no clean run measures its false alarms | ci | Low | Open |
| [0-221](#0-221-two-audit-reports-of-one-day-can-give-the-same-recommendation-id) | Two audit reports of one day can give the same recommendation id | ci | Low | Open |
| [0-224](#0-224-no-reviewer-is-told-to-read-the-log-pipelines-rules-when-a-change-touches-docker) | No reviewer is told to read the log pipeline's rules when a change touches `docker/` | ci | Low | Open |
| [0-225](#0-225-the-autopilot-allows-the-grep-and-glob-tools-and-no-secret-rule-or-hook-names-them) | The autopilot allows the Grep and Glob tools, and no secret rule or hook names them | security | Low | Open |
| [0-226](#0-226-a-resumed-run-records-no-scope) | A resumed run records no scope | ci | Low | Open |
| [0-228](#0-228-a-blocked-draft-writes-scope-not-measured-and-the-audit-reads-scopenot) | A BLOCKED draft writes "Scope: not measured." and the audit reads `scope:not` | ci | Low | Open |
| [0-230](#0-230-renovate-rebases-every-open-pr-on-every-merge-58-of-the-actions-minutes) | Renovate rebases every open PR on every merge: 58% of the Actions minutes | ci | Medium | Open |
| [0-231](#0-231-a-new-push-to-a-pull-request-does-not-cancel-its-running-ci) | A new push to a pull request does not cancel its running CI | ci | Low | Open |
| [0-232](#0-232-no-check-keeps-the-concurrency-block-of-the-pull-request-workflows) | No check keeps the concurrency block of the pull request workflows | ci | Low | Open |
| [0-234](#0-234-a-refused-second-factory-ops-call-leaves-no-record-the-audit-reads) | A refused second factory-ops call leaves no record the audit reads | ci | Low | Open |
| [0-236](#0-236-the-factorys-runtime-state-lives-in-the-working-tree-the-agents-git-commands-act-on) | The factory's runtime state lives in the working tree the agents' git commands act on | security | Medium | Open |
| [0-239](#0-239-the-build-vms-scripts-have-no-repeatable-test) | The build VM's scripts have no repeatable test | ci | Low | Open |
| [0-242](#0-242-the-build-vms-listener-check-runs-only-when-the-vm-is-created) | The build VM's listener check runs only when the VM is created | security | Low | Open |
| [0-243](#0-243-two-parsers-read-the-devcontainers-allow-list) | Two parsers read the devcontainer's allow-list | ci | Low | Open |
| [0-244](#0-244-no-review-rule-covers-the-build-vms-own-allow-list) | No review rule covers the build VM's own allow-list | security | Low | Open |
| [0-255](#0-255-an-approval-re-runs-the-whole-factory-guards-job) | An approval re-runs the whole Factory guards job | ci | Low | Open |
| [0-256](#0-256-a-pr-description-opens-with-the-list-of-changes-not-the-problem) | A PR description opens with the list of changes, not the problem | ci | Low | Open |
| [0-257](#0-257-an-agent-takes-a-handoff-from-an-earlier-run-as-fact) | An agent takes a handoff from an earlier run as fact | ci | Medium | Open |
| [0-258](#0-258-a-change-to-the-factory-is-first-run-on-a-real-item) | A change to the factory is first run on a real item | ci | Medium | Open |
| [0-259](#0-259-every-reviewer-of-the-panel-is-the-same-model-as-the-implementer) | Every reviewer of the panel is the same model as the implementer | ci | Medium | Open |
| [0-260](#0-260-a-dispute-needs-no-evidence-and-the-pr-shows-no-ledger-of-findings) | A dispute needs no evidence, and the PR shows no ledger of findings | ci | Low | Open |
| [0-261](#0-261-the-dispatcher-has-no-written-requirements-for-locks-state-retries-and-rate-limits) | The dispatcher has no written requirements for locks, state, retries and rate limits | ci | Medium | Open |
| [0-262](#0-262-review-apps-comments-have-no-format) | review-app's comments have no format | ci | Low | Open |
| [0-263](#0-263-nothing-runs-a-changes-tests-on-the-code-before-the-change) | Nothing runs a change's tests on the code before the change | ci | Medium | Open |
| [0-264](#0-264-a-green-pr-is-merged-on-a-base-that-moved-under-it) | A green PR is merged on a base that moved under it | ci | Medium | Open |
| [0-265](#0-265-a-task-back-after-a-pause-is-resumed-without-asking-whether-it-still-makes-sense) | A task back after a pause is resumed without asking whether it still makes sense | ci | Low | Open |
| [0-274](#0-274-dispatcher-passes-the-egress-list-of-factory-wider-than-it-needs) | `dispatcher` passes the egress list of `factory`, wider than it needs | ci | Low | Open |
| [0-279](#0-279-the-dev-apps-ids-and-permissions-are-kept-in-two-places-with-no-check) | The dev app's ids and permissions are kept in two places with no check | ci | Low | Open |
| [0-281](#0-281-the-dispatchers-credential-checks-are-held-at-the-call-that-sends-them-and-its-static-scans-close-their-bounds) | The dispatcher's credential checks are held at the call that sends them, and its static scans close their bounds | ci | Medium | Open |
| [0-282](#0-282-incident-platform-ships-a-task-configuration-for-the-dispatchers-container) | incident-platform ships a task configuration for the dispatcher's container | ci | High | Open |
| [0-285](#0-285-what-a-task-leaves-in-factorys-reach-outside-the-daemon-is-decided-before-a-task-holds-a-credential) | What a task leaves in `factory`'s reach outside the daemon is decided before a task holds a credential | ci | High | Open |
| [0-287](#0-287-the-dispatcher-calls-no-agent-yet-migration-step-m2) | The dispatcher calls no agent yet (migration step M2) | ci | High | Open |
| [0-288](#0-288-the-dispatcher-opens-no-pull-request-and-leaves-no-trace-of-its-agent-calls-migration-step-m3) | The dispatcher opens no pull request and leaves no trace of its agent calls (migration step M3) | ci | High | Open |
| [0-289](#0-289-claudes-credential-would-sit-in-the-task-container-and-the-cost-of-a-run-is-unknown-migration-step-m3) | Claude's credential would sit in the task container, and the cost of a run is unknown (migration step M3) | security | High | Open |
| [0-290](#0-290-the-old-autopilot-path-and-the-rollback-that-shares-the-vm-stay-after-the-dispatcher-takes-over-migration-step-m4) | The old autopilot path and the rollback that shares the VM stay after the dispatcher takes over (migration step M4) | ci | Medium | Open |
| [0-291](#0-291-the-queue-has-no-schema-in-github-and-no-rule-for-whose-text-a-dispatcher-reads-migration-step-m5) | The queue has no schema in GitHub and no rule for whose text a dispatcher reads (migration step M5) | design | High | Open |
| [0-292](#0-292-the-open-items-live-only-in-backlogmd-which-two-writers-change-migration-step-m5) | The open items live only in `BACKLOG.md`, which two writers change (migration step M5) | ci | High | Open |
| [0-293](#0-293-the-dispatcher-does-not-pick-its-own-work-and-runs-one-task-at-a-time-migration-step-m5) | The dispatcher does not pick its own work and runs one task at a time (migration step M5) | ci | High | Open |
| [0-294](#0-294-review-runs-in-the-zone-where-agent-code-runs-and-a-reviewer-can-run-commands-migration-step-m6) | Review runs in the zone where agent code runs, and a reviewer can run commands (migration step M6) | security | High | Open |
| [0-295](#0-295-the-risk-lane-is-not-decided-by-github-and-a-high-risk-pr-has-no-review-aid-for-the-owner-migration-step-m6) | The risk lane is not decided by GitHub, and a high-risk PR has no review aid for the owner (migration step M6) | ci | High | Open |
| [0-296](#0-296-the-factorys-sessions-still-depend-on-hooks-that-match-the-text-of-an-agents-commands-migration-step-m7) | The factory's sessions still depend on hooks that match the text of an agent's commands (migration step M7) | ci | Medium | Open |
| [0-297](#0-297-a-feature-cannot-be-planned-with-the-owner-cut-into-tasks-and-traced-across-its-prs-migration-step-m8) | A feature cannot be planned with the owner, cut into tasks and traced across its PRs (migration step M8) | design | Medium | Open |
| [0-298](#0-298-the-private-repository-holdout-cloud-and-auto-merge-steps-have-no-items-migration-steps-m9m12) | The private repository, holdout, cloud and auto-merge steps have no items (migration steps M9–M12) | design | Low | Open |
| [0-301](#0-301-the-dispatcher-runs-no-phase-of-a-task-migration-steps-m22m23) | The dispatcher runs no phase of a task (migration steps M2.2–M2.3) | ci | High | Open |
| [0-302](#0-302-agents-would-commit-their-own-work-with-no-trailer-of-run-or-agent-migration-step-m24) | Agents would commit their own work, with no trailer of run or agent (migration step M2.4) | ci | High | Open |
| [0-304](#0-304-what-the-reviews-of-43ac-left-for-the-control-flow-is-not-built-migration-step-m26) | What the reviews of 4.3a–c left for the control flow is not built (migration step M2.6) | ci | Medium | Open |
| [0-305](#0-305-the-dispatcher-pushes-nothing-and-opens-no-pull-request-migration-steps-m31m32) | The dispatcher pushes nothing and opens no pull request (migration steps M3.1–M3.2) | ci | High | Open |
| [0-306](#0-306-a-dispatcher-pr-carries-no-trace-of-its-agent-calls-and-the-audits-do-not-read-it-migration-step-m33) | A dispatcher PR carries no trace of its agent calls, and the audits do not read it (migration step M3.3) | ci | Medium | Open |
| [0-307](#0-307-the-factory-version-is-pinned-in-two-places-and-the-copy-check-compares-with-factorymain-migration-step-m36) | The factory version is pinned in two places, and the copy check compares with `factory@main` (migration step M3.6) | ci | Low | Open |
| [0-308](#0-308-the-starters-stderr-files-are-never-removed-found-by-the-review-of-factory-pr-22) | The starter's stderr files are never removed (found by the review of `factory` PR #22) | ci | Medium | Open |
| [0-309](#0-309-a-volume-named-like-a-secret-makes-every-later-sweep-refuse-found-by-the-review-of-factory-pr-22) | A volume named like a secret makes every later sweep refuse (found by the review of `factory` PR #22) | ci | Medium | Open |
| [0-310](#0-310-three-small-follow-ups-of-the-review-of-factory-pr-22-0-284) | Three small follow-ups of the review of `factory` PR #22 (#0-284) | refactor | Low | Open |
| [0-311](#0-311-factorys-own-devcontainer-installs-claude-code-unpinned-and-lets-node-widen-its-firewall) | `factory`'s own devcontainer installs Claude Code unpinned and lets `node` widen its firewall | ci | Medium | Open |
| [0-312](#0-312-nothing-watches-anthropics-claude-code-signing-key) | Nothing watches Anthropic's Claude Code signing key | ci | Low | Open |
| [0-313](#0-313-the-first-real-agent-call-on-the-vm-would-need-claudes-key-in-the-task-container-migration-step-m27) | The first real agent call on the VM would need Claude's key in the task container (migration step M2.7) | security | High | Open |
| [0-314](#0-314-factory-stays-public-when-its-product-goes-private-migration-step-m9) | `factory` stays public when its product goes private (migration step M9) | ci | Low | Open |
| [0-316](#0-316-every-agent-call-reads-a-215-kb-claudemd-written-as-a-runbook) | Every agent call reads a 21.5 KB `CLAUDE.md` written as a runbook | docs | Medium | Open |
| [0-318](#0-318-a-git-failure-in-the-dispatchers-base-tree-puts-gits-stderr-in-a-stops-reason) | A git failure in the dispatcher's base tree puts git's stderr in a stop's reason | ci | Low | Open |
| [0-320](#0-320-the-build-vm-probes-that-factory-reaches-no-anthropic-host-only-when-the-vm-is-made) | The build VM probes that `factory` reaches no Anthropic host only when the VM is made | security | Low | Open |
| [0-321](#0-321-nothing-holds-the-vms-contract-files-to-what-the-pinned-factory-reads) | Nothing holds the VM's contract files to what the pinned `factory` reads | ci | Low | Open |
| [0-322](#0-322-nothing-tells-the-owner-a-newer-claude-code-is-out-and-a-bump-is-hours-of-hand-work) | Nothing tells the owner a newer Claude Code is out, and a bump is hours of hand work | design | Medium | Open |
| [0-325](#0-325-incident-platform-nothing-stops-a-new-tolowercase-or-touppercase-without-a-locale) | incident-platform: nothing stops a new `toLowerCase()` or `toUpperCase()` without a locale | ci | Low | Open |
| [0-330](#0-330-the-autopilot-pushes-and-opens-pull-requests-with-the-bots-classic-pat) | The autopilot pushes and opens pull requests with the bot's classic PAT | security | Medium | Open |
| [0-331](#0-331-a-bug-reaches-the-autopilot-only-through-a-pull-request-to-backlogmd) | A bug reaches the autopilot only through a pull request to `BACKLOG.md` | ci | Medium | Open |
| [0-333](#0-333-the-autopilot-has-no-gate-and-no-review-rules-for-a-frontend) | The autopilot has no gate and no review rules for a frontend | design | Medium | Open |
| [0-334](#0-334-a-shipped-needs-decision-pr-cannot-be-resumed-by-the-autopilot) | A shipped `needs-decision` PR cannot be resumed by the autopilot | ci | Low | Open |
| [0-324](#0-324-incident-platform-validation-errors-redact-secrets-by-a-list-of-name-fragments-not-tied-to-the-dtos) | incident-platform: validation errors redact secrets by a list of name fragments, not tied to the DTOs | security | Low | Open |
| [0-134](#0-134-diff-cover-is-installed-by-version-without-hashes) | `diff-cover` is installed by version, without hashes | ci | Low | Open |
| [0-135](#0-135-kubectl-in-ci-is-downloaded-unverified) | kubectl in CI is downloaded unverified | ci | Low | Open |
| [0-136](#0-136-the-security-review-rules-have-no-rule-for-the-ci-supply-chain) | The security review rules have no rule for the CI supply chain | docs | Low | Open |
| [0-139](#0-139-the-hpas-scale-the-jvm-services-on-memory) | The HPAs scale the JVM services on memory | design | Low | Open |
| [0-140](#0-140-the-services-pods-are-not-spread-over-zones-nor-rebalanced-after-scale-down) | The services' pods are not spread over zones, nor rebalanced after scale-down | design | Low | Open |
| [0-143](#0-143-the-images-do-not-use-a-cds-or-aot-cache) | The images do not use a CDS or AOT cache | design | Low | Open |
| [0-151](#0-151-local-actions-are-called-by-path-not-by-githubs-self-repository-syntax) | Local actions are called by path, not by GitHub's self-repository syntax | ci | Low | Open |
| [0-152](#0-152-refresh-the-snyk-cli-signing-key-before-2027-01-06) | Refresh the Snyk CLI signing key before 2027-01-06 | ci | Medium | Open |
| [0-153](#0-153-decide-which-paths-need-the-owners-review-before-auto-merge) | Decide which paths need the owner's review, before auto-merge | design | Medium | Open |
| [0-155](#0-155-a-scan-that-cannot-run-on-main-alerts-no-one) | A scan that cannot run on `main` alerts no one | ci | Medium | Open |
| [0-158](#0-158-spring-boot-35-is-out-of-open-source-support-decide-the-move-to-4x) | Spring Boot 3.5 is out of open-source support; decide the move to 4.x | design | High | Open |
| [0-159](#0-159-security-version-overrides-in-the-root-pom-are-bumped-and-checked-by-hand) | Security version overrides in the root POM are bumped and checked by hand | ci | Medium | Open |
| [0-167](#0-167-no-hook-of-the-owners-session-refuses-gits-writing-options) | No hook of the owner's session refuses git's writing options | security | Medium | Open |
| [0-336](#0-336-devcontainer-up-prints-the-ntfy-topic) | `devcontainer up` prints the ntfy topic | security | Low | Open |
| [0-337](#0-337-no-review-rule-names-how-an-event-contract-may-change) | No review rule names how an event contract may change | ci | Low | Open |
| [0-342](#0-342-build-test--coverage-builds-the-seven-services-one-after-another) | Build, Test & Coverage builds the seven services one after another | ci | Low | Open |
| [0-352](#0-352-an-authenticated-only-route-admits-every-principal-type) | An authenticated-only route admits every principal type | design | Low | Open |
| [0-353](#0-353-the-record-that-the-plugins-hooks-are-live-is-not-tied-to-one-call) | The record that the plugin's hooks are live is not tied to one call | ci | Low | Open |
| [0-355](#0-355-the-verifier-has-no-source-for-a-claim-about-a-dependencys-own-code) | The verifier has no source for a claim about a dependency's own code | ci | Medium | Open |
| [0-357](#0-357-profile-hooksh-resolves-the-profile-itself-and-a-profile-hooks-name-has-three-rules) | `profile-hook.sh` resolves the profile itself, and a profile hook's name has three rules | tech-debt | Low | Open |
| [0-358](#0-358-no-check-refuses-a-verifierdomains-entry-that-is-a-whole-host) | No check refuses a `verifierDomains` entry that is a whole host | security | Low | Open |
| [0-359](#0-359-the-profiles-hook-list-is-read-from-the-working-tree-at-every-call-with-no-integrity-check) | The profile's hook list is read from the working tree at every call, with no integrity check | security | Low | Open |
| [0-363](#0-363-an-agent-can-commit-past-the-pre-commit-hook-with-a-form-of---no-verify-the-guard-does-not-read) | An agent can commit past the pre-commit hook with a form of --no-verify the guard does not read | security | Medium | Blocked (superseded, #0-396) |
| [0-364](#0-364-the-gates-secret-scan-runs-the-working-trees-script-and-leaves-no-record-in-the-gates-artifact) | The gate's secret scan runs the working tree's script and leaves no record in the gate's artifact | ci | Low | Blocked (superseded, #0-395) |
| [0-365](#0-365-the-owners-claude-code-on-the-host-updates-itself-away-from-the-pin) | The owner's Claude Code on the host updates itself away from the pin | ci | Medium | Open |
| [0-366](#0-366-reviews-pre-read-of-someone-elses-branch-names-its-paths-by-hand) | `/review`'s pre-read of someone else's branch names its paths by hand | ci | Medium | Open |
| [0-368](#0-368-the-gate-does-not-render-the-k8s-manifests-a-change-touches-so-claims-about-them-go-unsettled) | The gate does not render the k8s manifests a change touches, so claims about them go unsettled | ci | Medium | Open |
| [0-371](#0-371-a-safe_prefixes-entry-that-no-allow-rule-uses-stays-as-a-stale-reason) | A `SAFE_PREFIXES` entry that no allow rule uses stays as a stale reason | ci | Low | Open |
| [0-373](#0-373-factorymd-has-no-rule-for-an-agents-instruction-in-an-agent-editable-file-or-a-hooks-copy-of-a-configured-value) | `factory.md` has no rule for an agent's instruction in an agent-editable file, or a hook's copy of a configured value | ci | Medium | Open |
| [0-374](#0-374-the-review-panel-does-not-try-to-get-past-a-new-check-nor-compare-a-moved-rule-with-its-source) | The review panel does not try to get past a new check, nor compare a moved rule with its source | ci | Medium | Open |
| [0-375](#0-375-the-gate-runs-no-test-of-the-factory-so-a-factory-change-reaches-the-panel-and-the-verifier-unproven) | The gate runs no test of the factory, so a factory change reaches the panel and the verifier unproven | ci | Low | Open |
| [0-376](#0-376-the-panel-has-no-reviewer-whose-task-is-to-get-past-the-change) | The panel has no reviewer whose task is to get past the change | ci | Medium | Open |
| [0-381](#0-381-the-rest-of-0-379-incident-services-incidentwebsocketcontroller-tests) | The rest of #0-379: incident-service's `IncidentWebSocketController` tests | tech-debt | Low | Open |
| [0-382](#0-382-auth-services-slackworkspace-javadoc-names-the-wrong-reason-for-its-version) | auth-service's `SlackWorkspace` Javadoc names the wrong reason for its `@Version` | docs | Low | Open |
| [0-383](#0-383-items-of-some-size-reach-the-autopilot-without-an-architectural-direction-the-owner-saw) | Items of some size reach the autopilot without an architectural direction the owner saw | ci | Medium | Open |
| [0-386](#0-386-no-seeded-pattern-measures-architecture-migration-k8s-or-docs-on-the-changes-the-autopilot-ships) | No seeded pattern measures architecture, migration, k8s or docs on the changes the autopilot ships | ci | Low | Open |
| [0-387](#0-387-the-plugin-has-no-gradle-profile) | The plugin has no Gradle profile | ci | Low | Open |
| [0-388](#0-388-nothing-measures-whether-the-autopilot-ships-better-changes-than-a-plain-session) | Nothing measures whether the autopilot ships better changes than a plain session | ci | Low | Open |
| [0-392](#0-392-the-plugin-is-installed-as-a-copy-in-the-products-tree-not-from-a-marketplace) | The plugin is installed as a copy in the product's tree, not from a marketplace | security | Low | Open (deferred) |
| [0-394](#0-394-a-product-has-no-place-for-the-core-rules-calibration) | A product has no place for the core rules' calibration | ci | Low | Open |
| [0-395](#0-395-starting-a-product-copies-by-hand-what-is-the-same-in-every-product) | Starting a product copies by hand what is the same in every product | ci | Medium | Open |
| [0-396](#0-396-a-commit-does-not-say-why-nor-name-its-item-in-a-form-code-can-read) | A commit does not say why, nor name its item in a form code can read | ci | Medium | Open |
| [0-397](#0-397-the-owners-research-and-ship-skills-live-in-one-product) | The owner's research and ship skills live in one product | ci | Medium | Open |
| [0-398](#0-398-a-resumed-branch-is-compared-with-the-base-on-plugins-alone) | A resumed branch is compared with the base on `plugins/` alone | security | Low | Open |
| [0-399](#0-399-a-pipe-into-grep--q-can-miss-what-it-looks-for-in-the-build-vms-scripts) | A pipe into `grep -q` can miss what it looks for in the build VM's scripts | ci | Low | Open |
| [0-403](#0-403-nothing-shows-the-queue-its-progress-and-what-can-start-now) | Nothing shows the queue, its progress and what can start now | ci | Medium | Open |
| [0-404](#0-404-the-shipper-holds-the-products-type-to-commit-type-table-as-prose) | The shipper holds the product's Type to commit-type table as prose | tech-debt | Medium | Open |
| [0-405](#0-405-the-fixture-product-cannot-run-the-autopilot-on-an-app-token) | The fixture product cannot run the autopilot on an app token | ci | Low | Open |
| [0-406](#0-406-a--inside-touches-cuts-it-so-a-protected-path-after-it-is-not-seen-before-the-start) | A ` · ` inside Touches cuts it, so a protected path after it is not seen before the start | security | Medium | Open |
| [0-408](#0-408-a-plugin-test-that-checks-an-answer-with-jq--e-passes-when-the-answer-is-empty) | A plugin test that checks an answer with `jq -e` passes when the answer is empty | ci | Medium | Open |
| [0-409](#0-409-the-webfetch-guards-refusal-names-another-way-out-and-reads-the-sessions-marker-by-itself) | The WebFetch guard's refusal names another way out, and reads the session's marker by itself | security | Low | Open |
| [0-410](#0-410-nothing-checks-the-index-annotations-of-incident--escalation--oncall--and-postmortem-service) | Nothing checks the `@Index` annotations of incident-, escalation-, oncall- and postmortem-service | tech-debt | Low | Open |
| [0-411](#0-411-nothing-checks-a-stored-enums-values-against-its-columns-check) | Nothing checks a stored enum's values against its column's `CHECK` | bug | Medium | Open |
| [0-412](#0-412-the-path-gate-does-not-see-a-file-whose-name-git-quotes) | The path gate does not see a file whose name git quotes | bug | Low | Open |
| [0-414](#0-414-every-run-names-each-of-the-owners-queue-rows-it-passes-over-about-52-on-todays-queue) | Every run names each of the owner's queue rows it passes over, about 52 on today's queue | ci | Low | Open |
| [0-415](#0-415-an-unverifiable-claim-reaches-the-owner-without-anyone-trying-to-settle-it) | An unverifiable claim reaches the owner without anyone trying to settle it | ci | Medium | Open |
| [0-416](#0-416-one-long-command-stalls-a-guard-until-its-timeout-and-no-guards-entry-sets-a-timeout-of-its-own) | One long command stalls a guard until its timeout, and no guard's entry sets a timeout of its own | security | Medium | Open |
| [0-417](#0-417-nothing-records-the-factorys-security-findings-what-was-found-in-what-situation-and-what-was-decided) | Nothing records the factory's security findings: what was found, in what situation, and what was decided | security | High | Open |
| [0-418](#0-418-a-claim-about-a-dependencys-code-has-no-source-the-verifier-can-read) | A claim about a dependency's code has no source the verifier can read | ci | Low | Open |

---

### 0-2. Make the docker-compose smoke test a required check, and add context-boot tests

**Type:** ci · **Priority:** High · **Status:** Open

**Problem.** The "Docker Compose Smoke Test" was red on `main` for at least six consecutive runs
(2026-09-19) and PRs kept merging. The cause, a missing `TokenRevocationChecker` bean that stopped
incident-service from starting, was fixed in PR #410. It slipped through because
`StompAuthChannelInterceptorTest` mocks the checker, so no unit test boots the real context.

**Work.**
1. GitHub branch protection on `main`: require "Docker Compose Smoke Test" (a repository setting;
   skipped path-filtered jobs count as passing, so this does not block unrelated PRs).
2. Add a fast context-boot test per service (a slim `@SpringBootTest` or context runner) so wiring
   errors fail in "Build, Test & Coverage" (~2 min) and not only in the ~5 min compose run.
3. Optional: notify on failing `main` CI.

**Acceptance.** A PR that breaks service startup cannot merge, and the failure shows in the fast
job first.

---

### 0-3. Decide token-revocation coverage across services

**Type:** design · **Priority:** Medium · **Status:** Open

**Context.** Revocation (Redis `auth:revoked:{jti}`) is enforced only in auth-service. Every other
service, including STOMP `CONNECT` on incident-service, uses the no-op `TokenRevocationChecker`
from `SharedSecurityAutoConfiguration` (PR #410). A logged-out user's access token stays usable on
those services until it expires (default access-token TTL is 15 minutes; service tokens 1 hour).

**Questions to settle first.**
- Is a 15-minute window acceptable for this system (multi-tenant SOC / ops data)?
- If not: check per service, or once at a gateway?

**Options.**
1. Accept and document (current state); shorten the TTL if wanted.
2. Redis-backed checker in `shared`, registered where Redis is configured. Today only ingestion and
   auth have Redis; this adds a per-request lookup and a Redis dependency to the rest, plus a
   fail-open policy to agree on.
3. Enforce at a gateway or ingress once, in front of all services.

**Also decide.** A WebSocket authenticates only at `CONNECT`, so an open connection outlives a
logout under any option: periodic re-validation, a session-revoked event that closes connections,
or accept it.

**Deliverable.** A recorded decision (`.ai/README.md` asks for an ADR for technology decisions).
Implementation, if chosen, becomes its own item.

---

### 0-4. Escalation event is published at-most-once

**Type:** tech-debt · **Priority:** Medium · **Status:** Open

**Problem.** `EscalationScheduler.escalate()` marks the task `ESCALATED` in its own short
transaction and only then publishes `IncidentEscalatedEvent` to Kafka. If the process crashes in
between, the task is `ESCALATED` but the event is never sent: nobody is notified for that level.
The code documents this trade-off in a `TODO` (see backlog #0-6).

**Approach.** Transactional outbox for the escalation event, as already done for
`incidents.lifecycle` in incident-service (backlog #36: `IncidentEventOutbox` and its scheduler are
the reference implementation). Justified because a lost escalation is the failure the platform
exists to prevent.

**Acceptance.** State change and event staging commit atomically; a crash between them no longer
loses the notification; the `TODO` in `EscalationScheduler` is replaced by a `backlog #0-4`
reference or removed.

---

### 0-5. Testcontainers and Kafka test jars ship in every service jar

**Type:** tech-debt · **Priority:** Medium · **Status:** Open

**Problem.** `shared/pom.xml` declares `org.testcontainers:testcontainers`, `postgresql` and `kafka`
with `compile` scope, so `testcontainers-1.21.4.jar` and `kafka-1.21.4.jar` end up in
`BOOT-INF/lib` of every service's fat jar and Docker image.

**Approach.** Move them to `test` scope, or into a separate test-jar/module that services depend on
in `test` scope. Changing `shared` rebuilds all 7 services, so do it as its own PR.

**Acceptance.** The jars are absent from a built service jar (`jar tf`), all services still build,
and existing Testcontainers-based tests still pass.

---

### 0-6. Untracked `TODO`s need a backlog reference

**Type:** tech-debt · **Priority:** Low · **Status:** Open

**Problem.** CLAUDE.md forbids `TODO`/`FIXME` without a backlog reference. These have none; some
sit near comments that cite other items, so triage each one:

- `auth-service`: `AuthServiceApplication` (future service split — now linked, backlog #0-31); `User` and
  `UserManagementService` (Data Vault — now linked, backlog #0-48)
- `escalation-service`: `EscalationScheduler` (outbox for the escalation event, see backlog #0-4)
- `incident-service`: `IncidentKafkaConsumer` (per-severity topics); `IncidentCommandService`
- `ingestion-service`: `AlertKafkaProducer` (envelope pattern)
- `shared`: `TenantKafkaRecordInterceptor` (OpenTelemetry)

**Work.** For each: create or link an item and write `TODO (backlog #N)`, or delete it.
Optionally add a CI grep that fails on a new `TODO` without `backlog #`.

---

### 0-13. Asymmetric service tokens or mTLS for service identity

**Type:** design · **Priority:** Medium · **Status:** Open

**Context.** Every service holds the same HMAC secret (`jwt.secret`), so any service can mint a token
with any tenant and any role. Per-tenant service tokens (backlog #0-11) stop a forged header from
outside the platform but not a compromised service. The README "Design Decisions" section records why
RS256/Keycloak was rejected; this item asks whether that still holds.

**Options.** (1) Accept and keep documenting the limitation. (2) Asymmetric signing (RS256/EdDSA +
JWKS), private key only in auth-service, services verify only. (3) mTLS or a service mesh for service
identity, with authorization policy at the mesh. (4) OAuth2 client-credentials tokens issued by
auth-service, with `aud` and scopes.

**Deliverable.** A recorded decision (an ADR, per `.ai/README.md`). Implementation becomes its own item.

---

### 0-15. `IncidentAckClient` is not authorized on the status endpoint

**Type:** bug · **Priority:** Medium · **Status:** Open, deferred to be done together with #0-35 (found by code reading, not run)

**Problem.** notification-service's `IncidentAckClient` calls `PATCH /api/v1/incidents/{id}/status`
with a service token (ACK via Slack). That endpoint has `@PreAuthorize("hasRole('RESPONDER') or
hasRole('ADMIN')")` and dereferences `principal.userId()`. After backlog #0-11 the token
authenticates, but as a `ServicePrincipal` with `ROLE_SERVICE`, so the call is answered with 403; and
`@AuthenticationPrincipal UserPrincipal` would be `null` for a service caller.

**Decision needed.** How a service acts on behalf of a user: a dedicated service endpoint that takes
`acknowledgedBy` from the request, or propagating the user's identity. Then add a test that sends a
real service token to this endpoint.

**Found in the analysis of 2026-10-15** (`/research`, not run):
- The path is unreachable today: no message carries the Acknowledge button since #0-21, and #0-35 brings it back.
  So this is a precondition of #0-35, deferred to be done with it (the owner's decision): the OAuth install may
  change how a Slack user maps to a platform user, which decides the answer for an unmapped one.
- `UpdateStatusCommand` has only `status` and `comment`: the `acknowledgedBy` the client sends is dropped
  silently, and the actor would be the principal; `principal.userId()` would also be a 500 (NPE) for a service
  caller, past the 403.
- `SlackActionService` invents the actor for a Slack user with no on-call mapping
  (`UUID.nameUUIDFromBytes(slackUserId)`), so history and audit would name a user who does not exist.
- Recommended direction: a trusted subsystem, not identity propagation (a click carries no platform token, and a
  token minted for the user would be an impersonation capability). An internal `ROLE_SERVICE` endpoint in
  incident-service for the acknowledgement only, the pattern of auth-service's `/api/v1/internal/...` endpoints
  (tenant from the token's claim, `hidden = true`), with a required `acknowledgedBy`, the source recorded as Slack
  and the relay in the audit; an unmapped Slack user is refused and counted, not given an invented id; tests with a
  real service token (accepted), a user token and another audience (refused). Widening `PATCH /status` to services
  was rejected: it would give a service token every transition and put an on-behalf-of field on a user endpoint.

---

### 0-17. Alert on `service_client_fallback_total{reason="auth"}`

**Type:** tech-debt · **Priority:** Medium · **Status:** Open

**Problem.** Fail-open clients count every fallback in `service.client.fallback{client,target,reason}`
(backlog #0-11), and `reason="auth"` (401/403) is a misconfiguration, not an outage. Nothing alerts on
it. Also: `service.client.fallback` does not say which operation fell back (for example a target lookup or a PRIMARY
lookup); an `operation` tag needs a change in `shared`.
**Unblocked by #0-16 (Done):** a rule in `docker/prometheus.rules.yml` with `scope: platform` now reaches the
operator — by email if `severity: critical` (out of band, `docker/alertmanager.yml`), and as an incident of the
reserved `platform-operator` tenant in any case. Earlier it would have become an incident of the unowned `system` tenant.

---

### 0-20. Tenant-owned fallback contact

**Type:** design · **Priority:** Medium · **Status:** Open

**Context.** The proper counterpart of the "fallback users on each escalation level" in PagerDuty: a
tenant configures its own last-resort contact, used before an entry is parked as UNDELIVERABLE (backlog
#0-18 removed the shared fallback address, so today "nobody on call" means UNDELIVERABLE plus an alert to
the operator). No notification setting exists per tenant (`tenant_settings` in auth-service only has
`mfaRequired`).

**Decide.** Where it lives (auth-service tenant settings, or a notification-service table), whether it is per
tenant or per team (see #0-12), who may edit it, and how notification-service reads it (HTTP with the
service token, or a copy kept in sync).

Related, accepted trade-off of #0-18: `NO_ONCALL` is terminal on the first attempt (unlike an oncall-service outage, which is
retried), so a shift-handover gap parks an `INCIDENT_OPENED` notification as UNDELIVERABLE. A short retry for `NO_ONCALL`
is worth weighing together with the tenant-owned contact.

---

### 0-22. The operator alert is email only

**Type:** tech-debt · **Priority:** Low · **Status:** Open

**Problem.** The content-free alert for an UNDELIVERABLE notification (backlog #0-18) is sent by email only.
`SlackNotificationChannel.send` posts into the tenant's own workspace (backlog #0-21) and stores the message
against the incident id, which an operator alert must not do, so Slack and SMS operator alerts need a plain-message path of their own.
Without an operator address only the ERROR log and the `notification.undeliverable` metric remain, and an
alert on that metric is backlog #0-17.
The email is limited to one per tenant and reason per interval, in memory and per replica; a cross-replica limit
(for example Redis, which ingestion already uses) or a digest is possible if that proves noisy.
The alert is sent synchronously on the scheduler thread, and the SMTP timeouts bound each socket operation, not the whole send.

---

### 0-24. On-call contacts are not verified against tenant membership

**Type:** design · **Priority:** Medium · **Status:** Open

**Problem.** The `email`, `phone` and `slackUserId` of an on-call entry are free text entered by whoever creates the
schedule. Nothing checks that they belong to a member of the tenant, so a tenant admin can point its own incident
content at any address or Slack user. It is the tenant's own content going where the tenant chose, so it is not a
cross-tenant leak, but "tenant content only reaches members of that tenant" is then enforced by trust and not by the
platform. Found by security review of #0-18.

**Approach.** Take the contact from the user record in auth-service (a member of the tenant) instead of from free
text, or verify the address on creation (a confirmation email). Hardening in the same area: `SlackNotificationChannel.isSlackUserId` is only `startsWith("U")`; a stricter shape (for
example `^U[A-Z0-9]{8,}$`) would narrow what a tenant-controlled id can address, and the router shares the predicate.
Related: #0-20 (tenant-owned fallback contact).

---

### 0-31. auth-service identity/config split — evaluated and deferred

**Type:** design · **Priority:** Low · **Status:** Open

**Context.** `AuthServiceApplication`'s own class Javadoc carries a `TODO (Backlog)` sketching a future split
(`auth-service` → authentication only; `identity-service` → users/teams/tenant settings; `apikey-service` →
machine-to-machine credentials, optional), explicitly flagged there as one of backlog #0-6's untracked TODOs. While
scoping backlog #0-21/#0-30, a *different* two-way split (identity/AuthN vs. config/integration, i.e. `ApiKey` +
`Integration` + `TenantSettings` together) was evaluated as an alternative to building #0-21 inside the existing
monolith. **Rejected for now, evidence below.**

**The TODO's own trigger doesn't apply yet.** Its stated criteria: *"Split when: independent scaling is needed,
separate teams own auth vs identity, or compliance (PCI-DSS, SOC2) mandates credential isolation. Do NOT split
prematurely."* None currently hold. Its own listed prerequisites also aren't done: a Redis credential cache for the
login hot path (`AuthService.login()` fetches `User` in the same transaction today), an outbox pattern for the
invite/user-deletion flow, and database separation.

**Why the user-proposed grouping (ApiKey+Integration+TenantSettings) isn't a clean file-move either, found by
reading the code:**
- `ApiKeyLookupServiceImpl.buildPrincipal` eager-fetches `User` (`ApiKeyRepository.findActiveByHash` does
  `LEFT JOIN FETCH k.ownerUser`) and reads `ownerUser.getRoleNames()`/`getEmail()` **in the same transaction, on
  every API-key-authenticated request** — not a one-off reference, a hot-path one.
- `Team` is needed by both proposed halves: `TeamService` (user-team membership, identity side) and
  `Integration.team` + `ApiKeyLookupServiceImpl.resolveTeamId` (config side, same hot path as above).
- `TenantSettings.isMfaRequired()` is read synchronously inside `AuthService.login()` — the TODO's own split
  already anticipated this by keeping `tenant_settings` with `identity-service`, not with `apikey-service`,
  which argues against grouping it with `Integration`/`ApiKey` as "config".
- `UserManagementService.archiveUser()`/`anonymizeUser()` write `User` and revoke the user's personal `ApiKey`s in
  one local `@Transactional` block today — a GDPR-relevant deletion flow that would become a distributed
  transaction post-split, exactly the class of problem the TODO's own "outbox pattern" prerequisite exists to solve
  first.
- Two FK constraints would cross the boundary (`api_keys.owner_user_id → users`, `integrations.team_id → teams`,
  both `ON DELETE SET NULL`) — schema-level, comparatively cheap — but the *ORM object-graph* coupling above is the
  real cost, not the FK syntax.
- The good news: the HTTP layer is already a clean boundary — none of the 6 controllers in auth-service mix both
  concerns.

**Decided.** Build backlog #0-21's new `SlackWorkspace` entity now, inside auth-service, shaped to require near-zero
rework if a split ever happens: no JPA relation to `User`, `teamId` stored as a plain column (not a `@ManyToOne`),
same flat-package convention `Integration`/`ApiKey` already use. Defer the actual split until the TODO's own trigger
conditions are met.

---

### 0-32. No notification channel is retried after a failed send

**Type:** design · **Priority:** Medium · **Status:** Open

**Problem.** Delivery is "at most once" per channel. `NotificationService.processEntry` tries each routed
channel once (plus, for Slack only, the in-call `@Retry` of `SlackApiClient`, which ran on a send only since #0-103;
email and SMS have none), records a failure in `notification_log`,
and marks the queue entry SENT anyway. A Slack API outage, an SMTP timeout or a Twilio error therefore loses
that channel's message for good. Backlog #0-21 adds one more cause: if auth-service cannot answer the
tenant's Slack-workspace lookup, Slack is skipped for that notification while email/SMS go out. That was a
deliberate choice: holding the whole entry (the #0-19 pattern) would make auth-service a hard dependency of
email and SMS, and retrying only the auth-service case would make one config lookup more reliable than the
send itself.

**What already exists.** Idempotency in `notification_log` is keyed per channel (incident + tenant + event type
+ escalation level + channel). If an entry stayed PENDING after a partial send, the next cycle would skip the
channels that already went out, so a per-channel retry needs no migration for that part. Since #0-104 one more cause loses a channel's message without a retry: while the `slack`
circuit breaker is open, Slack messages are recorded FAILED (`SLACK_UNAVAILABLE`, `circuit_open`) without being tried,
accepted until this item; a per-channel retry would send them once it closes. It costs more than a slow Slack did:
an open breaker fails a run's whole batch (up to `batch-size`, 200) in milliseconds, where a hanging Slack used to
reach about three entries per run and leave the rest PENDING (review of #0-104). Leaving such an entry PENDING, as a
failed on-call lookup does, needs this item's per-channel state: the failed Slack row in `notification_log` would
make the next run skip the channel. Since #0-93 every
channel failure carries a `NotificationFailureReason` marked permanent or not (a rejected address, a Slack channel
the bot is not in, versus an unreachable server or a rate limit), so what is worth retrying is already decided;
what is left is the per-channel state and its retry window.

**Open questions.** (1) The router asks oncall-service again on every cycle, and the on-call can change between
cycles: a retried Slack DM could go to someone other than the person who got the email. Pin the resolved
recipient on the entry, or accept it? (2) What does an entry become when the retry window runs out after some
channels were delivered? Not UNDELIVERABLE, since someone was reached. (3) `first_lookup_failure_at` is shared
with the #0-19 lookup window, so a per-channel window probably needs its own column or table. (4) Which failures
are worth retrying (5xx, timeout) and which are permanent (Slack `channel_not_found`, `invalid_auth`)?

**Approach.** Per-channel delivery state (pending / sent / failed-permanent) with backoff and a bounded window,
the same for every channel and cause. Not a Slack-only special case. Precedent since #0-52: auth-service's
`auth_email_outbox` (`next_attempt_at`, `deadline`) with `AuthEmailRetryPolicy` (backoff list, last step repeats,
bounded by a deadline, the last attempt moved to it), one writer with state-guarded conditional UPDATEs, and counters
for sends and give-ups.

---

### 0-33. Unify caching on Caffeine once a third cache appears

**Type:** tech-debt · **Priority:** Low · **Status:** Open

**Context.** The codebase has two in-memory caches, both hand-rolled `ConcurrentHashMap`s with a TTL and a
1000-entry cap (at the cap: evict expired, otherwise skip caching): `ServiceTokenProvider` (`shared`, one
token per tenant and audience, valid until token expiry minus a buffer, `synchronized` refresh so one token
is minted per miss) and `CachingSlackWorkspaceClient` (notification-service, backlog #0-21, 60 s TTL, caches
"no workspace" but never a failure, no lock around the HTTP call on purpose). No service configures Spring's
cache abstraction (`@EnableCaching`, `CacheManager`, Caffeine).

**Why not now.** Two caches, both working, each with semantics that would need custom configuration in
Caffeine (a per-entry `Expiry` for the token). Migrating means a new dependency, a change in `shared` (all 7
services rebuild), and ordering the cache aspect against Resilience4j on the same bean — `@Cacheable` is
applied by the same AOP proxy, so a self-call through `this` bypasses it exactly like the #0-21 circuit-breaker
bug. The gain (LRU instead of "skip when full", built-in metrics, less duplicated code) is small for two sites.

**Trigger.** A third cache. The likely one is the API-key lookup (`ApiKeyLookupServiceImpl.findActiveByHash`,
once per API-key-authenticated request) when `ApiKeyAuthFilter` is wired outside auth-service (backlog
#0-16 option 3, #0-30). It needs eviction on revoke (`@CacheEvict`), which is where the Spring abstraction
pays off. At that point introduce one Caffeine `CacheManager` and migrate both existing caches with it.

**Checked and deliberately not cached** (so nobody adds these believing they are missing):
- On-call lookups (`OncallClientImpl`, escalation's `OncallServiceClient`): rotations and overrides change who
  is on call; a stale entry pages the wrong person. Low volume, and #0-19's retry relies on fresh answers.
- `TenantSettings.isMfaRequired` (once per login): a security setting — a cached "false" would let logins skip
  MFA for a TTL after an admin enables it. One primary-key read.
- `IncidentAckClient` (a write), `GeminiClientImpl` (unique input per postmortem).
- Token revocation (`isRevoked`): already in Redis.

---

### 0-35. Slack install via OAuth ("Add to Slack") brings back ACK via Slack

**Type:** design · **Priority:** Medium · **Status:** Open

**Problem.** Backlog #0-21 connects a tenant's Slack by a manually pasted bot token. Without OAuth the only way an
admin can get an `xoxb-` token is from a Slack App they created in their own workspace. Slack signs every
interactive callback (a button click) with the signing secret of the App that posted the message, so each tenant's
clicks are signed with a secret the platform does not have. `SlackSignatureVerifier` checks one platform-wide
`SLACK_SIGNING_SECRET` and answers 401. The Acknowledge button was removed from messages rather than left to fail on
every click. `/api/v1/slack/actions`, `SlackActionService` and `updateMessageAfterAck` are kept unchanged. Found by
the #0-21 security review, where the DTO Javadoc (tenant's own App) and #0-21's reasoning for a global signing secret
(one App) contradicted each other.

**Options.**
- **(B, recommended) One platform App, OAuth v2 install.** An admin, logged in with the platform's own JWT, starts
  the install. The backend redirects to `slack.com/oauth/v2/authorize` with a signed, short-lived, single-use
  `state` bound to tenant and admin. The callback exchanges `code` + client secret via `oauth.v2.access` and stores
  the `xoxb-` token and `team.id` in the existing `SlackWorkspace`. The global signing secret is then correct and the
  button comes back as it was. This is standard for multi-workspace Slack apps (PagerDuty, Opsgenie). **It is Slack
  OAuth with the platform as the client, not an external identity provider for user login**, so the plan to stay on
  the platform's own JWTs (README "Design Decisions") is unaffected. Needs: `SLACK_CLIENT_ID`/`SLACK_CLIENT_SECRET`,
  public distribution enabled on the App (no Marketplace listing needed), an HTTPS redirect URL (a tunnel for local
  development), and a callback that is public in the filter chain (a browser redirect carries no JWT), so its whole
  security rests on `state`: test CSRF, replay and tenant mismatch.
- **(A) Keep one App per tenant, store its signing secret too.** The webhook reads the unverified `payload.team.id`,
  finds the workspace by `slack_team_id` (new internal auth-service lookup), verifies with that tenant's secret, then
  checks that the button's tenant matches the workspace's. It works without OAuth, but it needs a second encrypted
  secret (V18), manual Interactivity URL setup per tenant, and it becomes throwaway once (B) exists.
- Socket Mode was considered: with one App per tenant it means one WebSocket and app-level token per tenant held
  by notification-service. Rejected.

**Approach.** (B), together with #0-15.

**Requires #0-15.** The button's path ends in `IncidentAckClient`, which incident-service refuses today (403, and
its `acknowledgedBy` is dropped): with the button back and #0-15 open, every click would fail silently. The two
are done together; #0-15 records the analysis and the recommended endpoint.

**When.** Before the first production tenant uses Slack (the owner's decision, 2026-10-15): acknowledging from Slack
is part of the offer from the start, so this and #0-15 are done before anyone connects Slack in production. It used
to read "when Slack is actually used by tenants", a moment nothing in the platform would signal. Until then
incidents are acknowledged in the app.

---

### 0-37. Ingest rate limiter answers 429, which Alertmanager drops without retry

**Type:** design · **Priority:** Medium · **Status:** Open (found while researching #0-16, not run)

**Problem.** `AlertIngestionController` answers 429 when the tenant or IP bucket is empty (around line 199).
Alertmanager's webhook notifier retries only network errors and 5xx and drops every 4xx, 429 included
(`notify/util.go`, `notify/webhook/webhook.go` in prometheus/alertmanager; the PagerDuty/Opsgenie notifiers add 429
to their retry codes, the webhook one does not). A tenant over its limit therefore loses its pages silently until
the next group flush, which is the failure the platform exists to prevent.

**Decide.** (1) 503 + `Retry-After` for webhook sources, so the sender retries within its flush window. (2) A limit
that does not reject per request (queue, or shed low severities first). (3) Keep 429 and document the loss.
Related: the response-code contract from #0-16 (a definite "no" is 4xx, "don't know / try later" is 503).

---

### 0-38. Integration key format has no checksum and a separator inside its alphabet

**Type:** tech-debt · **Priority:** Low · **Status:** Open

**Problem.** `ApiKeyHasher` produces `ipl_` + a base64url body. `_` and `-` are part of that alphabet, so the
separator can also appear inside the body (GitHub chose `_` for its token prefixes because it is not in their
body alphabet). There is no checksum, so a malformed key cannot be rejected without a lookup, and secret
scanning (GitHub's partner program asks for a unique prefix, high entropy and a 32-bit checksum) is weaker.
Entropy (24 random bytes, 192 bits) is fine.

**Work.** A new format, e.g. `ipl_` + base62 body + 6-character CRC32. Accept both formats during a transition.
Stored hashes need no migration, because the hash covers the full raw key.

**Acceptance.** New keys carry a checksum; a key with a bad checksum gets 401 without a lookup.

---

### 0-40. Dead-letter topics have no consumer or replay tooling

**Type:** design · **Priority:** Medium · **Status:** Open

**Problem.** `alerts.dead-letter`, `incidents.dead-letter`, `escalation.dead-letter`, `notification.dead-letter`
and `postmortem.dead-letter` are written by `DeadLetterPublisher` and read by nothing. A dead-lettered alert or
lifecycle event is lost unless someone reads the topic by hand, and nothing says that it happened.

**Decide.** (1) Alert on dead-letter growth (a metric plus a rule routed to the operator route from #0-16).
(2) A replay tool or endpoint, and who may use it: replaying a record re-enters tenant data into the pipeline, so
it needs the same per-record tenant resolution as the original consumers.

---

### 0-41. `teamId` from event payloads is not validated against the tenant's teams

**Type:** design · **Priority:** Low · **Status:** Open (found by code reading, not run)

**Problem.** `teamId` travels in `UnifiedAlertDto` and every `IncidentEvent` and is used for routing
(`IncidentCreationService`, escalation-service's `IncidentEventConsumer`, notification-service's
`NotificationRouter`) without checking that the team belongs to the tenant. The oncall lookups it feeds are
tenant-scoped, so a wrong id finds nobody rather than another tenant's people; the effect is a missed PRIMARY
lookup, not a leak.

**Decide.** Validate once where the id enters the platform (at incident creation, pulling from auth-service per the
#0-30 pattern), or accept and document it next to #0-12.

---

### 0-43. API key introspection can be amplified from many IPs

**Type:** design · **Priority:** Low · **Status:** Open (accepted residual risk of #0-16, found in review, not run)

**Problem.** Every unknown `ipl_…` key sent to ingestion-service is one introspection call to auth-service.
`AuthFailureRateLimiter` bounds that per client IP (10 failures, refilled per 60 s), and the negative cache
(`CachingApiKeyIntrospectionClient`, 5 s, 1,000 entries) only helps when the same wrong key repeats. A sender
with many IPs and a fresh random key per request therefore turns its request rate into auth-service calls,
up to the IP bucket capacity times the number of IPs. It cannot authenticate (192-bit keys), and under
sustained load the `api-key-introspection` breaker opens, so ingest answers 503: the failure mode is
unavailability of key authentication, not a bypass. It also hurts valid keys that are not in the positive
cache while the breaker is open.

**Decide.** (1) Accept and document (today's state). (2) A global cap on introspection calls per second in
ingestion-service (bulkhead or rate limiter on the client), so an attack degrades only uncached keys.
(3) Reject malformed keys offline first, which needs the checksum from #0-38. (4) Edge rate limiting (the
Cloudflare/Ingress layers in `application.yml`'s rate-limiting comment). (2) and (3) are cheap together.

---

### 0-44. Concurrent cache misses for one API key each call auth-service

**Type:** tech-debt · **Priority:** Low · **Status:** Open (found in review, not run)

**Problem.** `CachingApiKeyIntrospectionClient.introspect` checks its maps and on a miss calls the delegate
directly, with no per-key coalescing. When an active key's entry expires (every 60 s), N concurrent requests
with that key send N introspection calls instead of one. Negligible at today's traffic; it grows with the
concurrency of a single integration and with the number of ingestion-service replicas.

**Work (when a high-throughput integration appears).** Single-flight per key hash (a map of in-flight
futures), or a cache library with an async loader — which is also the trigger for #0-33. Keep the rule that
failures are never cached.

---

### 0-45. API key usage write holds a second auth-service DB connection

**Type:** tech-debt · **Priority:** Low · **Status:** Open (found in review, not run)

**Problem.** `ApiKeyIntrospectionService.resolve` runs in a read-only transaction and calls
`ApiKeyUsageRecorder.recordUsage`, whose `last_used_at` update runs in `REQUIRES_NEW`: the outer transaction
is suspended and a second Hikari connection is taken for the update. auth-service's pool is 5
(`maximum-pool-size`). The write is throttled (once per `api-key.usage.write-interval`, default 5 min, per
key), so this matters only when many distinct keys miss the introspection cache at once — for example after
an ingestion-service restart (cold cache), when every integration's first request lands together.

**Work.** Load-test that cold-cache burst first. If the pool saturates: raise `maximum-pool-size`, or do the
write after the read transaction has ended (not nested), or hand it to a bounded executor with the metric
kept. The synchronous `REQUIRES_NEW` design is documented in `ApiKeyUsageRecorder`; a change reverses it and
should say so there.

---

### 0-48. User PII lives on the `users` row; erasure is in-place anonymization

**Type:** design · **Priority:** Low · **Status:** Open (was an untracked `TODO (Data Vault)`, see #0-6)

**Problem.** `User` stores `email` and `password_hash` on the `users` row. GDPR erasure
(`UserManagementService.anonymizeUser` → `User.anonymize`) overwrites them in place with a placeholder
and keeps the row, so historical references (audit log, incident assignments) stay valid. The residual
risk: any copy of the email outside that row (a cache, a log line, another service, a backup) can still
be linked to the user's UUID, and every new PII column has to be remembered in `anonymize()`.

**Option considered ("Data Vault" split).** Keep `users` PII-free (`id`, `tenant_id`, `active`, ...) and
move PII to a `personal_data` table (`user_id` FK, `email`, `password_hash`, ...); erasure becomes
`DELETE FROM personal_data WHERE user_id = ?`. Costs: a migration of existing rows, a join on the login path
and on every email lookup (`findByEmailAndTenantId`, the unique email-per-tenant constraint moves with it),
and it does not by itself remove copies held elsewhere.

Copies known so far include the audit log: events such as `USER_CREATED` and, since #0-80,
`TENANT_PROVISIONED` / `TENANT_ADMIN_REINVITED` carry the user's email address in their payload, and
anonymizing the user does not touch them.

**Work.** Decide whether the in-place approach is enough (document what "erased" covers, including logs
and backups) or plan the split, when a customer or audit requires stronger erasure guarantees. The
`TODO`s in `User` and `UserManagementService` point here.

---

### 0-55. Auth email failures do not tell an SMTP outage from a rejected address

**Type:** design · **Priority:** Low · **Status:** Open (found with #0-52)

**Problem.** `AuthEmailScheduler` treats every failed send alike: counted as
`auth.email.send{outcome="failed"}` and retried until the request's deadline. An SMTP connection or
authentication failure (the platform's problem) and a recipient the server rejects with a permanent
5xx, e.g. a typo in an invite address (the tenant's problem), look the same. So at low volume one
rejected address fires `AuthEmailDeliveryFailing`, a critical email to the operator about a tenant's
data, and a permanently rejected address is retried for 7 days for nothing.

**Approach.** Classify the exception from `JavaMailSender`: connection / authentication / timeout
(`MailAuthenticationException`, `MailSendException` caused by `ConnectException`,
`SocketTimeoutException`) versus a rejected recipient (`SendFailedException` with invalid addresses,
SMTP 5xx on RCPT). Tag the counter (`cause=transport|recipient|other`) and alert only on `transport`.
notification-service already does this classification (#0-93, `EmailNotificationChannel.classify`, with a
recipient rejection only for an SMTP reply naming the address: an enhanced `5.1.x`, or 550/551/553 without one,
so "550 5.7.1 Relaying denied" stays the platform's); moving it to `shared` would give both services one rule.
Decide whether a permanent recipient rejection gives up at once (`PERMANENTLY_FAILED`, reason
`RECIPIENT_REJECTED`) and how the tenant's admin learns about it (audit event, admin UI), since it
is not the operator's to fix. Check how 4xx (greylisting, mailbox full) is reported, since that must
keep being retried.

**Also: bounces after acceptance.** An entry is SENT once the SMTP server accepts the message; a later bounce
(mailbox does not exist, complaint) never reaches auth-service. With a real provider (SES, Postmark, SendGrid —
none is configured yet, and Kubernetes' `MAIL_HOST` points at a missing host, #0-42) consume its bounce/complaint
webhook or notification, mark the entry, and tell the tenant's admin, the same "tenant's problem, not the
operator's" route as a rejected recipient.

---

### 0-56. forgot-password leaks whether an account exists through response time

**Type:** design · **Priority:** Medium · **Status:** Open (found with #0-52)

**Problem.** `POST /api/v1/auth/forgot-password` always answers 202, but does different work on the request
thread depending on the account: an unknown email sleeps in `WorkSimulator` (8–11 ms, calibrated once to the
"user exists" path), a reset already PENDING returns after one read, and a new reset looks up the user
and inserts the outbox request (since #0-52 the token is created later, by the scheduler). Each branch
has its own latency, so response times measured at scale tell which emails have accounts. The calibration
drifts with every change to the "user exists" path. The endpoint has no rate limit, which makes the
measurement cheap and also lets anyone flood a mailbox with reset emails.

**Approach.** (A) Take the work off the request path, as the OWASP Forgot Password Cheat Sheet suggests:
the endpoint only records "reset requested (email, tenant)" and returns 202, the same single insert whether or
not the account exists; a scheduled job (ShedLock) resolves the user, invalidates old tokens, creates the new
one and writes the email outbox entry. `WorkSimulator` then goes away. Needs a table (and a retention rule for
requests about unknown emails, which hold an email address). (D) Rate limit per IP and per email with bucket4j on
Redis, the pattern ingestion-service already uses (#67), answering 202 either way.

---

### 0-62. Any GitHub Action from the Marketplace is allowed to run

**Type:** ci · **Priority:** Low · **Status:** Open (found with #0-59)

**Problem.** The repository's Actions policy is `allowed_actions: all` (Settings → Actions → General;
`GET /repos/{owner}/{repo}/actions/permissions`), so any workflow change can pull in any third-party
action, and only review stands between a typo-squatted or abandoned action and the job's token and
secrets. #0-60 fixes *which version* of an action runs; this is about *which actions* may run at all.

**Approach.** Switch to "Allow {owner}, and select non-{owner}, actions and reusable workflows": allow
actions created by GitHub, and list the others by owner or repository (today `dorny/paths-filter`,
`madrapps/jacoco-report`, `azure/setup-kubectl`, `docker/*`; `github/codeql-action` is GitHub's own).
Adding a new third-party action then needs a deliberate settings change as well as a PR. Prefer an
explicit list over "verified creators", which admits every verified publisher. Record the list in
README "Infrastructure Hardening", since the setting is invisible in diffs. It takes two calls:
`PUT /repos/{owner}/{repo}/actions/permissions` sets `allowed_actions=selected`, and
`PUT .../actions/permissions/selected-actions` sets the list. The first call also carries
`sha_pinning_required` (on since #0-60), and GitHub's docs do not say what omitting it does: send
`sha_pinning_required=true` with it and re-read the settings afterwards, so narrowing the allowed
actions does not switch SHA pinning off.

---

### 0-64. Kubernetes pods run without a `securityContext`

**Type:** design · **Priority:** Medium · **Status:** Open (found in the 2026-09-30 infrastructure security audit)

**Problem.** No Deployment or StatefulSet in `k8s/base` sets a pod or container `securityContext`, and the namespace
(`k8s/base/namespace/namespace.yml`) carries no Pod Security Admission label. The service images already run as a
non-root user (`USER appuser` in every Dockerfile), but nothing in the manifests enforces it, so an image that drops
that line would run as root unnoticed. Containers also keep the default capabilities, may escalate privileges, have a
writable root filesystem and no seccomp profile, and every pod gets the namespace's service account token mounted
although no service calls the Kubernetes API.

**Approach.** Label the namespace `pod-security.kubernetes.io/enforce: restricted` (and `warn`/`audit`), then give every
workload `runAsNonRoot: true`, `allowPrivilegeEscalation: false`, `capabilities.drop: [ALL]`,
`seccompProfile.type: RuntimeDefault`, `readOnlyRootFilesystem: true` with an `emptyDir` for `/tmp` (the JVM and
Tomcat write there), and `automountServiceAccountToken: false`. Postgres, Redis and Kafka need their own check: their
images expect to write to their data directories and some start as root.

---

### 0-65. No NetworkPolicy: every pod can reach every other pod

**Type:** design · **Priority:** Medium · **Status:** Open (found in the 2026-09-30 infrastructure security audit)

**Problem.** `k8s/` has no NetworkPolicy, so the namespace is flat: any pod reaches Postgres, Redis, Kafka, every
service's management port (8091–8097) and incident-service's `/dev/**` wherever the dev profile is on. One compromised
or misbehaving pod can use all of them. This is what made #0-63 exploitable from inside the cluster even though the
Ingress does not route `/dev`.

**Approach.** A default-deny policy for ingress (and later egress) in the namespace, then explicit allows: the Ingress
controller to the API ports, each service to the data stores it uses (auth-service and ingestion-service to Redis,
everything but oncall-service to Kafka, all services to Postgres), service-to-service calls that exist
(notification → incident, oncall, auth; escalation → oncall; ingestion → auth; postmortem-service has an
`incident-service.base-url` setting but no code calls it), and the
monitoring namespace to the management ports. Egress default-deny also needs DNS (kube-dns) for every pod and the
external calls: postmortem-service to the Gemini API, notification-service to Slack, the SMTP server and the SMS
provider, auth-service to the SMTP server. Needs a CNI that enforces NetworkPolicy; Minikube's default does not.

---

### 0-66. Redis and Kafka in Kubernetes have no authentication, and no data store uses TLS

**Type:** design · **Priority:** Medium · **Status:** Open (found in the 2026-09-30 infrastructure security audit;
the Postgres part is done: the Secret with #0-78, the default password in PR #444)

**Problem.**
- **Redis** (`k8s/base/infrastructure/redis.yml`) runs `redis-server --appendonly yes` with no password. It holds
  the token revocation list and the rate-limit buckets, so any pod can un-revoke a token or reset a limit. Since
  Redis 8 (2026-11-12) the image also ships the Query Engine, JSON, time series and probabilistic modules, so more
  commands sit behind the same open port (review of the Redis 8 move, security).
- **Kafka** (`kafka.yml`) listens `PLAINTEXT` with no SASL and no ACLs. Any pod can produce to `alerts.raw` or
  `incidents.lifecycle` for any tenant: since #0-92 consumers refuse a record whose header and payload disagree,
  but a forged record naming one tenant in both is taken as that tenant's.
- **Postgres** (done): since #0-78 the password comes from each overlay's `app-secrets` (`DB_PASSWORD`, passed to the
  six services that use the database and to the init script that creates the role), and the base no longer ships a
  Secret. `application.yml` used to fall back to `${DB_PASSWORD:incident_secret}`, so a run without the variable
  connected with the dev password; it now reads `${DB_PASSWORD}` with no default, and a CI step ("No service has a
  default database password") keeps it that way. No in-app check was added: Kubernetes (`secretKeyRef`) and compose
  (`${VAR:?}`) already stop a missing password with a clear message (an empty Kubernetes value gets
  through and fails like a wrong password), and for `spring-boot:run` the symptom ("password
  authentication failed", since Spring Boot leaves an unresolved placeholder in `spring.datasource.*`) is documented
  in `docs/database-roles.md`.
- No connection to any of the three uses TLS.

**Approach.** Redis `requirepass`
(or ACL users) from a Secret, wired to `REDIS_PASSWORD`, which the services already read. Kafka SASL/SCRAM with a
user per service and ACLs per topic, which also closes the forged-header path. TLS on all three once a certificate
source exists (#0-75). Pairs with #0-67.

---

### 0-67. All seven services share one database role

**Type:** design · **Priority:** Medium · **Status:** Open (found in the 2026-09-30 infrastructure security audit)

**Problem.** Every service connects as `incident_app`, which owns the database, the `public` schema and every table
in it (since #0-78 it is no longer a superuser, but as the one owner it still has every right on every table, and an
owner bypasses Row-Level Security unless a table sets `FORCE ROW LEVEL SECURITY`; and as an owner it can create
triggers and functions that run with the rights of whoever fires them, including the admin). That
each service owns its own tables (CLAUDE.md "Persistence") is a convention; the database does not enforce it. A SQL injection or code execution bug in any service, including the least trusted ones
(postmortem-service handles LLM output), can read and write auth-service's tables: Argon2 password hashes, encrypted
MFA and Slack secrets, API key hashes, auth tokens.

**Approach.** Builds on #0-78 (done: `incident_app` is no longer a superuser, `postgres` is the admin; see
`docs/database-roles.md`). One role per service that owns its tables and its
Flyway history table, with no rights on other services' tables; a separate migration role if Flyway should not run as the runtime role. Existing tables need an
ownership transfer migration per service. Decide whether each service gets its own schema (cleaner grants,
`search_path` per role) or stays in `public` with per-table grants.

---

### 0-68. SAST has never run: Snyk Code is not enabled, and CodeQL is not set up

**Type:** ci · **Priority:** Medium · **Status:** Open (found in the 2026-09-30 infrastructure security audit)

**Problem.** The `snyk-code` job in `snyk.yml` fails on every run with `403 Snyk Code is not enabled (SNYK-CODE-0005)`
(verified on the #0-61 dispatch run), and `continue-on-error: true` shows it as a success. No SARIF is produced, so
the Security tab has never had a code-scanning result, while README describes the job as "static analysis of Java
source code". GitHub's CodeQL, free for public repositories, is not configured (`code-scanning/default-setup`:
`not-configured`, languages `actions`, `java-kotlin`).

**Approach.** Enable CodeQL default setup (Java and Actions; the Actions queries also check workflows for injection
and permission problems), then remove the `snyk-code` job, or enable Snyk Code on the account if a second SAST engine
is wanted. Correct README "Security Scanning" either way.

---

### 0-69. The Snyk dependency scan fails on every run, so a new finding changes nothing

**Type:** ci · **Priority:** High · **Status:** Open — A1 done in PR #622 (owner, after `/research 0-69`, 2026-11-13); A2, B1-B3 open
(found in the 2026-09-30 infrastructure security audit; updated 2026-10-20 and 2026-11-13)
**Autopilot:** human-only · **Risk:** high · **Complexity:** high · **Depends on:** #0-158 (the date B2's ignores expire on)
**Touches:** root (pom.xml, .snyk, BACKLOG.md), ci (.github/workflows/snyk.yml), docs (README.md "Infrastructure Hardening")

**Problem.** `snyk test --severity-threshold=high` is red on every push to `main` and every weekly run, so a new
critical CVE would not change its status. The `.snyk` ignores were no sound baseline either: the Tomcat ones
(removed by #0-157) justified the risk with "All endpoints require JWT authentication", which is false (login,
health, Swagger #0-73 and the Slack webhook are public, ingestion takes API keys) and no mitigation for a Tomcat CVE,
reached before any Spring Security filter.

**State on 2026-11-13 (run 43451054483, `/research 0-69`).** 34-42 issues in each of the eight projects, 295 entries.
`.snyk` holds 9 ignores, expiring 2026-12-31 or 2027-01-01. By how each can be fixed (versions: Maven Central today):

| Group | Newest open-source release of our line | Fix |
|---|---|---|
| Spring Framework 6.2 (`spring-webmvc` Critical Arbitrary Code Injection, `spring-web` XSS / cookie without `Secure` / DoS, `spring-expression`, `spring-beans`, `spring-context-support` Directory Traversal) | 6.2.19, ours: the line's last | 7.x only, Spring Boot 4 (#0-158) |
| Spring Security 6.5 (Timing Attack, Predictable IV with CBC) | 6.5.11, ours: the last | 7.x only |
| spring-kafka 3.3, kafka-clients 3.9 (data amplification, sequential allocation) | 3.3.16, 3.9.2: the last | 4.x (Kafka 4, Renovate #165) |
| Micrometer 1.15 (CRLF Injection, memory not released), reactor-core 3.7 | 1.15.12, 3.7.19: the last | 1.16.x (a minor above what Boot 3.5 manages) / Boot 4 |
| jaxb-core 4.0.9 (XXE) | 4.0.9: the last 4.0 | Boot 4 |
| Jackson 2.21 (databind Critical deserialization, DoS), also through Flyway's `jackson-dataformat-toml` | 2.21.8 | **A1, done**: `jackson-bom.version` (Flyway needs no bump) |
| PostgreSQL JDBC (failing open) | 42.7.14 | **A1, done**: `postgresql.version` |
| Netty 4.1 through Lettuce (Critical, host mismatch, infinite loop) | 4.1.140 | **A1, done**: `netty.version` (GitHub's advisories fix the Critical and the loop by 4.1.137; Snyk names no fixed version, so the next run on main shows what it clears) |
| zstd-jni 1.5.6-4, snappy-java 1.1.10.5, at.yawk lz4-java 1.10.1, from kafka-clients | 1.5.7-26, 1.1.10.12, 1.14.0 | A2: overrides, if kafka-clients 3.9.2 takes them |
| zookeeper 3.8.6 through `spring-kafka-test` (scope `test`, not in any jar) | 3.8.8 | A2: override, or the gate leaves test scope out (check Snyk's Maven options) |

No producer enables Kafka compression (`git grep compression`), so the compression issues need a compressed batch
from someone else; Kafka in k8s has no authentication (#0-66), so that is a limit, not a fix.

**Plan (owner, after `/research`).**
- **A1 (done):** the overrides of the table, each with its Snyk ids in the root `pom.xml` comment (the #0-157 pattern).
- **A2:** zstd-jni, snappy-java and lz4-java overrides with a Kafka test that sends compressed batches; zookeeper 3.8.8
  or test scope out of the gate.
- **B1, first of B:** triage `spring-webmvc`'s Critical (Arbitrary Code Injection): what it needs and whether a service
  reaches it. Reachable: #0-158 becomes urgent and no ignore is written for it.
- **B2:** for each issue only Boot 4 fixes, an ignore in `.snyk` with a reason from reachability (which feature it
  needs, whether a service uses it), expiring on the date #0-158's ADR sets (its AC1: the migration plan, or a deferral
  with a date). An ignore "tracked for the 4.x migration" without that date is what this item exists against.
- **B3:** before 2026-12-31, re-check the 9 ignores that expire then, so the job does not turn red again for that;
  among them the two Netty ones (`SNYK-JAVA-IONETTY-16438322`, `-16438930`), whose reason, "requires Spring Boot 4 /
  Netty 4.2", may be false since 4.1 is patched up to 4.1.140 (security review of A1).
- Find out why OWASP Dependency-Check is green where Snyk reports Critical issues (another database, CPE matching, a
  suppression) before a green OWASP run is read as clean.

**Acceptance criteria.**
AC1. Every issue with a fix in the current line is fixed by an override naming its Snyk ids (A1 done, A2 open).
AC2. `spring-webmvc`'s Critical is triaged in this item, with what it needs and whether a service reaches it.
AC3. Every remaining issue has an ignore with a reachability reason and an expiry no later than #0-158's decision date.
AC4. The dependency job is green on `main`, and a new high issue turns it red.

---

### 0-70. Built images are not scanned, and no SBOM is produced

**Type:** ci · **Priority:** Low · **Status:** Open (found in the 2026-09-30 infrastructure security audit)

**Problem.** OWASP Dependency-Check and Snyk scan the Maven dependency tree only. The operating system packages of the
`eclipse-temurin:*-jre-alpine` runtime images, and the JRE itself, are scanned by nothing. CI builds all seven images
(`push: false`) but does not scan them, and no SBOM records what an image contains.

**Approach.** Scan each built image in the Docker job (Trivy or Grype, pinned by version and checksum like the Snyk CLI,
#0-61), failing on fixable high and critical findings, and emit an SBOM (Syft or `docker buildx` attestations) as a
build artifact.

---

### 0-71. Kubernetes and compose images use mutable tags, and some are not tracked by Renovate

**Type:** tech-debt · **Priority:** Low · **Status:** Open (found in the 2026-09-30 infrastructure security audit)

**Problem.**
- The service Deployments in `k8s/base` use `image: <service>:latest` with `imagePullPolicy: IfNotPresent`; the
  overlays replace the tag with `dev`, `staging` or `1.0.0`, all mutable, so a node can keep running an old image
  under the same tag.
- Third-party images in `k8s/` are not tracked by Renovate, whose `kubernetes` manager needs file patterns that
  `renovate.json` does not set: `apache/kafka:3.7.0` (compose runs 3.9.2), `redis:8-alpine` (was 7 until 2026-11-12), `postgres:16-alpine`,
  `busybox:1.36`, and since #0-42 `axllent/mailpit` in `k8s/overlays/dev/mailpit.yml`, whose tag
  `check-k8s-mail.rb` requires to equal compose's: a compose-only Renovate PR fails that check until the manifest is
  bumped by hand (ADR-0026).
- `docker/docker-compose.yml` uses `:latest` for `provectuslabs/kafka-ui`, `danielqsj/kafka-exporter` and
  `dpage/pgadmin4` (`grafana/grafana` was pinned to `13.2.3` in #0-94 step 2, as it reads every tenant's logs).

**Also (owner, 2026-11-12): a major of an image moves everywhere at once.** Four Renovate PRs bump a major in compose
only, each green on CI but each leaving the image at another version in the tests and in k8s: #165 `apache/kafka`
3.9.2 → 4.4.0 (`DeadLetterPublisherKafkaIntegrationTest` pins `apache/kafka:3.9.2`, "the compose tag" per CLAUDE.md;
k8s runs 3.7.0), #194 `redis` 7 → 8 (`MfaResetRateLimiterTest` and `PlatformRateLimiterTest` ran `redis:7-alpine`, as
k8s did; done on 2026-11-12 the way this paragraph says: compose, both tests, k8s and the mutation case of
`test-k8s-environments.sh` in one change, #194 superseded), #171 `postgres` 16 → 18 (conflicting; every Testcontainers test and k8s run `postgres:16-alpine`; 18 needs
the volume mounted one level up and an empty volume, `make dev-reset`), and #166 `eclipse-temurin` 21 → 25 in the seven
Dockerfiles (the runtime would differ from the JDK that compiles and tests, 21 in CI and the devcontainer: a decision
of its own, with #0-158). The other three are held, not merged: a major goes to compose, the Testcontainers tags and k8s in one change, or
not at all; Renovate does not see the tags in Java test code, so the grouping has to name them too (a `customManagers`
regex, or one constant per image the tests read).

**Approach.** Pin every third-party image to a version tag (and a digest where Renovate can keep it current), enable
Renovate's `kubernetes` manager for `k8s/**/*.yml`, and deploy service images by immutable tag (the commit SHA) or
digest once a registry exists. Group an image that compose and k8s both run (`axllent/mailpit`, and Kafka once its
versions agree) across the two managers in one `packageRules` entry, so both files move in one PR.
Since #0-29, `.github/scripts/check-k8s-environments.rb` refuses an untagged or `latest` image in the prod render
and a service tagged with an environment's name, but accepts any other tag (`1.0.0` included), so it does not
make prod immutable; once services deploy by digest, tighten its rule 3 to require a digest for them (its
mutation test already has a digest case).

---

### 0-72. docker-compose publishes every port on all interfaces, with default credentials

**Type:** tech-debt · **Priority:** Low · **Status:** Open — Grafana done in #0-94 step 2 (found in the 2026-09-30 infrastructure security audit)

**Problem.** Every `ports:` entry in `docker/docker-compose.yml` has the form `"5432:5432"`, which binds `0.0.0.0`,
so on any shared network (office, café) other machines reach Postgres (the services' role with `incident_secret`, and
since #0-78 the `postgres` superuser with `postgres_admin_dev`, both the `docker/.env.example` values), Redis (no password), Kafka
(plaintext), pgAdmin (`admin`), Prometheus (with `--web.enable-lifecycle`, which lets anyone
reload or shut it down), Alertmanager and every service's management port. Docker's port publishing also bypasses
host firewalls such as `ufw`. Grafana is no longer one of them: since it reads every tenant's logs (#0-94 step 2)
it is on `127.0.0.1:3000` with `GRAFANA_ADMIN_PASSWORD` (no default) instead of `admin`/`admin` on every interface.

**Approach.** Prefix every published port with `127.0.0.1:`. Services talk to each other on the compose network and
need no published ports for that; only the ports a developer opens in a browser or a client need publishing.

---

### 0-74. No way to report a vulnerability privately

**Type:** docs · **Priority:** Low · **Status:** Open (found in the 2026-09-30 infrastructure security audit)

**Problem.** The repository is public but has no `SECURITY.md`, private vulnerability reporting is off
(`private-vulnerability-reporting`: `enabled: false`), and Dependabot alerts are off (`vulnerability-alerts`: 404).
Someone who finds a vulnerability has only public issues to report it in, and GitHub's own advisory matching does not
alert on the dependency graph. Renovate updates dependencies but is not an alerting channel.

**Approach.** Add `SECURITY.md` (supported versions, how to report, expected response), turn on private vulnerability
reporting and Dependabot alerts (alerts only; Renovate keeps doing the updates). Should Dependabot's security updates
be turned on as well, its `dependabot/**` branches are refused by the ruleset `branches` (#0-272, ADR-0034 as
amended): the same change lists the Dependabot app as an `Integration` in its bypass.

---

### 0-75. The Ingress has no TLS

**Type:** design · **Priority:** Low · **Status:** Open (found in the 2026-09-30 infrastructure security audit)

**Problem.** `k8s/base/infrastructure/ingress.yml` has no `tls:` section, so login requests, JWTs and Integration API
keys cross the network in plain text, and the HSTS header every service sends is ignored by browsers over HTTP.

**Approach.** A `tls:` block per overlay with a certificate from cert-manager (or the cloud provider's), and
`nginx.ingress.kubernetes.io/ssl-redirect: "true"`. The dev overlay can keep plain HTTP on Minikube.

---

### 0-77. Should `/dev/token` require an explicit switch as well as the dev profile?

**Type:** design · **Priority:** Low · **Status:** Open (from the review of #0-63)

Not a committed fix: decide first whether it is worth doing.

**Problem.** `DevTokenController` exists whenever the `local` or `dev` profile is active, and its startup guard only
rejects a missing profile. #0-63 showed that one wrong line in a shared ConfigMap is enough to give a production
deployment the dev profile. Since #0-63 the CI check on the rendered overlays catches that, but it is a tripwire for
accidents in `k8s/`, not a property of the application.

**Approach, if taken.** Require an explicit property on top of the profile (for example
`dev.token-endpoint.enabled=true`, `@ConditionalOnProperty`), set only by `application-local.yml` and the dev overlay.
Against: a second setting to keep in sync for a dev-only convenience, and the profile check plus the CI check may be
enough. Decide before implementing.

---

### 0-79. At HPA maxima during a rolling update, the connection pools exceed what Postgres allows

**Type:** design · **Priority:** Medium · **Status:** Open (found in the review of #0-78)

**Problem.** In Kubernetes every service that uses the database keeps a Hikari pool of 5 connections
(`DB_POOL_SIZE` in `app-config`; auth-service hard-codes 5). The HPAs own the replica counts and each overlay sets
their ceilings (since #0-137, which kept the ceilings as they were): staging keeps base's 3 for auth-service and
incident-service and 2 for each of the other four, which is 70 connections; prod raises incident-service to 5 (80;
ingestion-service's 5 adds none, it has no database); dev caps every HPA at 1 (30). If every Deployment rolls at the same time, each adds one
surge pod (`maxSurge: 1`): 100 in staging, 110 in prod. (Written while #0-29 had swapped the two overlays, as
"staging 110"; corrected when #0-29 was fixed: prod is the one with the most.) Postgres runs with the default `max_connections` of 100. Since #0-78 the services' role is not a
superuser, so it cannot use the 3 connections reserved for superusers (`superuser_reserved_connections`), and gets 97.
A deploy at peak load can then fail new pods with "too many connections". Before #0-78 the margin was zero. The
Postgres pod's 512Mi memory limit also caps how far `max_connections` can simply be raised. The admin can still log in
when the services have taken every other connection, which is the reserve's purpose.

**Approach.** Decide with a measurement, not by guessing a number. The options are:
- size `max_connections` together with the pod's memory (`-c max_connections=...` on the StatefulSet);
- lower `DB_POOL_SIZE` per pod, which needs a throughput check;
- put a pooler (PgBouncer) in front once the replica counts grow.

`docs/database-roles.md` explains the arithmetic.

---

### 0-85. A tenant id with data in other services but no user can be provisioned

**Type:** design · **Priority:** Low · **Status:** Open (found in the review of #0-80; needs verification)

**Problem.** `POST /api/v1/platform/tenants` (#0-80) refuses an id only if auth-service's `tenants` table
has it, and V21 filled that table from auth-service's `users`. The other six services keep `tenant_id` as a
plain string on their own rows. If any of them holds rows under an id that never had data in auth-service,
an operator can provision that id, and its new admin sees those rows. Possible sources, to be verified:
- incident-service's `/dev/token` (dev profile only) mints a token for any tenant id, so a dev or test
  database may have incidents, on-call schedules or postmortems under such ids. Its default is
  `test-tenant`, which the README's end-to-end test uses;
- a hard-deleted tenant's users (only archive/anonymize exist today, so possibly none);
- alerts ingested under an Integration API key always belong to a tenant with a user, so probably not.

Only an operator can do this, so it is an accident or a rogue-operator risk, not an outside attack. Today
`docs/tenant-provisioning.md` tells the operator to check the id first. An id with any data in auth-service,
archived users included, is already refused: since #0-82 every auth-service table holding a tenant's data has a
foreign key to `tenants` (V31), so such an id has its row, and provisioning's insert refuses it (that replaced a
check of the users, `UserRepository.existsAnyByTenantId`).

**Approach.** First verify: list the tenant ids each service's tables hold and which of them auth-service
has no record of, on every deployed database. Then either:
- **Document and close.** If no production database can hold such ids, keep the guide's check.
- **Refuse at provisioning.** auth-service asks every service whether the id is in use, through an internal
  service-token endpoint per service; many calls, and a new cross-service dependency for a rare action.
- **Record unknown ids.** A one-off backfill of `tenants` from every service's distinct `tenant_id`,
  which blocks those ids for good.

---

### 0-87. Operator MFA enrolment is not bound to the invite

**Type:** design · **Priority:** Low · **Status:** Open (option deferred in #0-83)

**Problem.** Enabling MFA needs only a password-authenticated session. #0-83 answered the risk that a
password thief enrols their own factor with an email on every MFA change and a 24 h grace period
before the platform API accepts a new factor. That leaves a window: an owner who does not read the
email within the grace period, or whose mailbox is also compromised, does not stop it.

**Option.** For the `platform-operator` tenant, make enrolling the TOTP part of accepting the invite
(the invite link is itself proof from outside the password channel), and refuse `/mfa/setup` from a
password-only session of an operator. Existing operator accounts without MFA would then be
re-invited. Stronger, with no window, but it changes the invite flow and the operator bootstrap.

**Also possible, smaller.** A content-free alert to the platform channel whenever a
platform-operator account enables MFA (the pattern of the operator's undeliverable-notification
alert), so a second person sees it even if the owner's mailbox does not (suggested in the review of
#0-83).

**Or, with several operators.** A new operator factor counts only once a second operator admin
approves it (four eyes), so a thief who holds both the password and the mailbox still cannot pass
the platform API alone. Needs at least two operator admins, and a recovery path for a deployment
with one (suggested in the review of #0-83).

**When.** If the platform API gains more powerful actions (suspension, #0-82, has landed and is
alerted on every change; offboarding, #0-101, would be the next), or a deployment has several
operators.

---

### 0-94. Logs are plain text, with no structure, escaping or collection

**Type:** design · **Priority:** Medium · **Status:** Open — step 1 done (PR #463), step 2 done (PR #464), step 3 open (raised in the analysis of #0-91/#0-92)

**Problem (before step 1).** Every service logged plain text: six shared the pattern
`%d [%X{tenantId}] [%X{requestId}] [%X{userId}] %-5level %logger - %msg%n`, auth-service uses Spring Boot's
default. No `logback*.xml`, no encoder escapes anything. So:
- **Log injection.** Any value from outside that reaches a log line (a Kafka header such as `X-Event-Type`, a
  payload field, an HTTP header, an exception message quoting a library's input) can carry CR/LF and forge or
  split lines. #0-92 closes it for the tenant id only (a strict format checked at every entry); other fields
  rely on each call site remembering not to log them raw (`notification` `IncidentEventConsumer` does,
  others do not).
- **No machine-readable fields.** The MDC keys (tenant, request, user, Kafka message id) are only positions in a
  string, so filtering one tenant's or one request's lines, or correlating them across services, needs regexes.
- **No collection.** Neither docker-compose nor `k8s/` runs a log collector or store (no Loki, Promtail, Fluent
  Bit, Alloy, ELK): logs live in each container's stdout until it is replaced. An incident on the platform
  itself is investigated container by container, and nothing alerts on log content.

**How production systems handle it.** Structured (JSON) logs to stdout, one object per line, the encoder
escaping every value; a common field schema (ECS or similar: timestamp, level, logger, message, trace and span
ids, service, plus the platform's own tenant and request ids); a collector shipping them to a store queried by
field, with retention and access control (logs carry tenant data); trace ids from OpenTelemetry linking logs,
metrics and traces. Spring Boot 3.4+ (this project: 3.5) has built-in structured logging
(`logging.structured.format.console=ecs|logstash|gelf`), so no extra encoder dependency is needed.

**To analyse as a whole, before any change:**
- format and field schema (ECS vs Logstash vs GELF), MDC keys mapped to fields, the same in all seven services;
- local readability: JSON for containers, plain text for `spring-boot:run` (profile-dependent) or one format;
- collection and storage: which stack (Loki + Alloy is the usual fit next to the existing Prometheus/Grafana/
  Alertmanager), in compose and k8s, retention, who may read logs (they hold tenant content and PII: #0-48);
- tracing: OpenTelemetry/Micrometer Tracing for trace ids in logs (none today);
- what must never be logged (secrets, tokens, raw payloads) and how that is checked;
- CI: the smoke test and anything that greps log output.

**Decided (2026-10-08, analysis of the whole item).** Three steps, one PR each:
1. **JSON in ECS for every service — done.**
   - *Format.* Spring Boot's own structured logging, ECS on the console and in a log file if one is configured,
     set for all seven services by `shared`'s `StructuredLoggingDefaults` (an `EnvironmentPostProcessor`, added
     after the config data). ECS rather than Logstash or GELF: a standard schema with room for
     `trace.id`/`span.id` (step 3), read as is by Loki, Elastic and Grafana. ECS nests its own fields (`log.level`,
     `service.name`, `error.stack_trace`) and puts every MDC key at the top level; the set reaching the log is
     pinned (`tenantId`, `requestId`, `userId`, `kafkaMessageId`), the interceptor's `_kafkaStartNanos` excluded.
     The encoder escapes every value, so the log injection above is closed for every field, not only the
     tenant's. The six services' copies of the text pattern are gone; auth-service, on Boot's default before, is
     like the others (its break-glass command too).
   - *Enforcement.* A default can be overridden from anywhere, so `StructuredLoggingGuard` refuses to start a
     service whose effective console or file format is not `ecs`, that names a Logback file (`logging.config`,
     `logback.configurationFile`) or has one on the classpath (`logback*.xml`/`.groovy`, test ones included, in
     any jar), or whose JSON object is reshaped (`logging.structured.json.*` beyond the platform's own `exclude`:
     a renamed or excluded `tenantId` would vanish from every line), whatever set it. The one exception is `platform.logging.plain-text: true`, which a developer puts
     in the gitignored `application-local.yml` with an empty console format to get plain text in the old MDC
     pattern (the default's `logging.pattern.console`); set anywhere else it still works, and is logged as a
     warning at every start. CI's sixth structural rule (`check-structured-logging.sh`, with its own cases) fails
     on that switch in the usual spellings, and on a Logback file, in tracked files; any other way of switching
     JSON off already stops the service in the smoke test. This replaced, in review, a first CI check of format
     keys in committed configuration, which a `config/` copy, YAML flow style, quoted keys,
     `SPRING_APPLICATION_JSON` or a ConfigMap outside the repository got around.
   - *What a line must never carry* (tokens, secrets, keys, raw payloads) is a rule in CLAUDE.md, not a check: the
     encoder makes any value safe to print, not safe to disclose. The manual guards (`AuditText`, `printable()`
     in `SlackApiClient`) stay where a value goes to a tenant-readable record (audit, `notification_log`).
   - *Tests.* `StructuredLoggingDefaultsTest` runs a real `SpringApplication`: ECS fields and the MDC key set, a
     CR/LF in the message, an argument, an MDC value and an exception kept inside one line, a log file in ECS,
     a start refused for a format set in `application.yml`, by an argument, through `SPRING_APPLICATION_JSON` and
     by `logging.config`, plain text with the switch. `StructuredLoggingGuardTest` takes each refusal on its own
     (either output, case and padding, `logback.configurationFile`, every Logback file, the classpath lookup, a
     reshaped JSON object, the switch honoured only when true and logged, both environment-variable spellings). A
     packaged service jar logs JSON from its first line (checked on oncall-service).
   - *Not covered:* a deployment outside this repository setting the switch on purpose (whoever can, can also
     change the image; it is logged), and the content of an exception's message (escaped, not filtered).
2. **Collection — done (decided 2026-10-09).** docker-compose only: `docker-socket-proxy` → Alloy → Loki, read in
   Grafana (Explore → Loki), every new image (and Grafana) pinned by tag. k8s has no monitoring at all (no Prometheus, Grafana or
   Alertmanager), so logs there come with the rest of it, in #0-106, not alone.
   - *Collection.* Alloy (`docker/alloy/config.alloy`) discovers the containers named `incident-*` (the filter does
     not depend on the compose project name) and reads their stdout from the Docker API. Labels stay few and
     bounded: `service` (the compose service), `container`, `level` (from ECS's `log.level`). `tenantId`,
     `requestId`, `userId` and `kafkaMessageId` are **structured metadata** of each line, queryable
     (`| tenantId="acme"`) without a stream per value: the cardinality reason the `tenant` tag left
     `kafka.records.received` in #0-92. Only the services (compose names ending in `-service`) are parsed
     (`stage.match`): another container's JSON (kafka-ui, a library image) sets no level and no identifiers, as its
     values are not the platform's and as labels could add streams without bound. Lines that are not JSON
     (Postgres, Kafka, Redis) are kept unparsed. A service's level outside TRACE..ERROR (JSON of its own on its
     raw stdout) becomes `OTHER`, so `level` has at most six values. The other containers' raw lines are kept too,
     on purpose, under the same 15 days: an incident on the platform is often in Postgres, Kafka or the proxy, not
     only in the services. They may carry tenant content (a Postgres error quoting a row, a Kafka UI request), so
     they get the same access rules as the services' lines, nothing looser. A
     service run with `spring-boot:run` is no container and is not collected, nor is auth-service's break-glass
     command (`docker compose run --rm`, docs/tenant-provisioning.md: its container is not named `incident-*` and is
     removed when it ends); its audit events are recorded as usual, its log lines go only to the operator's
     terminal. Positions are kept on a volume, so a
     restarted Alloy does not resend everything.
   - *Docker API.* Through `tecnativa/docker-socket-proxy`, never the socket: the socket is root on the host,
     and `:ro` protects the file, not the API. The proxy answers GET on `/containers` and `/networks` (Alloy's
     discovery lists both) and refuses the rest, every POST (exec, stop, create) included, and is on an
     `internal` network with Alloy alone. Rejected: the socket mounted in Alloy (the usual tutorial; a compromised
     collector would own the host) and Docker's Loki logging driver (a plugin on every developer's host, and a
     `logging:` block in every service). *Not covered:* the proxy cannot narrow `/containers` further, so whoever
     controls Alloy can still read every container's environment (secrets included, Grafana's password too, through
     inspect) and files (archive, export); and `attach/ws`, a GET that upgrades to a websocket able to feed a
     container's stdin (checked: 101), harmless here as no container keeps stdin open. Much less than root on the
     host, but not nothing. The proxy is pinned by
     digest (the one container with the socket) and hardened (read-only root with a tmpfs for its rendered config,
     every capability dropped, `no-new-privileges`, 128 MiB), and the smoke test fails if a write gets through it or its
     network is not internal. The way
     past it, should it matter, is a collector with no Docker API at all: `loki.source.file` over Docker's
     `/var/lib/docker/containers` mounted read-only (works on a Linux host, not inside Docker Desktop's VM, so not
     for the developers' machines) or a logging driver; kept for k8s, where Alloy reads the kubelet's files (#0-106).
   - *Retention and access.* 15 days (`retention_period: 360h`, compactor `retention_enabled`; without it Loki
     deletes nothing), the same as Prometheus: one window for investigating an incident on the platform from both,
     and no tenant content kept longer. Lines older than 7 days are refused, and so is a line about an hour behind its stream's newest (Loki's
     out-of-order window): an Alloy that lost its positions re-reads old Docker logs, those lines are dropped and
     `LogsDropped` fires once (seen in testing). Loki has `auth_enabled: false` (one
     org): whoever reaches it can read, push and query every line. So it publishes no port, its delete API is off
     (`deletion_mode: disabled`; retention does not need it), and it is on the internal `logs` network alone with
     Alloy, Grafana and Prometheus; Alloy, whose HTTP API shows its config, is on `logs` and `docker-api` only. The
     services, kafka-ui, pgAdmin and the rest are on `default` and cannot reach either (a first version had both on
     `default`, where any compromised container could read every tenant's logs and erase lines). Grafana is its
     only reader, so who may read the logs is who may log in to Grafana; it is on `logs` (Loki and Prometheus are
     there) and on `grafana-ui`, a network of its own only to publish its port, not on `default`: from there a
     compromised container could log in (an old volume still has `admin`) and query Loki through Grafana's
     datasource proxy, around the `logs` network (found in the third review). The smoke test checks that none of
     the proxy, Loki, Alloy and Grafana is on `default` in the compose file, that Loki and Alloy (and Grafana when
     it runs) do not answer from the services' network (only a curl DNS, connect or timeout error counts, never a
     docker failure) and the proxy is on internal networks only, and that Loki and Alloy answer on `logs`; it also pins exactly who is on
     `logs`, `docker-api` and `grafana-ui`, and that the first two are internal, so adding a service or a UI
     image to one of them fails CI.
     Grafana was `admin`/`admin` on every interface (#0-72); since it reads tenant content it is published
     on `127.0.0.1` only, its admin password is `GRAFANA_ADMIN_PASSWORD` with no default (empty in
     `.env.example`, so compose refuses to run until a developer sets one; CI sets a dummy) and its image is
     pinned (`13.2.3`, was `latest`). The password applies to a new `grafana_data` volume only; an older one keeps
     `admin` until reset (README Step 5), and `make dev-up` warns while Grafana still accepts `admin`/`admin`, or when the password is under 16 characters (`docker/grafana-password-check.sh`, reading it as compose does: BOM, `export`, quotes, inline comments, and a `$` outside single quotes said to be interpolated rather than measured; its 28 cases, with a stub curl, run in CI's build job, `.github/scripts/test-grafana-password-check.sh`).
     Grafana sends nothing it does not need (usage reporting, update and plugin checks, news feed off) and installs
     no plugin from its UI, as `grafana-ui` gives it a route out. Memory is capped (Loki 1 GiB, Alloy 512 MiB, about
     150 and 80 MiB in use when measured), so a heavy query cannot starve the services on a laptop or CI runner;
     Loki also runs with `GOMEMLIMIT` and bounds each query (no longer than the retention, 8 parallel parts and 16 for the TSDB index (128 by
     default), 500 series, 2000 lines, 2 GB read, 1 minute (the HTTP server's timeouts, 30 s by default, raised to 70 s so they do not cut it first), 4 at once; the index-stats and volume caches off), and its ingestion rate is written out (4 MB/s, bursts of 8), which caps the rate, not the
     disk. Its WAL replay is capped at 400 MB (the default, 4 GB, is above the container's limit: after one OOM
     kill the replay would pass it again and Loki would restart for ever). Alloy has `GOMEMLIMIT` too and sends no
     usage report. Loki and Alloy are hardened like the proxy (read-only root, no capabilities, no privilege
     gain), Alloy running as its image's `alloy` user (473) rather than root; a line over 64 KB is cut (4 queries x 2000 lines x 256 KB, Loki's own size, would not fit 1 GiB), not
     refused (a refusal would count as a drop). `LogPipelineRestarting` (two restarts in 30 minutes) covers the
     restart loop `LogPipelineDown` cannot see, as every `up=1` between restarts resets its 5 minutes. Alloy's
     and Loki's own lines are collected too, on purpose (they are where a pipeline problem shows); while Loki is
     down, Alloy's errors about it wait in its queue like any other line. Grafana 13 downloads app plugins from grafana.com at start (seen: advisor, the Drilldown apps,
     Pyroscope); `GF_PLUGINS_PREINSTALL_DISABLED` stops it, as none is needed where every tenant's logs can be
     read. No access per tenant: the logs are the platform's, read by its
     operators. One tenant's lines cannot be deleted before the retention is up: #0-101. Usage reporting to
     Grafana Labs is off. Docker keeps at most 3 x 10 MB of each container's json-file log (`x-logging` in
     compose; it grew without bound before), Alloy having shipped it.
   - *Alerts on the pipeline* (`logs` group in `prometheus.rules.yml`, all `high`, to the platform webhook): a
     pipeline that stops says nothing by itself. `LogPipelineDown` (Loki or Alloy unreachable for 5 minutes),
     `LogPipelineRestarting` (two restarts in 30 minutes, at once: a loop keeps `up` mostly 1, so
     `LogPipelineDown` stays quiet; a first version, three in 15 minutes, missed a slow loop of one OOM kill
     every 6-10 minutes), `LogsNotFlowing` (Alloy sent no line for 15 minutes while up and discovering: a
     renamed container, lost targets; a live stack is never silent that long, as the proxy alone logs each
     discovery call; 112 lines a minute was the fewest in 3 idle hours, measured),
     `LogPipelineNotScraped` (no `up` series for either for 5 minutes: a scrape job removed or renamed, which
     `LogPipelineDown` cannot see; added in review),
     `LogDiscoveryFailing` (Alloy's Docker discovery kept failing for 5 minutes: a 2-minute window, as a 10-minute
     one let a single failed refresh fire it, e.g. the proxy is
     down: Alloy's own component health stays "healthy" then, found by stopping the proxy) and `LogsDropped` (any
     line Alloy gave up on, per reason; lost for good; late by design, as Alloy retries a batch for about 8.5
     minutes first, its backoff written out in `config.alloy`; the counter exists at 0 for every reason from
     Alloy's start, so the first drop counts). Rotation bounds what an Alloy outage can catch up on: a chatty
     service fills its 3 x 10 MB in minutes, and lines rotated away meanwhile are lost uncounted. promtool tests for each (sustained, blip, idle, other
     job/mechanism), and `routes test` lines in CI. Alerts on what the lines say: #0-107.
   - *CI.* `validate-monitoring-config` runs `loki -verify-config`, `alloy validate` and `alloy fmt` (canonical
     form) on the images it reads from the compose file, so the tags cannot drift apart. The smoke test starts the pipeline with the services and runs
     `.github/scripts/test-log-collection.sh`: every service's lines are in Loki with a `level`; a probe
     container's JSON line has its level as a label and `tenantId`/`requestId` as structured metadata, never
     labels; a line that is not JSON arrives unparsed; the proxy, asked from Alloy's network, answers Alloy's
     reads and refuses writes (aimed at a container that does not exist, so a misconfigured proxy cannot make the
     check stop a real one) and other reads; every network of the proxy, Loki and Alloy is internal, and neither
     Loki nor Alloy answers from the services' network; a non-service container's JSON is not parsed. One
     deadline for the whole run (4 minutes; one per check could add up past the job's timeout), and every request
     to Loki has its own 10 s limit. Breaking the `service` relabel, the level path, the tenant mapping, the
     services-only match, `POST=0`, `internal` or Loki's network makes it fail (checked). `test-postgres-roles.sh`
     checks compose refuses to run without `GRAFANA_ADMIN_PASSWORD`, as it does for the database passwords.
3. **Tracing — open.** Micrometer Tracing with OpenTelemetry: `trace.id`/`span.id` in every line, `traceparent`
   across HTTP and Kafka (the header half of #0-95), so one alert can be followed from ingestion to its notifications.

### 0-95. Kafka messages have no envelope (correlation id, schema version, producer)

**Type:** design · **Priority:** Low · **Status:** Open (a `TODO` in `AlertKafkaProducer` that cited no backlog
item, found in the review of #0-91/#0-92)

**Problem.** A record is its domain payload plus headers (`X-Tenant-Id`, a copy of the payload's tenant since
#0-91; `X-Event-Type` on `incidents.lifecycle`). Nothing carries a correlation id from the alert through the
incident to its notifications, a schema version, or the producing service and time, so tracing one alert
across services, replaying with context or evolving a payload shape has nothing to go on.

**Options.** A typed `KafkaEnvelope<T>` in `shared` (routing metadata next to the payload; every producer and
consumer changes, a deserialization strategy for both shapes during a migration), or standard headers
(W3C `traceparent` via Micrometer Tracing / OpenTelemetry, a schema-version header) with payloads unchanged.
The tenant stays the payload's either way (#0-92). Justified together with tracing (#0-94) or when producers
and consumers multiply; not before.

### 0-97. Kafka consumers on `DefaultErrorHandler`, and a dead-letter replay

**Type:** design · **Priority:** Low · **Status:** Open (option deferred in #0-96)

**Problem.** Since #0-96 every consumer decides each record's fate itself, in `MANUAL_IMMEDIATE` mode, through
`DeadLetterPublisher` (`deadLetterThenAcknowledge`, `redeliverLater`, `redeliverIfTransientElseDeadLetter`) and
`KafkaFailures`. That is correct, but six consumers repeat the same catch blocks, and nothing stops a new one from
acknowledging too early or returning without acknowledging, which skips the record (`DeadLetterPublisherKafkaIntegrationTest`).
A transient failure is retried every 5 s, with no backoff, until its redelivery deadline (30 min, in memory per
instance, `RecordRedeliveries`). And nothing reads the dead-letter topics: a record put there is kept, not processed.

**Options.**
- Spring Kafka's `DefaultErrorHandler` with a recoverer built on `DeadLetterPublisher` (the tenant-less record,
  the `AuditText` reason and the `X-Tenant-Unresolved` marker of #0-92 stay there): listeners throw, the
  container retries with an exponential backoff, a non-retryable exception (or `KafkaFailures` says not
  transient) goes to the recoverer, which waits for the copy before the offset is committed. One place for all
  consumers; `AckMode.RECORD`, no `Acknowledgment` in the listeners; an exponential backoff instead of a fixed
  5 s, and the deadline expressed as the handler's (`ExponentialBackOffWithMaxRetries` or a max elapsed time).
- A replay tool for the dead-letter topics: it must resolve the tenant again from the original payload (README
  "Infrastructure Hardening": the topics' content is untrusted until Kafka ACLs, #0-66), and deduplicate copies
  stored twice by `sourceTopic`, `sourcePartition` and `sourceOffset` (at-least-once since #0-96).

**When.** When consumers multiply, or when the first dead-lettered record has to be processed.

---

### 0-98. MFA recovery verifies the person by procedure only

**Type:** design · **Priority:** Low · **Status:** Open (left out of #0-90 on purpose)

**Problem.** The operator-assisted MFA recovery of a customer tenant's only admin (#0-90) records how the
operator verified the person (`MfaVerificationMethod` and a note), but the platform checks none of it. It holds
no contact of the tenant independent of the admin's own account (`tenants.first_admin_email` is usually the very
mailbox that may be compromised), and a `DNS_TXT_RECORD` verification is the operator's own lookup. The waiting
period and the notice to the account are the platform's safeguards; the verification itself rests on the
operator following docs/tenant-provisioning.md.

**Approach.** Record verified contacts per tenant at onboarding (a phone number, a billing or security contact,
the customer's domain), editable only through the platform API with the same rules; let the recovery request name
which contact was used, and for a domain have auth-service look the TXT record up itself (a value it generated,
on `_incident-platform.<domain>`), refusing the request until it matches.

**When.** When customers are onboarded under contract (a contact exists anyway), or when a recovery request is
disputed.

---

### 0-99. Public token endpoints have no request limit

**Type:** security · **Priority:** Low · **Status:** Open (found in the security review of #0-90)

**Problem.** auth-service's public endpoints that take an emailed token (`POST /api/v1/auth/reset-password`,
`/accept-invite`, and since #0-90 `/mfa-recovery/cancel`) have no request limit. A token is 32 random bytes,
stored as a hash and single-use, so guessing one is out of reach; an unauthenticated flood of invalid tokens still
costs a database lookup and a WARN line each. Login has its own brute-force protection; these do not.

**Approach.** One limiter for the public token endpoints together, not one per endpoint: per client address (the
Ingress's forwarded address, trusted only from the Ingress) and in total, in the Redis bucket4j setup ingestion
uses, fail-open like it (a refused recovery or password reset is worse than a flood that Redis's absence lets
through); 429 with Retry-After; the WARN for an invalid token sampled or counted instead of logged per request.

**When.** Before the platform is exposed to the internet without a WAF or rate limit at the edge.

---

### 0-101. Offboard a tenant

**Type:** design · **Priority:** Medium · **Status:** Open (split out of #0-82)

**Problem.** A tenant can be suspended (#0-82) but not ended: a customer who leaves keeps its data in all
seven services (incidents, audit, notifications, on-call, postmortems, users, teams, keys, Slack
workspace) and in Redis, with no export and no deletion short of editing the databases.

**Approach.** The pattern of Azure's tenant life cycle and AWS SaaS Lens: on request, suspend the tenant
in full and move it to `OFFBOARDING`; export its data (a signed link to the account owner for a limited
time); a grace period in which it can still be resumed; then an orchestrated, resumable, idempotent
deletion in every service (an internal per-service "delete tenant" step, the orchestrator in auth-service
recording each one), Redis included; then `OFFBOARDED`, a tombstone that keeps the id taken (ties into
#0-85). Decide first: the export format, the grace period, the audit trail's retention (often longer than
the customer), backups, and whether the destructive step needs a second operator (#0-87). Run it from an
approval, keep a tested runbook. The platform's own logs too (since #0-94 step 2): Loki keeps every tenant's
lines for 15 days in one org with no tenant label, so one tenant's cannot be deleted sooner; either the
offboarding waits out the retention (state it in the export/erasure answer), or it uses Loki's delete API with
a `tenantId` structured-metadata filter (needs `deletion_mode` set and the compactor's delete requests; to be
tried).

**When.** Before the first customer leaves, or the first erasure request for a whole organisation.

### 0-102. The pause of suspended tenants' background work at scale

**Type:** performance · **Priority:** Low · **Status:** Open (found in the review of #0-82 step 2b)

**Problem.** `PausedTenantsSync` (notification-, escalation-, postmortem-service) asks auth-service about every
tenant with waiting work, one call each, serially, every 10 s, and the sync interval equals the status cache's TTL,
so nearly every call misses the cache: about 3 services x N tenants / 10 s on `/internal/tenant-status`. Its
candidate queries (`SELECT DISTINCT tenant_id ... WHERE status ...`) and the schedulers' `NOT EXISTS` read every
pending row of a paused tenant on each run, as the partial indexes they use do not hold `tenant_id`; a tenant held
with nothing waiting is still asked about every run (it must be, to see its resumption); a tenant held
for weeks with alerts still flowing (notifications are written meanwhile) makes every poll walk its backlog.
`notification_queue` has no `tenant_id` index for the resumption's UPDATE. Fine at today's scale; not at
thousands of tenants with work waiting. A run that runs out of its budget leaves the rest to the next (which goes on
after it), so at that size a suspension takes several runs to reach every service (the timers no longer depend on it:
the pause is measured from `suspended_at`).

**Approach.** Measure first (the provider's cache hit/miss counters, `EXPLAIN ANALYZE` on a seeded database).
Then, as needed: a sync interval at least twice the status cache's TTL (most lookups then hit the cache) or
lookups fanned out a few at a time on virtual threads instead of one after another; a partial index
`(tenant_id) WHERE status = 'PENDING'` per work table (the candidate query becomes an index-only scan); a batch
status endpoint in auth-service (a service token per tenant today: a tenant-less list
would need a second purpose token, CLAUDE.md's deny-by-default rule), or a sync interval above the TTL; `tenant_id`
in the partial pending indexes (`CREATE INDEX CONCURRENTLY`, alone in its migration, with
`spring.flyway.postgresql.transactional-lock: false`).

**When.** Before tenants with work waiting number in the hundreds, or when auth-service's status endpoint shows in
its own latency.

---

### 0-105. The email channel's worst-case send is not checked against the scheduler lock

**Type:** performance · **Priority:** Low · **Status:** Open (found in the second review of #0-103)

**Problem.** `NotificationScheduler` checks its budget between entries, and since #0-103 refuses to start unless
budget + 30 s + each channel's `NotificationChannel.worstCaseSendTime()` fits its 4-minute ShedLock. Only Slack
declares one (about 51 s). Email and SMS return zero, so they share the fixed 30 s margin with the entry's database
writes and the Slack workspace lookup in auth-service. An SMTP server that accepts the connection and then stalls
costs up to `mail.smtp.connectiontimeout` + `timeout` (+ `writetimeout`) per command, 5 s each by default, over
several commands of one session; with Slack, SMTP and auth-service all hanging at once, the entry in flight could
outlive the lock and a second replica send the same notifications. Not new with #0-103 (the margin always assumed
it), but now there is a place to say it.

**Options.** `EmailNotificationChannel.worstCaseSendTime()` derived from the `spring.mail` timeouts and a bound on the
commands of one send, if JavaMail gives one; or a hard deadline on the send (a `TimeLimiter`, or the session
closed after a total timeout), which bounds it whatever the protocol does and is then what it declares. The same
for SMS once it has a real provider.

---

### 0-106. Kubernetes has no observability stack

**Type:** design · **Priority:** Medium · **Status:** Open (found in the analysis of #0-94 step 2)

**Problem.** `k8s/` deploys the seven services, Postgres, Redis and Kafka, and nothing that watches them: no
Prometheus, Alertmanager or Grafana, so none of the alerts in `docker/prometheus.rules.yml` (the operator's email,
the dead man's switch, #0-16) exist in a cluster, and since #0-94 step 2 no log collection either: logs live in
each pod's stdout until it is replaced. Everything in `docker/` (compose) is all the platform has.

**Approach (to analyse).** The usual way is the kube-prometheus-stack / Grafana's Kubernetes monitoring Helm charts,
or the same components as Kustomize manifests: Prometheus (or Alloy as the scraper) with the same rule file, Alertmanager with
the same routes, Loki, and Alloy as a DaemonSet reading `/var/log/pods` (no Docker socket: the kubelet's files, with
RBAC for pod metadata only). Retention and access as decided for compose in #0-94 step 2; a managed backend is the
other option. Touches #0-64 (securityContext) and #0-65 (NetworkPolicy: who may reach Loki).

### 0-107. No alert reads log content

**Type:** design · **Priority:** Low · **Status:** Open (left out of #0-94 step 2 by decision)

**Problem.** Since #0-94 step 2 the platform's logs are in Loki, but nothing reads them for alerts: Loki's ruler is
off (`docker/loki.yml`). Most signals already are metrics with alerts (errors per service, failed deliveries, the
outbox, Kafka redeliveries), so this is for what only a line shows, e.g. `StructuredLoggingGuard`'s WARN that
plain-text logs were switched on in a deployment (#0-94 step 1), or a burst of ERROR lines from a service whose
metrics look healthy. Also a service that stops logging: `LogsNotFlowing` (#0-94 step 2) fires only when Alloy
sends no line at all, and `docker-socket-proxy` logs each of Alloy's discovery calls, so one service, or all seven,
going silent never fires it; a per-service query on the lines (`absent_over_time` per `service`) would.

**Approach (to analyse).** Loki's ruler with LogQL alerting rules sent to the same Alertmanager (rules in the repo,
tested like the Prometheus ones if a tool allows), or recording rules turning a log query into a metric that a
Prometheus rule alerts on. Only for signals no metric gives.

---

### 0-108. Architecture tests (ArchUnit) for the decided patterns

**Type:** ci · **Priority:** Medium · **Status:** Open
**Autopilot:** not-ready (human-only: `architecture-tests/` and `.ai/rules/` are Owner-only) · **Risk:** low ·
**Complexity:** medium · **Depends on:** —

**Problem.** The decided patterns of `.ai/rules/review/architecture.md` §3 and SEC-04 are enforced only by review.
Several have been broken before (#0-47 `= 0L` on `@Version`, #0-83 a bulk `@Modifying` without
`flushAutomatically`), and the seeded-defect benchmark plants exactly these (P-06 ARC-22, P-07 ARC-23, P-08 ARC-25).
With unattended agents writing code, a rule that only a reviewer checks is a rule a reviewer can miss; a test that
fails in the autopilot's test gate (`run-tests.sh`, before the panel) also costs a round less than a finding.

**Approach.** A test module `architecture-tests` (test scope only, depends on `shared` and every service) with one
ArchUnit rule per invariant, each `.because("<rule id>: <why in one sentence>")`, so the failure names the rule a
change broke. Candidates, re-checked against `main` on 2026-11-01 (a grep, not ArchUnit: the module's first run
gives the real count):
1. **ARC-23.** A `@Scheduled` method's class takes its lock: the method has `@SchedulerLock`, or its class holds a
   `LockingTaskExecutor` (`AuditOutboxRelay`, `PausedTenantsSync` lock programmatically), or the method is marked
   per-replica (see Decided below). Today two jobs run on every replica on purpose (`TenantWebSocketSessions`,
   `OperatorTenantBootstrap.refreshPendingGauge`), with the reason only in Javadoc, which ArchUnit cannot read.
   Label: Backed by (whether a job changes shared state, and whether the executor wraps the body, stay reviewed).
2. **ARC-22, SEC-04.** `KafkaTemplate.send` is called only with a `ProducerRecord` (no `send(topic, ...)`
   overload) and only from the sender classes of today: `AlertKafkaProducer`, `AuditEventKafkaSender`,
   `IncidentEventKafkaSender`, `DeadLetterPublisher`. (The first wording, "only `TenantRecords` /
   `DeadLetterPublisher`", was false: three senders call `send(record)` with a record `TenantRecords` built.)
   Catches P-06 (a direct send from a new class). Label: Backed by (that the record comes from
   `TenantRecords.forTenant` is data flow, not visible to ArchUnit).
3. **ARC-25.** A `@Version` field is `Long`, and no constructor of its class writes it (a field initialiser
   `= 0L` compiles to a write in every constructor, so a bytecode rule sees it; no source-level test needed).
   Catches P-08. Label: Backed by (whether a new entity needs `@Version` at all is ARC-25's judgement).
4. **ARC-26.** Every `@Modifying(clearAutomatically = true)` also sets `flushAutomatically = true`. The rule is
   the whole invariant. Label: Enforced by (`build-and-test`, a required check of `main`).
5. **ARC-24.** No `@KafkaListener` method, and no class holding one, is `@Transactional`
   (`IncidentEscalationEventConsumer` was, and was fixed). Label: Backed by (acknowledgement paths stay reviewed).

Dropped from the first list: "no class of one service depends on a package of another; `shared` on none". Every
service is its own Maven module, so such a dependency needs a POM entry (`review-k8s`, Factory guards' POM step),
and `shared` → service is a cycle Maven does not build: the rule would guard what the build already guards.

Violations of `main` are fixed or marked per-replica in the same PR, not frozen: `FreezingArchRule` and its store
only if the first run finds a violation that cannot be fixed there, each one listed in this item with its reason
(a store is a file a change could edit to pass).

**Decided (owner, 2026-11-01).**
- All five candidates go in.
- A per-replica job is marked by an annotation in `shared` (e.g. `@PerReplica("<reason>")`), which the ArchUnit rule
  accepts and the reviewer judges: ARC-23's "says why" moves from Javadoc to the annotation. Not an allow-list in the
  test: `architecture-tests/` is Owner-only, so every item adding a legitimate per-replica job (clean pattern C-01)
  would stop at the test gate and wait for the owner.

**Acceptance criteria.**
AC1. `./mvnw verify` runs the architecture tests in "Build, Test & Coverage" and they pass on `main`.
AC2. Each rule fails a fixture that violates it (one negative test per rule), and its message starts with the rule id.
AC3. `.ai/rules/review/architecture.md` (and `security.md` for SEC-04) carries each rule's label, "Enforced by" or
     "Backed by", naming the test; `check-rule-claims.rb` passes. CODEOWNERS covers the module
     (`check-protected-paths.sh`).
AC4. The benchmark stays true: `seed-bugs` runs no test gate before the panel (only `seed-compile.sh`, #0-181), and a
     reviewer spends no finding on an "Enforced by" rule (`_common.md`). Every pattern of `patterns.md` whose rule
     becomes "Enforced by" is retired with that reason; a "Backed by" pattern stays (the rule is still reviewed).
AC5. README "Infrastructure Hardening" lists the control.

**Touches:** `architecture-tests/` (new), root `pom.xml` (`<modules>`), `.github/CODEOWNERS`,
`.ai/rules/review/architecture.md`, `.ai/rules/review/security.md`, `.ai/audit/benchmark/patterns.md`, README
"Infrastructure Hardening", `shared` (the annotation) and the two per-replica jobs.

---

### 0-110. Maven Enforcer: allowed repositories and pinned plugin versions

**Type:** ci · **Priority:** Low · **Status:** Open
**Autopilot:** not-ready · **Risk:** high · **Complexity:** low · **Depends on:** —

**Problem.** `mvn verify` runs every plugin a POM declares. An unattended change to a POM can add a plugin or
a repository, and the build runs that code with the network and files of wherever it runs. Review and
`factory-guards.yml` (a POM supply-chain change needs the owner's approval) are the only checks.

**Approach.** `maven-enforcer-plugin` in the root POM: `requirePluginVersions`, `banRepositories` /
`requireNoRepositories` (Maven Central only), `banDuplicatePomDependencyVersions`, and `bannedDependencies`
for known-bad coordinates. Root POM is a CODEOWNERS path.

**Acceptance criteria.**
AC1. A module declaring a plugin without a version, or a `<repository>`, fails `./mvnw verify`.
AC2. The current build passes unchanged.

---

### 0-111. OpenAPI contract diff on pull requests

**Type:** ci · **Priority:** Low · **Status:** Open
**Autopilot:** not-ready · **Risk:** low · **Complexity:** medium · **Depends on:** —

**Problem.** A change to a controller can change the public API (a removed field, a new required
parameter) without any check noticing; the Angular frontend (and any API client) finds out at runtime.

**Approach.** Generate each service's OpenAPI document in CI (springdoc at build time) and diff it against
`main` (openapi-diff); a breaking change fails unless the PR carries the owner's approval, the same rule
`factory-guards.yml` applies to test tampering. Interacts with #0-73 (OpenAPI public in every profile).

**Acceptance criteria.**
AC1. A PR removing a response field fails the check; adding an optional field passes.
AC2. The check's result names the endpoint and the breaking change.

---

### 0-112. Mutation testing on the classes a PR changes

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Low · **Status:** Open
**Autopilot:** not-ready · **Risk:** low · **Complexity:** medium · **Depends on:** —

**Problem.** Coverage (#0-57) proves lines ran, not that tests would notice them change. The reviewers'
behaviour → test map is a judgement by a model. Nothing measures it.

**Approach.** PIT (`pitest-maven`) on the classes changed by a PR only (`scmMutationCoverage` or an explicit
target list), threshold start at 60% and raised later; informational for two weeks, then required.

**Acceptance criteria.**
AC1. A PR reports the mutation score of its changed classes in the job summary.
AC2. Once required, a score under the threshold fails the check.

**Also (the analysis of tstack, 2026-11-16).** It belongs with ADR-0055 stage 6b (deterministic gates), beside
#0-263, which proves a bug fix's test on the old code; this generalises it to every type. The factory ships many
items that only add tests (#0-58, PR #639: 100% of both classes' lines), where line coverage says nothing of what the
assertions check; mutation score does. Scoped to the classes of the diff, as above, or it is slow and noisy.

**Also (the analysis of 100x-engineer-skill, github.com/DeadInternetStudios/100x-engineer-skill v0.1.7,
2026-12-09).** Its `100x verify mutate` shows the report worth copying: killed, survived, invalid and timed-out counts
with the seed and the sample size, the score without the timeouts, and *every survivor read* (a survivor is a defect
the tests missed or an edit no one could see; only a reader tells which), never a word like "strong". An outside test
of it planted 92 defects and 7 survived (its issue #26), which is the case for reading survivors, not for trusting a
score. PIT is a new build plugin, so adding it stays the owner's decision (`plugins/autopilot/rules/implementation.md`).

---

### 0-116. The devcontainer firewall does not bind code an agent runs

**Type:** design · **Priority:** High · **Status:** Open (carried out by migration stage 2, then C, ADR-0055); accepted for shadow mode (decision 2026-10-09); must be done before phase 3 (auto-merge)
**Autopilot:** human-only · **Risk:** high · **Complexity:** high · **Depends on:** —
**Stage 2 (#0-238, ADR-0056):** narrowed, not closed. In the build VM the Docker that code an agent runs gets root
over is the VM's, which mounts nothing of the Mac; that code still holds the VM (the bot's token and Claude Code's
login in the devcontainer's volumes) and reaches the Mac's loopback services (Grafana with every tenant's logs, Ollama, anything bound to `127.0.0.1`) through Lima's user-mode network (#0-240).
**ADR-0057 (2026-11-14, spike approved by the owner):** in the build VM, AC1 and AC2 hold. The VM's Docker is rootless,
so root in any container a test starts is the unprivileged `factory`; root's `FACTORY-EGRESS` lets `factory` reach DNS
and an allow-list only. Checked as `dev` through `docker`: a `--network host` or bridged container reaching
`example.com`, and one reaching the Mac's `127.0.0.1`, are rejected; `iptables` flushes and writes to the VM's `/etc` do
not reach the VM; the gate passes (639 tests). `create.sh` checks the boundary on every VM. Left open: code still reads
what `factory` holds (the devcontainer's volumes with the bot's token and Claude Code's login, stage 4 of ADR-0055),
and on the Mac nothing changed. This item closes with #0-238's AC5, once the autopilot runs only in the build VM.

**Problem.** The devcontainer's firewall (`.devcontainer/init-firewall.sh`) is `iptables` in the same network
namespace the agents run in, and it holds only while nothing there is root. Testcontainers needs Docker, so
the container reaches the host's Docker (docker-outside-of-docker), and Docker access is root over the
devcontainer itself: `docker exec -u 0 <this container> …` works from `dev` (checked 2026-10-09), and so
would a container on the host network or in this container's network namespace. Code an agent writes and
runs (a test) can therefore drop the firewall or send data out around it, read files the agents' tools may
not (`docker/.env`, `application-local.yml`), and start containers outside it. The agents' own commands
are still bound: `Bash(docker *)`, `curl` and `sudo` are denied in `.claude/settings.autopilot.json`, and
the hooks refuse what they can recognise.

**Decided for now (2026-10-09).** Accepted while the autopilot runs in shadow mode: the machine account's
token reaches this repository only, CI runs on every PR, the owner reads each PR before merging, and the
autopilot cannot merge. Recorded in `docs/ai-factory.md` ("What isolates what") and README "Infrastructure
Hardening". Not accepted for unattended merging: this item is a precondition of phase 3.

**Options (to analyse before implementation).**
- **A. No Docker in the devcontainer.** The firewall becomes a real boundary (no root for `dev`); the
  test gate runs unit tests only and Testcontainers tests run in CI alone, so items touching repositories,
  migrations or Kafka show their failures only on the PR.
- **B. A filtering Docker API proxy (recommended).** The container gets a proxy instead of the socket,
  deny by default on the request body: no `exec` into the devcontainer, no `Privileged`, no `CapAdd`, no
  host or `container:` network mode, no host PID, no bind mounts outside an allow-list, and only listed
  images (`postgres:16-alpine`, `apache/kafka`, Ryuk): an image name is itself a channel, as pulling
  `<host>/<data>:tag` contacts that host. The path-only proxy used for Alloy (#0-94 step 2, tecnativa)
  cannot inspect bodies, so this is a component of our own, with its own tests, kept in step with the
  calls Testcontainers makes.
- **C. The boundary outside the container**: a separate VM (Lima, Colima) or cloud runner whose egress is
  filtered at the host or hypervisor. A second Docker daemon for the tests (dind) on Docker Desktop needs
  `--privileged`, from which escaping into Docker Desktop's VM, which has the internet, is easy.

**Also: Claude Code's Bash sandbox** (found in `/research 0-235`, 2026-11-13; not measured). `sandbox.filesystem.denyWrite`
binds the commands an agent runs and the processes they start, Maven's included, and `sandbox.network` proxies their
egress; hooks run outside it, so `factory-ops-bash.sh` keeps its marks; `failIfUnavailable` and
`allowUnsandboxedCommands: false` in `--settings` keep a session from running without it (code.claude.com/docs/en/sandboxing).
Neither settings file has a `sandbox` key today. Three things to measure before it counts as a boundary here: the
Testcontainers tests need the Docker socket (`allowUnixSockets`), which the documentation names as access to the host,
the hole this item is about; bubblewrap in an unprivileged container needs `enableWeakerNestedSandbox`; and the factory
scripts write the lock and the state, so they would be `excludedCommands`, outside it. A spike in the devcontainer
decides whether it is an option D next to A-C or a layer under one of them.

**Acceptance criteria** (for the option chosen).
AC1. From inside the devcontainer, code run as `dev` cannot change the firewall's rules or reach a host
outside the allow-list, directly or through any container it can start.
AC2. The Testcontainers tests still run in the autopilot's test gate (B, C), or the gate's reduced scope
is documented and CI covers the rest (A).
AC3. `docs/ai-factory.md` and README "Infrastructure Hardening" describe the boundary as it is.
AC4. Since #0-330 the autopilot app's hour token is mounted at `/run/factory-token`, readable by any code run as `dev`
     (a branch's tests included), which the agents' deny rule and guard do not bind (review round 3 of #0-330's third
     pull request, security, its rule gap): the chosen option says whether the test gate runs where the token is
     mounted, and `factory.md` names a secret mounted into the container as readable by the code the agents run.

---

### 0-134. `diff-cover` is installed by version, without hashes

**Type:** ci · **Priority:** Low · **Status:** Open (found while fixing #0-76, 2026-10-15)

**Problem.** "Build, Test & Coverage" in `ci.yml` runs `pip install 'diff-cover==10.6.0'`: the version is
pinned, but neither the wheel nor its dependencies are checked, and the dependencies (`Jinja2`, `pluggy`,
`chardet`, `Pygments`) are resolved from PyPI at install time, so a new release of any of them changes
what runs with no change in this repository. README cites it as pinned beside the Snyk CLI (#0-61), which
is checked against a SHA-256, and kubeconform now is too (#0-76); `diff-cover` is the one tool CI installs
at a weaker level. The job runs a PR's own code with a read-only token and no secrets, so the reach is a
coverage gate that could be made to pass, not a credential.

**Approach.** A lock file with every package's hashes (`pip-compile --generate-hashes`, or `uv pip
compile`) committed under `.github/`, installed with `pip install --require-hashes --no-deps -r`; Renovate
can update a pip-compile file and its hashes together (`pip-compile` manager), so the bump need not be by
hand (as for the release-asset tools since #0-147, ADR-0033). Decide whether that manager is turned on for `.github/`.

---

### 0-135. kubectl in CI is downloaded unverified

**Type:** ci · **Priority:** Low · **Status:** Open (found in the review of #0-76, 2026-10-15)

**Problem.** The k8s job (`validate-k8s-manifests` in `ci.yml`) installs kubectl with
`azure/setup-kubectl` (v4.0.1, pinned by SHA), which downloads `dl.k8s.io/release/v<version>/bin/linux/amd64/kubectl`
with `toolCache.downloadTool` and caches it without checking a checksum or a signature (`src/run.ts` at that
SHA). Since #0-76 its version is pinned, but nothing checks that the binary is the one Kubernetes released.
kubectl renders the manifests into `/tmp/*-rendered.yml`, and the checks after it read those files: #0-63's
"staging and prod set no Spring profile", #0-42's mail check and kubeconform itself, so a replaced kubectl could
make them all pass, the vector #0-76 closed for kubeconform. Same reach as #0-76: a read-only token and no
secrets in that job.

**Approach.** Kubernetes signs its release binaries with Sigstore: `kubectl.sig` and `kubectl.cert` sit next
to the binary on `dl.k8s.io` (checked for v1.36.5: the certificate is issued by `sigstore.dev` to
`krel-staging@k8s-releng-prod.iam.gserviceaccount.com`, OIDC issuer `https://accounts.google.com`). Download
kubectl directly instead of through the action, and verify it with `cosign verify-blob --certificate
--signature --certificate-identity --certificate-oidc-issuer` before it runs. cosign itself then has to be
installed pinned and checked (`sigstore/cosign-installer` by SHA, or the binary with its published checksum),
and the expected identity checked against the Kubernetes release documentation rather than taken from one
certificate. The `.sha256` next to the binary is from the same host, so on its own it is the weaker check
ADR-0021 refused for Snyk.

**Also (review round 2 of #0-166 PR 1, 2026-10-25).** The runtimes' setup actions have the same gap: `setup-java`,
`setup-python` and, since #0-166 (ADR-0040), `ruby/setup-ruby` (all pinned by SHA) download a prebuilt runtime and
verify nothing (`setup-ruby` v1.335.0's `downloadAndExtract`: download, then `tar -xz`), and every check of their
jobs runs on it. Ruby's builds (`ruby/ruby-builder`) publish no signature; decide per runtime what can be checked
(a published digest, an attestation) and what stays the action's word, in the same pass as kubectl.

---

### 0-136. The security review rules have no rule for the CI supply chain

**Type:** docs · **Priority:** Low · **Status:** Open (found in the review of #0-76, 2026-10-15)
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** `.ai/rules/review/security.md`

**Problem.** ADR-0021 (Snyk CLI) and ADR-0027 (the k8s job's inputs) decide that a tool CI downloads is
pinned and checked before it runs, and ADR-0027 says how a reviewer recognises a violation (a tool fetched
from `latest` or without a checked checksum or signature, an unpinned validation input). No rule in
`.ai/rules/review/security.md` says so: SEC-50 is about the project's dependencies and their CVE suppressions
(`owasp-suppressions.xml`, `.snyk`), not about tools a workflow downloads. The security reviewer of
#0-76 reported it as a rule gap, so a change that reintroduced `releases/latest` could be found but not
cited as blocking.

**Approach.** The owner adds one rule (`.ai/rules/` is human-owned), written as #0-115 asks, e.g. "A tool or
data file a workflow downloads is pinned (version, commit or digest) and checked (checksum from two
channels, or a signature) before it runs; ADR-0021, ADR-0027. Check: every new `curl`/`wget`/install in
`.github/` names a version and verifies it." Open gaps it would flag today: #0-134, #0-135.

**Also (found in the review of #0-147, 2026-10-17).** ADR-0033 replaced ADR-0021's two channels with a check
against the publisher (attestation, signature, checksums file or digest), so the rule cites ADR-0033 and reads
"checked against its publisher by `check-pinned-tools.sh`, installed only by `install-pinned-tool.sh`". The
security reviewer of #0-147 named two more checks the rule should carry: a privileged trigger (`workflow_run`,
`pull_request_target`) decides by event and repository, never by branch name (the fork's `main` of #0-148,
today only in `.ai/context/security.md` "CI workflows"); and no code from the checkout that a step holding a
secret relies on (an installer script, a tool it runs) runs after an untrusted build step in the same job (the
Snyk CLI's installer ran after `./mvnw compile` until that review).

**Also (found in the security review of #0-109, 2026-10-18).** No rule covers a scanner the scanned change can
reconfigure: a tool that reads its config or ignore file from the checked-out tree (betterleaks' `.gitleaks.toml`
and `.gitleaksignore` at the root, read even when a flag names another directory) lets the pull request it checks
switch its rules off; `secret-scan.sh` refuses both (ADR-0036). Nor one for a workflow command built from a
repository-controlled string (a file name with a newline in an `::error file=...` annotation). Candidate rule: "a
CI check reads its rules from the base branch or from flags, never from the tree it checks".

**Also (found in the review of #0-29, 2026-10-15).** No rule covers the separation of deployment environments
either: which namespace an overlay deploys into and what prod runs. `check-k8s-environments.rb` enforces both in
CI, but a reviewer cannot cite a rule for a change that weakens it. The check also skips resources without
`metadata.namespace`, the cluster-scoped ones: no overlay renders one other than its Namespace today, but a
ClusterRole or ClusterRoleBinding added to one environment would act across the whole cluster unchecked. When the
rule is written, decide whether the check should also refuse every cluster-scoped kind other than Namespace in an
overlay's render; that part touches `.github/scripts/check-k8s-environments.rb` and its test as well.

**Also (the research of #0-161, 2026-10-24).** `.ai/context/security.md` "CI workflows" (privileged triggers,
secrets only in an environment `main` may use, a step holding a secret relying on nothing that ran after the
build, `permissions:` per job) is knowledge without ids, so none of it can be cited as blocking either. #0-161
left CI out of `factory.md` on purpose (a different domain: GitHub's tokens and the supply chain, not agents),
but its form is the precedent: a file read only when the diff touches `.github/workflows/` or `.github/actions/`
(or rules in `security.md`, read by the implementer for every item — which no autopilot item needs, as
`.github/` is Owner-only); decide here which.

**Also (the research of #0-115's `security.md`, 2026-10-26).** Kept apart from that rewrite; why: #0-115, "Decided for
`security.md`". The rules written here take its form (an invariant with a "Check:" line, "Backed by:" where a check
exists).

---

### 0-139. The HPAs scale the JVM services on memory

**Type:** design · **Priority:** Low · **Status:** Open (found in the analysis of #0-137, 2026-10-15)

**Problem.** Every HPA in `k8s/base/*/service-hpa.yml` scales on CPU (70%) and on memory (80%), and an HPA scales up when
either metric is above its target. The services are JVMs: the heap grows to what the JVM is allowed and is rarely given
back to the operating system, so memory utilisation stays high after the load is gone. The memory metric can then hold a
service at its ceiling, or scale it up on heap growth that is not load; and the ceilings are what #0-79's connection
arithmetic counts. Not measured: no cluster runs these manifests yet.

**Approach.** Measure first, on a cluster under load: whether memory utilisation follows the load at all. If it does
not, scale on CPU only, or on a metric that follows the work (requests per pod, or the Kafka consumer lag through KEDA
for the consumers), and keep memory as a limit (OOM protection), not a scaling signal.

---

### 0-140. The services' pods are not spread over zones, nor rebalanced after scale-down

**Type:** design · **Priority:** Low · **Status:** Open (left open by #0-138, ADR-0029, 2026-10-16)

**Problem.** Since #0-138 each service's pods spread over nodes (`topologySpreadConstraints` on
`kubernetes.io/hostname`, `ScheduleAnyway`), but not over zones: on a cluster with several zones, every pod of a
service may run in one zone, whose outage takes the service down. And the spread is applied only when a pod is
scheduled: an HPA scale-down removes pods without regard to it, and a drain's evicted pods land wherever there is
room, so the placement can drift until the pods are rescheduled. Not observable yet: no cluster runs these manifests.

**Approach.** Once the target cluster and its zones are known: a second constraint on `topology.kubernetes.io/zone`
(`ScheduleAnyway` unless every zone is sure to have capacity), extended in `check-k8s-environments.rb` rule 6; and
decide whether the cluster runs a descheduler (`RemovePodsViolatingTopologySpreadConstraint`) or accepts the drift.

---

### 0-143. The images do not use a CDS or AOT cache

**Type:** design · **Priority:** Low · **Status:** Open (left open by #0-141, ADR-0030, 2026-10-16)

**Problem.** Since #0-141 every image runs the jar extracted into Spring Boot's layers, the layout Spring Boot's
CDS support (and Java 24+'s AOT cache) is built on, but no image creates or uses an archive: each start loads and
links every class again. Start-up time matters for the HPAs' scale-up and for a rollout; not measured.

**Approach.** Measure the start-up of one service first. If worth it: a training run in the `layers` stage
(`-XX:ArchiveClassesAtExit=application.jsa -Dspring.context.exit=onRefresh`) and `-XX:SharedArchiveFile` in the
`ENTRYPOINT`; the training run starts the Spring context, so it must not need the database, Kafka or secrets
(check what each service's refresh touches), and the JVM flags of the training run and of the runtime must match.

---

### 0-151. Local actions are called by path, not by GitHub's self-repository syntax

**Type:** ci · **Priority:** Low · **Status:** Open (found in the review of #0-147, 2026-10-17; waits on actionlint)

**Problem.** The workflows call `.github/actions/restore-maven-caches` and `save-maven-caches` as
`uses: ./.github/actions/...`. GitHub's `$/` self-repository syntax (July 2026) names the repository the workflow
runs from rather than a path in the checkout, and zizmor's `self-repository` audit asks for it. The pinned
actionlint (v1.7.12) predates the syntax and would refuse it, so `.github/zizmor.yml` turns the audit off for the
whole repository (#0-147): a new local action called by path is not flagged either.

**Approach.** When Renovate bumps actionlint (#0-147, ADR-0033) to a release that accepts `$/`: switch the five
`uses: ./.github/actions/...` lines (zizmor's auto-fix), check that `check-maven-caches.rb` (the tenth structural
rule) still recognises the two actions under the new form, and delete the `self-repository` entry from
`.github/zizmor.yml`. Touches `.github/`, so human-only.

---
### 0-152. Refresh the Snyk CLI signing key before 2027-01-06

**Type:** ci · **Priority:** Medium · **Status:** Open — C and D done in PR #621 (owner, after `/research 0-152`, 2026-11-13); B
waits for Snyk's next key (found in the review of #0-147, 2026-10-17; due before 2027-01-06)
**Autopilot:** human-only · **Risk:** low · **Complexity:** medium · **Depends on:** —
**Touches:** ci (.github/scripts/check-pinned-tools.sh, .github/scripts/test-check-pinned-tools.sh,
.github/scripts/watch-signing-keys.sh, .github/scripts/test-watch-signing-keys.sh, .github/workflows/ci.yml,
.github/workflows/snyk.yml, .github/workflows/signing-keys.yml, .github/keys/), docs (ADR-0033, README.md
"Infrastructure Hardening", .ai/context/infrastructure.md)

**Problem.** `check-pinned-tools.sh` checks the Snyk CLI pin against `sha256sums.txt.asc`, signed by the key
committed as `.github/keys/467717A30B2B4658415975629691DA64D0025194.asc` (ADR-0033). That key and its subkey expire
on 2027-01-06, and the checker refused `EXPKEYSIG`: from that day Lint Workflows would be red on every pull request
and on `main` (`main-guard.yml` then opens `autopilot-stop`), and both `snyk.yml` jobs would stop before the scan.
What `/research` found (2026-11-13, `gh api` on snyk/cli, gpg in a container):
- **Snyk rotates, it does not extend**: the key file's history holds three keys, `68BF…9569` (2022, no expiry),
  `A226…296E` (2023-01-05 to **2025-01-04**) and ours, `4677…5194` (**2025-01-06** to 2027-01-06): the new key came two
  days after the old one expired. In December there would be no new key to take, as the first Approach assumed.
- **gpg judges the key at verification time**: v1.1294.2 (2024-11-26), signed by the 2023 key before it expired, now
  reads `EXPKEYSIG` (exit 0, `VALIDSIG` with the signature's date in field 5). Every old release fails with the key,
  so no older pin is a way round.
- Snyk publishes no GitHub attestation (404) and its releases are not immutable: `gpg:` stays the only method.

**Decided (owner, after `/research`).**
- **C (done):** an expired key passes only for a pin that was already on main before the key expired (same file,
  word for word, at the last first-parent merge commit dated before the expiry; `fetch-depth: 0` in lint-workflows and both
  `snyk.yml` jobs) and whose signature is dated before that expiry. A pin that reached main later, a shallow history,
  no git or a file the commit lacks needs an unexpired key; a revoked key refuses every pin. Why it holds: a stolen
  expired key could backdate a signature, but only for a pin that reaches main after the expiry (ADR-0033 amended).
  Review round 1 (security sec-5b1e, architecture arc-5c1e) replaced the first anchor, `HEAD^`: in `snyk.yml`, which
  runs on main only, a bypass-merged pin would have been "unchanged" from the next commit on and got `SNYK_TOKEN`.
  Review round 2 (security): a key both expired and revoked read `EXPKEYSIG` plus `KEYREVOKED`, not `REVKEYSIG`, and
  passed (checked with gpg 2.4.7), so the checker also refuses `KEYREVOKED` and a key whose validity is `r`; and the
  anchor takes merge commits only, since the ruleset allows rebase and squash, whose commits carry their author's dates.
- **D (done):** `signing-keys.yml` runs `watch-signing-keys.sh` every Monday: each key file's `<fingerprint>.source`
  names the publisher's file (`snyk/cli help/_about-this-project/snyk-code-signing-public.pgp`); a new primary
  fingerprint, a revocation or a later expiry there opens one issue, and a key it cannot fetch or read opens another
  and fails the job (both labelled `security`, found by label and author `app/github-actions`, so an outsider's issue
  with the same title cannot silence it). lint-workflows checks offline that every key has its `.source`.
- **B (open):** when the watch's issue opens (or Renovate's bump fails on the old key), one owner PR: the new key
  file and its `.source`, after the three-way fingerprint check (snyk/cli, docs.snyk.io, keys.openpgp.org), the new
  `verify=gpg:` in `snyk.yml`, and the pin bumped to a release the new key signed.
- Rejected: refreshing in December (no key yet), accepting `EXPKEYSIG` without the base condition (a backdated
  signature for a new pin would pass), a new install method (no Snyk attestation; npm provenance unverified).

**Acceptance criteria.**
AC1. An expired key passes for a pin on main before its expiry, signed before it, also after later changes to the
file; it refuses a pin that reached main after the expiry, a backdated side-branch commit merged after it, a
backdated commit straight on main (a rebase), a shallow history, no history, and a signature dated after the expiry;
a revoked key refuses a pin long on main, and so does a key both expired and revoked; shown by
`test-check-pinned-tools.sh`. (done)
AC2. `watch-signing-keys.sh` reports a rotated, a revoked and an extended key (exit 3), passes the committed one
(exit 0), fails closed on a missing source, a failed fetch or an unreadable key (exit 1), and `--sources-only` fails a
key without its source; shown by `test-watch-signing-keys.sh`. (done)
AC3. Snyk's next key is committed after the three-way check and the Snyk CLI pin names it and a release it signed,
with `check-pinned-tools.sh` green on that pull request. (open)

---

### 0-153. Decide which paths need the owner's review, before auto-merge

**Type:** design · **Priority:** Medium · **Status:** Open (carried out by migration stage 6a, ADR-0055); noted 2026-10-16 (PR #499) in #0-113, moved here from it and widened by its security review (2026-10-18); a precondition of phase 3 (auto-merge, `docs/ai-factory.md`)
**Autopilot:** human-only · **Risk:** high · **Complexity:** low · **Depends on:** —

**Migration (ADR-0063, 2026-11-21):** step M6, with #0-295.

**Problem.** Since #0-113 (ADR-0034) the code owner review of `.github/CODEOWNERS` is enforced, so what it does not
name is what a PR can change on green checks alone, and with auto-merge without anyone reading it. Three points are
known.

**1. `.dockerignore` (noted 2026-10-16, PR #499).** Since #0-141 the root
`.dockerignore` is the allowlist that keeps sources, `.env` files and `application-local.yml` out of every
image's build context (SEC-33). An agent may change it: a narrowing breaks the image build (the smoke test is
red), and a widening reaches an image only together with a Dockerfile `COPY`. Both changes go to the k8s
reviewer (PR #499) and to the security reviewer, who answers `NEEDS_HUMAN` for a widening; no script checks
it (`check-no-local-config-in-jars.sh` checks the jars, not the images). That is enough while the owner
reads every PR before merging. Once a PR can merge without that read, decide whether `.dockerignore` and
`*/Dockerfile.dockerignore` go on the build-config list of `.ai/rules/protected-paths.md` (the autopilot then
stops on any change to them, and Factory guards rule 6 asks for the owner's approval). Not done in #499: the
list is for what decides how the build is verified, and today a reviewer and the owner catch a widening.

**2. `.ai/context/` and `.ai/decisions/` (security review of #0-113, 2026-10-18).** Every agent and reviewer reads
them as authority (the architecture, security and CI rules, the decided patterns), but neither is in CODEOWNERS nor
on the protected list. A PR that changes only Markdown skips the build (`detect-changes`), so a bot PR rewriting
`.ai/context/security.md`, or adding an ADR that "decides" a pattern the reviewers then accept, merges on green.
Harmless while the owner reads every PR (shadow mode); decide before phase 3 whether they become code-owned (the
autopilot's own knowledge updates, `plugins/autopilot/rules/implementation.md`, then wait for the owner) or stay open with
another check.

**Also (review round 2 of #0-166 PR 1, 2026-10-25).** The build-config list (`mvnw`, `mvnw.cmd`, `.mvn/`, and
`.ruby-version` since #0-166) is code-owned today only through the shadow-mode catch-all (point 3): `check-protected-paths.sh` asks
CODEOWNERS lines of the owner-only list alone, and Factory guards rule 6 is what holds the build-config list. When
phase 3 removes `*`, decide whether those paths get lines of their own.

**3. The shadow-mode catch-all (#0-113, 2026-10-18).** Until phase 3 `.github/CODEOWNERS` opens with `* @lukaszplawiak`,
so every PR needs the owner's approval (the machine account's own approval would otherwise count). Phase 3
removes that line; what this item decides is what stays owned once it is gone.

**4. Who may dismiss a review (#0-237, 2026-11-13).** In an organisation the ruleset's `pull_request` rule has
`dismissal_restriction`; `rulesets/main.json` keeps GitHub's default, `enabled: false`, so any account with Write, the
machine account included, can dismiss the owner's "changes requested". It gives that account no approval, so while
the owner approves every PR it only removes a block the owner can set again. Once a PR can merge on another approval
(review-app, stage 5; auto-merge, phase 3), decide whether dismissals are restricted to the owner (`enabled: true`,
`allowed_actors` naming the owner) and how that actor's id is written in the file.

**Acceptance criteria.**
AC1. Each path above is either code-owned (CODEOWNERS, and `.ai/rules/protected-paths.md` when an agent must not
write it) or the reason it is not is recorded here and in `docs/ai-factory.md`.
AC2. `docs/ai-factory.md` phase 3 names the decision.

---

### 0-155. A scan that cannot run on `main` alerts no one

**Type:** ci · **Priority:** Medium · **Status:** Open — found in the analysis of #0-154 (2026-10-18)
**Autopilot:** human-only · **Risk:** low · **Complexity:** medium · **Depends on:** —

**Problem.** From 2026-10-18 06:16 every run of `snyk.yml`'s dependency scan on `main` ended in `Authentication
error (SNYK-0005)`: `SNYK_TOKEN` (last set 2026-07-19) no longer authenticates, most likely a Snyk token expired
after 90 days. Until then the same job failed on its findings (46–47 issues, #0-69), so a red Snyk run on `main` was
normal and the switch from "found issues" to "could not scan at all" changed nothing anyone sees. Nothing watches
it: `main-guard.yml` reacts to the CI workflow only, the code scan hides its errors behind `continue-on-error: true`
(its 403, #0-68), and so does the OWASP scan, whose NVD outage or bad key would look the same as a clean run. The
platform then has no dependency scan while every signal says what it always said.

**Approach (to analyse).** Tell a tool that could not run from one that found something: `snyk test` exits 1 on
findings and 2 on an error (authentication, configuration), 3 when it finds no project; dependency-check reports
an NVD failure in its log. A scan step could fail hard only on the error case, and something must then reach the
owner: `main-guard.yml` widened to the scan workflows for that case only (it would stop the autopilot, which may be
too much for a scan), or an issue of its own, opened by the scan's run on `main` or `schedule` and closed by its
next good run. Also, as #0-152 does for Snyk's signing key: record the token's expiry and warn ahead of it. Whatever
is chosen, the #0-69 and #0-68 failures must not raise it every week, or it says nothing either.

**Acceptance criteria.**
AC1. A scan on `main` (push or schedule) that cannot authenticate or reach its database reaches the owner in a way
that does not depend on opening the Actions tab.
AC2. A scan that only finds issues (#0-69) does not.

---


### 0-158. Spring Boot 3.5 is out of open-source support; decide the move to 4.x

**Type:** design · **Priority:** High · **Status:** Open — found with #0-157 (2026-10-20)
**Autopilot:** human-only · **Risk:** high · **Complexity:** high · **Depends on:** —

**Problem.** The platform runs Spring Boot 3.5.16 (root `pom.xml`), whose open-source support ended 2026-06-30
according to `.snyk` (to verify on spring.io). Snyk names the 4.x line (Spring Boot 4, Framework 7, Security 7,
spring-kafka 4) as the only fix for a growing share of the findings: `spring-webmvc` `SNYK-JAVA-ORGSPRINGFRAMEWORK-19267098`
(Critical, Arbitrary Code Injection), `spring-web` (XSS, cookie without `Secure`, two resource exhaustions),
`spring-expression`, `spring-beans`, `spring-security-core` (Timing Attack) and `spring-security-crypto`
(Predictable IV with CBC), `spring-kafka` `-19267472`, Netty via Lettuce, lz4 and zookeeper via
`spring-kafka-test`. Since June every such `.snyk` ignore says "tracked for the Spring Boot 4.x migration", but no
item tracks it.

**Approach (to analyse).** Commercial support for 3.5 against migrating. The migration's reach: Spring Security 7,
Jackson 3, spring-kafka 4 with kafka-clients 4, Hibernate 7, springdoc 3, Testcontainers 2, the starters split in
Boot 4. One parent POM means the services cannot move one at a time: decide one PR or steps (`shared` first,
behind a branch), and what CI proves at each. Record the decision in an ADR.

The migration also removes the root POM's `tomcat.version` override (#0-157), which keeps Tomcat 10.1 patched until
then.

**Acceptance criteria.**
AC1. An ADR decides: the migration with its plan, or a deferral with its reason and a date to revisit.
AC2. If migrating, the steps are items in this backlog, and the `.snyk` ignores citing "the 4.x migration" name them.

---

### 0-159. Security version overrides in the root POM are bumped and checked by hand

**Type:** ci · **Priority:** Medium · **Status:** Open — found by the `/review` of #0-157 (2026-10-22)
**Autopilot:** not-ready · **Risk:** medium · **Complexity:** low · **Depends on:** —

**Problem.** The root `pom.xml` overrides versions the Spring Boot parent manages (`tomcat.version`,
`postgresql.version`, `jackson-bom.version`, ...) to take CVE fixes. Two things nothing checks: (1) Renovate sees
no dependency that uses `tomcat.version` (it only drives the parent's BOM), so a new Tomcat 10.1 release with a
fix reaches us only when a person reads Apache's security page; `postgresql.version` was bumped by hand too (PR
#305). (2) Nothing fails when an override is lower than what the parent manages, so a parent bump can be held back
silently by a stale override (at the move to Spring Boot 4, #0-158, a leftover `tomcat.version` 10.1.x would force
Tomcat 10.1 onto Boot 4).

**Approach (to analyse).** (1) Whether Renovate's maven manager bumps these properties as they are, or a
`customManagers` regex (a `<!-- renovate: depName=... -->` comment before the property, like the CI tools' pins,
#0-147) is needed; limit Tomcat to the 10.1 line (`allowedVersions`). (2) A check in CI that every overridden
property is at least the parent's managed version: `maven-enforcer-plugin` with a custom rule, or a script over
`help:effective-pom` of the parent; consider it with #0-110 (Enforcer in the root POM).

**Acceptance criteria.**
AC1. A new Tomcat 10.1 or PostgreSQL JDBC release opens a Renovate PR for its property.
AC2. A root POM property lower than the version the Spring Boot parent manages fails CI, with the property named.

---

### 0-167. No hook of the owner's session refuses git's writing options

**Track:** Factory – ulepszenia
**Type:** security · **Priority:** Medium · **Status:** Open (unblocked by the owner, 2026-12-13: the plugin's path is the target since ADR-0070, as for #0-210); was Blocked — superseded by migration stage 6a, ADR-0055, 2026-11-13 — moved out of #0-165 (2026-10-25), whose round-1
review found the first version of the hook passable
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-165
**Touches:** factory (plugins/autopilot/hooks/ (a session-level Bash guard, `_lib.sh`), plugins/autopilot/hooks/readonly-bash.sh,
plugins/autopilot/hooks/guard-protected-bash.sh, plugins/autopilot/hooks/guard-factory-scripts.sh, scripts/factory/local-review.sh,
plugins/autopilot/hooks/test-hooks.sh, .claude/settings.json, .claude/settings.autopilot.json,
.claude/skills/myship/SKILL.md, plugins/autopilot/checks/check-hook-entries.rb, plugins/autopilot/checks/test-hook-entries.sh),
.ai/rules/review/factory.md (owner, FAC-S03), .ai/decisions/, docs (README.md "Infrastructure Hardening",
.ai/context/security.md, docs/ai-factory.md)

**Problem.** `git diff`, `git show` and `git log` take `--output=<file>` (writes anywhere) and `--ext-diff`/
`--textconv` (run a program git's configuration names). In autopilot sessions too (#0-131, review round 3): `Bash(git log *)` and its
siblings are allowed there, and since #0-131 `guard-protected-bash.sh` refuses those options only in their plain
form, so a spliced form could still write `.ai/runs/LOCK`, the run's branch the push guard trusts. `/myship` pre-approves `git diff *` (`/research` did, with
`git log *` and `git show *`, until #0-397), and the owner's session has no Bash hook, so text the session reads (a
diff, a backlog item, a web page) that steers it into such a command runs without a prompt. #0-165 removed the
wildcards from `/review` and `/accept` only. `readonly-bash.sh` refuses the options for the reviewers by matching
the raw text, which quoting inside a word or a line continuation can split.

**What round 1 of #0-165 found in the first version** (a word split as bash splits it, then compared): an option
spliced with empty quotes or a backslash, a backslash-newline continuation, a quote spanning lines (a newline
reset the quote state), a word built at run time from variables set in the same command, and a hook that ignored
its check's exit status. Claude Code's own permission check refused brace expansion, `$( )` and `$'…'` but
pre-approved the variable case under `Bash(git log *)` (spike, 2026-10-25).

**Approach (to analyse).** Either a guard that reads a command as bash does (continuations, quotes, heredocs,
expansions; failing closed on what it cannot read) with mutation-tested cases for each shape above, or exact
`allowed-tools` in `/research` and `/myship` too (cheaper; `/research` then prompts for most git reads). Also decide
`readonly-bash.sh`'s raw-text match.

**Also (round 2 of the review of #0-165, 2026-10-25; non-blocking there).** `scripts/factory/local-review.sh` reads
`_common.md` and `general.md` from the working tree (`cat`), not from main; the autopilot's reviewers could read
the rules at the recorded `mergeBase` instead of `refs/remotes/origin/main`; `docs/ai-factory.md` "What isolates
what" does not describe #0-165 yet; and `factory.md` has no rule that a control reading the base names an
unambiguous ref, nor one listing the files of a branch that steer the owner's session (`.claude/`, `CLAUDE.md`,
`.ai/context/`).

**Acceptance criteria.**
AC1. No skill of the owner's session pre-approves a git command that can carry `--output`, `--ext-diff` or
`--textconv`, or a hook of every session refuses them, shown by test cases for each shape of round 1 of #0-165.
(`/research` is done, #0-397: `/autopilot:research` lists no git command, and the plain reads then run unasked all the
same, so the cost named in the approach above does not hold. `/myship` is left, until `/autopilot:ship` replaces it.)
AC2. `readonly-bash.sh` refuses those options however the word is quoted or continued, shown by test cases.
AC3. README "Infrastructure Hardening" no longer lists this gap.

---

### 0-171. A `/seed-bugs` run that measured nothing leaves no record

**Track:** Factory – pomiary i audyt
**Type:** ci · **Priority:** Low · **Status:** Open — `nonBlocking` FAC-A03 of review-architecture in the `/review` of
#0-170 (2026-10-25)
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** #0-170
**Touches:** factory (.claude/workflows/seed-bugs.js, plugins/autopilot/scripts/seed-record.sh: the row writer since #0-177), ci
(plugins/autopilot/tests/test-autopilot-workflow.mjs), .ai/rules/audit.md (owner)

**Problem.** `seed-bugs.js` writes a row to `.ai/audit/benchmark/results.md` only for a MEASURED run; a FAILED or
SKIPPED one is returned to the session that started it and nowhere else. The audit then cannot tell a dimension that
was measured and caught nothing from one that was never measured, which is how #0-170 went unseen: no row had ever
been written.

**Approach (to analyse).** Record every run, its outcome and reason included (a row with `FAILED`/`SKIPPED`), and have
the audit count the attempts per dimension next to the catches.

**Also (review round 2 of #0-176, architecture FAC-A02).** A MEASURED run reports `recorded: true` once `audit-synthesis`
answers without an error, whatever it answered: nothing checks that the row was written. A typed answer
(`{ appended: boolean }`, FAC-A06) and `recorded` only on `appended === true` would close it, with the same row writer.
Done by #0-177: `scripts/factory/seed-record.sh` writes the row (into `.ai/runs/benchmark/results.md`) and the run is
recorded only on its `appended: true`; `audit-synthesis` no longer takes part. A FAILED or SKIPPED row (AC1) would go
through the same script.

**Acceptance criteria.**
AC1. A FAILED or SKIPPED run leaves a row with its outcome and reason, shown by a test.
AC2. The audit's benchmark section reports, per dimension, runs that measured nothing.

---

### 0-178. A real defect the panel missed never becomes a seeded pattern

**Track:** Factory – pomiary i audyt
**Type:** design · **Priority:** Medium · **Status:** Open — the owner's question in the research of #0-115's
`security.md` (2026-10-26): should real defects found by review or audit become seeded patterns?
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium · **Depends on:** —
**Touches:** .ai/rules/audit.md (owner), .claude/agents/audit-reviewers.md, .claude/agents/audit-synthesis.md,
.claude/skills/apply-audit/SKILL.md, scripts/factory/audit-data.sh (+ its test), .ai/audit/benchmark/patterns.md
(owner), docs (docs/ai-factory.md); optionally scripts/factory/seed-branch.sh and .claude/workflows/seed-bugs.js (replay)

**Problem.** `.ai/audit/benchmark/patterns.md` says "A defect that escaped to `main` becomes a new pattern here (the
audit report proposes it; the owner adds it)", but nothing does it: neither `.ai/rules/audit.md`, nor the audit agents,
nor `/apply-audit` has a step that proposes a pattern, so the catalogue holds only the 18 synthetic patterns written at
the start. The two signals a pattern should come from are recorded and then lost:
- an escape (the "Fixes … Escaped from" marker of an item, vouched by `audit-data.sh`) shows what the panel
  does not see, the most valuable pattern there is; the audit counts it, but no pattern follows, so nothing checks that
  the rule written after it now catches it;
- a `ruleGap` in a verdict (a defect the reviewer saw but could not block, e.g. `releases/latest` in #0-76, which became
  #0-136) reaches the backlog only when the session that ran the review copies it; `audit-data.sh` does not collect
  them.

**Approach (to analyse).** Close the loop: escape or rule gap → the rule (new or sharpened, the owner's
`.ai/rules/review/<dimension>.md`) → a pattern in `patterns.md` with its source → `/seed-bugs` on it once the rule is on
`main`.
- Which defects: an escape always; a `ruleGap` once its rule exists; a defect the panel caught and blocked only by the
  owner's choice, for the critical classes (tenant isolation, auth) as a regression guard when rules are rewritten
  (#0-115). Not every finding: a catalogue fed by what the panel already catches measures less and less (survivorship).
  A pattern is a repeatable mutation ("drop the tenant predicate"), not a one-off, and not a duplicate of one there.
- Who: the audit, which already has the escapes and the verdicts; a recommendation "pattern P-NN from <rule>, source PR
  #…" in its report, applied by the owner with `/apply-audit` like any other. `audit-data.sh` collects the verdicts'
  `ruleGap` entries per dimension.
- `patterns.md` gets a "Source" column: the PR or commit of the real defect, or "synthetic".
- Optional, "replay": for an escape, the fix commit is the exact recipe: `seed-branch.sh` could revert the fix on the
  change that held the defect, with no seeder (deterministic, as realistic as it gets); only while that revert still
  applies to `main`, so for recent escapes; older ones fall back to a described pattern.

**Acceptance criteria.**
AC1. A vouched escape in an audit's period ends in a recommendation for a pattern (or a recorded reason why not), shown
by a test of the audit's data or of the synthesis' rules.
AC2. `audit-data.sh` reports the verdicts' `ruleGap` entries per dimension, shown by its test.
AC3. `patterns.md` names each pattern's source, and `docs/ai-factory.md` describes the loop.

**Also (review round 2 of #0-115's `architecture.md`; moved to #0-184, 2026-10-28).** Nothing checks that the rule a pattern cites is a live id
of its dimension's file. Retiring ARC-20 left P-06…P-08 citing it until the same PR renamed them, and nothing would
have failed if it had not. A Factory guards check could read `patterns.md`'s "Rule" column against the ids of
`.ai/rules/review/<dimension>.md` and refuse one that is missing or `retired`.

### 0-183. The k8s reviewer could render a tracked-only snapshot with no network

**Type:** security · **Priority:** Low · **Status:** Blocked — superseded by migration stage 5 (ADR-0055, 2026-11-13); was Open. From #0-182 (owner, 2026-10-27): B took the render away
from the k8s reviewer; this is how to bring it back safely, if the owner's manual review misses it.
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-182
**Touches:** factory (plugins/autopilot/scripts/ or plugins/autopilot/hooks/: a render script and its test, readonly-bash.sh,
.claude/agents/review-k8s.md, both settings files), .ai/rules/review/_common.md and factory.md (owner), security
(README "Infrastructure Hardening")

**Problem.** Since #0-182 the k8s reviewer reads manifests as files; an overlay's patches over a base are read by
hand. A guard that predicts what `kubectl kustomize` reads failed twice (#0-182's rounds: `~`, YAML escapes and tags,
remote shorthands, file-name case, gitignored files).

**Approach (to analyse).** Control what kustomize can reach instead of predicting it, as Argo CD and Flux do: a script
(e.g. `render-k8s.sh <overlay>`) copies to a temporary directory only the files under `k8s/` that git tracks or
that are new and not ignored, refuses a symlink (mode 120000), and runs `kubectl kustomize` there with no option and
no network (an unreachable proxy, `GIT_ALLOW_PROTOCOL=file`, or `sandbox-exec` on macOS). The reviewer's hook allows
that script with one overlay name and nothing else. Nothing outside the snapshot exists for kustomize to read, so
YAML tricks no longer matter.

**Acceptance criteria.**
AC1. The script renders the repository's overlays as CI does, and refuses a symlink, an ignored file and a remote
base; shown by its test, with a mutation of each refusal failing a case.
AC2. Every attack of #0-182's rounds, replayed against the script, prints no file from outside the snapshot.
AC3. README "Infrastructure Hardening" and `review-k8s.md` describe the render; `_common.md` names it (owner).

### 0-188. A logged exception's message reaches the log as the library wrote it

**Type:** security · **Priority:** Medium · **Status:** Open. Known gap of README "Infrastructure Hardening" since #0-94
step 1, which had no item. Split out of #0-187's review (2026-10-30, security and architecture round 1).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium · **Depends on:** —
**Touches:** shared (logging: `StructuredLoggingDefaults` or a converter, and its tests), all 7 services through
`shared`, security (README "Infrastructure Hardening", its known gap), .ai/rules/review/security.md SEC-31's last
sentence (owner)

**Problem.** A throwable passed to a logger (`log.warn("…", e)`) puts its message into ECS's `error.message` and every
cause's message into `error.stack_trace`, as the library wrote it. The ECS encoder escapes it, but nothing filters it.
A database, driver, parser or client exception quotes what its query, call or input held: SQL text, a Postgres
`Detail` with key values, a JSON fragment, a URL with a query string. Logs are read across tenants (one Loki org,
#0-94 step 2). `KafkaFailures.reason`/`describe` (#0-96) keeps such messages out of dead-letter reasons and the lines
built from them, but every other `log.*(…, e)` keeps them. SEC-31 (#0-187) judges a new line that adds an exception's
message itself, and leaves the throwable to this item. Dropping the throwable everywhere would also drop the stack
traces the operator debugs with.

**Approach (to analyse, `/research`).**
- What reaches the log today, by exception type and service.
- A converter in `shared` that writes `error.stack_trace` with each foreign exception's message replaced by its type
  (the platform's own content-free exceptions kept), against what debugging loses.
- How systems of this kind handle it (log redaction at the encoder, an allow-list of exception types).
- Whether an operator-only log stream changes the answer.

**Acceptance criteria.**
AC1. A decision, as an ADR, on what a logged throwable may carry.
AC2. If it filters, a test per service type of exception shows a foreign message absent from `error.message` and
`error.stack_trace`, and the platform's own message kept.
AC3. README's known gap sentence names the outcome.

### 0-190. A failed `/seed-bugs` run leaves the tree on its branch once the seeder has edited

**Track:** Factory – pomiary i audyt
**Type:** ci · **Priority:** Low · **Status:** Open. Found in `clean-c01-r3` (2026-10-31): the seeder named line 134,
the host's own per-replica job, not its plant at 148-165, and `seed-bugs.js` failed the run ("the seeder's line is not
in its edit", #0-181), rightly.
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** factory (plugins/autopilot/scripts/return-to-main.sh, .claude/workflows/seed-bugs.js,
plugins/autopilot/tests/test-seed-branch.sh, plugins/autopilot/tests/test-autopilot-workflow.mjs), docs (ADR-0044, docs/ai-factory.md)

**Problem.** Every failure after the seeder's edit (`seed-check.sh` refuses it, the line is not in it, an `also`
place is wrong, the fold or the compile fails) ends with the seeder's edit uncommitted on the seed branch.
`return-to-main.sh` never discards work (`working tree not clean: left as it is for the owner`), so the run ends on
`review/<hex>` and the owner restores the file, runs `return-to-main.sh` and deletes the branch by hand
(`clean-c01-r3`). Until then the session runs on the seed branch, with `.ai/runs/SEED` still holding the seeder's
scope, and the next run is refused. The edit is the run's own: a throwaway plant on a throwaway branch.

**Approach (to analyse).**
- `return-to-main.sh` takes an explicit mode for a seed run that discards only a tracked edit of the change's files on
  the branch named in `.ai/runs/SEED` (never untracked files, never another branch, never on `main`), then returns.
  The autopilot's call keeps "never discards work".
- Or `seed-bugs.js` keeps the plant's diff in the outcome (for the owner to read) and asks a new `seed-discard.sh`.
- Either way, the outcome says what was discarded, so a failed run's plant can still be read.

**Acceptance criteria.**
AC1. A seed run that fails after the seeder's edit ends on a clean `main`, the branch deleted and `.ai/runs/SEED`
gone; shown by tests.
AC2. Nothing but the run's tracked edit on its own branch is ever discarded (untracked files, another branch, `main`
and an autopilot run keep today's refusal); shown by tests.

### 0-193. Four forked security chains do not add `ApiKeyAuthFilter`, as SEC-12 says they do

**Type:** security · **Priority:** Medium · **Status:** Open. Found in `/ready #0-191` (2026-11-01).
**Autopilot:** not-ready · **Risk:** medium · **Complexity:** low · **Depends on:** —

**Problem.** SEC-12 (`.ai/rules/review/security.md`) and CLAUDE.md "Invariants" say a forked `SecurityFilterChain` "adds
`ApiKeyAuthFilter` itself"; `.ai/context/architecture.md` says so only "if it needs API keys". Of the five forks outside
auth-service, only ingestion-service does (`ingestion/config/SecurityConfig`). incident, notification, oncall and
postmortem build their chain with `SharedSecurityAutoConfiguration.buildCommonSecurity`, which adds `JwtAuthFilter` and
`TenantStatusFilter` but not `ApiKeyAuthFilter`; only the shared default chain adds it
(`SharedSecurityAutoConfiguration`, `addFilterBefore(apiKeyAuthFilter, …)`). None of the four accepts keys (the no-op
`ApiKeyLookupService` answers `Invalid`), so a key should still end in 401, but nothing shows it, and a reviewer judging
a new fork by SEC-12 checks a step the existing ones do not have. `ApiKeyAuthFilter` is also a `@Bean`
`OncePerRequestFilter` with no `FilterRegistrationBean`, so Spring Boot may register it as a servlet filter outside the
security chain in every service; to verify.

**Seen in the security review of PR #572 (#0-191, 2026-11-01).** Spring Boot also registers the auth filter beans
(`JwtAuthFilter`, and `ApiKeyAuthFilter` in incident, whose chain does not add it) as plain servlet filters, so they run
outside the security chain as well; no test shows it either way. `JwtAuthFilter`'s Javadoc ("Why no @Component") says
the `@Bean` in `SharedSecurityAutoConfiguration` "ensures exactly one registration", which a `@Bean` of a `Filter` does
not: Boot registers every `Filter` bean unless a `FilterRegistrationBean` disables it. Whichever of A or B is chosen,
the registrations are settled with a test (a `FilterRegistrationBean` with `setEnabled(false)`, or proof that none is
needed) and the Javadoc says what is true.

**Approach (to decide).** (A) `buildCommonSecurity` adds `ApiKeyAuthFilter`, so every chain has it from one place,
and the servlet registration question is settled with it; or (B) SEC-12 and CLAUDE.md say what `architecture.md`
already does (only a service that accepts keys adds it). #0-191's tests show the behaviour either way.

**Touches:** shared (security, with A; then `.ai/context/architecture.md` too), `.ai/rules/review/security.md`
(owner), CLAUDE.md "Invariants" (owner).

### 0-202. The owner and the bot share one working tree

**Type:** design · **Priority:** Low · **Status:** Open (carried out by migration stage 2, ADR-0055); To consider (owner, 2026-11-02, before the first autopilot
run of the #0-199 queue).
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** —
**Touches:** root (.devcontainer/devcontainer.json, .ai/decisions/ an ADR), docs (docs/ai-factory.md)
**Stage 2 (#0-238, ADR-0056):** settled for the build VM: the devcontainer there mounts the VM's own clone
(`create.sh`), with no gitignored file of the owner's; it closes with #0-238's AC5, once the autopilot runs only there.

**Problem.** The devcontainer bind-mounts the host's checkout (`devcontainer.json:21`, `workspaceMount …
type=bind` → `/workspace`), so the owner's sessions on the host and the bot's in the container share one `.git`, one
HEAD, one index and one set of files. Only the commit identity (`GIT_AUTHOR_*`/`GIT_COMMITTER_*`, `:33-36`), the `gh`
login and the `~/.claude` and `~/.m2` volumes are the bot's own. What follows today:
- the owner cannot work while the autopilot runs: a `git switch` or an edit on the host moves or dirties the bot's
  branch mid-run; the preflight refuses a dirty tree only at start (`docs/ai-factory.md`, the stop conditions), nothing
  guards the run itself;
- a file in the tree reaches both: `.claude/settings.local.json` would merge into the bot's `dontAsk` session, so the
  preflight refuses to start while it exists (`docs/ai-factory.md:78-80`);
- every gitignored file of the checkout is readable in the container, `docker/.env` and the services'
  `application-local.yml` included (the same reason `ci-local.sh` sends the tree as a tar instead of a mount, #0-166);
  the container's firewall (`init-firewall.sh`) limits where it could go.

**Seen.** Autopilot run 20261102-113931 (#0-199) started while the shared tree was on the owner's `plan/2026-11-02`;
during the run the owner, on the host, switched it to `main` and merged PRs #579 and #580. The run's branch happened to
start from `main` (`eea28f7d`) and nothing broke, but nothing guarded it either.
Again on 2026-11-03 (reflog of the shared tree): run 20261103-121611 (#0-200) ended on `main` at 12:33:28Z; at
12:49:08Z the owner's session on the host created `docs/backlog-factory-run-trace` and began editing `BACKLOG.md`;
at 12:49:41Z HEAD moved back to `main`, with no new entry in `state.json`, and the session's uncommitted edits went
with it, which the session noticed only later. What moved it is not known: no autopilot run of the container is in
its transcripts at that time (its runs that day started 13:33Z and 13:36Z), and a run its preflight refuses does not
run `return-to-main.sh` (`backlog-autopilot.js:432-435` returns before it; only `notStarted()`, after a passed
preflight, does), so a refused run does not explain it either. Nothing was lost this time, but the owner's work in
progress was changed under them, and in the other direction a run could have started with the owner's edits.

**Not this.** ADR-0044 rejected a worktree per `/seed-bugs` run: the workflow's agents read hooks from the session's
own directory, so the session would have to start inside it. This item is about the container's tree as a whole, not
one run's.

**Approach (to consider).** A separate clone for the container (a named volume, or a second host directory, cloned
from `origin` and with no gitignored files of the owner's), with the owner's checkout no longer mounted; or a
`git worktree` of the host's repository as the container's workspace (one object store, separate HEAD and index;
gitignored files stay out, but `.git` is still shared); or keep the shared tree and record the rule ("no work on the
host during a run") with a guard that notices a HEAD move by someone else during a run. To weigh: where the bot's
`application-local.yml` and `docker/.env` then come from (the test gate needs a build, Testcontainers, no services),
how the owner reviews the bot's branch (fetch from `origin`), the `--admin` merge from the host, the clean-`main`
preflight, and the cost of a second Maven/Docker cache.

### 0-204. A run's record keeps no run id, no agent calls and no stage of each commit

**Track:** Factory – pomiary i audyt
**Type:** ci · **Priority:** Low · **Status:** Open (to be built on the plugin's path since 2026-12-13, see "On the plugin's path" below; was migration stage 4's, ADR-0055); Owner, 2026-11-03 (what the factory keeps of a run, for the audits).
**Autopilot:** human-only · **Risk:** low · **Complexity:** medium · **Depends on:** —
**Touches:** factory (plugins/autopilot/workflows/backlog-autopilot.js, plugins/autopilot/scripts/ (state.sh, audit-data.sh, run-summary.sh moved there), plugins/autopilot/agents/shipper.md, plugins/autopilot/skills/ship-record/SKILL.md, plugins/autopilot/rules/audit.md, scripts/factory-admin/ (run-summary.sh, seed-scan.sh), .github/scripts/ (test-autopilot-workflow.mjs, test-factory-state.sh, test-run-summary.sh, test-audit-data.sh): owner-only), docs (docs/ai-factory.md)

**Migration (ADR-0063, 2026-11-21; until 2026-12-13):** step M3.3; built by #0-306 (the trace per agent call) and closed with it.

**Problem.** The workflow counts the work agents' calls (`calls`, `backlog-autopilot.js:62,77`) and returns them in
the run's result (`agentCalls`, `:262,700,711`), but `state.sh record` keeps only `t`, `item`, `outcome`, `pr` and
`stage` (`state.sh`, the `record` filters): no run id, no call count, no time per stage, and nothing that ties a commit
to the stage and round that wrote it. `progress.md` has one line per stage, but it is a work file the agents write. So
the pipeline audit (#0-121) cannot say from the record which stage introduced a line, and cost per item is not
measured at all.

Separately, `docs/ai-factory.md:48` tells phase 3 to allow `gh pr merge * --squash --auto`. A squash merge leaves
`main` with one commit per PR, so the branch's commits, their trailers (#0-203's extension) and the per-stage ranges
below no longer exist on `main` (the run's branch is deleted on merge). The repository merges with merge commits
today.

**Approach (to decide at `/ready`).** The workflow keeps, per agent call, `{agent, stage, round, startedAt,
durationMs, headBefore, headAfter}`, and passes the list to the shipper with the review record, which puts it into
the PR body (one more `<details>` block of `ship-record`; `audit-data.sh` already reads PR bodies, so the trace
reaches the audit durably, like the review record). `state.sh record` gains the run id and the call count, plain
values that pass the workflow's `SAFE` pattern (`q()`), which a JSON list would not. How the workflow learns the head
around a call is to decide: the work agents' answers name it (checked against the branch afterwards), or an ops
call per committing stage (one more `factory-ops` call each). Whether the workflow can know its own `wf_<id>` (the
transcripts' directory, #0-205) is to check in the runtime. Phase 3's merge becomes `--merge --auto`.

**Acceptance criteria (draft).**
AC1. A shipped or blocked PR's body holds the run's trace: one row per agent call with agent, stage, round, duration
     and the commits it added; a workflow test with a fake `agent()` shows it for a run with a fix-review round.
AC2. `state.json`'s history entry carries the run id and the agent call count; `test-factory-state.sh` shows both and
     an old entry without them still reads.
AC3. `docs/ai-factory.md`'s phase 3 says `--merge --auto`, with the reason (the branch's commits are the audit's
     evidence).

**Stage 3 (owner, 2026-11-17).** Not done in today's workflow: everything above lives in `backlog-autopilot.js`,
`state.sh` and the shipper, which stage 4's dispatcher replaces (they stay only as its rollback, `shipBy: shipper`). The
dispatcher starts and ends each call itself, so it records the trace (agent, stage, round, time, the commits a call
added) without asking an agent, with #0-212's trailers. Stage 3's baseline is #0-205's, keyed by the run's `wf_<id>`,
so the run id in `state.json` is not needed for it.

**On the plugin's path (the owner, 2026-12-13).** The dispatcher that was to record this is paused (ADR-0066) and the
plugin is the target (ADR-0070), so the trace is built in the plugin, without waiting for #0-306. It also takes in
tokens: what a run costs is needed by the audits before the factory works on a new product. Today only
`scripts/factory-admin/run-summary.sh` (#0-205) counts them, by hand, from the transcripts, in this repository alone.
To settle at its analysis: how a run finds its own transcripts (the `wf_<id>` question above);
and `seed-scan.sh`, which reads the same transcript layout and is to be fixed together with `run-summary.sh`: the two would
then live in different repositories.
AC4. Each row of AC1's trace also has the model and the tokens by kind (input, output, cache), and the PR's body has the
     run's totals of tokens and time.
AC5. `run-summary.sh` is the plugin's, so that every product has it; it still copies no content, argument or secret
     (#0-205 AC2), with its tests.
AC6. `audit-data.sh` gives for the audited period: the median and the costliest items, tokens and time per stage and per
     agent, rounds, failed gates and the reasons of stops, beside the previous audit's; `rules/audit.md` says how the
     analysts read them.
AC7. A value that could not be read is recorded as `not measured`, never as zero or left out, with a test.

### 0-208. Five route walks hold five copies of `isExempt`

**Type:** tech-debt · **Priority:** Low · **Status:** Open. From the security reviewer's non-blocking finding on PR #587
(#0-198, 2026-11-04).
**Autopilot:** not-ready · **Risk:** low · **Complexity:** medium · **Depends on:** —
**Touches:** shared (test-jar?), incident-service, ingestion-service, notification-service, oncall-service,
postmortem-service (src/test: `*/api`), root (.ai/decisions/0048-every-route-is-walked-deny-by-default.md, BACKLOG.md)

**Problem.** `isExempt(String pattern)` (rule 3 of ADR-0048: an exact key, or a `/**` key matching its base and what
lies under it) is the same method, byte for byte, in `IncidentDenyByDefaultTest:503`, `IngestionDenyByDefaultTest:438`,
`NotificationDenyByDefaultTest:533`, `OncallDenyByDefaultTest:388` and `PostmortemDenyByDefaultTest:402` (checked
2026-11-04: the five bodies are identical); auth-service's two walks have their own `isExempt(String, RequestMethod)`.
Nothing keeps the copies in step: a fix to one leaves four services matching their exempt sets the old way, and no test
reports it. The reviewer saw two of the five. The same goes for the rest of the walk (`routes()`, the method
expansion, the positive control): ADR-0048 decision 6 chose one copy per service on purpose, "a shared helper would
need a test-jar of `shared` … it can follow once all five exist", which they now do. A second, smaller point from the
same PR (general, GEN-30): two positive controls (`Ingestion`, `Oncall`) assert `isEqualTo(403)` on top of
`isNotEqualTo(401)`, the other three only the latter; the exact 403 also pins the role rule, so a role change breaks
the control for a reason that is not authentication.

**Approach (to decide).** (a) A test-jar (or `test-fixtures`) of `shared` with the walk and `isExempt`, each service's
test keeping its literal exempt set and its context (a new inter-module test dependency: owner); (b) keep five copies
and add a check that they are equal (a test or a Factory guard comparing the method bodies); (c) leave it, and record in
ADR-0048 why. Whether the positive controls should agree on `isNotEqualTo(401)` alone is part of it.

### 0-211. Two lists of secret paths, and nothing keeps them equal

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Medium (raised 2026-12-15: since #0-330 the lists guard the app's hour token, `/run/factory-token`) · **Status:** Open (unblocked by the owner, 2026-12-13: the plugin's path is the target since ADR-0070, as for #0-210); was Blocked — superseded by migration stage 6c, ADR-0055, 2026-11-13. From the security reviewer's rule gap in review round 1 of #0-207
(2026-11-06).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** factory (plugins/autopilot/hooks/guard-protected-bash.sh, plugins/autopilot/hooks/test-hooks.sh, .claude/settings.json,
.claude/settings.autopilot.json, possibly .github/scripts/ for a check), root (BACKLOG.md)

**Problem.** The secret files an agent must not reach are named twice: as `Read(…)` deny rules (`settings.json`:
`./docker/.env`, `./docker/secrets/**`, `./.env`, `./.env.*`; `settings.autopilot.json` adds `application-local.y*ml`,
`~/.config/gh/**`, `~/.claude/.credentials.json`, `~/.claude.json`, `~/.ssh/**`, `~/.netrc`, `~/.git-credentials`,
`~/.m2/settings*.xml`) and as the `secrets` regex of `guard-protected-bash.sh`, which stops a Bash command naming one
(a deny rule on Read does not cover `cat` or `cp`). The two have drifted: the regex names `settings-security.xml` but
not `~/.m2/settings.xml`, nor the root `.env`/`.env.*`. Today a Bash copy of `~/.m2/settings.xml` is refused only
because Claude Code refuses a source outside the working directory (#0-207's round 1). The root `.env` is inside it,
yet in review round 2 of #0-207 the same `dontAsk` session refused `cp .ai/work/_template/handoff.md .env
.ai/work/0-999/` and the same with `.env.local` (both files present, nothing copied). Which layer refused them is not
shown (no control run): possibly `settings.json`'s `Read(./.env)`/`Read(./.env.*)` deny applied to a `cp` source, so
the hook's gap is not open today, but it rests on Claude Code, not on the hook. The same shape as FAC-A01: one
control, two lists, no check.

**Acceptance criteria (draft).**
AC1. The regex names every path the Read deny rules of both settings files name, or a comment says why one is left
     out; `test-hooks.sh` has a refused case for each added path.
AC2. A check (Factory guard or `test-hooks.sh`) derives the list from the deny rules and fails when the regex misses
     one, so the next added secret cannot drift.
AC3. The regex is matched on the command's words after shell quote removal, as the guards that read words do
     (`shell_words`): today `cat /run/fac""tory-token/token`, or `gh pr create --body-file` and `git commit -F` with such a
     path, pass it, and the shipper may run both (review round 1 of #0-330's third pull request, security, finding 1, and
     its rule gap), nor a glob (`cat /run/fac*/token`, round 3); `test-hooks.sh` has a refused case for a quoted and a
     globbed secret path.
     The plugin's README (item 10) then says what the guard stops, as the product's README does since #0-330.
AC4. The guard also refuses the commands that print a mounted token without naming its path: `gh auth token`,
     `gh auth status --show-token`, `git credential fill`, the app token's helper called directly. Today the session's
     settings keep them away (`Bash(gh auth *)` denied, `git credential` allowed to no agent), and nothing records that
     a wider allow rule would open them (the independent review of #0-330's third pull request, finding 3). Now in the plugin
     (`plugins/autopilot/settings/core.json` and `hooks/guard-protected-bash.sh`, in `profitbuild/factory`).

### 0-212. A factory commit does not say which run and which agent wrote it

**Type:** ci · **Priority:** Low · **Status:** Blocked — superseded by #0-396 (2026-12-13, its AC7 and AC8); was Open (reopened for the interim path by ADR-0066, 2026-11-30: row 12 of `.ai/context/migration/interim.md`, done on the old path meanwhile; was carried out by migration stage 4, ADR-0055); Split from #0-203 (owner, 2026-11-03; split 2026-11-07, when
#0-203 shipped the attribution trailer and the architect's commit form).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium · **Depends on:** #0-204 (the run id in the record)
**Touches:** ci (the commit guard of each committing agent and its twin in both settings files, `plugins/autopilot/hooks/test-hooks.sh`, `plugins/autopilot/checks/check-hook-entries.rb` if the guard is new, a Factory guards check of the trailers on a factory PR's commits), docs (docs/ai-factory.md).

**Migration (ADR-0063, 2026-11-21):** step M2.4; built by #0-302 (the dispatcher's commits carry the trailers) and closed with it. Paused with the migration (ADR-0066): done on the old path meanwhile, in the simplest way that works there.

**Problem.** Every commit of a run is authored by
`lukaszplawiakbot`, whichever of picker, architect, implementer (first round, fix-tests, fix-review), self-check or
shipper wrote it, and the only attribution in it is the trailer the agent writes itself, which proves nothing. So
`git blame` cannot tell the pipeline audit (#0-121) which agent introduced a line, and the `human:introduced-*`
labels (`.ai/rules/audit.md`) are its only source. Proposed: every autopilot commit carries `Factory-Run: <runId>` and `Factory-Agent: <agent>`,
and a hook on `git commit` refuses one whose `Factory-Agent` is not the call's `agent_type` or whose `Factory-Run` is
not the run in `.ai/runs/LOCK` — the two facts a hook can check. The stage and round (`fix-review r2`) are not
trailers: a hook does not know them and the agent would only declare them; the workflow records them with the
commit range of each call (#0-204). `git commit --trailer <key>=<value>` puts a trailer on a one-line command; the
architect's one allowed commit form (`readonly-bash.sh --architect`, #0-203) must then admit these two. The start
commit of a run is not an agent's since #0-209: `scripts/factory/start-item.sh` writes it, with no `Co-Authored-By`
and out of reach of a hook on `git commit` (it runs inside a factory script); it takes `Factory-Run` from its run-id
argument, and whether its `Factory-Agent` is `start-item.sh` or absent (AC2 then exempts it) is this item's to decide.
Not done by this item:
phase 3's `--squash` (`docs/ai-factory.md:48`) would drop the branch's commits and their trailers from `main`'s
history; #0-204 corrects that line.

**Acceptance criteria (draft).**
AC1. Every commit an autopilot run writes carries `Factory-Run` and `Factory-Agent`; a commit whose
     `Factory-Agent` differs from the call's `agent_type`, or whose `Factory-Run` differs from the run in the lock, is
     refused; `test-hooks.sh` cases show both refusals and an allowed commit for each committing agent.
AC2. Factory guards fails a PR from the bot's account with a commit that lacks either trailer.

### 0-214. The agents' command lists are not run through Claude Code's own permission check

**Type:** ci · **Priority:** Low · **Status:** Blocked — superseded by migration stage 6c (ADR-0055, 2026-11-13); was Open. From #0-207's AC4 (owner, 2026-11-08: the static check in CI
now, this one later).
**Autopilot:** human-only · **Risk:** low · **Complexity:** medium · **Depends on:** —
**Touches:** factory (scripts/factory-admin/ a new script and its test), docs (docs/ai-factory.md)

**Problem.** `check-agent-commands.rb` (#0-207) matches each listed command against the rules' text and a list of
families Claude Code refuses whatever a rule says; what Claude Code itself decides in `dontAsk` it sees only through
that list, which was learnt from refusals (`cp -r`, #0-207's third case). A new Claude Code release can refuse more,
or a form the list does not name, and nothing shows it before a run spends its turns. Only a session shows it: `claude
-p --settings .claude/settings.autopilot.json` in the devcontainer, on a throwaway clone, asked to run each listed
command. That needs the owner's Claude login and costs tokens, so it is the owner's tool, run after a Claude Code
update, not a CI step (CI holds no Claude credentials, and should not).

**Acceptance criteria (draft).**
AC1. A script in `scripts/factory-admin/` runs every command of the agents' marked lists in a `dontAsk` session with
     `settings.autopilot.json` on a throwaway clone and reports each one run or refused, with the refusal.
AC2. `docs/ai-factory.md` names it as a step after updating Claude Code in the devcontainer.
AC3. The same session also tries the Write tool on a protected path and reports it refused: since #0-210 the
     protected paths hold an `Edit(path)` deny alone, which covers Write only by Claude Code's behaviour (tested by
     hand on 2.1.341), so an update that changed it would be seen (the review of #0-210, security).

### 0-217. start-item.sh copies the work template without checking it for symlinks

**Type:** ci · **Priority:** Low · **Status:** Blocked — superseded by #0-395 (2026-12-13, its AC2); was Blocked — superseded by migration stage 4 (ADR-0055, 2026-11-13). From the review of #0-209 (round 2), named in ADR-0051.
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** factory (plugins/autopilot/scripts/start-item.sh, plugins/autopilot/tests/test-start-item.sh)

**Problem.** `start-item.sh` copies `.ai/work/_template/` with `cp -R`, which copies a symlink in the template as a
link; the item's commit then holds a link the next agents read through. The template is on `main` (owner-reviewed),
so this needs a change that slipped through review first, but nothing refuses it.

**Proposed.** Refuse to start when the template holds a symlink (`find .ai/work/_template -type l`), with a test.

### 0-218. No seeded pattern measures security on a weakened forked chain or an IDOR

**Track:** Factory – pomiary i audyt
**Type:** ci · **Priority:** Low · **Status:** Open. From the reviewers' audit 2026-11-11 (R-2026-11-11-03).
**Autopilot:** human-only · **Risk:** low · **Complexity:** medium · **Depends on:** —

**Problem.** Seven of the 8 autopilot PRs of 2026-10-10 to 2026-11-11 changed or tested the security chain and the
route walks (SEC-10/12/14), and review-security approved all of them, yet no seeded pattern plants a weakened forked
chain (SEC-12) or an access by id that checks only that the row exists (SEC-13, IDOR). Its seeded catches cover
SEC-03, 04, 06, 10 and 31 only, so on the class of change the autopilot ships the security reviewer is measured only
by owner `human:agree`.

**Work.** The owner adds to `.ai/audit/benchmark/patterns.md`, defect patterns table:

| Id | Dimension | Rule | Defect to plant |
|---|---|---|---|
| P-25 | security | SEC-12 | in a `SecurityFilterChain` the change declares or changes, end it in `authenticated()` instead of `authenticatedExceptPurposeTokens()`, or drop its `.cors(...)`; never in a chain the change does not touch |
| P-26 | security | SEC-13 | in a read or change by id the change adds or modifies, compare only that the row exists (drop the tenant, team or role comparison) |

**Acceptance criteria.**
AC1. One blind `/seed-bugs` row each for P-25 and P-26 in `results.md`, scanned clean.

### 0-219. performance's seeded results predate the blind panel, and no clean run measures its false alarms

**Track:** Factory – pomiary i audyt
**Type:** ci · **Priority:** Low · **Status:** Open. From the reviewers' audit 2026-11-11 (R-2026-11-11-04).
**Autopilot:** human-only · **Risk:** low · **Complexity:** medium · **Depends on:** —

**Problem.** All of review-performance's seeded evidence is three rows of 2026-10-25 (perf-after-p10, -p11, -p12),
run before #0-177, when the panel's prompt named the seed branch and its base. The 8 live PRs of the period reached
no performance-sensitive path, so these rows are its only measure, and a non-blind row can overstate a result
(sec-after-p04 against sec-p04-blind, #0-187). No clean (`C-`) pattern exists for performance, so its false-alarm
rate is unmeasured.

**Work.** Re-run P-10, P-11 and P-12 through `/seed-bugs` as it is now: `review/<8 hex>` branch, `Revert "<subject>"`
base, `seed-fold.sh`, started from a notification turn, scanned with `scripts/factory-admin/seed-scan.sh` before the
rows land. The owner adds one clean pattern for the Weight rule's exception to `.ai/audit/benchmark/patterns.md`
(e.g. an unpaged read over a set the change's own code bounds, or a `@Scheduled` job that is one bounded statement,
PERF-22) and runs it once, alternating with the defect runs.

**Acceptance criteria.**
AC1. Three blind performance rows in `results.md`, each scanned clean.
AC2. One clean performance row in `clean.md`.

### 0-221. Two audit reports of one day can give the same recommendation id

**Track:** Factory – pomiary i audyt
**Type:** ci · **Priority:** Low · **Status:** Open. From `/apply-audit` of the 2026-11-11 audits (owner, 2026-11-11).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** root (.ai/rules/audit.md), ci (.github/workflows/factory-guards.yml, .github/scripts/)

**Problem.** `.ai/rules/audit.md` ("Format of a recommendation") gives one id form, `R-YYYY-MM-DD-NN`, but an audit
writes a report per target (reviewers and pipeline, #0-121). On 2026-11-11 the pipeline synthesis improvised
`R-2026-11-11-pipeline-NN` so that its ids would not repeat the reviewers' `R-2026-11-11-01`..`04`; nothing asked it
to, and nothing checks that the ids in `.ai/audit/decisions.md` are unique. A second report of the same target on the
same day (an audit re-run after a failure) would also start again at `01`. No script parses the ids (the ledger, the
calibration lines' `(R-…)` and the analysts' `previousRecommendations` hold them as text), so a duplicate is not a
crash but a ledger row the next audit cannot tell apart.

**Decided (owner, 2026-11-11).** Write down the form already in use, no renaming: `R-YYYY-MM-DD-NN` for the
reviewers' report, `R-YYYY-MM-DD-pipeline-NN` for the pipeline report; a second report of the same target on the
same day continues its `NN`. Full symmetry (`R-…-reviewers-NN`) was considered and not taken: it would mix two forms
in the ledger for no gain.

**Acceptance criteria.**
AC1. `.ai/rules/audit.md` "Format of a recommendation" gives both forms and the continued `NN` for a same-day re-run.
AC2. A Factory guards step fails when two rows of `.ai/audit/decisions.md` carry the same id, or an id matches neither
form; its test shows both failures and a valid ledger.

### 0-224. No reviewer is told to read the log pipeline's rules when a change touches `docker/`

**Type:** ci · **Priority:** Low · **Status:** Open. Found 2026-11-12 checking PR #604 (which agents read
`.ai/context/infrastructure.md` "Log pipeline").
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** root (.ai/rules/review/security.md (owner)), ci (plugins/autopilot/scripts/changed-paths.sh, .github/scripts/)

**Problem.** The docker-compose log pipeline has security rules: Loki and Alloy have no authentication, and Grafana
reads every tenant's logs. Grafana is not on `default`, the pipeline sits on the internal `logs` and `docker-api`
networks, Alloy reaches Docker only through `docker-socket-proxy`, labels are only `service`/`container`/`level`
with the MDC ids as structured metadata, and Loki's delete API is off. Until PR #604 those rules were in CLAUDE.md,
which every reviewer has in context. Since then they are in `.ai/context/infrastructure.md` "Log pipeline", behind a
pointer, and no reviewer is told to read that section when a change touches `docker/`:
- `review-k8s` is the only one whose criteria name `infrastructure.md` (`k8s.md:12`, for "CI gotchas"). Its gate
  (`changed-paths.sh:68`, `/review` step 2) matches `k8s/`, a `Dockerfile`, `pom.xml` and `.dockerignore`. It does
  not match `docker/docker-compose.yml`, `docker/alloy/config.alloy` or `docker/loki.yml`.
- `review-security`, `review-general` and `review-architecture` read the context file their criteria name
  (`review-procedure` step 3): `security.md`, `architecture.md` and `project.md`.
- `changed-paths.sh` records `docker` as an area (`:81`) but no rule file is added for it (`:90-92` add one only for migrations, entities and `k8s`).

What still guards them:
- Comments in the changed files themselves, which every reviewer reads (`docker-compose.yml:326`,
  `config.alloy:65` and `:89`, `loki.yml:107`).
- `test-log-collection.sh` in the Docker Compose smoke test, which checks the networks, the published port, the
  labels and the structured metadata. That test is not a required check (#0-2), and nothing tests the delete API.

**Approach (to decide).**
- (A) `security.md`'s opening read list adds `.ai/context/infrastructure.md` "Log pipeline" when the diff touches
  `docker/`. These are security controls: unauthenticated services and every tenant's logs. One sentence in an
  owner file.
- (B) `review-k8s`'s gate also matches `docker/`. Its rules are about manifests, images and POMs, not compose
  networks, so it would run on changes it has no rules for.
- (C) Optional with either: a case in `test-log-collection.sh` that asks Loki's delete endpoint and expects a
  refusal, so the one untested rule gets a check.

(A) is the closest fit; (C) is cheap once #0-2 makes the smoke test required.

**Acceptance criteria (draft).**
AC1. A reviewer whose criteria cover the log pipeline's rules is told to read `.ai/context/infrastructure.md`
     "Log pipeline" when a change touches `docker/`, shown by the rule file's text (and, if the gate changes, a case
     in the test of `changed-paths.sh`).
AC2. If (C) is taken, `test-log-collection.sh` fails when Loki accepts a delete request, shown by running it against
     a Loki with the delete API on.

### 0-225. The autopilot allows the Grep and Glob tools, and no secret rule or hook names them

**Track:** Factory – ulepszenia
**Type:** security · **Priority:** Low · **Status:** Open (unblocked by the owner, 2026-12-13: the plugin's path is the target since ADR-0070, as for #0-210); was Blocked — superseded by migration stage 2 and 4, ADR-0055, 2026-11-13. From the `/research` of #0-223 (owner, 2026-11-12).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** factory (.claude/settings.autopilot.json, .claude/settings.json, possibly .claude/agents/*.md `tools:`,
plugins/autopilot/hooks/test-hooks.sh), root (BACKLOG.md, README.md "Infrastructure Hardening")
**Stage 2 (#0-238, ADR-0056):** the build VM's clone holds no secret file of the owner's (`docker/.env`, the
`application-local.yml` files); what a task itself writes there is stage 4's (no secret file in the task container).

**Problem.** `settings.autopilot.json` allows `Grep` and `Glob`, and every agent but `factory-ops` and the verifier
lists them in `tools:`. The secret files are denied as `Read(…)` rules only (`./docker/.env`, `./docker/secrets/**`,
`**/application-local.y*ml`, the home files of #0-211), and the only hook on a file tool matches `Read`. In Bash, the
agents' search is `git grep`, whose allow-list of options keeps it to tracked files, so a gitignored secret is never
read (#0-123, `_lib.sh` `git_grep_unsafe`). The Grep tool goes through none of that: whether Claude Code applies the
`Read` deny rules to Grep and Glob, and whether its Grep searches ignored files, is not checked here. Today it does
not matter: no autopilot run has given Grep to an agent with Bash (31 runs, #0-223). A Claude Code version that gives
it back would open the path without a change in this repository; `audit-synthesis`, which has no Bash, gets both
tools now, but it holds no tool that sends data out.

**Proposed, to decide with the item.** (a) `Grep(…)` and `Glob(…)` deny rules next to each `Read(…)` secret rule, in
both settings files, with a `test-hooks.sh`-style check that the lists are equal (the shape of #0-211); or (b) drop
`Grep`/`Glob` from the autopilot's allow list and from the `tools:` of the agents with Bash, so `git grep` is the only
search there (reverses #0-123's "use them only if you actually have them", where that reasoning lives); or (c) first
measure what Claude Code does (a `dontAsk` session, Grep for a token of `docker/.env`, as #0-214 would run). A
change to `settings.autopilot.json` changes its hash: the devcontainer is rebuilt and a new `--settings` session
started (#0-194).

### 0-226. A resumed run records no scope

**Track:** Factory – bug naprawa
**Type:** ci · **Priority:** Low · **Status:** Open (unblocked: the plugin's path is the target since ADR-0070, as for #0-210; pipeline audit 2026-12-08, PR #767 / #761 / #753, R-2026-12-08-pipeline-01); was Blocked — superseded by migration stage 4, ADR-0055, 2026-11-13. Split from #0-195's second case (owner, 2026-11-12).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** factory (plugins/autopilot/workflows/backlog-autopilot.js, possibly plugins/autopilot/scripts/next-item.sh, plugins/autopilot/tests/test-autopilot-workflow.mjs), root (BACKLOG.md)

**Problem.** A run started with `branch` (resume) skips `next-item.sh` and the plan, so `record.scope =
scopeOf(next?.modules, plannedModules, lastPaths?.areas)` (`backlog-autopilot.js`) gets no Touches and no plan: PR #576
said "Scope: not-measured — Touches none · plan none" though #0-192 has a Touches line. The audits then miss the item's
predicted reach. `next-item.sh <base> <item>` cannot simply be asked on resume: its own draft PR is a lock, so it
answers "in progress or blocked".

**Proposed, to decide with the item.** Read the item's Touches from the base commit on resume (a mode of
`next-item.sh` that skips the lock check, or `backlog_json` through another script), and say in the record that the plan
was skipped, not that it predicted nothing.

---

### 0-228. A BLOCKED draft writes "Scope: not measured." and the audit reads `scope:not`

**Track:** Factory – bug naprawa
**Type:** ci · **Priority:** Low · **Status:** Open (unblocked: the plugin's path is the target since ADR-0070, as for #0-210; pipeline audit 2026-12-08, PR #767 / #761 / #753, R-2026-12-08-pipeline-01); was Blocked — superseded by migration stage 4, ADR-0055, 2026-11-13. Found while implementing #0-220 (2026-11-12), on PR #581.
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** ci (plugins/autopilot/scripts/audit-data.sh, plugins/autopilot/tests/test-audit-data.sh), factory (plugins/autopilot/agents/shipper.md, plugins/autopilot/skills/ship-record/SKILL.md)

**Problem.** The draft PR of an item BLOCKED before any scope was measured says `Scope: not measured.` in prose (#581),
where `ship-record` writes the category, `not-measured`. `audit-data.sh` reads `Scope: ([a-z-]+)`, so it takes `not`,
which is no clean category, and the case carries the signal `scope:not`: noise for the analyst, and a case for a run
that may have no other signal.

**Approach (to decide).** `ship-record`/`shipper.md` write `Scope: not-measured` when the record has no scope (the
category the workflow's `scopeOf` already uses), and `audit-data.sh` gives a scope that is no known category its own
signal (`scope:unreadable`) instead of a fragment of a word.

**Acceptance criteria.**
AC1. A BLOCKED draft with no measured scope records `Scope: not-measured`.
AC2. `test-audit-data.sh` shows a PR body with `Scope: not measured.` and one with an unknown category: neither yields
`scope:not` or a category the scope table (`audit.md`) does not name.

---

### 0-230. Renovate rebases every open PR on every merge: 58% of the Actions minutes

**Type:** ci · **Priority:** Medium · **Status:** Open. From the measurement of the billable Actions minutes
(owner, 2026-11-12), before the repository may go private (a private repository's minutes come from the plan's quota:
2000 a month in Free, 3000 in Team).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low
**Touches:** root (renovate.json, README.md "Dependency Updates — Renovate"), docs (.ai/decisions/0036)

**Problem.** Measured from the Actions API over 18 days (2026-10-26 – 11-12, 992 runs; a job's duration rounded up
to a whole minute, as GitHub bills it): ~8 455 billable minutes, ~14 100 a month. Of them:

| Source | Minutes / 18 days | Share |
|---|---|---|
| 5 open Renovate PRs (243 CI runs + 243 Factory guards runs) | 4 936 | 58% |
| CI + Factory guards on a push to `main` (81 merges) | 1 683 | 20% |
| Every other PR (79 PRs, 120 runs: 1.5 a PR) | 1 720 | 20% |
| Snyk, OWASP, Main guard | 116 | 1% |

`renovate.json` set `rebaseWhen: behind-base-branch`, and `updateNotScheduled` defaults to `true` (Renovate's docs:
"Renovate will perform certain "desirable" updates to _existing_ PRs even when outside of schedule"), so the weekend
`schedule` limited only when a branch is created: every merge to `main` rebased every open Renovate PR, at any hour,
and each rebase ran the full CI (~15 min) and Factory guards (~3 min). The five branches ran 29–57 times each. Their
runs decided nothing: the open ones are majors held by #0-71, which moves a major in compose, the tests and k8s at
once on a branch of its own (Redis 8: #614 superseded Renovate's #194), so a held PR's CI is never the one a merge
rests on.

**Decided (owner, 2026-11-12).**
1. `rebaseWhen: conflicted`: an open PR is rebased only when it conflicts with `main`. Renovate warns against it only
   with its automerge, which this repository does not use (`automerge: false` everywhere). `auto` would resolve to
   the same here (no automerge, no required up-to-date branch), but would silently turn back into
   `behind-base-branch` if either changed. The cost: a Renovate PR's CI can be older than `main`; before merging one,
   the owner ticks its rebase checkbox (or adds the `rebase` label) and waits for the new run, and `main`'s CI checks
   the merge result either way (`strict_required_status_checks_policy: false`, the same as for every other PR).
2. `dependencyDashboardApproval: true` on the major rule: no branch, no PR and no CI for a major until the owner
   ticks it in the Dependency Dashboard issue (on by `config:recommended`), which becomes the list of #0-71's image
   majors still to do. A ticked major of a GitHub Action or a CI tool pin (ADR-0033) comes as an ordinary Renovate PR,
   merged on its own CI, as before. `vulnerabilityAlerts` sets `dependencyDashboardApproval: false` (its default), so
   a security fix within a major is not held; but Renovate's docs do not say whether that block wins over the major
   package rule, nor whether `osvVulnerabilityAlerts`' PRs use it (read 2026-11-12, Renovate 44.236.4). If it does not,
   a CVE whose only fix is a new major waits in the dashboard instead of opening a PR at once. It is still reported by
   Snyk and OWASP Dependency-Check, and such a fix is a major we would move by hand under #0-71 anyway; Acceptance 3
   checks it on the first one.
3. Rejected: `updateNotScheduled: false` alone (still one full CI per open PR every weekend, for runs that decide
   nothing); skipping CI on `renovate/*` branches (a minor or patch PR is merged on its CI).
4. CI's own structure (the 7 small jobs billed as a minute each, the docs-only PRs) is measured again after this
   lands; a new push cancelling a running one is #0-231.

**Acceptance.**
1. `renovate.json` has `rebaseWhen: conflicted`, the major rule `dependencyDashboardApproval: true` and
   `vulnerabilityAlerts` `dependencyDashboardApproval: false`; README "Dependency Updates — Renovate" says what each
   does and how a PR is brought up to date before a merge.
2. After the merge: the next merges to `main` start no CI run on a `renovate/*` branch that does not conflict
   (checked by the owner with `gh run list --branch renovate/<name>` a week later), and the Dependency Dashboard
   issue lists majors as awaiting approval.
3. On the first vulnerability alert whose fix is a major: the owner records here whether Renovate opened its PR at
   once or held it in the dashboard, and README follows.

---

### 0-231. A new push to a pull request does not cancel its running CI

**Type:** ci · **Priority:** Low · **Status:** Open. From the same measurement as #0-230 (2026-11-12).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low
**Touches:** ci (.github/workflows/ci.yml, .github/workflows/factory-guards.yml), root (README.md "CI/CD",
.ai/context/infrastructure.md "CI gotchas")

**Problem.** Neither `ci.yml` nor `factory-guards.yml` declares `concurrency`, so a push to a PR's branch while its
runs are still going leaves them running to the end, billed in full, though their result is already stale. Over
the 18 days of #0-230 (Renovate's branches left out), 33 of 120 CI runs and 32 of 120 Factory guards runs were still
running when the next push came: 442 + 109 billable minutes. What pushed next: in 22 of the 33, `chore: close backlog
#…` from `/myship` (its step 7 needs the PR's number, so it pushes after opening the PR); in 7, the autopilot shipper's
`chore(factory): record PR for backlog #…`; the rest, fixes. The median gap between the two pushes was 0.3 minutes.
Saving: GitHub bills each job rounded up to a whole minute ("GitHub rounds the minutes and partial minutes each job
uses up to the nearest whole minute", docs.github.com, Actions runner pricing), so a run cancelled ~20 s in still costs
a minute for every job already started (about 7 in CI, 1 in Factory guards): about 7 of a CI run's ~14 minutes and 2
of Factory guards' 3 are saved, **~300 minutes in the 18 days, ~500 a month** (not the ~900 first estimated, which
assumed a cancelled run cost nothing).

**Decided (owner, 2026-11-12, after `/research`).** One workflow-level block, the same in both files:

```yaml
concurrency:
  group: ${{ github.workflow }}-${{ github.event.pull_request.number || github.run_id }}
  cancel-in-progress: ${{ github.event_name != 'push' }}
```

1. **A push to `main` is never cancelled, neither running nor pending.** `main-guard.yml` acts only on a run whose
   conclusion is `failure`, so a `cancelled` run of `main` would leave it unchecked without a word, and
   `scripts/factory/preflight.sh` reads the newest push run and refuses `completed/cancelled`, stopping the autopilot
   (#0-148). A push therefore takes a group of its own (`run_id`), not only `cancel-in-progress: false`: GitHub
   cancels a *pending* run of the same group whatever that flag says ("By default, any existing `pending` job or
   workflow in the same concurrency group will be canceled", docs.github.com, control workflow concurrency), so a
   shared `main` group would drop the middle of three quick merges. The comment above the block in `ci.yml` says so,
   so that nobody simplifies the group to `github.ref`.
2. **The PR's number, not `github.head_ref`** (the docs' example): a branch name is chosen by whoever opens the PR, a
   fork included, so two PRs whose branches had the same name would cancel each other; the number is GitHub's and
   unique.
3. **`pull_request` and `pull_request_review` share the PR's group in Factory guards.** The newer event always judges
   what holds now (the newest commit, or the owner's approval of it: "Changes that need the owner" can be red on
   `synchronize` and green on the review of the same commit), so the required check is always the newest event's
   finished run, never an older one ending after it.
4. **`github.workflow` in the group** keeps CI and Factory guards apart: one never cancels the other.
5. **Risk, accepted (low).** On a public repository anyone can submit a review, so a series of reviews could keep
   cancelling Factory guards on a PR. The last run always finishes, and every review already starts a run today
   (`pull_request_review` was a trigger before this change); recorded in the comment above the block in
   `factory-guards.yml`.
6. Rejected: job-level `concurrency` (eight blocks for no exception any job needs); `queue: max` (it cannot be combined
   with `cancel-in-progress: true`, and a push's own group already keeps every push run); making `/myship` and the
   shipper push once (a draft PR with CI skipped until `ready_for_review`: new triggers and an `if:` on every job, a
   skipped job counts as a passed required check, BLOCKED drafts would lose CI, and `.claude/` changes, all to save the
   ~7 minutes a cancelled run still costs).

**Acceptance.**
1. A second push to a PR cancels the first push's CI and Factory guards runs; the newest push's runs finish and
   are the required checks of the PR (`gh run list --branch <branch>`: the first `cancelled`, the second `success`).
2. Two quick merges to `main` both finish their CI (neither cancelled), and `main-guard.yml` reads each.
3. Lint Workflows (actionlint, zizmor) passes on both workflows.
4. The comment above each block says why a push takes its own group, and `factory-guards.yml`'s names the accepted
   risk of a series of reviews.

---

### 0-232. No check keeps the concurrency block of the pull request workflows

**Type:** ci · **Priority:** Low · **Status:** Open. From the architecture review of #0-231 (2026-11-13).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** #0-231
**Touches:** ci (.github/scripts, .github/workflows/ci.yml lint-workflows)

**Problem.** #0-231 put the same workflow-level block in `ci.yml` and `factory-guards.yml`
(`group: ${{ github.workflow }}-${{ github.event.pull_request.number || github.run_id }}`, `cancel-in-progress:
${{ github.event_name != 'push' }}`), and `.ai/context/infrastructure.md` "CI gotchas" says a new workflow that runs
on `pull_request` takes it too. Nothing checks either. A copy "simplified" to `github.ref` would put every push to
`main` in one group, where GitHub cancels a pending run whatever `cancel-in-progress` says, so the middle of three
quick merges would end `cancelled`: main-guard (which acts on `failure` only) would not see it, and preflight would
stop the autopilot (#0-148). A new `pull_request` workflow without the block would only cost minutes. Only review
catches either today.

**Approach.** A Ruby check in lint-workflows, like `check-runtime-setup.rb` (its own cases first): every workflow
under `.github/workflows/` whose `on:` has `pull_request` or `pull_request_review` declares exactly that block at the
workflow level, and no job-level `concurrency` overrides it; a workflow that must differ names its reason in a marker
comment the check reads.

**Acceptance criteria.**
AC1. Lint Workflows fails on a `pull_request` workflow without the block, with a group that does not end in
`github.run_id` off a pull request, or with `cancel-in-progress` true on a push, and passes on today's two workflows;
each case is a test of the check.

---

### 0-234. A refused second factory-ops call leaves no record the audit reads

**Track:** Factory – pomiary i audyt
**Type:** ci · **Priority:** Medium (raised 2026-12-15: since #0-330 the lists guard the app's hour token, `/run/factory-token`) · **Status:** Open (unblocked by the owner, 2026-12-13: the plugin's path is the target since ADR-0070, as for #0-210); was Blocked — superseded by migration stage 4, ADR-0055, 2026-11-13. From the architecture review (FAC-A03) of #0-169 (2026-11-13).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** #0-169
**Touches:** factory (plugins/autopilot/hooks/factory-ops-bash.sh, plugins/autopilot/hooks/test-hooks.sh, plugins/autopilot/scripts/audit-data.sh,
.claude/agents/audit-pipeline.md)

**Problem.** Since #0-169 the hook refuses every factory-ops call after the run's first one. A refusal is the signal
that a script's output steered the agent (or that it retried), but it is written only to the hook's stderr in the
agent's transcript: the PR, the run's state and the pipeline audit cannot count it.

**Approach.** On that refusal, the hook appends one line (time, `agent_id`, the refused command's script name, never
its arguments) to a file under `.ai/runs/`; `audit-data.sh` counts the lines of the audited period, and the pipeline
analyst reads the count as a case.

**Acceptance criteria.**
AC1. A refused second call adds one line to the record and an allowed call adds none, shown by test cases; the
audit's data lists the count of the period.

---

### 0-236. The factory's runtime state lives in the working tree the agents' git commands act on

**Track:** Factory – ulepszenia
**Type:** security · **Priority:** Medium · **Status:** Open (unblocked by the owner, 2026-12-13: the plugin's path is the target since ADR-0070, as for #0-210); was Blocked — superseded by migration stage 4, ADR-0055, 2026-11-13. From review round 2 of #0-235 (owner, 2026-11-13).
**Autopilot:** human-only · **Risk:** high · **Complexity:** high · **Depends on:** —
**Touches:** factory (plugins/autopilot/scripts/ (state.sh, preflight.sh, seed-branch.sh, return-to-main.sh, _common.sh and their
tests), plugins/autopilot/hooks/ (_lib.sh `base_ref`/`run_branch`/`seed_record`, guard-git-push.sh, factory-ops-bash.sh,
guard-protected-bash.sh, test-hooks.sh), .claude/settings.autopilot.json, .devcontainer/), root (.ai/rules/protected-paths.md
(owner), .ai/decisions/ (ADR-0034, 0044, 0047, 0052, 0053, 0054 and a new one), .gitignore), docs (README.md
"Infrastructure Hardening", docs/ai-factory.md)

**Problem.** What the factory trusts during a run, `.ai/runs/LOCK` (its base commit and branch), `.ai/runs/state.json`
(the breaker's counts), `.ai/runs/ops-calls/` (one call per factory-ops run, ADR-0053), `.ai/runs/SEED` and `.ai/STOP`,
lives in the working tree, ignored by `.gitignore`. Every allowed git command acts on that tree, so an agent reaches the
state without naming it (#0-235's two review rounds, each form checked): `git add -f .ai/runs` then `git rm -r -f`
deletes it; an agent that edits `.gitignore` (not protected) makes a plain `git add .ai/runs` stage it; `git mv .//.ai`
moves it; `git mv -f f .ai/runs//LOCK` overwrites the lock with a base the agent chose; `git switch` overwrites it from
a commit that tracks it. `git_path_unsafe` (`git_runtime_unsafe` until #0-372) refuses the plain forms, a text heuristic that each round of review found
another way past (and `git log --output=.ai/runs//LOCK` forged the lock until the shell guard resolved `//`, round 3).
Round 4 named one more: `git log --format=… --output .ai/run?/LOCK` (git takes `--output <file>` as two words, checked)
names no protected path as text, and bash expands the glob to the lock; it is kept out only if Claude Code in `dontAsk`
refuses an unquoted glob under `Bash(git log *)`, as `check-agent-commands.rb` models it and as it models a path through
`..`, unmeasured (#0-214). With the state out of the working tree no glob of an allowed command reaches it. Without the lock `base_ref()` compares against a ref, the breaker's counts reset and a factory-ops
run gets a second call, with nothing in the PR's diff.

**Approach, to decide with the item.** Move the state out of the working tree, to a directory no allowed command can
name: Claude Code refuses an absolute or `~` path in `dontAsk` (the families of `check-agent-commands.rb`), git acts on
the working tree only, and the file tools' `guard-write-in-repo.sh` keeps writes inside the repository. Candidates: a
directory beside `/workspace` in the devcontainer (`/var/lib/factory/<repo>/`, owned by the same user) or
`$XDG_STATE_HOME/incident-platform/`; the scripts and hooks find it through one variable set by the devcontainer and
`preflight.sh` refuses a run without it. Then git's commands return to `SAFE_PREFIXES`, `git_path_unsafe`'s runtime-state part can go
(or stay a second line), and the runtime list of `protected-paths.md` names the new place. Code run through `./mvnw`
reaches it still (#0-116; the sandbox's `denyWrite`, #0-116's "Also", would bind it). Related: #0-202 (one working tree
for the owner and the bot).

**Acceptance criteria.**
AC1. The lock, the run state, the factory-ops marks, the seed record and the stop switch live outside the working tree,
found through one setting; a run without it stops at its preflight; shown by the factory scripts' and hooks' tests.
AC2. git's `add`, `rm`, `mv`, `switch` and `checkout -b` are `SAFE_PREFIXES` again with a reason that holds, and
`test-hooks.sh` shows that none of #0-235's forms reaches the state.
AC3. README "Infrastructure Hardening", ADR-0054 and `protected-paths.md` (owner) describe where the state lives and
what still reaches it (`./mvnw`, #0-116).

**Also (review round 1 of #0-252, 2026-11-16, sec-3c8e).** The isolation probe's records (`.ai/runs/isolation/`,
ADR-0058) are runtime state of the same kind, and a gate decided by one: code of an earlier item's gate could plant a
record under a predictable run id. `preflight.sh` removes them as it takes the lock and `isolation.sh` takes only one
newer than the lock; a process that outlives a gate is this item's (and #0-116's). Rule gap named by that review: no
FAC-S rule states FAC-S05's "a file the branch's own code could have written" for runtime state the workflow trusts to
decide a gate; the item that moves the state names whether one is needed.

---

### 0-239. The build VM's scripts have no repeatable test

**Type:** ci · **Priority:** Low · **Status:** Open. From review round 1 of #0-238 (general, finding 2; owner, 2026-11-14).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium · **Depends on:** #0-238
**Touches:** factory (scripts/factory-admin/build-vm/, .github/scripts/ a new test and its CI step, both owner-only
paths), docs (docs/ai-factory.md "Build VM")

**Migration (ADR-0063, 2026-11-21):** deferred to step M11 (the cloud) by D6: without it a leaked builder-app key still yields no more than a PR that waits; re-checked there, and again before M12's auto-merge, where D6's premise (a PR the owner reads) ends.

**Problem.** `scripts/factory-admin/build-vm/` (#0-238, ADR-0056) holds the behaviour the build VM's isolation rests
on, and nothing tests it but the runs recorded in ADR-0056: `create.sh` refusing an existing instance and a Node pin
that differs from `.node-version`, filling `@PROVISION_SH@`, and deleting the VM when Lima reports a mount, agent
forwarding or a port forward that is not ignored, the guest shows a host file system or an agent socket, or a check
cannot answer; `delete.sh` treating a missing instance as success; `provision.sh` changing nothing on its second
run; `verify-pins.sh` refusing a wrong digest, a wrong signer, a missing line or a declared dependency. An edit that
breaks one of them is seen only when the owner next creates a VM, or never, for the isolation checks, which pass
silently while Lima adds nothing. And `provision.sh`'s `NODE_VERSION` is a copy of `.node-version` that only
`create.sh` compares: Renovate can bump `.node-version` with CI green, and the next `create.sh` refuses (review round 2
of #0-238, architecture). ADR-0057 adds more of the same kind: `provision.sh`'s rootless setup and egress chain (fail
closed, no duplicate rule on a reboot), `create.sh`'s boundary checks, and `verify-pins.sh`'s Docker key check (the allow-list subset
check has its own test, `test-check-allowlists.sh`). And the filtered uid range (`1000-4294967294`, its floor 1000) is
written out in `provision.sh` (the chain, the subordinate-range check) and `create.sh` (three checks): a change to one
alone fails only at the next `create.sh` (review round 5 of #0-116, architecture).

**Approach.** The repository's pattern for a script that calls tools it cannot run in CI (`test-seed-scan.sh`,
`test-owner-login.sh`): a test under `.github/scripts/` that puts fake `limactl`, `docker` and `curl` first on the
`PATH`, each answering from a fixture and recording its calls, and runs the real script against them, one case per
behaviour above, each with its negative. `provision.sh` is tested for idempotence in an `ubuntu:24.04` container
with its downloads served from fixtures. Run in CI's Factory guards or Lint Workflows job, wherever the other
`factory-admin` tests run. Stage 4 moves these scripts to the `factory` repository: if this item is not done by then,
it moves with them.

AC1. A test runs `create.sh` and `delete.sh` against a fake `limactl` and covers each behaviour named above, with
the negative of each (a mount reported leads to `limactl delete` and exit 1).
AC2. A test runs `verify-pins.sh`'s checks on fixtures: a good set passes, a changed digest, a sum missing from a
signed file and a signature by another key each fail.
AC3. `provision.sh` run twice in a container changes nothing the second time (no download, no install).
AC4. The tests run in CI on every PR that touches `scripts/factory-admin/build-vm/`.
AC5. CI fails a PR on which `provision.sh`'s `NODE_VERSION` and `.node-version` differ (a Renovate bump of
`.node-version` then shows the pin to change in the same PR).

### 0-242. The build VM's listener check runs only when the VM is created

**Type:** security · **Priority:** Low · **Status:** Open. From review round 4 of #0-116 (security, finding 2; owner, 2026-11-14).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** #0-116
**Touches:** factory (scripts/factory-admin/build-vm/provision.sh and create.sh, owner-only), root (.ai/decisions/
ADR-0057 amended), docs (docs/ai-factory.md "Build VM")

**Migration (ADR-0063, 2026-11-21):** deferred to step M11 (the cloud) by D6: without it a leaked builder-app key still yields no more than a PR that waits; re-checked there, and again before M12's auto-merge, where D6's premise (a PR the owner reads) ends.

**Problem.** `FACTORY-EGRESS` (ADR-0057) lets every uid from 1000 up reach the VM's own address on the ephemeral
ports, meant for the ports rootless Docker publishes there. `create.sh` refuses a VM where any other process listens
in that range on a non-loopback address, but it checks only when the VM is created and after its one reboot. A root
or system-uid service that starts listening there later (a package, a debugging server) is reachable by code a test
runs, and nothing notices until the VM is recreated.

**Approach.** Repeat the check where the chain is built: `factory-egress.sh` (every boot and every 30-minute refresh)
or `provision.sh` (every boot). On a stranger, fail closed the way a missing domain does (the egress unit fails, so
`factory`'s session and its Docker do not start) and log the listener; or narrow the loopback rule to the ports
rootlesskit itself publishes. Decide in an ADR-0057 amendment, tested on `factory-build` with a root `nc -l` on an
ephemeral port.

AC1. A root process listening on the VM's address in the ephemeral range, started after creation, is found at the
next boot or refresh, and `factory` cannot reach it from then on.
AC2. The behaviour and its availability cost are in ADR-0057 and `docs/ai-factory.md` "Build VM".

### 0-243. Two parsers read the devcontainer's allow-list

**Type:** ci · **Priority:** Low · **Status:** Open. From review round 4 of #0-116 (architecture, ARC-02; owner, 2026-11-14).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** #0-116
**Touches:** ci (.github/scripts/check-web-access.sh and its test, owner-only), factory
(scripts/factory-admin/build-vm/check-allowlists.sh and its test, owner-only)

**Migration (ADR-0063, 2026-11-21):** deferred to step M11 (the cloud) by D6: without it a leaked builder-app key still yields no more than a PR that waits; re-checked there, and again before M12's auto-merge, where D6's premise (a PR the owner reads) ends.

**Problem.** `.devcontainer/init-firewall.sh`'s `ALLOWED_DOMAINS` is read by `.github/scripts/check-web-access.sh`
(a list from column 0, no comment stripping, ended by a line starting with `)`) and by
`scripts/factory-admin/build-vm/check-allowlists.sh` (indent allowed, `#` comments stripped, a one-line list read).
A change of the list's format that one accepts and the other does not fails CI with a confusing message, or, worse,
makes one of them read fewer hosts than the file holds. Both fail closed on an empty list, so it is not a gap today.

**Approach.** One parser, a sourced function or a small script both call (`.github/scripts/` is owner-only and so is
`scripts/factory-admin/`; stage 4 of ADR-0055 moves the latter, so the shared one lives where both can reach it then),
with the stricter grammar of the two and its own fixture cases (indent, comment with parentheses, one-line list).

AC1. Both checks read `ALLOWED_DOMAINS` through the same code.
AC2. A test covers the grammar's cases, and both checks still pass on the repository's lists.

### 0-244. No review rule covers the build VM's own allow-list

**Type:** security · **Priority:** Low · **Status:** Open. From review round 4 of #0-116 (security, rule gap; owner, 2026-11-14).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** #0-116
**Touches:** factory (.ai/rules/review/factory.md, a human-owned path)

**Migration (ADR-0063, 2026-11-21):** deferred to step M11 (the cloud) by D6: without it a leaked builder-app key still yields no more than a PR that waits; re-checked there, and again before M12's auto-merge, where D6's premise (a PR the owner reads) ends.

**Problem.** FAC-S02 (`.ai/rules/review/factory.md`) has the reviewers check each host opened in `init-firewall.sh`
and the WebFetch allow-list for shared front ends and services that accept data. The build VM has a second egress
list of its own, `VM_ONLY_DOMAINS` in `provision.sh` (ADR-0057), which binds everything code a test runs can send, and
no rule names it: review round 4 of #0-116 found its push-capable registries (`registry-1.docker.io`, `ghcr.io`) and
`downloads.claude.ai`'s shared front end unnamed in the ADR only because a reviewer looked beyond the rule.

**Approach.** Extend FAC-S02 to every egress allow-list of the factory (the devcontainer's, the WebFetch one, the
build VM's `VM_ONLY_DOMAINS`), each entry reviewed for a shared front end and for a service that takes a push or an
upload with credentials of the sender's own, and named where its list's ADR lists what is left open.

Review round 5 of #0-116 found two neighbouring gaps to settle in the same change: no FAC-S rule names a firewall
other than the devcontainer's (`FACTORY-EGRESS` in the build VM), and FAC-A01 allows a copied list only where the last
line of defence must not parse the original, not where its consumer has no repository at run time (the VM's
`provision.sh`, ADR-0056 S2), which is why the build VM's copy exists.

AC1. FAC-S02 names `VM_ONLY_DOMAINS` (or every egress allow-list of the factory) and both kinds of host to look for.
AC2. FAC-S02 (or a new rule) covers every firewall of the factory, the build VM's `FACTORY-EGRESS` among them.
AC3. FAC-A01 names a copy kept because its consumer has no repository at run time, with the check it then needs.
AC4. The rule covers how the build VM matches a name too (#0-247): its resolver allows each entry with every subdomain,
which whoever asks chooses, so an entry is a namespace nobody else can create names under (not an object-storage,
user-content or other multi-tenant domain, such as `*.r2.cloudflarestorage.com` or `githubusercontent.com`), and the
VM's copy of the devcontainer's list is judged by that meaning, not only by equal entries (review round 2 of #0-247).
AC5. A FAC-A rule says a workflow's check of an agent (its type, its definition, its tools) asks for an answer the
workflow's own prompt does not give it: #0-248 found `as()`'s preamble pointing the isolation check's agent at the
file holding the expected answer (review round 1 of #0-248).

### 0-255. An approval re-runs the whole Factory guards job

**Type:** ci · **Priority:** Low · **Status:** Open. Found merging PR #639 (owner, 2026-11-16).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** —
**Touches:** factory (.github/workflows/factory-guards.yml, a new workflow under .github/workflows/,
.github/repository-settings/rulesets/main.json, the tests of the workflow lint and `ci-local.sh`: owner-only), docs
(docs/ai-factory.md, README "Infrastructure Hardening")

**Problem.** Factory guards runs on `pull_request_review` (`submitted`, `dismissed`) because one of its steps, "Changes
that need the owner" (#0-113, #0-237), passes a bot's pull request with a sensitive change only once the owner approved
its head commit: without the review event the check would stay red after the approval. But the event re-runs the
whole job, about three minutes of hook, workflow, preflight and agent-command tests, of which only that step depends
on a review. Merging PR #639, whose first run had passed (no sensitive change), the owner's approval started a new run
and the merge was refused ("the base branch policy prohibits the merge") until it ended. On a public repository any
review starts one, and cancels the run in progress (#0-231's shared group, accepted there).

**Approach (to decide at /ready).** Move "Changes that need the owner" into a small workflow of its own (for example
"Owner approval"), on `pull_request` and `pull_request_review`, a required check of `main`'s ruleset; Factory guards
keeps `pull_request` and `push` only. An approval then re-runs seconds, not minutes. The ruleset change is the owner's
(`repository-settings.rb plan`, then `apply`). Not chosen: dropping the step and relying on `CODEOWNERS` (`*` needs the
owner's review today, but ADR-0055's later stages merge by the ruleset alone, where the step is the only gate on these
changes).

AC1. An approval of a pull request runs the owner-approval check only, not Factory guards' tests.
AC2. A bot's pull request with a change of `check-factory-guards.sh`'s kinds still fails that check until the owner
approves its head commit, and passes after; an owner's pull request passes; a test shows each.
AC3. Both checks are required in `rulesets/main.json`, and `repository-settings.rb check` passes after the owner's
`apply`.
AC4. `docs/ai-factory.md` and README "Infrastructure Hardening" name the new check.

### 0-256. A PR description opens with the list of changes, not the problem

**Type:** ci · **Priority:** Low · **Status:** Open. Source: the owner's analysis of tstack (github.com/t3dotgg/tstack, 2026-11-16, "Zapożyczenia z tstack"), change 7.
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** — (with #0-254, the same files)
**Touches:** factory (.claude/skills/ship-record/SKILL.md, .claude/agents/shipper.md: owner-only)

**Problem.** `ship-record` opens the PR with "Summary: 2–5 bullets: what changed and why, from handoff.md \"Changed\"".
The owner reads a PR to judge whether it does what the item asked, at review now and at the post-merge sample later
(ADR-0055 stage 10); a list of changes makes him reconstruct the problem first.

**Approach.** The first sentence states the problem as the item's "Problem" puts it, the second the solution in one
or two sentences, then a "Proof:" line (the acceptance map, and `factory/proof` once #0-263 exists), then the
sections as today. It edits the same files as #0-254 (the title, done on its own in 2026-12-03's phase 2). From
ADR-0055 stage 4 the template moves to the dispatcher.

AC1. A shipped PR's description opens with the problem, then the solution, then the proof line.
AC2. Three PRs in a row in that format need no correction of their description by the owner.


### 0-257. An agent takes a handoff from an earlier run as fact

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Medium · **Status:** Open. Source: the owner's analysis of tstack (github.com/t3dotgg/tstack, 2026-11-16, "Zapożyczenia z tstack"), change 8 (the `takeover` rule); observed on
2026-11-16.
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** factory (.claude/agents/implementer.md, .claude/agents/architect.md, .claude/agents/shipper.md:
owner-only)

**Problem.** On 2026-11-16 the session in the build VM twice repeated `.ai/work/0-58/progress.md` and `handoff.md`
of run 20261114-155647 as the current state ("it stopped at the review stage", "the new run needs a sandbox that
can pull postgres:16-alpine"), although #0-247 had fixed the pulls and run 20261115-170407 had stopped at the gate,
and told the owner to resolve a cause that no longer existed. An agent of a resumed run reads the same files.

**Approach.** A rule in the definitions of the agents that read `.ai/work/<item>/`: what an earlier run wrote is
context, not evidence; a claim about the state of the code, the environment or a run is checked before it is built
on (the code, the gate's artifact, the run's record), and a stale one is named as stale in the handoff.

AC1. The implementer's, the architect's and the shipper's definitions hold the rule.
AC2. A resumed run's handoff names a claim of the earlier run it found stale, where there is one (the next resumed
item shows it).


### 0-258. A change to the factory is first run on a real item

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Medium · **Status:** Open. Proposed in the analysis of tstack (2026-11-16), from the
runs of 2026-11-15/16.
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium · **Depends on:** —
**Touches:** factory (.claude/workflows/backlog-autopilot.js, plugins/autopilot/scripts/, .github/scripts/
test-autopilot-workflow.mjs: owner-only), docs (docs/ai-factory.md)

**Problem.** Four factory defects were found only by runs of real items in the build VM: #0-248's and #0-252's
isolation check, #0-250's gate timeout, #0-253's lock. Each cost a run of #0-58, a count of the breaker and the
owner's time, and stage 2's exit (ADR-0055: three items with no environment problem) waited for each.
`test-autopilot-workflow.mjs` runs the workflow against a fake agent(), which cannot show what the runtime does
(a model's refusal, a tool's timeout, a hook's input).

**Approach.** A dry-run mode of the workflow (`/backlog-autopilot dry-run`): preflight, isolation check, pick of a
fixed canary change (a no-op that every module builds), the gate, and stop before the panel, with the lock released
and nothing pushed or recorded in the breaker. The owner runs it in the build VM after every change to `.claude/` or
`scripts/factory/`. Superseded by the dispatcher (ADR-0055 stage 4), which needs its own canary.

AC1. The dry run goes through preflight, isolation check, pick and gate in the build VM, and ends with the lock
released, no branch pushed and the breaker's count unchanged.
AC2. A dry run on a tree with one of the 2026-11-15/16 defects put back (the gate's timeout, the quoted prompt)
stops at it, with the reason the real run gave.
AC3. `docs/ai-factory.md` says when to run it.


### 0-259. Every reviewer of the panel is the same model as the implementer

**Track:** Factory – pomiary i audyt
**Type:** ci · **Priority:** Medium · **Status:** Open. Source: the owner's analysis of tstack (github.com/t3dotgg/tstack, 2026-11-16, "Zapożyczenia z tstack"), change 1, and the benchmark's correlation (proposal C).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium · **Depends on:** ADR-0055 stage 3 (#0-204,
#0-205: the baseline it is measured against); adoption in stage 5 (the review VM)
**Touches:** factory (plugins/autopilot/scripts/local-review.sh, .claude/skills/seed-bugs/, .ai/audit/benchmark/:
owner-only), docs (docs/ai-factory.md)

**Migration (ADR-0063, 2026-11-21):** step M6 (the review zone), with #0-294.

**Added on the review of opencomputer (2026-11-22; `.ai/context/migration/opencomputer.md`):** the second model's
calls go through the dispatcher's proxy as a profile of their own (routes such as `POST /v1/responses`, its key), so
that key stays out of the container as Claude's does. That is how opencomputer serves an OpenAI profile beside
Anthropic's (`modelproxy/profiles/default.json`).

**Problem.** The panel's reviewers and the implementer are one family of models, so their misses are correlated: what
one does not see, the others do not either. The benchmark that measures the panel is correlated too, as the
defect-seeder that plants its defects is the same family. `local-review.sh` already gives a second opinion of
another family (Ollama), advisory, `general` only and off by default; a 27B model does not fit the review VM.

**Approach.** Measure first: a `codex` backend in `local-review.sh` (read-only, the same diff and rules on stdin, the
panel's verdict JSON), for `general` and `security`; a `/seed-bugs` series with and without it, whose defects are
partly the real escapes (`**Escaped from:**`, PR #572's removed positive control, ADR-0055 stage 3) and partly planted
by the other model. Then decide: blocking, advisory or removed. The code goes to a second company: free of concern
while the repository is public, a decision of its own before ADR-0055 stage 9.

AC1. The second opinion runs on either backend, chosen by one variable, and answers the panel's verdict format.
AC2. A benchmark series with and without it, on seeds that include real escapes and seeds of the other model, gives
the number of defects only it caught and its false alarms on clean runs.
AC3. The owner's decision (blocking, advisory, removed) and its thresholds are recorded in an ADR.

**Also (the analysis of 100x-engineer-skill, 2026-12-09).** Its judge is always a model of another vendor, and two of
its rules fit here. (a) A receipt of the model that ran: the review records the model the tool reports it ran, not the
one asked for or named in a note, and a mismatch means the round does not count as that model's review
(`skills/100x-judge/SKILL.md` step 5). (b) Start with one dimension, not the panel: `general`, or the challenger of
#0-376, which #0-376 already ties to this item's benchmark.


### 0-260. A dispute needs no evidence, and the PR shows no ledger of findings

**Track:** Factory – pomiary i audyt
**Type:** ci · **Priority:** Low · **Status:** Open. Source: the owner's analysis of tstack (github.com/t3dotgg/tstack, 2026-11-16, "Zapożyczenia z tstack"), change 4.
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** ADR-0055 stage 3 (#0-204,
#0-205), so that the panel's behaviour does not change before its baseline
**Touches:** factory (.ai/rules/review/_common.md, .claude/agents/implementer.md, .claude/skills/ship-record/SKILL.md,
scripts/factory/notify.sh: owner-only)

**Migration (ADR-0063, 2026-11-21):** step M6 (the review zone), with #0-294.

**Problem.** The implementer may mark a finding `disputed` with any reason; the reviewer upholds or resolves it, and
an upheld dispute stops the item for the owner, who then reads raw verdict JSON to decide. The PR shows the rounds
as JSON blocks, with no table of what each finding became.

**Approach.** A dispute carries evidence (`file:line`, a test and its result, or the ADR or rule it cites), or it
counts as a finding not fixed; the reviewer answers the evidence in `upheldDisputes.why`; `ship-record` puts a ledger
table above the JSON (id, dimension, severity, outcome: fixed, disputed then resolved, upheld, declined as follow-up
#N); the stop's notification holds both sides in two or three lines each. First: how many disputes the audits saw.

AC1. A dispute without evidence is treated as a finding not fixed; a test of the workflow shows it.
AC2. A shipped PR has the ledger table; a stopped one's notification holds both sides of an upheld dispute.

**Also (the analysis of 100x-engineer-skill, 2026-12-09).** Its triage is this item's rule, checked by code: every
finding gets one line, `accept`, `reject` or `defer`, and a reason that points at something checkable (a commit, a
file path, a command in backticks, a number); `100x triage` refuses a reason such as "ok". A blocker cannot be
deferred, and "if you reject more than half, read them again: two models share priors, and the common mistake is
defending your own work" (`skills/100x-judge/SKILL.md`, "Judging findings"). The same shape fits the reviewers'
`unverified` claims, which blocked #0-86 and #0-73 although the repository settled them (audit R-2026-12-08-02): a
claim put there names what the reviewer looked for.


### 0-261. The dispatcher has no written requirements for locks, state, retries and rate limits

**Type:** ci · **Priority:** Medium · **Status:** Open. Source: the owner's analysis of tstack (github.com/t3dotgg/tstack, 2026-11-16, "Zapożyczenia z tstack"), change 6 (`pr-wait`'s patterns), and #0-251, #0-253.
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** ADR-0055 stage 4 (#0-212): written
into its brief, built with it; the lock, the state and the retries are built (#0-275, `factory` PR #15, 2026-11-20,
their tests in `stage-4.md` "4.3"). Which step builds which requirement (review of the split of 4.3, 2026-11-20): the lock,
the state that survives a restart and the retries, #0-275 (4.3a); the per-task baseline, "a pass with no new event
writes nothing" and the gate's `summary` kept short, 4.4 (the flow, where passes and the gate's answer are read); the
GraphQL rate limit, stage 7 (v0 uses REST). AC1 is met when the last of them is written with its test; AC2 by 4.7's runs
**Touches:** docs (the brief of ADR-0055 stage 4, in the `factory` repository)

**Migration (ADR-0063, 2026-11-21):** the per-task baseline and the gate's summary in step M2 (#0-301); the GraphQL rate limit in step M5 (#0-293).

**Problem.** The dispatcher (ADR-0055 stage 4) will run from a timer around the clock and poll GitHub, Projects v2
only through GraphQL (stage 7). Today's autopilot already showed the failures it must not repeat: a lock that turns
stale under a live run (#0-251) and a lock left by a run its own guard stopped (#0-253).

**Approach.** Requirements in the stage's brief, each with its test: a lock per task (`flock`) that a stopped run
always releases and a live one renews; state per task with a baseline (the first pass records what exists, later ones
react to new events only), surviving a restart; transient errors (5xx, 429, timeout, DNS) retried with backoff and
not counted as attempts, ten in a row a block with the reason; the GraphQL rate limit read before each pass, reads of
PRs and checks over REST when it is low; a pass with no new event writes nothing.
Where the dispatcher takes `run-tests.sh`'s answer, its `summary` on a `pass` is up to 60 green lines (the
`Tests run:.*Fail` pattern of `run-tests.sh` matches "Failures: 0" too): kept to the totals there, and to the failing
lines on a failure, it is what the implementer should be given (#0-266's run 3, where the relay shortened it).

AC1. The stage 4 brief holds each requirement with the test that shows it.
AC2. A restart of the build VM in the middle of a task loses no event and opens no second PR; a simulated GraphQL
limit does not stop it (stage 4's exit).


### 0-262. review-app's comments have no format

**Type:** ci · **Priority:** Low · **Status:** Open. Source: the owner's analysis of tstack (github.com/t3dotgg/tstack, 2026-11-16, "Zapożyczenia z tstack"), change 9.
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** ADR-0055 stage 5 (review-app)
**Touches:** factory (the review dispatcher's comment template, in the `factory` repository)

**Problem.** Today the factory writes only the PR's description. From stage 5 review-app comments on findings, and
the owner reads those comments at the post-merge sample and on the high-risk lane.

**Approach.** One template: the conclusion first ("Blocks: …", "For the owner: …"), then id, rule, `file:line`, the
failure and the smallest fix; what the verifier confirmed apart from the reviewer's judgement; a declined finding
always with its reason; a thread resolved only once GitHub returned the reply's URL; a secret scan of the text before
it is posted, with the tool CI uses.

AC1. review-app's comments follow the template; a test of the dispatcher shows each part.
AC2. The first five comments pass the owner's reading with no change of format.


### 0-263. Nothing runs a change's tests on the code before the change

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Medium · **Status:** Open. Source: the owner's analysis of tstack (github.com/t3dotgg/tstack, 2026-11-16, "Zapożyczenia z tstack"), change 2.
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium · **Depends on:** ADR-0055 stage 6b
(deterministic gates, one at a time)
**Touches:** factory (.github/workflows/ci.yml or the `factory` repository's gate contract, the `spring-boot`
profile's adapter, .github/repository-settings/rulesets/main.json, .ai/rules/review/general.md: owner-only)

**Problem.** GEN-06 ("a fix comes with a test that fails without it") is judged by `review-general` only: it names a
test that would fail on the old code, and nothing runs it there. A test that always passes looks in a diff like one
that catches the bug. The same holds for a feature that changes the behaviour of existing code (AC4, 2026-12-09): its
test that passes on the old code checks nothing the change did. Until then the title was "Nothing runs a bug fix's
test on the code before the fix".

**Approach.** A check `factory/proof`, for items of type `bug` (later the task's field): check out the base commit,
put the PR's added or changed test files on it, run those classes (the adapter's command, `./mvnw -pl <modules> -am
test -Dtest=…` for Spring); at least one must fail there (a compile failure counted apart, as weaker evidence); the
head's green is the existing build. Other types pass with "not applicable" unless a test of theirs compiles on the
base (AC4), so it can be required. GEN-06 gets
"Backed by: factory/proof". In incident-platform few items are bugs (3 of 124 open); the new application gains more.

AC1. On a bug fix the check fails when the PR's tests pass on the base, and passes when one fails there; a test shows
both, and a compile failure is reported apart.
AC2. Not required for five bug PRs with no false red, then required in the ruleset.
AC3. `general.md`'s GEN-06 names the check.
AC4. (2026-12-09, the owner, from the analysis of 100x-engineer-skill.) The check also runs for an item of another
     type whose added or changed tests compile on the base (a change of behaviour in existing code): at least one of
     them must fail there, as for a bug. Tests that do not compile on the base (they call code the change adds) are
     reported apart and do not fail the check; their evidence is #0-112's mutation score. A test shows a feature whose
     test passes on the base failing the check, and one whose test does not compile there passing it with the note.
     Left out, because their tests are meant to pass on the base (the check reports them as such, and their evidence
     is #0-112's mutation score): an item whose acceptance criteria state that behaviour does not change (a refactor,
     usually `tech-debt`), and an item that only adds tests for behaviour that exists (such as #0-58, PR #639).

**Also (the analysis of 100x-engineer-skill, 2026-12-09).** Its rule is the same, stated for every check: "a check
that has never failed proves nothing"; the failing run is kept as a file next to the passing one, made by the tool
(a hand-typed `FAIL` line is flagged), and its finish refuses a pass with no failing run
(`skills/100x/references/must-not-break.md` step 3). For this item: keep the base's failing output in the check's
artifact, so the verifier and the owner read the failure itself, not a claim that there was one.


### 0-264. A green PR is merged on a base that moved under it

**Type:** ci · **Priority:** Medium · **Status:** Open. Source: the owner's analysis of tstack (github.com/t3dotgg/tstack, 2026-11-16, "Zapożyczenia z tstack"), change 3; corrected: a merge queue is available.
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium · **Depends on:** ADR-0055 stages 9 and 10
(private repository, auto-merge): decided before auto-merge starts
**Touches:** factory (.github/repository-settings/rulesets/main.json, the workflows' `merge_group` trigger, or the
review dispatcher: owner-only)

**Problem.** `main`'s ruleset has `strict_required_status_checks_policy: false` and no merge queue: two PRs can each
be green and `main` red after both. Today the owner approves every PR, the lock lets one run at a time and CI runs on
`main`, so the risk is small; with parallel PRs and auto-merge (stage 10) nobody looks before the merge.

**Approach (to decide).** While the repository is public in the organisation, GitHub's merge queue is available: it
tests the merged result, so it also catches a semantic conflict in other files; it needs a `merge_group` trigger on
every required workflow and runs CI once more per PR. On GitHub Team with a private repository (stage 9) there is no
merge queue: then the check of the tstack analysis, the files changed on `main` since the green run intersected with
the PR's, `pending` and an update of the branch (by the bot's token: a push by `GITHUB_TOKEN` starts no workflow)
when they meet, blind to a semantic conflict. `strict: true` is the third option, a full run per PR per merge.

AC1. The owner's choice, and why, is in an ADR before auto-merge is on.
AC2. Two PRs green alone and conflicting together are not both merged; a test or a staged pair shows it.


### 0-265. A task back after a pause is resumed without asking whether it still makes sense

**Type:** ci · **Priority:** Low · **Status:** Open. Source: the owner's analysis of tstack (github.com/t3dotgg/tstack, 2026-11-16, "Zapożyczenia z tstack"), change 8 (`modernize`).
**Autopilot:** human-only · **Risk:** low · **Complexity:** medium · **Depends on:** ADR-0055 stage 7 (the queue in
Issues), #0-257
**Touches:** factory (the build dispatcher and a read-only agent, in the `factory` repository)

**Problem.** A resumed item continues on its branch; a clean rebase says only that git sees no conflict, not that the
change still fits a `main` that moved. Today the owner resumes by hand and judges; from stage 7 the dispatcher
resumes on its own.

**Approach.** A read-only agent, run when a task goes from Blocked to Ready, when its PR waits in "Changes requested"
for more than a few days, or when `main` changed the task's files many times since the branch: it states the task's
goal, reads what changed and the PRs of the same area, and answers MODERNIZE (rebase and continue), REWORK (a new
branch from `main`, the old one as context) or CLOSE (to the owner, never closed on its own), each with its evidence.
Thresholds to decide.

AC1. The dispatcher runs the agent in the three cases and acts on MODERNIZE and REWORK; CLOSE reaches the owner.
AC2. On three resumed tasks the disposition agrees with the owner's.

### 0-274. `dispatcher` passes the egress list of `factory`, wider than it needs

**Type:** ci · **Priority:** Low · **Status:** Open (migration stage 4; found by the analysis of #0-272, 2026-11-19;
problem restated by the analysis of its second pull request, 2026-11-20).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** #0-272
**Touches:** factory (scripts/factory-admin/build-vm/provision.sh and its checks: owner-only), root (README.md
"Infrastructure Hardening", .ai/context/migration/stage-4.md)

**Migration (ADR-0063, 2026-11-21):** deferred to step M11 by D6 (a leaked builder key yields no more without it), unless #0-289's proxy needs a rule of its own; re-checked before M12's auto-merge.

**Problem.** As first written, this item said the VM's egress filter (`factory-egress.sh` and `factory-dns.sh` in
`provision.sh`) matched `factory`'s uid alone, so `dispatcher` would reach any host. It does not: it matches every uid
from 1000 up (`FILTERED=1000-4294967294`, `-m owner --uid-owner`), any user added later included. #0-272 therefore
gave `dispatcher` an ordinary uid (its H2), and its traffic passes the same chain: GitHub, Anthropic's API and the
VM's image and package hosts reach it; private networks, the gateway (the Mac) and every other host do not. What is
left is the list's width: `dispatcher` needs GitHub (the API and git) and, from 4.6, Anthropic's API; the registries,
apt hosts and Maven's are `factory`'s needs. It is the one process with both keys. No list stops a key sent through
GitHub itself, so a narrower one buys less than the chain already does.

**Work.** A list of `dispatcher`'s own in the chain (a rule on its uid before the shared one): GitHub, and from 4.6
Anthropic's API. Checked the way `check-allowlists.sh` checks today's two.

**Acceptance criteria.**
AC1. As `dispatcher` on the VM: a host on `factory`'s list but not on `dispatcher`'s (a registry) is refused;
     `check-app` passes.
AC2. A VM whose rule for `dispatcher` cannot be set refuses to start `dispatcher`'s work (fail closed), as `factory`'s
     session does today.
AC3. README "Infrastructure Hardening" drops the gap #0-272 named ("`dispatcher`'s traffic passes the egress chain of
     `factory`, whose list is wider than it needs").

### 0-279. The dev app's ids and permissions are kept in two places with no check

**Type:** ci · **Priority:** Low · **Status:** Open (found by the review of `factory` PR #14, #0-273, 2026-11-20).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** #0-273
**Touches:** factory (.github/scripts/check-factory-copies.rb and its tests: owner-only), decisions (an amendment of
ADR-0061, as #0-272's), the repository `profitbuild/factory` (`dispatcher/bin/dev-token.mjs`, perhaps a permissions
file like builder-app's)

**Migration (ADR-0063, 2026-11-21):** deferred to step M11 (the cloud) by D6: without it a leaked builder-app key still yields no more than a PR that waits; re-checked there, and again before M12's auto-merge, where D6's premise (a PR the owner reads) ends.

**Problem.** `dev-token.mjs` holds the dev app's `APP_ID`, `INSTALLATION_ID` and `EXPECTED_PERMISSIONS`;
`.github/repository-settings/apps/profitbuild-factory-dev.json` here holds what GitHub's installation must be.
`check-factory-copies.rb`'s check 5 holds builder-app's permissions equal both ways, not the dev app's, so the two can
drift unseen (FAC-A01). A change of either fails safe today (dev-token refuses a token GitHub does not match), but
the owner's `check` and dev-token would then disagree with no message saying why.

**Work.** The dev app's permissions in a JSON file of `factory`'s, imported by `dev-token.mjs` as builder-app's are,
and check 5 widened to it and to its `app_id`; or check 5 reads the values from `dev-token.mjs`. Its installation id
(`INSTALLATION_ID`) has no counterpart here (the files of `apps/` hold none), so it is not compared.
ADR-0061's Consequences defer "the dev app's identity in two files" to stage T, because #0-268's table could not derive
the bot's user id offline (`.devcontainer/devcontainer.json`); the app's id has an offline counterpart now
(`apps/profitbuild-factory-dev.json`, #0-272), so it is compared here and ADR-0061 is amended to say so; the bot's
user id stays deferred to stage T.

**Acceptance criteria.**
AC1. `check-factory-copies.rb` fails a pull request here that changes the dev app's file while `factory` differs,
     and warns otherwise (ADR-0061), with tests.

### 0-281. The dispatcher's credential checks are held at the call that sends them, and its static scans close their bounds

**Type:** ci · **Priority:** Medium · **Status:** Open (found by the review of `factory` PR #16, #0-276, 2026-11-20).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** #0-276
**Touches:** the repository `profitbuild/factory` (`dispatcher/src/github/app-token.mjs`, `dispatcher/bin/dev-token.mjs`,
`dispatcher/src/github/checked-token.mjs`, `dispatcher/testing/test-only-options-scan.mjs`, `.github/workflows/ci.yml`:
owner-only, their tests), factory (scripts/factory-admin/build-vm/verify-pins.sh, .github/scripts/check-factory-copies.rb
and .github/scripts/test-check-factory-copies.sh: owner-only), decisions (ADR-0061 amended: a new compared value)

**Migration (ADR-0063, 2026-11-21):** deferred to step M11 (the cloud) by D6: without it a leaked builder-app key still yields no more than a PR that waits; re-checked there, and again before M12's auto-merge, where D6's premise (a PR the owner reads) ends.

**Problem.** #0-276 holds every credential's destination to GitHub's origin (`pinnedOrLoopback`) at the CLI's options,
the mint and `gitPushCommand`. Behind them, what the reviews left as defence in depth:
- `app-token.mjs`'s request functions, `revokeQuietly` and `dev-token.mjs`'s exported `mint` send a JWT or a token to
  any `baseUrl`, and `fetch` follows redirects: the host is checked by every caller today, not where it is sent;
- the scan of test-only options does not list `readOwnFile` or `ensureOwnDirectory` (both take `uid`), and its bounds
  (an options object built elsewhere, a spread, a parameter reassigned) are named, not closed;
- the job `Test (git 2.43)` asserts the git version but no number of tests or `skipped 0`;
- its comment says the dispatcher's uid is 1001, which `provision.sh` does not fix;
- `ubuntu:24.04` is pinned by two digests, `factory`'s CI and `verify-pins.sh`, with no path to update either.
- the helper image `buildpack-deps:noble-scm` of the task's work directory (ADR-0062 point 8) is pinned by a digest in
  `verify-pins.sh` with no path to update it either.

**Work.** The host checked once in `app-token.mjs`'s request helper, with `redirect: 'error'`; `mint` and
`revokeQuietly` through it; the scan's functions and bounds; the job's floor; its comment. The digest kept in two
places by ADR-0061's mechanism, not a second one: this repository leads, `verify-pins.sh`'s `CONTAINER` the original,
`check-factory-copies.rb` comparing `factory`'s copy in `ci.yml` (a new compared value, so an ADR-0061 amendment);
or a stated reason why the two images differ.

**Acceptance criteria.**
AC1. A JWT or a token given to a host other than GitHub's (or a test's loopback) is refused by the request helper
     itself, and a redirect is not followed (tests).
AC2. A `uid:` given to `readOwnFile` or `ensureOwnDirectory` by a module of `src/` fails the scan (a planted case).
AC3. `Test (git 2.43)` fails on a run with skipped tests or fewer than a stated floor.
AC4. The job's comment states what the VM fixes (an ordinary uid), and the image's digest has one update path:
     `check-factory-copies.rb` fails a pull request here that changes it alone (a test).
AC5. `dev-token`'s exported `mint` and `checked-token.mjs`'s `revokeQuietly` reach GitHub only through the request
     helper of AC1 (a test with another host for each).
AC6. The scans' named bounds (an options object built elsewhere, a spread, a parameter reassigned) are closed, or each
     stays named with the caller that holds it (4.4's first `pushTask` call), stated in the scan's header.

### 0-282. incident-platform ships a task configuration for the dispatcher's container

**Type:** ci · **Priority:** High · **Status:** Open (migration stage 4, with step 4.3c; ADR-0062 point 4, decided
2026-11-20 on review round 2 of #0-277's decisions).
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** built with #0-277 (its AC1 runs
#0-277's check, #0-277's trial runs this configuration)
**Touches:** factory (.devcontainer/ (a new task configuration beside the owner's), .factory/adapter.json's
`taskImage` once it exists, the headers of `.devcontainer/Dockerfile` and `init-firewall.sh`: owner-only), root
(`stage-4.md` "4.3", docs/ai-factory.md)

**Problem.** The dispatcher builds and runs each task container from a configuration the product ships for it
(ADR-0062 point 4). incident-platform's only one, `.devcontainer/devcontainer.json`, is the owner's interactive
container: it mounts the volume `incident-platform-gh` (the bot's token) and `incident-platform-claude` (Claude Code's),
carries the bot's environment (`GIT_AUTHOR_*`, `FACTORY_BOT_LOGIN`) and needs `runArgs` and fields the dispatcher's
list refuses or sets itself.

**Work.** A task configuration in the same directory as the owner's (for example `.devcontainer/task.json`), so its
build context is that directory and it shares the Dockerfile and the firewall with the owner's, holding only what ADR-0062 point 4's list carries: the build, `remoteUser`, the commands run
inside (`postStartCommand`'s firewall), `capAdd` `NET_ADMIN`/`NET_RAW`, `--add-host` to `host-gateway`, the listed
`containerEnv` keys (Testcontainers' among them, no bot's), features with their lockfile (`docker-outside-of-docker`);
no mount, no credential, no `initializeCommand`. The owner's configuration stays as it is.

**Acceptance criteria.**
AC1. The task configuration passes the dispatcher's check of ADR-0062 point 4 (#0-277 AC9's test, run on it).
AC2. A task container made from it runs the gate (`run-tests.sh`) green on the VM, Testcontainers included, with the
     firewall up (recorded).
AC3 (dropped 2026-11-20, the owner, on the `/research` of this item): a test here that it holds no mount, no
     credential and none of the bot's variables would be a second, partial copy of the dispatcher's closed list
     (#0-277 AC9, FAC-A01), which AC1 runs on it; and running `factory`'s check from its clone here is what ADR-0061
     point 5 forbids.

**Tried on the VM, 2026-11-20** (before the dispatcher's code; narrower than its run: no `/opt/factory` mount and no
per-task `~/.claude` volume in the override, one test class rather than `run-tests.sh`): a clone of `main` under
`factory`'s home with `.devcontainer/task.json` written into it, the clone given to `dev`'s mapped uid as `create.sh`
does, an override holding the dispatcher's fields (`updateRemoteUserUID: false`, `containerUser: root`,
`workspaceMount`, `workspaceFolder`, an `~/.m2` volume), `devcontainer up --override-config --id-label factory.task=...`
as `factory` (the dispatcher's own call is `--config` since #0-277's first trial, ADR-0062 point 4):
- built and started; `postStartCommand`'s firewall up ("139 allowed networks; IPv6 closed");
- the container: `CapAdd` `NET_ADMIN` and `NET_RAW`, `ExtraHosts` `host.docker.internal:host-gateway`, mounts the
  workspace, the `~/.m2` volume and the feature's Docker socket only; no credential volume of the owner's
  `devcontainer.json` (the override replaces it);
- `--frozen-lockfile` passed, the only lockfile present `.devcontainer/devcontainer-lock.json` (the feature at
  1.10.1): the CLI reads the configuration directory's lockfile with an override too;
- `AuthRepositoryIntegrationTest` (Testcontainers' Postgres, through the socket) passed, exit 0 (the test count was
  not captured: the report was read after the run's directory was gone). AC2 stays open: `run-tests.sh` on the
  dispatcher's own override;
- the built image's `devcontainer.metadata` label carries, besides the task configuration's fields, the feature's
  own entry: `id`, `securityOpt: ["label=disable"]`, `entrypoint`, the Docker socket mount (`type: bind`) and
  `customizations` (a VS Code extension and a setting; read again from the image on review round 2): what #0-277's
  check of the label must accept, whole and value by value, and nothing else under the feature's id (ADR-0062
  point 4 as amended).
Removed after the trial: the container, the volume and the directory; nothing left on the daemon.

### 0-285. What a task leaves in `factory`'s reach outside the daemon is decided before a task holds a credential

**Type:** ci · **Priority:** High · **Status:** Open (found by the reviews of #0-277's VM part and of `factory` PR #18,
2026-11-20; for migration stage 4, before step 4.6).
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-277
**Touches:** factory (scripts/factory-admin/build-vm/provision.sh, create.sh: owner-only), decisions (ADR-0062's
Consequences, or a new ADR), the repository `profitbuild/factory` (the dispatcher's sweep), root (README
"Infrastructure Hardening")

**Migration (ADR-0063 as amended for the new product, 2026-11-22):** with M5, before `FACTORY_SLOTS=2`; its way decided
(below). Was: step M3, before #0-289's proxy. Its way is chosen knowing ADR-0063 G1-b phase 2: Sysbox's daemon inside the task container would also isolate concurrent tasks (`migration/m3.md` M3.4).

**Problem.** A task's code holds the Docker socket (docker-outside-of-docker, ADR-0057), so it can write, as
`factory`, everything `factory` can reach: its home (`~/.docker` with CLI plugins and credential helpers the docker
and devcontainer CLIs run on the VM itself, outside any container, `~/.config/docker/daemon.json`, systemd user
units, the rootless daemon's own unit), the image store and build cache, and named volumes. The dispatcher's sweep
removes the daemon's containers, networks and volumes only, and keeps one volume on purpose, the shared Maven cache
`factory-dispatcher-m2` (ADR-0062 point 7: a task can poison it for the next, a plugin planted there runs in the next
gate), so what a task leaves anywhere else survives into the next task. The rollback on the same VM is exposed the
same way, accepted for the migration (ADR-0062's Consequences).
ADR-0062 accepts this in v0 while no task holds a credential; from 4.6 a task holds one, and what an earlier task left
running as `factory` could take it.

**Work.** Decide, before 4.6, what keeps one task's leftovers from the next task's credential: a root-owned
`DOCKER_CONFIG` set by the dispatcher's sudo rule (its `env_file`), `factory`'s home checked or made anew between
tasks, a VM per run, or another way; record it (ADR) and build it.
Taken over from #0-303 (the owner's option B, 2026-11-21; `migration/m3.md` M3.4): with the daemon's model, the
orphans' sweep and the sweep's scope when two tasks can be live (M5), the Maven cache's layout (per slot, or read-only
shared with a per-task layer such as Maven 3.9's `maven.repo.local.tail`, to check on 3.9.16), and #0-309.
**Added on the review of opencomputer (2026-11-22, the owner; `.ai/context/migration/opencomputer.md`):** one more
option to compare, and what the chosen model also decides.
- **Option: nested rootless Podman in the task container,** as opencomputer runs one per session:
  - flags `--userns=keep-id`, `--security-opt unmask=/proc/*`, `--device /dev/fuse`, `--device /dev/net/tun`;
  - Docker inside as rootless Podman, and Testcontainers through `DOCKER_HOST` on it.

  The task then holds no socket of a host daemon. It is compared with Sysbox's daemon in the task container (ADR-0063
  G1-b) and a user per slot. Its cost, weighed with what it closes:
  - the outer task container gives things up: `unmask=/proc/*` (Docker's `systempaths=unconfined`), `/dev/fuse`,
    `/dev/net/tun`, and likely a seccomp profile that allows user namespaces, each an entry ADR-0062 point 6's closed
    `HostConfig` table refuses today;
  - choosing it amends ADR-0063 G1-b (Sysbox if its spike passes, else a user per slot) and revisits ADR-0057's
    rejected Podman alternative for Testcontainers;
  - opencomputer's outer runtime is rootless Podman, not rootless Docker, so its gates are a model, not a test that
    carries over.

  If it holds, it closes at once:
  - a token readable across tasks (`docker inspect`, #0-289's AC4);
  - limits that do not cover a task's test containers;
  - what a task leaves on the shared daemon (the orphans, part of #0-309);
  - ADR-0064's residual (root in the task's own container through the socket).
- **Its spike first,** by gates on the build VM modelled on opencomputer's `deploy/vm/sandbox-gates.sh` G1–G9: the
  runtime as written, a cold start, mounts, network from inside, the cost of an exec, cleanup as root, and Docker and
  Testcontainers inside; and one gate of its own, what the outer container gives up (its `HostConfig` against
  ADR-0062 point 6, and what the loosened `/proc`, devices and seccomp let a task do on
  the VM). It is measured beside today's shared daemon by `run-tests.sh`'s time, with images shared
  read-only (Podman's `additionalimagestores`) so each task does not pull PostgreSQL and Kafka again.
- **With the chosen model:**
  - limits per task container instead of the zeros `host-config.mjs` requires today (memory, PIDs, CPU), the
    container's `HostConfig` table amended;
  - and whether the proxy is reached by a unix socket per task (#0-313's AC9 measurement), which becomes a boundary
    between tasks only once a task holds no host daemon socket.

**Decided 2026-11-22 (the owner; ADR-0063 as amended for the new product, R1):** a VM user and rootless daemon per
slot, each slot wiped after each task. No Sysbox or nested-Podman spike; the options above stay a record.
- **Slots:** users `factory-1` and `factory-2` (`FACTORY_SLOTS` of them), each with its own rootless daemon, its own
  `user-<uid>.slice` limit (#0-315's, per slot) and its own sudo rule for the dispatcher; a task gets its slot's socket
  only, so it cannot reach another task's container or token (`docker inspect`).
- **The wipe, after every task, by a root script the dispatcher runs through a sudo rule of its own, in this order**
  (review round 1 of ADR-0063's amendment, security):
  1. the slot's user manager kept from starting again (its linger off or `user@<uid>.service` masked), then the slot
     user's processes ended (`loginctl terminate-user`) and its manager stopped, so a user unit the task planted
     cannot run again before step 3;
  2. removed: its home, its Docker data-root (images, build cache, volumes, the Maven cache among them), its files in
     `/tmp`, `/var/tmp`, `/dev/shm`, `/dev/mqueue` and `/run/user/<uid>`, its cron and at spools, and any other file it
     owns in a directory every user can write (found by `find -xdev -uid`), and every file owned by the slot's
     subordinate uids and gids (its `/etc/subuid` and `/etc/subgid` ranges: what a container's non-root user writes
     on the host, review round 2 of ADR-0063's amendment, security), the two slots' ranges disjoint, so a container
     user of one slot is never a host uid of the other;
  3. its home made anew from a root-owned template (`~/.docker`, systemd user units, `~/.config/docker/daemon.json`),
     mode 0700, so the other slot's daemon cannot mount it; the manager allowed and started again;
  4. the slot marked clean by a root-owned mark outside every slot user's reach (the old AC6 marker's rule); a task's
     token is issued only on a clean slot, and issuing it uses the mark up, so a slot is clean for one task only;
     this replaces #0-313 AC6's fresh VM.
- **The network between slots:** a slot's containers do not reach the ports another slot's tasks publish
  (Testcontainers' PostgreSQL and Kafka through rootlesskit on the VM), whatever address they try. **How (option C,
  measured 2026-11-23, `migration/measurements/0-313-m2-0-285/`):** each slot's daemon publishes on an address of its
  own on a dummy interface (`daemon.json` `"ip"` and `"host-gateway-ip"`, so `host.docker.internal` and Testcontainers
  stay unchanged), each slot's uid may reach only its own address on `lo`, and FACTORY-EGRESS's rule for the VM's
  address on the ephemeral range goes. Measured: on today's chain another slot's random port (`-P`) is reached; with
  option C it listens on the slot's address only, its own slot reaches it and the other does not.
- **Images after a wipe:** loaded from a root-owned tarball, or a local mirror, chosen by the time measured.
  Measured 2026-11-23: the whole wipe 11.9–14.7 s with 332 MB of images (about 1–1.5 minutes estimated with a task
  image of 2–3 GB), well under 3 minutes, so a tarball and no mirror; the user manager did not come back by itself
  under linger, and is kept down anyway; a socket for a task lives outside `/run` (rootlesskit's `--copy-up=/run`).
- **The Maven cache:** per slot, wiped with it, seeded read-only if the time measured needs it (`maven.repo.local.tail`).
- **Not closed:** ADR-0064's residual within one task (root in its own container through its slot's socket).
- **Its ADR amends ADR-0062** (one `factory` user), and this item comes before M5's `FACTORY_SLOTS=2`.

**Acceptance criteria.**
AC1. An ADR (or an amendment of ADR-0062) records what persists across tasks as `factory`, what of it can reach a
     task's credential, and the way chosen, the owner's choice.
AC2. What a task planted in `factory`'s Docker configuration, the daemon's unit, the image store or build cache, or the
     shared `factory-dispatcher-m2` volume does not reach the next task's credential, each by the way AC1 chose (a
     test or a VM trial, recorded).
AC3. README "Infrastructure Hardening" names what still persists across tasks.
AC4. A test of task A that tries `docker exec` into task B's container, one that connects to a port B's task
     published, a systemd user unit A plants to run after the wipe, and a file A plants for the next task in its
     slot (in the home, the daemon's configuration, the image store or the Maven cache), all fail (a VM trial with two
     slots, recorded; `migration/m9-m12.md`'s exit of the isolation, met here).
AC5. A token is never issued on a slot not wiped since its last task, and issuing one uses its clean mark up (tests);
     the two slots' subordinate id ranges are disjoint (a check `provision.sh` runs); the time a wipe and the images'
     reload take is recorded.

### 0-287. The dispatcher calls no agent yet (migration step M2)

**Type:** ci · **Priority:** High · **Status:** Open (ADR-0063, 2026-11-21).
**Autopilot:** human-only · **Risk:** high · **Complexity:** high · **Depends on:** #0-299, #0-300, #0-301, #0-302, #0-303, #0-304, #0-284, #0-249, #0-283
**Touches:** the items below; nothing of its own

**Problem.** After 4.3c the dispatcher starts a task container and stops (`PHASES = []`): no agent runs, nothing is
committed, and its lock and sweep are for one task at a time, which M5's two slots cannot use.

**Work.** The umbrella of step M2 (`migration/m2.md`). Split into one item per pull request on 2026-11-21 (the owner's choice: M2 and M3 now, later steps when each comes). Its parts, in order:
- #0-299 (M2.0): the build agents in `factory`'s plugin;
- #0-300 (M2.1): the spike;
- #0-301 (M2.2–M2.3): one agent call and the build zone's phases;
- #0-302 (M2.4): the dispatcher's commits;
- #0-303 (M2.5): per task, not per dispatcher;
- #0-304 (M2.6): what 4.3a–c left for this step.

With them: #0-284, #0-249 and #0-283. Closed when they are, and the exit holds.

**Acceptance criteria.**
AC1. One item named by the owner ends on the VM with a branch of the dispatcher's commits and a green gate, every call's `stream-json` recorded (recorded in `m2.md`).

### 0-288. The dispatcher opens no pull request and leaves no trace of its agent calls (migration step M3)

**Type:** ci · **Priority:** High · **Status:** Open (ADR-0063, 2026-11-21).
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-305, #0-306, #0-307, #0-285, #0-289
**Touches:** the items below; nothing of its own

**Problem.** M2 leaves the work in the task's repository on the VM. Nothing pushes it, opens a PR, records which
agent added which commit (#0-204), or reads the PR's fields for the audits.

**Work.** The umbrella of step M3 (`migration/m3.md`). Split into one item per pull request on 2026-11-21 (the owner's choice: M2 and M3 now, later steps when each comes). Its parts, in order:
- #0-305 (M3.1–M3.2): the checks before a push, push and PR;
- #0-306 (M3.3): the trace and `audit-data.sh`;
- #0-285 (M3.4): what a task leaves for the next;
- #0-289 (M3.5): the credential proxy;
- #0-307 (M3.6): the factory pin from one source.

Closed when they are, and the exit holds.

**Acceptance criteria.**
AC1. One PR opened by builder-app from a dispatcher run, through the proxy, with its trace, is reviewed by the owner and merged (recorded in `m3.md`).

### 0-289. Claude's credential would sit in the task container, and the cost of a run is unknown (migration step M3)

**Type:** security · **Priority:** High · **Status:** Open (ADR-0063, 2026-11-21).
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-287, #0-285, #0-313
**Touches:** the repository `profitbuild/factory` (dispatcher/src/proxy/), factory (scripts/factory-admin/build-vm/provision.sh: owner-only), root (README "Infrastructure Hardening")

**Moved 2026-11-22 (ADR-0063 as amended for the new product, R2):** with #0-285 into M5, before its two slots. With
a user per slot, "what a token yields on M5's shared daemon" becomes what it yields within one slot's task.

**Problem.** A task's agents need Claude. Today the login lives in the devcontainer's volumes; a token inside the task
container is readable by every test it runs, and nothing counts what a run costs.

**Moved to #0-313 (2026-11-22, ADR-0063 as amended for #0-301):** the proxy's core, the Console workspace and key,
the task's token (through `apiKeyHelper`, not `ANTHROPIC_AUTH_TOKEN`: ADR-0064 point 5), usage per task, and AC1–AC3
below. What stays here (the other Anthropic hosts out of the task allow-list moved to #0-313 on 2026-11-22, the review of
opencomputer): #0-274's rule if needed, AC4, the
transcripts (`m3.md` M3.5). AC4 also names, for M5's shared daemon, the proxy's plain HTTP hop on the Docker bridge,
which another task's container could reach.

**Work.** `migration/m3.md` part M3.5: a Console workspace with a monthly spend limit (owner); a `node:http` proxy on
the containers' host-gateway address (since 2026-11-23 a dummy address of its own, #0-313's measurement 2) that
accepts only the running task's random token, swaps in the key and
streams to `api.anthropic.com`, counting usage per task (the task allow-list without Anthropic's hosts is #0-313's
AC7 since 2026-11-22); #0-274 if the proxy needs a rule of its own.
Spike first: no login is needed with `ANTHROPIC_BASE_URL` and
`ANTHROPIC_AUTH_TOKEN`.

**Acceptance criteria.**
AC1. A request without the task's token, with another task's, or after the task ended is refused (tests).
AC2. The key never appears in a response, a log line or a task's files (tests, and a VM trial recorded).
AC3. Streaming passes through unchanged against a fake upstream, and usage is summed per task (tests).
AC4. README "Infrastructure Hardening" names the proxy and what a leaked task token yields, including that on M5's shared daemon another task can read it (`docker inspect`), so per-task usage is accounting, not a boundary, until ADR-0063 G1-b phase 2.

### 0-290. The old autopilot path and the rollback that shares the VM stay after the dispatcher takes over (migration step M4)

**Type:** ci · **Priority:** Medium · **Status:** Open (ADR-0063, 2026-11-21).
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-288, #0-289, the `/seed-bugs` baseline of P-25..P-27 on the old panel
**Touches:** .claude/ (workflows/backlog-autopilot.js, agents shipper, picker, architect, implementer and implementer-light, skills/backlog-autopilot), plugins/autopilot/scripts/ (next-item.sh, start-item.sh, resume-item.sh and what only they use), plugins/autopilot/tests/test-autopilot-workflow.mjs (the autopilot's tests; the dimension-list comparison), .ai/rules/protected-paths.md's runtime list, scripts/factory-admin/build-vm/ (rollback-*.sh): all owner-only; the repository `profitbuild/factory` (daemon.mjs, environment.mjs); decisions (ADR-0052, ADR-0034 amended, ADR-0053 superseded); .github/repository-settings/ (the bot's access); root (README "Infrastructure Hardening")

**Amended 2026-12-04 (ADR-0070):** the session runner (`/backlog-autopilot`, its agents and skills) is no longer
removed at M4: it becomes the factory's target, the `autopilot` plugin (`.ai/context/migration/plugin.md`). What this
item removes is re-read when the dispatcher resumes.

**Problem.** After M3 the factory has two paths: `/backlog-autopilot` with the bot's PAT, shipper and factory-ops,
and the dispatcher. The old one is kept runnable by the rollback that shares the VM by time (ADR-0062 point 5), and the
dispatcher carries refusals and sweeps for it. ADR-0063 D1 removes it once one PR of the dispatcher has merged.

**Work.** `migration/m4.md`, parts M4.1–M4.3. `/plan-backlog` and `.ai/plan/queue.md` stay until M5. `factory-ops`,
its hook and what `/seed-bugs` and `/audit` run through it stay until M6 ports them (#0-294): M6 exits on `/seed-bugs`
(review round 1 of #0-286). The preflight's "audit due" stop goes with the old path; until M6 the
owner starts the audits by hand at the count (`m4.md` M4.1b). Three ties of `seed-bugs.js`/`audit.js` to the removed
workflow are rewritten, not cut (M4.1).
`run-tests.sh`'s answer is held to two schemas until then: the old path's `ops()` schema (`test-autopilot-workflow.mjs`,
#0-175) and `factory`'s `gate.schema.json` (#0-280); the first goes with the old path (review round 1 of #0-280).

**Acceptance criteria.**
AC1. No file references a removed workflow, agent, skill or script (`git grep`, and Factory guards and `check-protected-paths.sh` green), and one `/seed-bugs` run and one `/audit` run still complete.
AC2. The dispatcher has no code for a `factory.rollback` container or the rollback's volumes, and its tests pass without them; the bot's `gh` login and Claude Code's login on the VM are logged out or revoked and their volumes deleted in this item (recorded).
AC3. The bot's write access is gone from `.github/repository-settings/` and `repository-settings.rb check` agrees; ADR-0052 and ADR-0034 are amended, ADR-0053 says it is superseded by ADR-0060.
AC4. #0-213, #0-217 (taken in by #0-395 since 2026-12-13: closed here only if still open), #0-225, #0-226, #0-228, #0-234, #0-236, #0-251, #0-253 and #0-254 are closed, each with the reason; one more item runs through the dispatcher after the removal (recorded in `m4.md`).

### 0-291. The queue has no schema in GitHub and no rule for whose text a dispatcher reads (migration step M5)

**Type:** design · **Priority:** High · **Status:** Open (ADR-0063, 2026-11-21).
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-290
**Touches:** GitHub (organisation issue types, the Project "Factory" and its fields, the interaction limit: owner), the repository `profitbuild/factory` (schemas/task.schema.json), decisions (a new ADR), .github/ISSUE_TEMPLATE/ (owner-only), root (README "Infrastructure Hardening": the trust rule)

**Problem.** ADR-0055 moves the queue to GitHub Issues + one Project but fixes no types, fields, body format or rule
for which text a dispatcher may act on; the repository is public, so anyone can open an issue or comment.

**Work.** `migration/m5.md` part M5.1: issue types `Feature`, `Task`, `Bug`, `Audit` (ADR-0063 G5); the Project's fields (Status, Priority
P0–P2, Risk, Complexity, Lease until, Attempts, Run) and views; a Task's body with its `factory` block and its JSON
Schema; native blocked-by; the trust rule, its fields split into the owner's inputs (body, title, Priority,
position, the owner's labels, blocked-by, parent, `Draft`→`Ready`, a blocker's close), trusted only when last set
by the owner or `bc-app` (a close only by a merged PR's `Closes` or the owner), and the dispatchers' state (In
progress, Lease, Attempts, Run, Blocked, `needs-owner`); builder-app's `Ready` accepted only as the return of a
lease it recorded, any other app's refused; "changes requested" derived from `factory/review` or the owner's
`CHANGES_REQUESTED` review on the head, not from a Project field; outsiders' comments never read, after a spike on what GraphQL names as the last actor of a Project field; the interaction
limit, renewed, since it lasts a chosen time; what stays in the repository (ADRs, audit markers).

**Acceptance criteria.**
AC1. An ADR records the schema and the trust rule, the owner's choice.
AC2. `task.schema.json` accepts the template's block and refuses a block without `spec`, `touches` or `risk` (tests in `factory`).
AC3. A dispatcher's reader refuses an issue whose owner's inputs (body, title, Priority, position, labels, blocked-by, parent, the move to Ready) were last set by anyone but the owner or `bc-app`; counts a blocker closed only by a merged PR or the owner; accepts builder-app's Ready only as the return of a lease it recorded and refuses any other app's; takes "changes requested" only from review-app's `factory/review` or the owner's `CHANGES_REQUESTED` review on the head, never from a Project field; and reads no outsider's comment (tests against a fake GraphQL).
AC4. The spike's answer (which last actors GraphQL names for Project fields and position, and the fallback where it names none) is recorded in the ADR.
AC5. The ADR states the fallback record of who moved a task to Ready, if the spike needs it, as an exception to ADR-0055's "dispatchers keep no state" (ADR-0063).

### 0-292. The open items live only in `BACKLOG.md`, which two writers change (migration step M5)

**Type:** ci · **Priority:** High · **Status:** Open (ADR-0063, 2026-11-21).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium · **Depends on:** #0-291
**Touches:** scripts/factory-admin/ (a new backlog-to-issues script and its test), .claude/ (skills ready and plan-backlog, agents ready-checker and planner), .ai/plan/, plugins/autopilot/scripts/check-queue.sh: owner-only; BACKLOG.md, BACKLOG-DONE.md, CLAUDE.md, .ai/context/migration.md

**Problem.** `BACKLOG.md` (over 400 KB) is the queue, written by `/ready`, the planner and every item's PR; with two
build slots and a Project it would be a second source of the queue.

**Work.** `migration/m5.md` part M5.2: one script turns every open section into an issue (`[0-N] <title>`, label
`legacy`, fields from the section, `Depends on` as blocked-by, the `factory` block appended), a dry run into a test
repository first, then all at once; both files frozen with a header; `/ready` writes to an issue; `queue.md`,
`check-queue.sh` and `/plan-backlog` removed (ADR-0063 G2, G3). Closes #0-201.

**Acceptance criteria.**
AC1. The script's test turns three sample sections, one with a dependency, into the expected issues and fields.
AC2. Every open item of `BACKLOG.md` has its issue, and both files carry the frozen header.
AC3. `/ready` writes its draft to an issue, and no file references `queue.md`, `check-queue.sh` or `/plan-backlog`.

### 0-293. The dispatcher does not pick its own work and runs one task at a time (migration step M5)

**Type:** ci · **Priority:** High · **Status:** Open (ADR-0063, 2026-11-21).
**Autopilot:** human-only · **Risk:** high · **Complexity:** high · **Depends on:** #0-291, #0-292
**Touches:** the repository `profitbuild/factory` (dispatcher: queue reader, claim, lease, sweeper, slots, rebase work), factory (scripts/factory-admin/build-vm/: the timer and the VM's memory; .github/repository-settings/: strict checks and builder-app's Projects and Issues permissions: owner-only), decisions (ADR-0060 D8 amended), root (README "Infrastructure Hardening": `--force-with-lease` to `factory/**`, two tasks on one daemon)

**Problem.** The owner names each item (ADR-0060 D8) and the dispatcher runs one task; a PR whose base moved after
another's merge is neither tested on the new base nor rebased.

**Work.** `migration/m5.md` part M5.3: the order (fixes, rebase, P0, Ready by Priority then card order) with blocked-by,
disjoint `touches`, WIP 2 and a free slot; claim and lease with a re-read, the sweeper, `Blocked` after two failures;
two slots on `factory`'s daemon (ADR-0063 G1-b phase 1); rebase work with `--force-with-lease` to `factory/**`; strict
required checks (#0-264's first half); `Task:`/`Feature:` trailers, `Closes #n`; a systemd timer; #0-261's GraphQL
rate limit; #0-265; the audit pause (ADR-0063 G5 (a): an `Audit` issue at every 10 merged builder-app PRs, no
new task while it is open).

**Acceptance criteria.**
AC1. Whole runs against a fake GitHub take work in the stated order and never two tasks with overlapping `touches` (tests).
AC2. An expired lease returns the task to Ready with Attempts+1, and two failures set Blocked with `needs-owner` (tests).
AC3. A PR whose base moved is rebased and pushed with `--force-with-lease` only to its `factory/**` branch (tests).
AC4. At `FACTORY_AUDIT_EVERY` merged builder-app PRs the dispatcher opens an `Audit` issue and takes no new task until the owner's login closes it (a close by another app neither ends the pause nor resets the count, which runs from the last `Audit` issue the owner closed), while fixes and rebases go on (tests).
AC5. Three tasks taken by the timer from the Project are closed by `Closes`; two ran at once and one was rebased after the other's merge (recorded in `m5.md`).

### 0-294. Review runs in the zone where agent code runs, and a reviewer can run commands (migration step M6)

**Type:** security · **Priority:** High · **Status:** Open (ADR-0063, 2026-11-21).
**Autopilot:** human-only · **Risk:** high · **Complexity:** high · **Depends on:** #0-293, #0-171, #0-190, #0-218, #0-219, #0-178
**Touches:** .ai/rules/review/, .claude/agents/review-*.md, verifier.md, acceptance-reviewer.md, factory-ops.md, .claude/skills/review-procedure/, .claude/workflows/seed-bugs.js, audit.js, docs-audit.js, .claude/agents/audit-*.md, defect-seeder.md, .claude/skills/apply-audit/, plugins/autopilot/hooks/factory-ops-bash.sh, .claude/settings.autopilot.json: owner-only; decisions (ADR-0053's mechanism removed); the repository `profitbuild/factory` (the review rules' core and `spring-boot` profile, the agents, the dispatcher's review mode, the review VM's provisioning); GitHub (review-app with Checks, Pull requests, Issues and Projects write and Contents read; the ruleset; owner); the `seed` label; root (README "Infrastructure Hardening")

**Problem.** The panel, verifier and acceptance run in the build zone, next to code an agent wrote, and with Bash;
an instruction planted in a diff can run commands, and two reviews as one user could change each other's workspace.
No review result is bound to its app or to the SHA it reviewed.

**Work.** `migration/m6.md` parts M6.1–M6.5 and M6.7: the rules split (core, `spring-boot`, the product's own); the
reviewers without Bash on a workspace the dispatcher prepares (ADR-0063 G4); the review VM without Docker or Maven and
review-app; the dispatcher's review mode (one review per PR, the head read again before publishing, two slots, a
global call limit, a verdict carried only by an identical `git patch-id --verbatim` of the whole `merge-base..head`
diff, never the owner's approval or the human gate, a different one reviewed by `git range-diff`, a red CI never
reviewed); audits as task kinds (M6.4b, ADR-0063 G5: `/audit` and `/docs-audit` in the review zone, their report through an
`Audit` issue that `/apply-audit` records in `.ai/audit/` with every decision, as today; `/seed-bugs` across both zones, the seed
run a draft PR labelled `seed` so CI runs as on any PR, its findings back through a review-app check run), and then
`factory-ops` goes; `factory/review` required and bound by `integration_id`; #0-262;
#0-259, #0-260. Closes #0-183.

**Acceptance criteria.**
AC1. No review agent lists a tool that runs commands, and an instruction planted in a seeded diff reaches none (the init event's tools, a seeded run).
AC2. A review whose head moved publishes a comment and no status; an identical `--verbatim` patch id of the whole diff carries the verdict to the new SHA without a model, a whitespace-only change does not, the human gate is never carried, and a different id is reviewed by `range-diff` (tests).
AC3. `factory/review` is required on `main`, bound to review-app, and `repository-settings.rb check` agrees.
AC4. One `/audit`, one `/docs-audit` and one `/seed-bugs` run complete as task kinds without `factory-ops`: the audit's report reaches `.ai/audit/<date>-<target>.md` and every decision `decisions.md` through `/apply-audit`'s PR, which refuses a body last edited by another actor; the seed run's draft PR gets CI, never gets `factory/review`, and is closed with its branch deleted, its findings come back only as review-app's check run, and the ground truth never reaches the review zone; nothing references `factory-ops`.
AC5. A `/seed-bugs` series of P-25..P-27 on the new path is caught at least as on the old panel (its baseline run before M4), two PRs were reviewed at once, and one verdict was carried after a rebase (recorded in `m6.md`).

### 0-295. The risk lane is not decided by GitHub, and a high-risk PR has no review aid for the owner (migration step M6)

**Type:** ci · **Priority:** High · **Status:** Open (ADR-0063, 2026-11-21).
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-294, #0-153
**Touches:** .github/workflows/, .github/CODEOWNERS, .github/repository-settings/, .claude/skills/ (human-review): owner-only; the repository `profitbuild/factory` (the lane's and trace's core); root (README "Infrastructure Hardening")

**Problem.** Which PR needs the owner is decided by the owner approving all of them; nothing in GitHub computes a
lane from the task's risk and the changed paths, checks that a PR's trailers match its task, or holds a high-risk PR
for the owner's approval of its current SHA.

**Work.** `migration/m6.md` part M6.6: `factory/lane`, `factory-trace` and `factory/human-gate` as Actions jobs;
CODEOWNERS on the high-risk paths (#0-153), the catch-all kept until M12; `/human-review <pr>` in a fresh read-only
clone on the Mac. Closes #0-167 and #0-227.

**Acceptance criteria.**
AC1. `factory/lane` computes high from either the task's `risk: high` or a high-risk path, low otherwise (its test).
AC2. `factory-trace` fails a builder PR without `Closes #T` or with trailers that do not match T (its test).
AC3. `factory/human-gate` passes a low lane and holds a high one until the owner's approval on the current SHA (its test).
AC4. The lane agrees with the owner on 3 PRs (recorded in `m6.md`).

### 0-296. The factory's sessions still depend on hooks that match the text of an agent's commands (migration step M7)

**Type:** ci · **Priority:** Medium · **Status:** Open (ADR-0063, 2026-11-21).
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-295
**Touches:** plugins/autopilot/hooks/, .claude/settings.autopilot.json, .github/workflows/, .ai/rules/protected-paths.md: owner-only; decisions (ADR-0054, ADR-0050 amended); root (README "Infrastructure Hardening")

**Problem.** After M6 the build zone's boundary is the task container and the review zone has no tool that runs
commands; the boundary hooks (`readonly-bash.sh`, `guard-protected-bash.sh`, `write-scope.sh`, …) guard nothing the
zones do not, and are kept in step with three copies of the protected list.

**Work.** `migration/m7.md`: the quality hooks' CI counterparts exist and are required (`Factory guards` rules 1, 2
for a deleted or weakened test, rule 4 for an edited applied migration; `guard-tests.sh` guards skipped verification,
which the dispatcher's own gate makes moot), recorded with a seeded case each (M7.1); then the boundary hooks and their allow rules go; the protected list's copies reduce to CODEOWNERS and the
dispatcher's check. Closes #0-211 and #0-214 (#0-210 too until the owner unblocked it, 2026-12-04).

**Acceptance criteria.**
AC1. A pull request of the dispatcher's that deletes or weakens a test, or edits an applied migration, fails `Factory
     guards` (seeded cases, recorded).
AC2. No factory session settings name a removed hook, and `check-protected-paths.sh` checks the copies that remain.
AC3. A seeded series (weakened test, edited migration, protected path) is still caught (recorded in `m7.md`).

### 0-297. A feature cannot be planned with the owner, cut into tasks and traced across its PRs (migration step M8)

**Type:** design · **Priority:** Medium · **Status:** Open (ADR-0063, 2026-11-21).
**Autopilot:** human-only · **Risk:** high · **Complexity:** high · **Depends on:** #0-293, #0-295
**Touches:** GitHub (bc-app: owner), .github/repository-settings/apps/, .github/workflows/ (the trace's feature check): owner-only; the repository `profitbuild/factory` (the skill `/plan-feature`, the agent `feature-planner`, the writer script); shared (a `FeatureFlags` interface and its tests: all 7 services); root (README "Infrastructure Hardening": bc-app)

**Narrowed 2026-11-22 (ADR-0063 as amended for the new product, R2):** for the new product, after M5, M9, T and its
adapter; without `FeatureFlags` in incident-platform's `shared` (a new product's flags are its foundation's decision)
and without M8.4's `factory-trace` check (the `Feature:` trailer only, until M6).

**Problem.** An item is written one at a time by `/ready`; nothing turns the owner's request for a feature into a
brief and a set of tasks with dependencies, keeps unfinished work unreachable on `main`, or gives a feature's history.

**Work.** `migration/m8.md`: `bc-app`; `/plan-feature` (the conversation and its mandatory questions), `feature-planner`
(a JSON answer: vertical slices, the first the flag and a walking skeleton, the last the flag's removal, the API
contract first in a `backend/` + `frontend/` repository) and a script that writes the Feature and its sub-issues in
Draft, `Ready` only on the owner's "ok" (ADR-0063 G3); `FeatureFlags` in `shared`; the `Feature:` trailer in
`factory-trace`.

**Acceptance criteria.**
AC1. `feature-planner`'s answer is checked against its schema, and the writer creates the Feature, sub-issues, blocked-by and fields as `bc-app`, in Draft (tests against a fake GitHub).
AC2. A disabled feature's endpoint returns 404 and an enabled one serves; the interface has its tests in `shared`.
AC3. `factory-trace` fails a PR whose `Feature:` trailer does not name the task's parent (its test).
AC4. One technical feature planned with `/plan-feature` is Done through the factory (recorded in `m8.md`).

### 0-298. The private repository, holdout, cloud and auto-merge steps have no items (migration steps M9–M12)

**Type:** design · **Priority:** Low · **Status:** Open (ADR-0063, 2026-11-21).
**Autopilot:** human-only · **Risk:** high · **Complexity:** high · **Depends on:** #0-297
**Touches:** context (.ai/context/migration/m9-m12.md, migration.md), BACKLOG.md (or the Project, after M5)

**Problem.** ADR-0063 orders M9 (private on Team), M10 (holdout), M11 (cloud), the isolation of tasks from each
other (G1-b phase 2) and M12 (auto-merge), but outlines them only (`migration/m9-m12.md`).

**Work.** When each step comes, write its full section in `m9-m12.md` (or a file of its own) and its items, from the
outline; the isolation before M12 starts with a Sysbox spike unless #0-285's way already covers it.

**Acceptance criteria.**
AC1. Each of M9, M10, M11, the isolation and M12 has its full plan and its items before its first item starts.
AC2. Auto-merge is not switched on until the eight conditions of `migration.md` hold, each recorded.

### 0-301. The dispatcher runs no phase of a task (migration steps M2.2–M2.3)

**Type:** ci · **Priority:** High · **Status:** Open (ADR-0063, 2026-11-21).
**Autopilot:** human-only · **Risk:** high · **Complexity:** high · **Depends on:** #0-300, #0-280, #0-284, #0-249, #0-283
**Touches:** the repository `profitbuild/factory` (dispatcher/src/flow/, dispatcher/src/container/ for the managed settings' mount, the managed settings file, schemas/answers/, the expected Claude Code version and tools, its tests and fixtures), ci (.github/scripts/check-claude-code-expectations.sh and its test, .github/workflows/ci.yml: the expected version of
`factory` at the pinned tag against `.devcontainer/claude-code.pin`, owner-only; decisions: ADR-0061 amended)

**Decided with the owner (2026-11-22, `/research` of #0-301; ADR-0063 and ADR-0064 points 3 and 5 amended):**
- **K2, a third option beside (a) and (b) below:** no Claude key in the container. The calls go through the
  dispatcher's proxy, whose core comes first as #0-313 (M2.7); `ANTHROPIC_BASE_URL` in the `env -i` list, the task's
  token through `apiKeyHelper` in the managed settings from a read-only file, never in an argument. It amends ADR-0062
  points 4 and 5 (one mount, the task's token the one credential on the daemon), ADR-0063 (M3.5's core into M2) and
  ADR-0064 point 5 (the channel); ADR-0060 D4 stands, as this is its design. A leaked token works only from the VM and
  only while its task runs. #0-285's residual (what an earlier task left as `factory` reaching the next task's token)
  is held until #0-285 by the rule that a run that holds a token runs only on a VM made anew that has run nothing before it.
  - **Not (a)**, a Console key in the container: the bare key ADR-0060 rejected, usable anywhere until revoked, and
    it amends ADR-0060 too.
  - **Not (b)**, all of #0-285 and #0-289 before M2's exit: #0-285 chooses the daemon's model for M5 (ADR-0063 G1-b),
    a decision M2 does not need for its few owner-named runs, and its dependencies would be cut first.
  - The security review the options ask of the one chosen is #0-313's own (its code, with `factory.md`).
- **f1:** no check of the architect's writes in this item: its write scope is #0-302's (M2.4), and until #0-302
  nothing is committed or pushed.
- **g1:** each agent's answer schema is the factory's (`schemas/answers/`, checked by `validate.mjs`); the task
  record's forms stay the product's (`CLAUDE.md`, `.ai/work/_template/`).
- The expected Claude Code version and `tools` are the factory's, compared with `.devcontainer/claude-code.pin` in
  Lint Workflows (ADR-0065's open point).
- **Decided on the review of the factory plan (2026-11-22):** `plugins` holds, besides `factory`, Claude Code's five
  built-in plugins, which every call loads, kept as a closed list beside the expected version (ADR-0064 point 3 as
  amended); `mcp_servers` stays strictly empty; and until #0-302 a `--resume` of a task whose `phase` is set is refused
  ("the task's work is not committed before #0-302: nothing to resume"), since a container lives one run and its
  uncommitted work is gone with it.
- The code needs no credential: AC1–AC3, AC5 and AC6 are tests. AC4, the first call on the VM with #0-300's VM part,
  waits for #0-313.
- **The code, done 2026-11-22:** `factory` PR #26 (merged as `254afb21`, tag `v0.1.5`, reviewed in four rounds), and
  AC6 in this repository with the pin's pull request (`ci/factory-v0.1.5`); record in `m2.md` M2.2–M2.3. The owner's
  measurement of `--json-schema` under F3 before the merge (`m2.md`'s Record, #0-301's entry) found two things every
  real call needed: no `$schema` of draft 2020-12 in the answer schemas (refused at startup) and `StructuredOutput` in
  each agent's frontmatter `tools` (`--agent` trims the tools to it; ADR-0064 points 3 and 4 amended). What is left
  is AC4, after #0-313.
- **AC6's place, decided on the pin's pull request (2026-11-22, the owner's option B):** the version is compared in
  `factory` at the adapter's `factoryVersion` (#0-278's checkout, held to `FACTORY_COMMIT`), the code the build VM
  runs, by a check of its own whose difference always fails (both values are this repository's, as #0-280's), not as
  a case of `check-factory-copies.rb` against `factory@main`, which would pass while the pinned version expects
  another Claude Code (ADR-0061 as amended).

**Problem.** After the spike the dispatcher still has no agent call and no phases, and `backlog-autopilot.js`'s
control flow lives only in incident-platform.

**Work.** `migration/m2.md` M2.2–M2.3:
- one agent call (`docker exec … claude -p … --output-format stream-json --json-schema …`), with stdout saved per
  call, the answer in `structured_output` and a stop on no answer or an unexpected init event;
- the build zone's phases only: plan, implement (by Complexity), the path gate, the test gate with up to two fix
  calls, and review fixes by finding id;
- `stopItem`, the limits and the breaker, as `backlog-autopilot.js` has them;
- not ported: pick, review rounds, verify, acceptance, ship (ADR-0063 D3);
- the factory's managed settings, mounted read-only on the task container's `/etc/claude-code` (ADR-0064: they
  replace a `settings/autopilot.json` passed by `--settings`, whose permission rules `allowManagedPermissionRulesOnly`
  would ignore), with the mount in the exact mount comparison and #0-284's `HostConfig` table (ADR-0064 amends
  ADR-0062 point 4); `strictKnownMarketplaces: []` and `plugins` checked as exactly the factory's; the call's
  environment closed by `/usr/bin/env -i` after `/usr/bin/timeout`, with a list that carries the accepted
  `containerEnv` and `DISABLE_AUTOUPDATER=1` (ADR-0064 point 5); a container kept one run, review fixes a new run
  (ADR-0064's Consequences); the call's flags as
  #0-300's spike decided; and the init event checked whole before the answer (ADR-0064 point 3). No earlier item
  writes them.
- **Taken over from #0-300 (2026-11-22, the owner's decision):** the VM's part of its AC2 and AC3, measured by this
  item's first call on the VM (the exact F3 argv with `--agent` through `docker exec`, its `result.subtype`, the VM's
  Claude Code, the init event's tools with and without Bash, `CLAUDE.local.md`). That call needs a Claude credential
  in the task container, which ADR-0062 point 5 keeps off the daemon until M3.5's proxy (#0-289), and so does M2's
  exit: **this item's `/research` decides first how a call gets its credential before M3.5** (decided 2026-11-22:
  K2, the block above). The options as they stood (review round 1 of #0-284's and #0-300's close):
  - (a) a dedicated Console key with a spend limit, passed per call and revoked after the trials: it amends ADR-0062
    point 5 (no credential on the daemon while the dispatcher runs), ADR-0060 (the task container holds no Claude
    credential), ADR-0063's order (#0-285 before any task holds a credential) and ADR-0064's premise, and accepts
    #0-285's residual (what an earlier task left running as `factory` could read the key);
  - (b) #0-285 and #0-289 moved before M2's exit: #0-289 depends on #0-287, which depends on this item, so the
    dependencies are cut first, and ADR-0063's step table (M2, M3) is amended;
  - whichever is chosen gets a security review of its own.

**Acceptance criteria.**
AC1. A call with no `structured_output`, or an init event with `plugin_errors` or not the expected agent and tools, stops the task (tests with recorded `stream-json` fixtures); the expected tools are the pinned Claude Code's for that agent: under ADR-0064's F3 exactly the `--tools` list, built from the agent's frontmatter `tools` (Grep and Glob next to Bash), and `mcp_servers` empty (`m2.md` M2.2).
AC2. Whole runs against a fake agent reach each stop through `stopItem` with its stage (`node:test`, ported from `test-autopilot-workflow.mjs`).
AC3. `MAX_TEST_FIXES`, `MAX_ROUNDS` and `MAX_AGENT_CALLS` each stop a run that exceeds them (tests).
AC4. One call on the VM, in a task container, records #0-300's VM part in `m2.md`'s Record, its credential as decided
     above (after #0-313, which needs AC1–AC3, AC5 and AC6's code): the init event's fields and its tools with and without Bash; `result.subtype`; the VM's Claude Code;
     whether the clone's `CLAUDE.md` loads (what F3's `--add-dir /workspace` is for) and whether `CLAUDE.local.md` does;
     whether any of the planted set takes effect; whether `--plugin-dir` loads under
     `strictKnownMarketplaces: []`; whether the plugin's hook still refuses `run_in_background`; the built-in plugins
     of the init event under ADR-0064 point 5's full list, `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1` included
     (2026-11-22), and against the closed list of point 3, and the built-in agents against theirs; which tools of
     the init event `dontAsk` lets run, each of them, not only Bash (`StructuredOutput` ran with no allow rule, the
     review of `factory` PR #26); the positive lookahead of the commit message's pattern in Claude Code's validator.
AC5. Each agent's answer is checked against its schema in `factory`'s `schemas/answers/`, the one passed to
     `--json-schema`, and each agent's "## Answer (JSON)" example passes it (tests).
AC6. Lint Workflows fails when the expected Claude Code version of `factory` at the adapter's `factoryVersion` differs
     from `.devcontainer/claude-code.pin` (`check-claude-code-expectations.sh` and its cases, as decided above), with
     ADR-0061 amended in the same change.

### 0-302. Agents would commit their own work, with no trailer of run or agent (migration step M2.4)

**Type:** ci · **Priority:** High · **Status:** Open (ADR-0063, 2026-11-21).
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-301
**Touches:** the repository `profitbuild/factory` (dispatcher/src/flow/, git/, schemas/adapter.schema.json, the task's own repository under the state directory), factory (.factory/adapter.json, .ai/rules/implementation.md's commit line: owner-only)

**Problem.** Today the agents commit with git inside the clone they write, so the trace of who added what is their
word, and git's writing commands stay within an agent's reach (#0-236). #0-212's trailers have no writer yet.

**Lifts #0-301's refusal (2026-11-22):** until this item, `cli.mjs run --resume` of a task whose `phase` is set is
refused, as its work is not committed; once the dispatcher commits after each call, a resume continues from the
branch, and that refusal goes.

**Decided with the owner (2026-11-22, `/research` of #0-302; ADR-0060 D7 amended):**
1. **`writeScopes` is an allowlist, held by the one path module.**
   - `product/trusted-paths.mjs` gains a second predicate, `insideEntry`, beside `changesEntry`, with one parser of
     entries, and `checkChangedPaths` takes the agent's scope as a second list. There is never a second module.
   - An entry is `*` alone, a directory `dir/` (a prefix) or a file (the exact name).
   - A file put in place of a scope directory (`.ai/work` for `.ai/work/`) is outside it: fail closed. "Touches an
     entry" is the denylist's question, and "lies inside one" is the allowlist's.
2. **Modes.** The call's changes are listed with `git diff-tree -r -z --raw --no-renames` (same flags otherwise), so
   modes are seen:
   - a gitlink (160000) is refused for every agent;
   - a symlink (120000) is refused for an agent whose scope is not `["*"]`.
3. **The commit message is the answer's `commitMessage`, held to a shape by the dispatcher, with its trailers the
   dispatcher's.**
   - **Shape:** a subject of one line of at most 100 characters, a blank line, a body of a few KB at most, printable
     characters and `\n` only, and no line shaped like a trailer the dispatcher writes (`Factory-…:`, `Task:`,
     `Feature:`).
   - **Trailers:** the dispatcher appends `Factory-Run` and `Factory-Agent` (and from M5 `Task:` and `Feature:`) as
     text of the message it builds, never with `git commit --trailer`, which would run the repository's
     `trailer.<key>.cmd` in the container.
   - **Read back:** `git interpret-trailers --parse`, in the dispatcher's repository, must give exactly that set.
   - **Where the shape lives:** it belongs to `commitMessage`'s schema in `schemas/answers/` (#0-301, g1), and this
     item uses it. If #0-301 is not merged when this is read, its answer schema carries the shape, as the owner told
     its plan's review.
   - **Not checked:** the product's own convention (Conventional Commits, `CLAUDE.md`) is the agent's and the
     review's.
4. **The dispatcher's git in the task container.**
   - **The command:**
     - `docker exec <task ID> /usr/bin/timeout … /usr/bin/env -i <a closed list> /usr/bin/git -c core.hooksPath=/dev/null -c core.fsmonitor=false -c commit.gpgsign=false -c commit.cleanup=verbatim -c gc.auto=0 …`
     - then `add -A` and `commit --no-verify`.
   - **The list:** `HOME` an empty directory, `GIT_CONFIG_NOSYSTEM=1`, `GIT_CONFIG_GLOBAL=/dev/null`, and
     `GIT_AUTHOR_*`/`GIT_COMMITTER_*` set to the dispatcher's identity.
   - **What it cannot reach:** the repository's own `.git/config` and `.gitattributes`. Everything else is held by the
     read-back (`loadBundle`, the one commit, its parent, author, committer, trailers).
   - **Accepted residual:** a clean filter or attribute of the agent's can make the commit differ from the working tree
     the in-container gate tested. The boundary that counts is the pull request's CI on a fresh runner (ADR-0064:
     the gates in the container count only against honest code).
5. **A call that changed nothing makes no commit;** the flow (#0-301, #0-304) decides whether that stops the task.
6. **The identity** of author and committer is one fixed identity, builder-app's bot (`<name>[bot]`, GitHub's noreply
   address), and the agent is named in `Factory-Agent` only. `main`'s ruleset requires no signed commit.
7. **The schema of `writeScopes`:**
   - its keys are only the agents the factory calls (`architect`, `implementer`, `implementer-light`), and an unknown
     key is refused;
   - its entries are relative, with no `..` and no leading `/`, and `*` only alone.

   So a typo fails CI's adapter step instead of leaving an agent uncalled.
8. **Resume (lifting #0-301's refusal, #694):**
   - **The task's repository is lasting:** `$FACTORY_STATE_DIR/tasks/<runId>/repo`, made as `withTaskObjects` makes
     one (config held to the reference's, alternates on `FACTORY_REPO_DIR`).
   - **Each call's bundle is read first into a one-read `withTaskObjects` repository.** Only once every check has
     passed (`loadBundle`, the one commit, its parent, trailers, scope, modes) is it fetched from there into the
     lasting one. `loadBundle` indexes a pack before its ref and ancestry checks, so a refused bundle's objects never
     reach the repository that lasts.
   - **On `run --resume`:** the new container's work directory is filled by ADR-0062 point 2's helper, exactly as a
     new task's (`makeWorkDir`: stdin to a file, `git clone -b`, `chown -R -h 1000:1000`). Its bundle is a whole
     bundle of a branch at the recorded head, made by the dispatcher's git in the lasting repository (the base's
     history through its alternates), instead of `refs/heads/base` of `FACTORY_REPO_DIR`. The workspace is then the
     recorded head by construction, and no `HEAD` is read back from the container; the next call's parent check holds
     it again. ADR-0062 point 2 is amended to say so.
   - **Its removal:** the lasting repository is removed with its task's record. So a BLOCKED task keeps it and can
     be resumed. What a killed run left is kept until a resume, or until the owner's or #0-285's cleanup.
   - **The push (#0-305) is still #0-276's:** a push repository made fresh for each push and filled by a bundle the
     dispatcher makes from the lasting repository. Nothing is ever pushed from the lasting repository itself.

**Work.** `migration/m2.md` M2.4. After each call that changed the tree, the dispatcher commits in the task's
container with its own git flags (`git add -A`, a message from the answer, `Factory-Run` and `Factory-Agent`). It
reads the commit back as a bundle into the task's own repository (alternates onto `FACTORY_REPO_DIR`, config held as
the push repository's) and checks that it is one commit with the recorded head as its only parent. Folds in #0-212.
Each call's changed paths (`--no-renames`) are held to its agent's write scope through the one path matcher
`checkChangedPaths`, which M3.1 extends too; the product names the scope in a new adapter field, `writeScopes`, keyed
by the agent's bare name (incident-platform: the architect to `.ai/decisions/` and `.ai/work/`, the implementers
`["*"]`); an agent with no entry is not called (fail closed). It replaces the architect's `write-scope.sh`, which the
plugin does not carry (#0-299, ADR-0063 as amended).
The old path's commit lines go out of the rules the plugin's agents read: `.ai/rules/implementation.md`'s "Commit locally
on the item's branch" is scoped to the old path here (owner-only), since `CLAUDE.md` tells the plugin's agents not to
commit (#0-299's review); with it, `CLAUDE.md`'s "whatever a rule file written for the old path says" goes (owner).

**Acceptance criteria.**
AC1. Every commit the dispatcher makes carries both trailers, and its author is the dispatcher's (tests).
AC2. A planted merge, a second commit or a missing trailer in what the container returns is refused (tests).
AC3. The task's repository's config equals the reference one, as the push repository's does (test).
AC4. An architect's commit that changes a path outside its `writeScopes` entry stops the task, one inside passes, and a
     move from outside into the scope is seen with both paths; an agent with no entry is not called, and `["*"]` is no
     limit (tests); the schema accepts `writeScopes` and this repository's adapter
     names the architect's scope (CI's adapter step).
AC5. A file put in place of a scope directory, a gitlink for any agent, and a symlink for a scoped agent are refused;
     the schema refuses an unknown agent key, a `..` or absolute entry, and `*` beside another entry (tests).
AC6. A `commitMessage` off its shape, or holding a line shaped like a dispatcher's trailer, is refused, and the
     commit's trailers read back are exactly the dispatcher's (tests).
AC7. The dispatcher's git in the container runs with no hook, fsmonitor or signing of the repository's (a planted
     pre-commit and commit-msg hook and `core.fsmonitor` take no effect), and a call that changed nothing makes no
     commit (tests).
AC8. A task stopped after a commit and resumed continues in a new container at the recorded head: its work directory
     is filled by `makeWorkDir` from a bundle of the lasting repository, and `run --resume` of a task whose `phase` is
     set is no longer refused. A call's bundle that fails a check leaves no object in the lasting repository (tests).

### 0-304. What the reviews of 4.3a–c left for the control flow is not built (migration step M2.6)

**Type:** ci · **Priority:** Medium · **Status:** Open (ADR-0063, 2026-11-21).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** #0-301
**Touches:** the repository `profitbuild/factory` (dispatcher/src/flow/, github/, state/)

**Problem.** The reviews of `factory` PRs #15, #16 and #18 left points for the step that runs the phases
(`stage-4.md` 4.4, "Carried from …"). #0-284, #0-249 and #0-283 are items of their own. The rest have none:
- a BLOCKED reason carrying GitHub's text into a PR;
- a task killed before its branch was recorded, which can be resumed by neither the item nor the `runId`;
- `blockTask` not counted by the breaker;
- a mint retried after a timeout that may leave a token unrevoked;
- `pushTask`'s first production caller.

**Work.** `migration/m2.md` M2.6, and from `factory` PR #20's review (#0-278): a container's `runId` checked equal
to its task's, and one helper for a task's base where two places read it. Build each, as `stage-4.md` 4.4's "Carried from 4.3b's decisions" and "Carried
from 4.3a's review" state.

**Acceptance criteria.**
AC1. A BLOCKED reason never holds text from GitHub's response (test).
AC2. A task is resumed by its `runId`, and a new task is refused while one is `running` on the same item (tests).
     Since #0-303 (`factory` PR #25) an item is held by a running task on a branch, or a live one with none yet; a dead
     task with no branch holds nothing (#0-277 AC13), which this AC keeps.
AC3. A block counts toward the breaker, and a retried mint revokes the token it can find (tests). Since #0-303 a new
     task whose start sweep fails, or whose task lock cannot be taken, ends BLOCKED: this AC decides whether those
     environment refusals count, since in M5 they could trip the breaker for every run.
AC4. `pushTask`'s production caller binds `repoDir` to the adapter's repository and passes no test-only option (test).

### 0-305. The dispatcher pushes nothing and opens no pull request (migration steps M3.1–M3.2)

**Type:** ci · **Priority:** High · **Status:** Open (ADR-0063, 2026-11-21).
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-287
**Touches:** the repository `profitbuild/factory` (dispatcher/src/github/, flow/), factory (.github/repository-settings/apps/profitbuild-builder.json, and repository.json's `allow_auto_merge: true` with this item's first PR, ADR-0063 R2.7: owner-only), root (README "Infrastructure Hardening": builder-app's Issues permission, `--force-with-lease` to `factory/**`)

**Problem.** M2's branch stays in the task's repository on the VM. ADR-0060 D7's checks before a push are not built,
and nothing opens a PR.

**Work.** `migration/m3.md` M3.1–M3.2, and #0-278 AC11's half moved here: the dispatcher's `protectedPaths` parser
tested against a fixture copied from `.ai/rules/protected-paths.md`, the copy held equal by `check-factory-copies.rb`
(its `MOVED_COPIES`, the list of copies at a path of their own, went with #0-393, its one entry's copy being gone: this
item brings it back if it still copies the list).
- the checks in the push repository: the recorded chain, no merges, `changed-paths` from `main`, `trustedPaths`
  unchanged, the trailers;
- the rebase path (base = current `main`, `--force-with-lease` to `factory/**` only), written here and used from M5;
- push and PR as builder-app: an existing PR reused, a conventional title, labels via the Issues API (the app's Issues
  permission added), a draft for a BLOCKED task, a body written by the dispatcher (problem first, #0-256);
- no required status set.

**Acceptance criteria.**
AC1. Each check refuses its planted case: a merge, an Owner-only path, a changed `trustedPaths` entry, a missing trailer, and a rebase whose base is not `main` (tests).
AC2. An existing PR is reused, not duplicated; a BLOCKED task opens a draft (tests against a fake GitHub).
AC3. builder-app's Issues permission is in `apps/profitbuild-builder.json`, and `repository-settings.rb check` agrees.
AC4. The dispatcher's `protectedPaths` parser is tested against a copy of `.ai/rules/protected-paths.md`'s lists, held equal to it by `check-factory-copies.rb` (#0-278 AC11's second half).

### 0-306. A dispatcher PR carries no trace of its agent calls, and the audits do not read it (migration step M3.3)

**Type:** ci · **Priority:** Medium · **Status:** Open (ADR-0063, 2026-11-21).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium · **Depends on:** #0-305
**Touches:** the repository `profitbuild/factory` (dispatcher/src/flow/, a per-call summary), factory (plugins/autopilot/scripts/audit-data.sh and its test: owner-only)

**Problem.** Nothing records which agent call added which commit, how long it took or what it cost (#0-204), and
`audit-data.sh` counts PRs by the bot's login only.

**Added on the review of opencomputer (2026-11-22; `.ai/context/migration/opencomputer.md`):** the proxy (#0-313)
gives the trace one event per model call: time to first byte, status, the rate-limit headers and refusals. A
thresholds file, which a threshold may only lower, is read by `audit-data.sh`, as opencomputer's
`telemetry/thresholds.json` holds `min(budget, trailing p95 × 1.25)`. A note of the plan, not yet an acceptance
criterion: its ACs are written when this item is made ready. Deferred on 2026-11-22 (ADR-0063 as amended for the new product, R3): the
thresholds file waits; the events per model call stay.

**Work.** `migration/m3.md` M3.3:
- one row per agent call in a `<details>` block of the PR body (agent, phase, round, duration, tokens, commits
  added), from the `stream-json` records;
- a summary per call, the successor of `run-summary.sh`;
- `audit-data.sh` reads PRs by `app/profitbuild-builder`.

Folds in #0-204 (since 2026-12-13 #0-204 is built in the plugin first and does not wait for this item).

**Acceptance criteria.**
AC1. The trace has one row per recorded call, and its tokens and commits match the records (tests with fixtures).
AC2. The body carries `Rounds:`, `Scope:` and the gate's summary, the fields `audit-data.sh` reads (test).
AC3. `audit-data.sh` counts a PR by `app/profitbuild-builder` (its test).

### 0-307. The factory version is pinned in two places, and the copy check compares with `factory@main` (migration step M3.6)

**Type:** ci · **Priority:** Low · **Status:** Open (ADR-0063, 2026-11-21).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** #0-278
**Touches:** factory (scripts/factory-admin/build-vm/provision.sh, .github/scripts/check-factory-copies.rb and its test: owner-only), .factory/adapter.json

**Deferred 2026-11-22 (ADR-0063 as amended for the new product, R3):** no step until the owner names one.

**Problem.** `FACTORY_COMMIT` in `provision.sh` and the adapter's `factoryVersion` are held equal by hand, and
`check-factory-copies.rb` (#0-268, ADR-0061) compares the copies with `factory@main`, not with the version this
repository runs.

**Work.** `migration/m3.md` M3.6: the adapter's pinned tag is the one source; the provision reads it, and the copy
check compares with that tag. The checks that hold the two pins equal go with the second pin: the `factoryVersion` pattern
is copied in three places (`ci.yml`'s adapter step, `create.sh`, `verify-pins.sh`, #0-278), removed together.

**Acceptance criteria.**
AC1. `provision.sh` takes the factory's version from `.factory/adapter.json` and holds no pin of its own (test or check).
AC2. `check-factory-copies.rb` compares with the pinned tag, and fails on a copy that differs from that tag (its test).

### 0-308. The starter's stderr files are never removed (found by the review of `factory` PR #22)

**Type:** ci · **Priority:** Medium · **Status:** Open (review of `factory` PR #22, 2026-11-21).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** #0-284
**Touches:** the repository `profitbuild/factory` (dispatcher/src/container/run-container.mjs, the sweep, README)

**Problem.** Since #0-284 the starter keeps every call's stderr, failed or not, in a mode-600 file of
`$FACTORY_STATE_DIR/stderr/` (at most 1 MiB each, text of the agent's side), and nothing removes them: the directory
grows with each `devcontainer build`/`up` and, from step 4.4, each agent call. From step 4.6 a file can hold a token
a task printed, kept on the VM's disk indefinitely. AC6 of #0-284 speaks of a failed call's stderr.

**Work.** One retention rule, in one place: either the files of a run go with its task (its end, or the sweep of
the next run), or only a failed call's stderr is kept. A refusal still names a file that exists when the owner reads
the reason.

**Acceptance criteria.**
AC1. After a run ends, no stderr file of a call that succeeded is left (or none of that run's at all, as the rule
     says), and the files a refusal names are kept until the rule removes them (tests).
AC2. The README's `$FACTORY_STATE_DIR` row states the rule.

### 0-309. A volume named like a secret makes every later sweep refuse (found by the review of `factory` PR #22)

**Type:** ci · **Priority:** Medium · **Status:** Open (review of `factory` PR #22, 2026-11-21).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** #0-284, #0-285
**Touches:** the repository `profitbuild/factory` (dispatcher/src/container/daemon.mjs, its tests)

**Problem.** The sweep removes volumes by name (`docker volume rm <name>`), and the starter refuses an argument
shaped like a secret (#0-284 keeps it out of every message). A task's own code holds `factory`'s Docker socket (its
tests, Testcontainers), so it can create a volume with such a name: every later sweep, so every run, is refused until
the owner removes the volume by hand. Nothing leaks; the cost is that one task can stop the factory.

**Decided with #0-285 (2026-11-21, #0-303's option B):** the way depends on the daemon's model, which #0-285 chooses;
under a daemon per task the case goes with it. On a shared daemon a task's code chooses names and labels, so a
filtered prune closes an accidental name, and a deliberate one is refused by a count.

**Work.** Remove the volumes without passing their names as arguments, e.g. a `docker volume prune` filtered to keep
the dispatcher's own cache volume (`factory-dispatcher-m2`), checked afterwards by a count; or by a list read and
written through stdin, never argv.

**Acceptance criteria.**
AC1. A volume whose name is shaped like a secret is removed by the sweep, and no message, reason or output quotes its
     name (a test with a planted name).
AC2. The dispatcher's own cache volume survives the sweep (test).

### 0-310. Three small follow-ups of the review of `factory` PR #22 (#0-284)

**Type:** refactor · **Priority:** Low · **Status:** Open (review of `factory` PR #22, 2026-11-21).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** #0-284
**Touches:** the repository `profitbuild/factory` (dispatcher/src/container/host-config.mjs, daemon.mjs, mounts.mjs, run-container.mjs, environment.mjs, their tests)

**Problem.** Round 2 of the review approved #0-284's code and left these, none a defect today:
- `host-config.mjs`, a table without I/O, imports `daemon.mjs` (and through it the starter) only for
  `DAEMON_DEFAULT_RUNTIME`;
- `mounts.mjs`'s `mountKey` turns an `RW` that is not a boolean into read-only instead of refusing it (another
  comparison still catches it today);
- `run-container.mjs`'s `finish()` rebuilds the original error as `new Kind(message, { cause })`, which holds only
  while every class reaching it has `Error`'s constructor;
- "the daemon is checked before any container" holds because every caller goes through `inTaskEnvironment`; nothing
  stops a later caller of `setUpTaskContainer` from skipping it.

**Work.** The daemon's constants (`DAEMON_SECURITY_OPTIONS`, `DAEMON_DEFAULT_RUNTIME`) in a module without I/O; a
mount whose `RW` is not a boolean refused by position; `finish()` wraps the original or says why it rebuilds; and a
check (a test, or a token only `inTaskEnvironment` can pass) that `setUpTaskContainer` runs only after the daemon
check.

**Acceptance criteria.**
AC1. `host-config.mjs` imports no module that runs a process (test or static check).
AC2. A container whose `Mounts` holds a non-boolean `RW` is refused, naming its position (test).
AC3. A call of `setUpTaskContainer` outside `inTaskEnvironment` is refused or cannot be written (test).

### 0-311. `factory`'s own devcontainer installs Claude Code unpinned and lets `node` widen its firewall

**Type:** ci · **Priority:** Medium · **Status:** Open (split from #0-249/#0-283, 2026-11-21). `factory`'s side
merged (factory PR #27, 2026-11-22); AC3 done here (2026-11-23, `check-factory-copies.rb`'s `BYTE_COPIES` and
`BYTE_DIRS`, ADR-0061 point 2 as amended); AC1 and AC2 wait for the owner's check in a rebuilt `factory` devcontainer.
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** #0-249, #0-283
**Touches:** the repository `profitbuild/factory` (.devcontainer/Dockerfile, .devcontainer/init-firewall.sh,
.devcontainer/devcontainer.json, its CI), root (`check-factory-copies.rb`, if the pin becomes a copy it compares)

**Problem.** `profitbuild/factory`'s `.devcontainer/Dockerfile` (since #0-269) has the two defects #0-249 and #0-283
fixed here: `curl -fsSL https://claude.ai/install.sh | bash` (whatever version is newest at build time, into the
user's `~/.local`) and `node ALL=(root) NOPASSWD: /usr/local/bin/init-firewall.sh` with any arguments. It is the
owner's container for working on `factory`, not a task container, so no agent's code runs there unattended; the
same pattern in two repositories is still the old one in one of them.

**Approach.** ADR-0065's: the pin file, `install-claude-code.sh` and the key, as copies of this repository's
(`check-factory-copies.rb` compares them, ADR-0061), the binary root's, `DISABLE_UPDATES`; the sudoers line `""`,
the script's extra hosts (if any) from the image; the base image's user out of `sudo` if it is in it.

AC1. `factory`'s devcontainer runs the pinned Claude Code, installed from the signed manifest, root's.
AC2. `sudo /usr/local/bin/init-firewall.sh <host>` is refused there.
AC3. The copies are compared from here, or the reason they are not is recorded.

### 0-312. Nothing watches Anthropic's Claude Code signing key

**Track:** Factory – migracja kompromisowa
**Type:** ci · **Priority:** Low · **Status:** Open (found by the review of #0-249, round 1, architecture, 2026-11-21).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** #0-249
**Touches:** ci (.github/scripts/watch-signing-keys.sh, .github/scripts/test-watch-signing-keys.sh,
.github/workflows/signing-keys.yml: owner-only), factory (.devcontainer/keys/), docs (ADR-0065 point 6, ADR-0033)

**Problem.** `.devcontainer/keys/31DD…CACE.asc` is the key `install-claude-code.sh` verifies Claude Code's manifests
with (ADR-0065). `watch-signing-keys.sh` (weekly, `signing-keys.yml`; `--sources-only` in Lint Workflows) reads only
`.github/keys/`, and its `<fingerprint>.source` is `<owner/repo> <path>` fetched through gh; this key's source is a
URL (`https://downloads.claude.ai/keys/claude-code.asc`). So a rotation or a revocation by Anthropic is noticed only
when a bump fails or someone refreshes the file: a bump whose hashes come from a manifest signed before the
revocation still passes `--check` with the stale key file. The installed binary stays held by the pin's hash.

**Approach.** Teach the watch a URL source (fetched with curl, https only, the same three-way check on a new
fingerprint), and read `.devcontainer/keys/` beside `.github/keys/`; or move the watch's input to a list of key
directories. A key without a watched source fails Lint Workflows, wherever it lives.

AC1. The weekly watch reports a rotated, revoked or extended Claude Code key, as it does Snyk's (test).
AC2. A committed signing key under `.devcontainer/keys/` without a source the watch reads fails Lint Workflows (test).

### 0-313. The first real agent call on the VM would need Claude's key in the task container (migration step M2.7)

**Type:** security · **Priority:** High · **Status:** Open (split from #0-289 by the owner, `/research` of #0-301,
2026-11-22; the measurements done; the VM's side done 2026-11-23, `m2.md` Record; the proxy's code done 2026-11-24,
`factory` PR #29, pinned `v0.1.6`; the trial left, with #0-301's AC4).
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-301's code (AC1–AC3, AC5, AC6: its managed file and call, which this extends); the measurements can come first. #0-301's AC4 (the first call on the VM) follows this item
**Touches:** the repository `profitbuild/factory` (dispatcher/src/proxy/, the managed settings' `apiKeyHelper`, the token's mount in
dispatcher/src/container/, its tests), factory (scripts/factory-admin/build-vm/provision.sh if the proxy needs an egress rule, .devcontainer/init-firewall.sh and task.json for the task's allowlist without Anthropic, provision.sh's `FACTORY-EGRESS` split by uid and check-allowlists.sh: owner-only), decisions
(ADR-0064 point 5 if the measurement fails; ADR-0062 points 4 and 5 as amended), factory
(scripts/factory-admin/build-vm/create.sh and provision.sh: the fresh-VM marker, owner-only), docs (docs/ai-factory.md: the VM made anew
before a run that holds a token), root (README "Infrastructure Hardening", `.ai/context/migration/m2.md`), and since the owner's
decisions of 2026-11-23: .devcontainer/ (`factory-proxy`, the Dockerfile's `FACTORY_ANTHROPIC`, devcontainer.json:
owner-only), scripts/factory-admin/build-vm/rollback-start.sh and rollback-exec.sh withdrawn (owner-only), ADR-0062
point 5 and ADR-0064 point 5 as amended, `migration/m4.md`, `opencomputer.md`

**Migration (ADR-0063 as amended for #0-301, 2026-11-22):** step M2.7, before #0-301's trial and M2's exit; the
core of #0-289 (M3.5), moved forward. #0-285 (M3.4) still comes before the rest of M3.5.

**Problem.** #0-301's trial (with #0-300's VM part) and M2's exit are real agent calls in a task container on the VM.
The container holds no Claude credential (ADR-0060 D4, ADR-0062 point 5), and ADR-0060 rejected a bare key there: it
would be readable by every test a task runs and usable anywhere until revoked. The proxy that keeps the key outside
was planned for M3.5, after M2.

**Work.** `migration/m2.md` M2.7:
- **measure first:** `apiKeyHelper` from the managed settings is read under F3's `--restricted` (if not, ADR-0064
  point 5 is amended before any code); the VM lets `dispatcher`'s proxy reach `api.anthropic.com` (ADR-0060's open
  "its address in the egress filter");
- the owner's part: a Console workspace for the factory with a monthly spend limit, its key in `dispatcher`'s
  `~/.config/factory/` (mode 600), never on `factory`;
- a `node:http` proxy of `dispatcher` on an address of its own on a dummy interface (measurement 2, 2026-11-23: was
  "the containers' host-gateway address"; `provision.sh` makes the interface and one FACTORY-EGRESS `ACCEPT` for that
  address and port): only the running task's random token,
  the key swapped in, the response streamed unbuffered (`HEAD /api/hello`, `/v1/messages`; `count_tokens` optional),
  usage counted per task; any other path refused and logged by its path alone, so what Claude Code's built-in plugins
  (telemetry among them) might send goes nowhere through it (review of #0-313's measurement record, 2026-11-22);
- the token in a file per task, mounted read-only into the task's container (the exact mount comparison and the
  `HostConfig` table), printed by the managed file's `apiKeyHelper`; `ANTHROPIC_BASE_URL` in the call's `env -i`
  list (ADR-0064 point 5 as amended);
- until #0-285: a run that holds a token runs only on a VM made anew that has run nothing before it (docs/ai-factory.md),
  held by the dispatcher too (AC6: a marker `create.sh` writes and the first run consumes). Its cost is a VM made anew each
  time, builder-app's key installed again included (#0-284's AC8 record); M2 needs few such runs (#0-301's AC4 and
  M2's exit);
- the init event's check gains `apiKeySource === "apiKeyHelper"` (measured: `"none"` without a credential and with
  `ANTHROPIC_AUTH_TOKEN`), so a call that got its credential any other way stops (ADR-0064 point 3 as amended);
- its pull request in `factory` gets a security review of its own (`/review factory#<n>` with `2` and `7`, by
  `factory.md`): the review #0-301's options asked of the one chosen.

**Added on the review of opencomputer (2026-11-22, the owner; `.ai/context/migration/opencomputer.md`):**
- **No way to Anthropic for a task but the proxy:** two changes, both needed.
  - **The task container's allowlist without Anthropic's hosts** (moved here from #0-289). With K2 every model call
    goes through the proxy, so a task needs no Anthropic host; kept, a task's code could still send to Anthropic
    around the proxy (telemetry, a key of its own).
    - The five hosts: `api.anthropic.com`, `claude.ai`, `platform.claude.com`, `console.anthropic.com` and the
      optional `statsig.anthropic.com`.
    - How the list is chosen: from a root-owned file written into the image at build time, as
      `/etc/factory-firewall/extra-hosts` is (ADR-0065), never from an environment variable, an argument or a file
      the task can write, since `dev` may run `sudo init-firewall.sh` again inside the container.
    - Fail closed: the default list has no Anthropic host, and the owner's container adds them (opt-in), so a
      missing or unreadable choice gives a task none.
  - **`FACTORY-EGRESS` split by uid** (the security review of the plan's update, round 1). The VM's filter takes
    every uid from 1000 up as one set (`provision.sh`, `FILTERED`) and allows the five hosts to all of them. A task
    holds `factory`'s daemon socket and can start a sibling container, which `init-firewall.sh` does not filter, so
    the first change alone closes only the traffic from inside the task container. Anthropic's addresses are allowed
    to `dispatcher`'s uid only, whose proxy needs `api.anthropic.com`, and closed to `factory`'s;
    `check-allowlists.sh` compares the lists that result.
- **The proxy's missing parts, each from opencomputer's `modelproxy`, as design and not as code:**
  - a client's `Authorization`, `X-Api-Key` and `Cookie` are removed before the key is set;
  - refusals use Anthropic's error shape, with `X-Should-Retry: false` on 401, 403 and 404, and `true` with
    `Retry-After: 1` on 429 and 503, so Claude Code retries only what can succeed;
  - the request body is streamed, never read or logged (*reversed 2026-11-23, the review of `factory` PR #29,
    sec-5a7e: read to check its tools and beta values, never logged or kept, ADR-0064 point 5 as amended*);
  - an in-flight limit per task (429 past it);
  - a refusal logged at most once per 10 s per task and reason, with a count of those skipped, so a looping agent
    cannot flood the log;
  - the response's rate-limit headers (`retry-after`, `anthropic-ratelimit-*`) reported to the dispatcher per task,
    the signal M5's slots need to stop taking work before a limit;
  - a test that a stream is not buffered.
- **A third measurement:** whether the pinned Claude Code (2.1.328) sends its calls through `ANTHROPIC_UNIX_SOCKET`
  under F3.
  - The result decides nothing here: a socket per task is #0-285's, with its model.
  - The reason: while a task holds `factory`'s daemon socket, a socket per task is no boundary between tasks, since
    `factory`'s daemon must reach every task's socket to mount it.
  - This item stays on TCP with the task's token, as decided, on the proxy's dummy address (measurement 2,
    2026-11-23; was "the host-gateway address").

**Acceptance criteria.**
AC1. A request without the task's token, with another task's, or after the task ended is refused (tests).
AC2. The key never appears in a response, a log line or a task's files (tests, and a VM trial recorded).
AC3. Streaming passes through unchanged against a fake upstream, and usage is summed per task (tests).
AC4. The two measurements above are recorded in `m2.md` before the proxy's code (the first, 2026-11-22: `apiKeyHelper`
     is read under `--restricted`; the second, 2026-11-23: `dispatcher` reaches the API, and a task's container
     reaches the proxy on a dummy address with one rule, `measurements/0-313-m2-0-285/`), and README "Infrastructure
     Hardening" names the proxy, the token's channel and what a leaked token yields (the VM only, the task's life).
AC5. The proxy listens on its dummy address only (measurement 2; was "the containers' host-gateway address"), and
     the VM's filter keeps it unreachable from outside the VM: an INPUT rule for that address and port, since a
     neighbour on the VM's network could still send to it through the VM's MAC (review of measurement 2,
     security) (a test of the bound address, and a VM trial recorded): what AC4's "the VM only" rests on.
AC6. Until #0-285 (whose clean slot then replaces the marker, ADR-0063 as amended for the new product), the dispatcher
     refuses to issue a task's token on a VM that has run anything before: a marker
     `create.sh` writes (root's, outside `factory`'s reach) and the first run consumes, so a skipped rebuild stops the
     run instead of exposing the next task's token to what an earlier one left (tests; review round 3 of #0-301's
     decisions, security).
AC7. The task container's allowlist holds none of the five Anthropic hosts, chosen from a root-owned file of the image
     and with none when that choice is missing, and the owner's container's still holds them; `FACTORY-EGRESS` allows
     Anthropic's hosts to `dispatcher`'s uid only (tests of each list and of `check-allowlists.sh`; on the VM, a
     sibling container started through `factory`'s daemon does not reach `api.anthropic.com`, and the first call
     answers through the proxy alone, recorded).
AC8. A client's `Authorization`, `X-Api-Key` and `Cookie` never reach upstream; every refusal is in Anthropic's error
     shape with its `X-Should-Retry`; the request body is read only to check it (its `tools` client tools alone, no
     `mcp_servers`, every `anthropic-beta` value on the measured list; else refused, the response still unbuffered) and
     never logged or kept (ADR-0064 point 5 as amended, 2026-11-23; widened by the six rounds of factory PR #29's review,
     2026-11-24: an allowlist of the measured top-level keys, content-block types and `base64`/`text` sources, no
     `file_id`, a body bounded by depth, items and bytes before it is parsed, and a filter that never throws; `m2.md`
     Record, measurement 4); a task past its in-flight limit gets
     429 with `Retry-After`; a refusal is logged at most once per 10 s per task and reason; the rate-limit headers
     reach the dispatcher per task; a stream is not buffered (tests).
AC9. Whether the pinned Claude Code routes its calls through `ANTHROPIC_UNIX_SOCKET` under F3 is recorded in `m2.md`
     for #0-285 (a measurement; done 2026-11-22: it does, as a transport only, with an `http://` base URL and
     `apiKeyHelper` still needed, and a missing socket does not fall back to TCP; `m2.md` Record, measurement 3).

### 0-316. Every agent call reads a 21.5 KB `CLAUDE.md` written as a runbook

**Type:** docs · **Priority:** Medium · **Status:** Open (the review of opencomputer, 2026-11-22;
`.ai/context/migration/opencomputer.md`).
**Autopilot:** human-only · **Risk:** low · **Complexity:** medium · **Depends on:** —
**Touches:** root (CLAUDE.md: owner-only), context (.ai/context/*.md, where the moved text goes)

**Problem.** The plugin's agents read this repository's `CLAUDE.md` first in every call (#0-299, ADR-0060 D5 as
amended). It is 220 lines and 21.5 KB, and most of it is a runbook: the `Commands` block, CI's local checks, the merge
procedure. Every call pays for it in tokens, and much of it is not what an agent of the build zone needs.

**Work.** Keep `CLAUDE.md` the durable starting point:
- what the repository owns, where to look first, the boundaries and contracts, and the rules that must not drift;
- the runbook parts moved to their sources (`.ai/context/`, README, the scripts' headers), with a pointer each.

This is opencomputer's rule for its root `AGENTS.md` (lines 14-25: "stable and high-level ... should not become a
runbook"). The "Working style" section stays: it binds interactive sessions.

**Acceptance criteria.**
AC1. `CLAUDE.md` holds the sections named above, each runbook part replaced by a pointer to where it now lives, and
     nothing it said before is lost (a diff read in the review).
AC2. Its size is recorded before and after.
AC3. One agent call on the VM after the change reads `CLAUDE.md` with the same section for the factory's agents
     (`### This product, for the factory's agents`).

### 0-314. `factory` stays public when its product goes private (migration step M9)

**Type:** ci · **Priority:** Low · **Status:** Open (the owner's decision, 2026-11-22: with M9, not after M12).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium · **Depends on:** #0-298 (M9's own items: the
organisation on GitHub Team and the read token for the VMs' clone)
**Touches:** ci (.github/workflows/ci.yml, owner-only), factory (scripts/factory-admin/build-vm/provision.sh and
create.sh, owner-only), the repository `profitbuild/factory` (its visibility, the owner's setting), decisions (ADR-0061
amended), docs (the anonymous clone command for `check-factory-copies.rb`: CLAUDE.md "Commands", or where #0-316
moves it), root (README "Infrastructure Hardening", `.ai/context/migration/m9-m12.md`, `migration.md`)

**Migration:** step M9 (ADR-0055 stage 9). M9 makes incident-platform private on Team; nothing in the plan says what
happens to `factory`, which would stay public on its own.

**Problem.** Three places fetch `factory` anonymously over https and would fail once it is private:
`.github/workflows/ci.yml` "The factory's copies match their originals" (`check-factory-copies.rb`, #0-268), the
fetch of the adapter's `factoryVersion` tag in the step after it (#0-278, #0-280), and
`scripts/factory-admin/build-vm/provision.sh`'s `FACTORY_REPO_URL` (the VM's checkout at `FACTORY_COMMIT`). On Free
a private `factory` would also lose its ruleset; on Team, after M9, it does not.

**Work.**
- The same read token M9 gives the VMs' clone of the product, or a GitHub App of its own with `contents: read` on
  `factory` only (never builder-app widened): decided in ADR-0061's amendment, with where its key lives (an environment
  of incident-platform, ADR-0035) and that it mints only short-lived installation tokens.
- The two CI steps and `provision.sh` fetch with that token; a run without it (a fork's pull request, which gets no
  secret) refuses with a readable error and never skips, so the pin's check keeps meaning something.
- Why `factory`'s own protection matters less once the product pins it: what runs on the VM is `FACTORY_COMMIT`, which
  changes only through a reviewed pull request here; recorded in the ADR, not assumed.
- The `gitleaks:allow` reason on `FACTORY_COMMIT` ("a public commit id") reworded; the anonymous clone
  command for `check-factory-copies.rb` updated where it lives then (CLAUDE.md, or where #0-316 moved it);
  `fetch-factory-pr.sh` checked (it reads through `gh`, logged in, so it should keep working).
- The plan pages of GitHub checked first for what Team gives a private repository (rulesets, environments and their
  protection rules, secret scanning), as M9 does for the product.

**Acceptance criteria.**
AC1. With `factory` private, both CI steps pass on a pull request of this repository and refuse, with their reason, on
     one without the token (tests of the steps' scripts, and a CI run recorded).
AC2. `create.sh` builds the VM from the private `factory` at the pinned commit, and `verify-pins.sh` passes (a VM
     trial recorded in M9's record).
AC3. ADR-0061 is amended with the token, its scope and where its key lives, and README "Infrastructure Hardening"
     names the token and what a leaked one yields (read access to `factory`, until it expires).

### 0-318. A git failure in the dispatcher's base tree puts git's stderr in a stop's reason

**Type:** ci · **Priority:** Low · **Status:** Open (the owner's decision on the review of `factory` PR #26, 2026-11-22).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** #0-301
**Touches:** the repository `profitbuild/factory` (dispatcher/src/product/base-tree.mjs, its tests)

**Problem.** When git fails in `base-tree.mjs` (`git ls-tree` or `git cat-file` on the dispatcher's own clone of the
product, the base's tree read for the gates), the stop's reason quotes the first lines of git's stderr, as it did
before #0-301. The reason is written to the task's record and shown to
the owner; git's stderr can carry a path, a remote's URL or text of the repository's configuration. It is not an
agent's or the daemon's text, so the rule of #0-284 (an agent's output never in a reason) does not cover it, and the
review of `factory` PR #26 (security, round 2) accepted it for that pull request with this item.

**Work.** As `run-container.mjs` does for the daemon:
- the reason names the git command and its exit code only;
- git's stderr goes to a file of the dispatcher's `$FACTORY_STATE_DIR/stderr/` (700, the file 600), which the reason
  names.

**Acceptance criteria.**
AC1. A failing git in `base-tree.mjs` gives a reason with the command and exit code and none of its stderr, and the
     stderr is in the `stderr/` file the reason names (tests with a git that fails and prints a marker).

### 0-320. The build VM probes that `factory` reaches no Anthropic host only when the VM is made

**Type:** security · **Priority:** Low · **Status:** Open (review round 2 of #0-313's VM side, security, 2026-11-23).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** #0-313
**Touches:** factory (scripts/factory-admin/build-vm/provision.sh, its `factory-egress.sh`: owner-only), root
(ADR-0057 amended), docs (docs/ai-factory.md "Build VM")

**Problem.** #0-313's AC7 on the VM rests on address separation: `dispatcher`'s Anthropic sets hold
`api.anthropic.com`'s addresses, and nothing `factory` reaches may hold one of them. A CDN host of a list `factory`
reaches (Docker Hub's, `downloads.claude.ai`, GitHub's ranges) could come to share an address with the API, and the
resolver's sets follow what it answers. `create.sh` probes the separation (a container of `factory`'s daemon does
not reach the API) only when the VM is made and after its one reboot, never at the 30-minute refresh.

**Work.** As #0-242 does for the listeners (and with it, one change): `factory-egress.sh`, at every boot and refresh,
runs the probe as `factory` (a positive one to `api.github.com` first, then the API must be refused); on a reach it
fails closed as a missing domain does, logging the address.

**Acceptance criteria.**
AC1. An address of `api.anthropic.com` that a list `factory` reaches comes to hold, after the VM was made, is found
     at the next boot or refresh, and `factory` reaches the API no more from then on (a VM trial recorded).
AC2. The behaviour and its availability cost are in ADR-0057 and `docs/ai-factory.md` "Build VM".

### 0-321. Nothing holds the VM's contract files to what the pinned `factory` reads

**Type:** ci · **Priority:** Low · **Status:** Open (review round 2 of #0-313's VM side, architecture, rule gap, 2026-11-23).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** #0-313
**Touches:** ci (.github/scripts/check-factory-copies.rb or a step of Lint Workflows, owner-only), factory
(scripts/factory-admin/build-vm/provision.sh and create.sh, owner-only)

**Problem.** `provision.sh` writes `/etc/factory-proxy.conf` (`ADDR=`, `PORTS=`) and `create.sh` writes
`/etc/factory-fresh-vm` (32 lowercase hex) for `factory`'s dispatcher, whose `proxy/conf.mjs` and `fresh-vm.mjs` read
them. The two sides live in two repositories; `check-factory-copies.rb` compares pins and copied scripts, not a
file's form. A change of the form on either side fails only on the VM, at the first run.

**Work.** A check, in Lint Workflows beside the adapter's steps, that the forms `provision.sh` and `create.sh` write
are the ones the pinned `FACTORY_COMMIT`'s dispatcher accepts (its own parser run on what this repository writes, or
a fixture both sides test against).

**Acceptance criteria.**
AC1. A form changed on one side alone fails CI on the pull request that changes it (tests of the check).

### 0-322. Nothing tells the owner a newer Claude Code is out, and a bump is hours of hand work

**Track:** Factory – migracja kompromisowa
**Type:** design · **Priority:** Medium · **Status:** Open (owner's question during review round 5 of factory#29, #0-313, 2026-11-24).
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-313
**Touches:** ci (.github/workflows/, owner-only), devcontainer (.devcontainer/claude-code.pin, install-claude-code.sh,
owner-only), factory (`profitbuild/factory`'s `claude-code/expectations.json` and the request-shape fixture),
docs (docs/ai-factory.md "Pinned versions", ADR-0065)

**Problem.** Claude Code is pinned in `.devcontainer/claude-code.pin` (ADR-0065), and pinning is right: a new release
changes nothing until the owner moves the pin, and a half-done bump fails in CI, not on the VM
(`install-claude-code.sh --check` against the signed manifest; `check-claude-code-expectations.sh`, #0-301 AC6; the
fixture's `claudeCodeVersion` in `factory`, factory#29 round 4). Two things are missing:
- **No signal.** Renovate cannot propose the bump (the binaries are no GitHub release assets, ADR-0065), so the owner
  learns of a new version, a security fix among them, only by looking. Releases can come every few days.
- **A bump costs hours by hand, in two repositories.** The pin's lines from the manifest; in `factory` the
  re-measurement of the init event (built-in plugins, agents, their `tools`) and of the request's shape (betas, body
  keys, block types: the credential proxy's allowlists, #0-313, refuse what was not measured), `expectations.json`,
  the fixture, a tag; here the pin PR with `factoryVersion`; then `/seed-bugs` (docs/ai-factory.md "Pinned
  versions"). At that cost the pin ages, and an old pin is missing fixes, not broken.

**Decision to make** (`/research` first): the bump policy (a fixed rhythm, e.g. every 2–4 weeks, and earlier for a
security fix or a needed feature); what notifies (a scheduled job reading the newest version from Anthropic's
manifest and opening an issue, not a PR, since a bump needs measuring); what one command does (pin lines from the
signed manifest, image build, the init-event and request-shape measurements, the diff of `expectations.json` and the
fixture ready to review); and an emergency path for a security release (what may be skipped and what is made up
after, recorded in ADR-0065).

**Acceptance criteria.**
AC1. A newer Claude Code than the pin's opens one issue (no duplicate while it is open) naming both versions, within
the job's period; tests of the job's logic on a fake manifest.
AC2. One command, run by the owner, produces the new pin's lines and the measurements' diffs for `factory`, with no
content of a request kept (shape only, as #0-313's measurement 4). The proxy's measured lists live in one record
beside the pin's version: `BODY_KEYS` (a constant of `request-filter.mjs` in `factory` v0.1.6) moves into
`claude-code/expectations.json` next to `anthropicBetas`, and each list is held equal to the fixture's measured
variants both ways, so a key added without a measurement fails (review round 6 of factory PR #29, architecture).
AC3. The policy and the emergency path are written in ADR-0065 and docs/ai-factory.md "Pinned versions".

### 0-324. incident-platform: validation errors redact secrets by a list of name fragments, not tied to the DTOs

**Type:** security · **Priority:** Low · **Status:** Open (non-blocking finding of the security review of #0-245,
2026-11-26).

**Problem.** `GlobalExceptionHandler` (`shared`) answers a 400 `VALIDATION_FAILED` with each field's rejected value,
except where the field name contains an entry of `SENSITIVE_FIELD_NAMES`. That is a denylist of name fragments: a
request field that holds a secret under a name with none of them (`signature`, `otp`, `pin`, `passphrase`, ...) is
echoed back. #0-245 checked every request DTO by hand and added `totp`, `backupcode` and `keyhash`, but nothing keeps
the list in step with the DTOs: a new field is safe only if its author knows the list exists. It is `shared`, so
every service.

**Options (to decide).**
- (A) A marker annotation (e.g. `@Sensitive`) on the DTO's field or record component, read by the handler from the
  binding target's class; the name list stays as a fallback. Explicit, but again needs the author to remember it.
- (B) A test that walks every request DTO of the services and fails on a field neither marked nor named sensitive
  unless it is on an allow-list of fields known to hold no secret. It catches the forgotten case, at the cost of a
  list to keep.
- (C) An allow-list instead: echo a rejected value only for fields marked safe, `[REDACTED]` for the rest. Safest,
  but a client loses the value for every field it did not mark.
How the field reaches the handler (a nested path such as `items[0].secret`) decides how (A) finds the field.

**Acceptance criteria.**
AC1. The option chosen, and why, is written in this item (or an ADR if it changes `shared`'s contract).
AC2. A request field holding a secret that no name fragment matches is redacted, shown by a test.
AC3. A new DTO field holding a secret cannot reach `main` unredacted without a test failing, or the item names why
that is not checked.

### 0-325. incident-platform: nothing stops a new `toLowerCase()` or `toUpperCase()` without a locale

**Type:** ci · **Priority:** Low · **Status:** Open (AC3 of #0-323, split out by the owner, 2026-11-27).

**Problem.** #0-323 moved every `toLowerCase()`/`toUpperCase()` of the services' and `shared`'s main code to
`Locale.ROOT`, among them the calls where the default locale changed a result (Prometheus severity, the dedup
fingerprint, `SourceType`, `Severity.fromString`, TOTP base32); no test runs under a particular locale (the owner's
decision in #0-323), so this check is the only guard. Nothing stops the next call without a locale: it
compiles, passes every test under the build's own locale, and breaks only on a machine or image whose default is
Turkish or Azeri.

**Approach.** forbidden-apis (`de.thetaphi:forbiddenapis`) in the root `pom.xml`, `check` (and `testCheck`) bound to
`verify`, with a signatures file of its own that lists only `java.lang.String#toLowerCase()` and
`java.lang.String#toUpperCase()`. Its bundled `jdk-unsafe` set would also flag `String.format`, `getBytes()` and
others: a separate decision, not this item. `architecture-tests/` (ArchUnit) does not exist, so a rule there would
be a new module. A new build plugin is a supply-chain change (`review-k8s`, the POM's pinned plugins, Renovate).

**Acceptance criteria.**
AC1. `./mvnw verify` fails on a call of `toLowerCase()` or `toUpperCase()` without a locale in any module's main
code, shown on a throwaway branch or by a test of the configuration.
AC2. The plugin's version is pinned the way the root POM pins its other plugins, and Renovate tracks it.

### 0-330. The autopilot pushes and opens pull requests with the bot's classic PAT

**Track:** Factory – ulepszenia
**Type:** security · **Priority:** Medium · **Status:** Open (ADR-0066, 2026-11-30; phase 3 of
`.ai/context/migration/interim.md`); the three pull requests are done: the app and its ruleset (PR #813, 2026-12-13),
`factory` PR #43 (merged as `1ef82b41`, 2026-12-15) and the pin with the devcontainer (2026-12-15). Left: AC2's run on
the new token, and AC5 a week after it.
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** —
**Touches:** factory (`.github/repository-settings/`, `.devcontainer/`, `.factory/autopilot.json`, `.factory/plugin.pin`,
`.github/scripts/check-factory-copies.rb` and its test, and in `profitbuild/factory` `dispatcher/bin/dev-token.mjs`, `plugins/autopilot/scripts/preflight.sh`,
`plugins/autopilot/agents/shipper.md` and their tests: owner-only), docs (`docs/ai-factory.md` "Setup", README
"Infrastructure Hardening", ADR-0034 and ADR-0052 as amended)

**Problem.** In the devcontainer the autopilot uses the bot's classic PAT (`repo`, `read:org`, held in the volume
`incident-platform-gh`), next to code an agent runs (#0-116). The bot has Write on this repository only, so that is what
the token reaches today, and any repository the bot is later invited to. Stolen, it works until it expires (90 days are
advised, nothing enforces it), and the bot's role lets it rewrite or delete the owner's own branches.

**Decided (the owner, 2026-12-13): an app of the autopilot's own, `profitbuild-autopilot`.** Not builder-app, as this item
first proposed: its token gets an empty list of `autopilot-stop` issues and no error, and a fourth permission would
stop the paused dispatcher. The probes and the rejected options are in ADR-0034, "Amendment (#0-330)".

**Work, in three pull requests:**
1. Here (done): the app as a file, and the ruleset `factory` names it. Then a probe of writing: its push to
   `factory/**` passes and one to another branch is refused, and its draft pull request starts CI.
2. `profitbuild/factory`: `dev-token.mjs` mints this app's token, with its five permissions; the preflight (AC1, AC4);
   `shipper.md` takes a commit's type from the item's **Type:**, not from the branch's prefix.
3. Here: the pin; the devcontainer reads the token from a file the host keeps fresh, mounted read-only, as `factory`'s
   does, and holds no `gh` login; `branchPrefixes` gives `factory` for every type (one with a slash, `factory/fix`, is
   refused by the configuration's check, the push guard and the branch pattern); the commit identity; the docs.

**Acceptance criteria.**
AC1. The devcontainer holds no classic PAT; `git` and `gh` there use a token of `profitbuild-autopilot` that reaches
     this repository alone, and the preflight refuses any other (a test: a user's token, a token of two repositories).
     The app's private key never enters the container, nor a directory that holds it: `dev-token.mjs` refuses to write
     the token beside the key, and a check refuses a mount of the key's directory in `devcontainer.json`.
AC2. A run pushes its branch and opens its PR under that token, CI runs on it, and the ruleset still requires the
     owner's approval (a run recorded in the PR).
AC3. `docs/ai-factory.md` "Setup" and the ADRs say how the token is minted and renewed, and what a run does when the
     host stops renewing it.
AC4. The preflight never takes an empty list for "no stop": it reads the issues with the stop label in every state,
     refuses when there is none at all (the token may not see them, or the product never had one) and when one is
     open (tests of the three). `autopilot-init` (#0-395) gives a new product its first one, closed.
AC5. A week after the switch the bot's PAT is revoked and the bot's Write removed (`writers` in `repository.json`): only
     that takes the owner's branches out of its reach.
AC6. The app's permissions are one list on both sides: `check-factory-copies.rb` holds `dev-token.mjs`'s equal to
     `apps/profitbuild-autopilot.json`'s, as it does builder-app's (ADR-0061, G2; a test).

### 0-331. A bug reaches the autopilot only through a pull request to `BACKLOG.md`

**Type:** ci · **Priority:** Medium · **Status:** Open (ADR-0066, 2026-11-30; phase 3 of
`.ai/context/migration/interim.md`).
**Autopilot:** human-only · **Risk:** high · **Complexity:** high · **Depends on:** #0-329
**Touches:** factory (`plugins/autopilot/scripts/next-item.sh` and the scripts that read `BACKLOG.md`, `.claude/skills/ready/`,
`.claude/agents/picker.md`, `.claude/agents/shipper.md`, their tests: owner-only), rules (`.ai/rules/ready.md`,
`.ai/rules/planning.md`: owner-only), docs (`docs/ai-factory.md`, `.ai/README.md`), settings (the repository's labels)

**Problem.** An item reaches `main` only through a pull request to `BACKLOG.md`, which CODEOWNERS makes the owner
merge with `--admin`. In the owner's week a bug found in the evening needs that round trip before the autopilot sees
it, and from the phone it cannot be done.

**Approach.** An issue is an item, written by `/ready` in the same fields. The trust rule: only a label set by the
owner (read from the issue's events, not from its text) makes it `ready` or sets its priority, and the autopilot
reads the item's text only from an issue so labelled. The autopilot reads issues through `gh`; `BACKLOG.md` keeps the
items not moved yet. The migration's own design for its queue (#0-291, #0-292) may be read for ideas, not followed.

**Acceptance criteria.**
AC1. An issue the owner labels `ready` (with the fields `/ready` writes) is picked like a ready item of `BACKLOG.md`,
     and a `ready` label set by anyone else is ignored (tests with a fake `gh`).
AC2. A bug issue labelled `priority:high` takes #0-329's lane.
AC3. Whose labels count, and how the open items move from `BACKLOG.md` to Issues, are decided in an ADR.

### 0-333. The autopilot has no gate and no review rules for a frontend

**Track:** Factory – migracja kompromisowa
**Type:** design · **Priority:** Medium · **Status:** Open (ADR-0066, the owner's week: features and bugs on backend
and frontend, 2026-11-30; phase 4 of `.ai/context/migration/interim.md`).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** high · **Depends on:** #0-345
**Touches:** the new product (its adapter's gate), factory (`.ai/rules/review/` split per profile, the review agents:
owner-only), possibly the repository `profitbuild/factory` (a frontend profile), docs (`docs/ai-factory.md`)

**Scope (2026-12-04, ADR-0070, the owner):** step 7 of `.ai/context/migration/plugin.md`: the plugin's
`profiles/react/`, built as architecture with its functions implemented (gate, triggers, guards, the frontend review
rules), tested thoroughly only once the backend works through the plugin; AC4 waits for that.

**Problem.** The gate, the review panel and its rules know Java, Maven, Spring and Kubernetes. A frontend change
(components, state, API calls, styles, accessibility) is judged by rules that do not name it, and its tests (unit,
end-to-end) are run by no gate.

**Acceptance criteria.**
AC1. An ADR decides the frontend profile (its gate, where it lives) and how the review rules split.
AC2. The frontend gate (lint, type check, unit tests, an end-to-end smoke) runs for a frontend change, its artifact
     read like `run-tests.sh`'s.
AC3. The review rules are split into the shared ones and a profile's; a frontend change gets the frontend rules.
AC4. One frontend item of the new product goes through the whole run, recorded; `/seed-bugs` gains at least one
     frontend pattern.

**Also (the analysis of 100x-engineer-skill, 2026-12-09).** A draft of the end-to-end smoke's evidence: its
`100x shots` runs each important screen state at a matrix of viewports (phone to desktop, rotated) with Playwright and
reports counts with their totals ("0 broken of 212 elements across 15 viewports"): overflow, clipped text, tap targets
too small, console errors; and a contact sheet of the screenshots a reviewer looks at
(`skills/100x/references/shots.md`, `references/must-not-break.md` kind `screen-sizes`).

**Also (the reviews of factory PR #42, #0-393 step 2, 2026-12-13): `plugins/autopilot/checks/check-agent-commands.rb` fits a
Maven product whose base branch is `main`.** A product runs it on itself, from a pinned copy it may not edit, so before a
second profile, or a product with another base branch:
- its exemption of `Bash(./mvnw *)` is the stack's, so it belongs to the profile: where no rule holds it, it fails as stale;
- `agents/shipper.md` says that `main` stands for the base branch, but the check matches its listed `git switch main`
  literally, while the settings are generated with the configuration's branch, so any other fails. The check could put the
  base branch in place of `main` in the forms that name the base;
- a product's own allow rule (`.claude/settings.json`, `.factory/settings.extra.json`) has no place for its reason:
  `SAFE_PREFIXES` and `EXEMPT_RULES` are in the copy. No mechanism until a product has such a rule;
- the cases for another base branch change two allow rules with `sed`: they should generate the settings, as `make_product`
  of `tests/_product.sh` does.

---

### 0-334. A shipped `needs-decision` PR cannot be resumed by the autopilot

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Low · **Status:** Open, deferred (the owner, 2026-12-21, the analysis of package 6): one
`needs-decision` PR so far (#767, merged unchanged), and pushing a change by hand settles one. It comes back when a
third such PR needs a change, or when a new product starts, whichever comes first. From the review of #0-227
(architecture, round 1, 2026-12-02; the owner asked for it as its own item).
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-227
**Touches:** factory (in `profitbuild/factory`: plugins/autopilot/scripts/resume-item.sh, plugins/autopilot/workflows/backlog-autopilot.js,
plugins/autopilot/agents/shipper.md, plugins/autopilot/skills/ship-record/SKILL.md, plugins/autopilot/hooks/_lib.sh's removable labels,
their tests under plugins/autopilot/tests/ and plugins/autopilot/hooks/; `.factory/plugin.pin` here: owner-only), docs (docs/ai-factory.md, ADR-0051)

**Problem.** Since #0-227 a risk-high item whose acceptance answers `NEEDS_HUMAN` ships as a ready PR labelled
`needs-decision`, with the question on top. The owner can merge it or push a change by hand, but not answer it through
the autopilot from the phone: `/backlog-autopilot #0-N <branch>` cannot resume it.
- The shipper's `ship` mode removes `.ai/work/<item>`, and `resume-item.sh` refuses a branch without
  `.ai/work/<item>/progress.md`: the resume stops BLOCKED and counts toward the breaker.
- A resume has no argument for the owner's answer (only `item`, `branch`, `acceptUnverifiable`).
- The shipper's step 5 handles no PR or a draft one, not a ready PR; and it can remove only `blocked`, so
  `needs-decision` stays on the PR once the question is settled.

**Approach (to decide at /research).** A resume of a shipped branch: its work record kept or rebuilt for it, the
owner's answer as an argument that reaches the implementer and acceptance, the shipper updating a ready PR, and
`needs-decision` removable. Or the owner's answer as a PR comment the next run reads (text from outside, so a guard
decides whose comment counts).

**Acceptance criteria (draft).**
AC1. `/backlog-autopilot #0-N <branch>` with the owner's answer resumes a shipped `needs-decision` PR: the change goes
     onto that PR, acceptance runs again, and the label goes when acceptance accepts.
AC2. The answer is the owner's only (it comes from the owner's command, or from a comment whose author is checked).
AC3. Tests in the workflow's and the scripts' tests show it; docs and ADR-0051 say it.

---

### 0-336. `devcontainer up` prints the ntfy topic

**Track:** Factory – ulepszenia
**Type:** security · **Priority:** Low · **Status:** Open. Found while moving the factory to a clone of its own
(2026-12-03, the owner's phase 0 steps).
**Autopilot:** human-only · **Risk:** high · **Complexity:** low · **Depends on:** —
**Touches:** factory (.devcontainer/devcontainer.json, plugins/autopilot/scripts/notify.sh, the devcontainer's checks and their tests under .github/scripts/: owner-only), docs (docs/ai-factory.md "Setup" 1 and 5)

**Problem.** The topic is the ntfy channel's only secret: whoever knows it reads the factory's pushes and can send the
owner false ones. `devcontainer.json` passes it as `containerEnv` (`FACTORY_NTFY_TOPIC: ${localEnv:…}`), and
`devcontainer up` prints the whole `docker run` line, `-e FACTORY_NTFY_TOPIC=<topic>` with it; `docker inspect` shows it
too. On 2026-12-03 that log was pasted into a session, and the topic was replaced. Today only a sentence in the runbook
(`docs/ai-factory.md` "Setup" 1, "don't paste or share its log") guards it.

**Approach.** Keep the topic out of the container's environment: a file outside the repository on the host (e.g.
`~/.config/incident-platform/ntfy-topic`, mode 600), mounted read-only into the container, read by `notify.sh`;
`FACTORY_NTFY_SERVER` can stay a variable (a host name, no secret). The devcontainer's checks accept the mount and
refuse the variable coming back.

**Acceptance criteria (draft).**
AC1. `devcontainer up`'s output and `docker inspect` of the container hold no topic.
AC2. `notify.sh` reads the topic from the mounted file, and answers `{"sent":false,…}` naming the missing file when it
     is absent.
AC3. A check refuses `FACTORY_NTFY_TOPIC` in `containerEnv`; tests show both; the runbook's "Setup" 5 says where the
     file goes.

---

### 0-337. No review rule names how an event contract may change

**Type:** ci · **Priority:** Low · **Status:** Open. From the review of #0-133 (PR #732, architecture, round 1,
2026-12-03: its `ruleGap`).
**Autopilot:** human-only · **Risk:** high · **Complexity:** low · **Depends on:** —
**Touches:** factory (.ai/rules/review/architecture.md: owner-only)

**Problem.** ADR-0067 (accepted 2026-12-03) decides how a field is added to an `incidents.lifecycle` event: the
record's last component, nullable, filled by the producer, read by consumers with `hasNonNull` and a fallback for
older records (outbox rows, the topic, dead-letter replays). `.ai/rules/review/architecture.md` has no rule that names
it, so a reviewer can only point to the ADR (ARC-05), not block a change by a rule with its check: an added component
that is not last, a consumer reading it with `has(...)`/`get(...)` without a null check, or a consumer that
dead-letters a record because an added field is absent.

**Approach.** An ARC rule that cites ADR-0067, with its "Check:" line naming those three violations as blocking.

**Acceptance criteria (draft).**
AC1. `architecture.md` has the rule, citing ADR-0067, with a check and an example of each violation.
AC2. The rule's id is in the review procedure's rule list wherever the other ARC ids are listed.

---

### 0-342. Build, Test & Coverage builds the seven services one after another

**Type:** ci · **Priority:** Low · **Status:** Open. Measured 2026-12-03 (PR #738's run): `verify` takes ~321 s as
shared 58 s, then ingestion 30, incident 27, escalation 20, notification 41, postmortem 24, oncall 27, auth 94.
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** #0-341
**Touches:** ci (.github/workflows/ci.yml: owner-only)

**Problem.** The services depend on `shared` only, never on each other, yet Maven's reactor builds them one at a
time, on one of the runner's four cores. Every pull request that changes Java, and every push to `main` (the smoke
test waits for it), pays the sum instead of the longest.

**Approach (draft).** A parallel reactor (`./mvnw -T 4 verify`): `shared` first, then the seven at once. Expected
~150–200 s (shared + auth-service is 152 s, plus contention). To measure before trusting it, over several runs: memory
(several Spring contexts and Postgres/Kafka/Redis containers at once on a 16 GB runner), time-sensitive tests
(Awaitility) under load, interleaved logs, plugin thread safety. Not shards: each would be a required check of its own
(#0-339's reason).

**Acceptance criteria (draft).**
AC1. `verify` of all modules takes under 3.5 minutes on the runner, measured over at least three runs with no new
     flaky failure.
AC2. JaCoCo's per-module check and the changed-lines gate read the same reports as before.

---

### 0-352. An authenticated-only route admits every principal type

**Type:** design · **Priority:** Low · **Status:** Open. Split from #0-14 by its `/ready` (2026-12-04, the owner).
**Autopilot:** human-only · **Risk:** high · **Complexity:** high · **Depends on:** —
**Touches:** shared (security), all services (config), root (.ai/decisions/, README.md "Infrastructure Hardening")

**Problem.** #0-14's "Wider than oncall": a route that is only `authenticated()` accepts every principal type. Since
#0-11 a service token authenticates only in the service its `aud` names, but within that service it reaches every
`authenticated()`-only route, and a controller that dereferences `@AuthenticationPrincipal UserPrincipal` would fail
with a 500 instead of a 403 for a service caller (from code reading, not run; #0-15 states the same).

**Decide (an ADR).** Whether the shared chain denies `ServicePrincipal` by default and lets each service opt routes in,
or each route names its roles; then an inventory of the routes that dereference `UserPrincipal`, and one item per
service.

---

### 0-353. The record that the plugin's hooks are live is not tied to one call

**Track:** Factory – migracja kompromisowa
**Type:** ci · **Priority:** Low · **Status:** Open. From review round 2 of #0-346 (2026-12-04, security and architecture, non-blocking).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** #0-346 · **Follow-up of:** #0-346
**Touches:** factory (`plugins/autopilot/hooks/` (plugin-probe.sh, factory-ops-bash.sh, test-hooks.sh), `plugins/autopilot/scripts/` (_common.sh, plugin-live.sh, preflight.sh), `plugins/autopilot/tests/test-preflight.sh`: owner-only)

**Problem.** `.ai/runs/plugin-hooks-live` holds only a time, and two hooks write it: `plugin-probe.sh` for
`plugin-live.sh` and `factory-ops-bash.sh` for the preflight (ARC-02). Hooks run in parallel, so the probe can write it
for a call another guard refuses; the record then reads as live for up to 60 s (`plugin-live.sh`) or 120 s (the
preflight), and a session without the plugin's hooks started in that window would pass. It needs a session with live
hooks followed within two minutes by one without, so it is hardening, not an open path: since #0-346 the record is a
protected runtime path and a time from the future is refused.

**Acceptance criteria (draft).**
AC1. The record names the call it was written for (the hook's `tool_use_id`, or a nonce the script passes and the hook
     sees), and `plugin_hooks_live` accepts it only for that call; a record of another call is not live.
AC2. One hook writes it, for both scripts, or the ADR-0041 amendment says why two do.
AC3. `test-hooks.sh` and `test-preflight.sh` cover a record of another call and a record from the window above.

---

### 0-355. The verifier has no source for a claim about a dependency's own code

**Track:** Factory – migracja kompromisowa
**Type:** ci · **Priority:** Medium · **Status:** Open. From the live test of #0-346 step 4a.2a (#0-86, 2026-12-04, the owner).
Option B (a dependency's sources, no new network) moved to #0-415 (the owner, 2026-12-21), then to #0-418 (2026-12-22): what
is left here is A, the web sources, for what is not code (reference docs).
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-346 (step 4a.2b: the verifier's domains are `.factory/autopilot.json`'s, read from the base)
**Touches:** factory (`.factory/autopilot.json` `verifierDomains`, `.claude/settings.autopilot.json` `WebFetch(domain:…)`, `.devcontainer/init-firewall.sh` `ALLOWED_DOMAINS`, `.claude/agents/verifier.md`: owner-only; option B's files are #0-418's), docs (ADR-0037 amended or a new ADR, `docs/ai-factory.md`), root (README.md "Infrastructure Hardening")

**Problem.** #0-86 stopped BLOCKED twice (draft PR #753) on four claims about Spring Boot's own code
(`AutoConfigurationExcludeFilter`, `TestTypeExcludeFilter`, `AnnotatedClassFinder` and what a test did on main's code):
the reviewers cannot read a dependency's code, and the verifier's six sources (OSV, GitHub advisories, Maven Central
metadata, Tomcat's and Spring's security pages) are advisories and versions, not code or reference docs. The owner
settled each by hand (`javap` of the jars in `~/.m2`, a test run on main), so every such item costs a resume per round
and the owner's time, and a claim accepted unread is a hole. A backend product's claims are mostly of this kind
(Spring, Hibernate, Kafka, Flyway, Testcontainers, the JDK, Maven's plugins, a base image).

**Approach (to decide; FAC-S02: an allow-list entry is a host *and* path prefix nobody but its owner can write under,
https, no query string).**
- (A) More web sources, each pinned to the version the gate resolved (`dependency-tree-r<n>.txt`), as path prefixes:
  - Spring's sources at a tag, `github.com/spring-projects/<repo>/blob/` (spring-boot, spring-framework,
    spring-security, spring-kafka): github.com is open in the firewall and the settings already; a `blob/` path under the
    vendor's organisation holds only its tagged code (not `github.com/spring-projects/` whole: issues and pull requests
    are anyone's text).
  - Reference docs by version: `docs.spring.io/spring-boot/`, `docs.spring.io/spring-framework/reference/`;
    `docs.jboss.org/hibernate/orm/`; `kafka.apache.org/documentation/`; `documentation.red-gate.com/fd/` (Flyway);
    `java.testcontainers.org/`; `docs.oracle.com/en/java/javase/21/docs/api/` (the JDK); `www.postgresql.org/docs/16/`.
  - Maven: `maven.apache.org/surefire/`, `maven.apache.org/plugins/` (the plugins' parameters); Maven Central is there
    (`repo1.maven.org/maven2/`), but a `-sources.jar` is binary, which WebFetch cannot read.
  - Docker: `docs.docker.com/reference/` (the Dockerfile and Compose reference); the official images' definitions,
    `github.com/docker-library/official-images/blob/` and `github.com/docker-library/<image>/blob/` (what a tag such as
    `postgres:16-alpine` is built from). Docker Hub's pages are rendered by script and its API pages by query string:
    neither fits.
  Every new host is a new egress: `init-firewall.sh` opens it for every process of the container, by IP (FAC-S02), so
  each is a decision of its own; a docs host can carry data in a path to its own logs only.
- (B) No network (moved to #0-418, 2026-12-22, where the local repository is measured to hold no `-sources.jar`, so the
  sources are downloaded): the gate (or a profile script) copies the sources of the classes a claim names, from the resolved
  version's `-sources.jar` in the local Maven repository (or `javap -p` output where none is published), into
  `.ai/runs/`, where the verifier's read scope already reaches (a new `--name` pattern). Exact to the resolved version,
  no new egress, but a step of the gate that has to know the claimed classes (the reviewers name them in `unverified`, or
  the verifier asks for them in a second step), and stack-specific (the spring-boot profile's).
- (C) Both: B for a dependency's own code, A for reference docs that are not code (a Dockerfile instruction, a JDK
  contract, a Maven plugin's parameter).

**Acceptance criteria (draft).**
AC1. The three claims about Spring Boot's code of #0-86's two runs (`ver-9c34e863`, `ver-ea96cf8d`, `ver-7f620d0c`;
     `ver-b9a7449d` was about a test run on main's code, a gate's matter) are answered `verified` with a source and a
     quote, by the verifier, in a replay on their claims.
AC2. Every new source is version-pinned (a tag, a version path, or the resolved artifact), and the verifier's definition
     says to use the version of the gate's `dependency-tree`.
AC3. A new web prefix is in `verifierDomains`, the settings' `WebFetch(domain:…)` and the firewall, and
     `check-web-access.sh` passes; no prefix lets anyone but the vendor write under it (no issues, pull requests,
     comments, gists or user content), and the README "Infrastructure Hardening" names each new egress.
AC4. (Moved with option B to #0-415 AC3, 2026-12-21, then to #0-418, 2026-12-22.)

---

### 0-357. `profile-hook.sh` resolves the profile itself, and a profile hook's name has three rules

**Track:** Factory – migracja kompromisowa
**Type:** tech-debt · **Priority:** Low · **Status:** Open. From review rounds 1 and 2 of #0-346 step 4a.2b (architecture, ARC-02; the owner, 2026-12-04: to the backlog).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** factory (`plugins/autopilot/hooks/profile-hook.sh`, `plugins/autopilot/scripts/_config.sh` `profile_load`, `plugins/autopilot/schemas/profile.schema.json`, `plugins/autopilot/checks/check-hook-entries.rb`, `plugins/autopilot/hooks/test-hooks.sh`, `plugins/autopilot/checks/test-hook-entries.sh`)

**Problem.** `profile-hook.sh` finds the profile's directory and checks its `profile.json` itself, which `_config.sh`'s
`profile_load` already does (it needs `FACTORY_SCRIPTS_DIR`, which a hook does not set). The rule for a profile hook's
file name is written three times, differently: `profile.schema.json` (`^[a-z0-9][a-z0-9.-]*\.sh$`, `uniqueItems`),
`profile-hook.sh`'s `case` (no `/`, no leading `.`, no `..`; no `.sh`), and `check-hook-entries.rb`
(`\A[a-z0-9][a-z0-9.-]*\z`, no `..`; no `.sh`, no uniqueness). `check-autopilot-config.sh` only admits the `hooks`
key, so the schema's `.sh` and uniqueness are enforced by nothing.

**Acceptance criteria (draft).**
AC1. `profile-hook.sh` resolves the profile through one function of `_config.sh` shared with `profile_load` (a
     `profile_dir <plugin dir>` both call), and its fail-closed cases in `test-hooks.sh` still pass.
AC2. One rule for a hook's name, the schema's (a `.sh` file name, no `..`, unique per kind), held by
     `check-hook-entries.rb` and by `profile-hook.sh`; `test-hook-entries.sh` fails a name without `.sh` and a name
     repeated in one kind.

---

### 0-358. No check refuses a `verifierDomains` entry that is a whole host

**Track:** Factory – migracja kompromisowa
**Type:** security · **Priority:** Low · **Status:** Open. From review rounds 1 and 2 of #0-346 step 4a.2b (security, FAC-S02 and its rule gap; the owner, 2026-12-04: to the backlog).
**Autopilot:** human-only · **Risk:** high · **Complexity:** low · **Depends on:** —
**Touches:** factory (`plugins/autopilot/scripts/_config.sh` `CONFIG_CHECK_JQ`, `plugins/autopilot/schemas/autopilot.schema.json`, `.github/scripts/check-web-access.sh`, `.github/scripts/test-check-autopilot-config.sh`, `.github/scripts/test-web-access.sh`)

**Problem.** FAC-S02 says an allow-list entry is a host and a path prefix, never a whole host. Since step 4a.2b the
verifier's list is `.factory/autopilot.json`'s `verifierDomains`, read by `webfetch-allowlist.sh` from the base, and
`config_load`'s validator (`^[a-z0-9.-]+\.[a-z]+/`) is the only programmatic gate between the list and the hook: it
accepts `github.com/`, and `check-web-access.sh` does not refuse it either. The six entries today are path prefixes;
the rule is held by review alone. `.factory/` is Owner-only, so only the owner's own PR could add such an entry.

**Acceptance criteria (draft).**
AC1. `config_load` refuses a `verifierDomains` entry with nothing after the host's `/` (and the schema's pattern says
     the same); `test-check-autopilot-config.sh` has the case.
AC2. `check-web-access.sh` fails on such an entry too, with a case in `test-web-access.sh`.

---

### 0-359. The profile's hook list is read from the working tree at every call, with no integrity check

**Track:** Factory – migracja kompromisowa
**Type:** security · **Priority:** Low · **Status:** Open. From review rounds 1 and 2 of #0-346 step 4a.2b (security, FAC-S03; the owner, 2026-12-04: to the backlog).
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** — · **Related:** #0-116
**Touches:** factory (`plugins/autopilot/hooks/profile-hook.sh`, `plugins/autopilot/hooks/_lib.sh` `factory_scripts_intact`, `plugins/autopilot/hooks/test-hooks.sh`)

**Problem.** `profile-hook.sh` reads the profile's name from the base, but its `profile.json` (which hooks run) and the
hooks themselves from the plugin's directory in the working tree, at every call: emptying `hooks` in `profile.json`
switches `guard-maven.sh` and `guard-migrations.sh` off at once. `plugins/` is Owner-only and the autopilot's denies and
guards keep its agents from writing there, the same trust as `hooks.json` and the core's hooks; the known way past them
is code run through `./mvnw` (#0-116). `factory_scripts_intact` compares `plugins/` with the base, but only where a
factory script runs, not in a hook's call.

**Approach (to decide).**
- (A) In the autopilot's session, `profile-hook.sh` refuses when `plugins/` differs from the base
  (`factory_scripts_intact`), at the cost of a `git diff` per call.
- (B) It reads `profile.json` from the base too (`git show`), and refuses when the working tree's hooks differ from the
  base's.
- (C) Leave it to #0-116's sandbox (`denyWrite` on `plugins/`), which binds what `./mvnw` runs too.

**Acceptance criteria (draft).**
AC1. In the autopilot's session, a `profile.json` or a profile hook changed in the working tree after the run's base
     refuses the call (or the approach chosen records why it need not), with a case in `test-hooks.sh`.
AC2. The owner's session is unchanged: it runs the working tree's plugin, as for every hook.

---

### 0-363. An agent can commit past the pre-commit hook with a form of --no-verify the guard does not read

**Type:** security · **Priority:** Medium · **Status:** Blocked — superseded by #0-396 (2026-12-13, its AC5 and AC6); was Open. From
the security review of #0-156 (round 1, non-blocking and ruleGap; the owner, 2026-12-05: to the backlog).
**Autopilot:** human-only · **Risk:** high · **Complexity:** low · **Depends on:** #0-156
**Touches:** factory (`plugins/autopilot/hooks/guard-tests.sh`, `plugins/autopilot/hooks/test-hooks.sh`, `.ai/rules/review/factory.md`: owner-only)

**Problem.** Since #0-156 the devcontainer's pre-commit hook is the primary control against a secret in an agent's
commit, and `guard-tests.sh` is what keeps agents from skipping it: it refuses `git commit --no-verify` and a separate
`-n`. It does not read combined short flags (`git commit -anm x`) or an abbreviation git accepts (`--no-veri`), and
both match the allow rule `Bash(git commit *)`. The test gate and the push guard still catch such a commit, but as a
stop for the owner instead of a fix by the implementer. Also, no review rule names git configuration that makes a
repository's content executable (`core.hooksPath`, `core.fsmonitor`, `include.path`, filter and diff drivers) set at
system or global level in the devcontainer: #0-156's round-1 finding sec-a7d2 rested on FAC-S01's general wording.

**Approach (to decide).** Parse `git commit`'s options as git does (short flags combined, unique long-option prefixes)
and refuse any that means `--no-verify`, or allow only a closed form of `git commit` for the implementers as the
architect's is (`readonly-bash.sh --architect`). A FAC-S rule for executable git configuration in the image.

**Acceptance criteria (draft).**
AC1. `git commit -anm x`, `git commit --no-veri -m x` and every other spelling of skipping the hooks are refused in
     the autopilot's session; cases in `test-hooks.sh`.
AC2. `factory.md` holds a rule naming git configuration that runs repository content, which a reviewer can cite.

---

### 0-364. The gate's secret scan runs the working tree's script and leaves no record in the gate's artifact

**Type:** ci · **Priority:** Low · **Status:** Blocked — superseded by #0-395 (2026-12-13, its AC2 and AC7); was Open. From
the review of #0-156 (round 1: security and architecture, non-blocking; the owner, 2026-12-05: to the backlog).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** #0-156
**Touches:** factory (`plugins/autopilot/scripts/run-tests.sh`, `plugins/autopilot/hooks/guard-git-push.sh`, `.github/scripts/secret-scan-local.sh`, their tests: owner-only)

**Problem.** The test gate and the push guard run `.factory/autopilot.json`'s `secretScan.command`
(`.github/scripts/secret-scan-local.sh`, which runs `secret-scan.sh` and reads `ci.yml`) from the clone's working tree.
Unlike `plugins/`, those files are not compared with the base (`factory_scripts_intact`) nor in `adapter.json`'s
`trustedPaths`: their integrity rests on the write denies, the shell guard and the path gate. The scanner comes from
`$BETTERLEAKS` or PATH, so an agent's environment could choose it if an allow rule ever admitted an env-prefixed call.
And the gate's artifact (`gate-r<round>.json`) does not say whether the scan ran or what it found: a reviewer cannot
tell from it (in the autopilot a scan that cannot run stops the gate, so only the record is missing).

**Approach (to decide).** Run the scan from the base's blobs (as the dispatcher's trusted paths are), or check the
three files against the base as `factory_scripts_intact` does; take the scanner from a fixed path in the container;
record `secretScan: {ran, range, findings}` in the artifact (`factory`'s artifact contract permitting).

**Acceptance criteria (draft).**
AC1. A branch that changes `secret-scan-local.sh` or `secret-scan.sh` cannot change what the gate or the push guard runs.
AC2. The gate's artifact says whether the secret scan ran, on which range, and with what result.

---

### 0-365. The owner's Claude Code on the host updates itself away from the pin

**Track:** Factory – migracja kompromisowa
**Type:** ci · **Priority:** Medium · **Status:** Open. From spike 4b.0 of #0-347 (2026-12-04, the owner's question).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** — · **Related:** #0-322
**Touches:** docs (README "Step 2" or `docs/ai-factory.md` "Pinned versions", ADR-0065), possibly `plugins/autopilot/scripts/plugin-live.sh` and the skills' entry check, `.claude/settings.json` (owner-only)

**Problem.** Claude Code is pinned for the autopilot (`.devcontainer/claude-code.pin`, ADR-0065): the image sets
`DISABLE_AUTOUPDATER=1` and `DISABLE_UPDATES=1`, and the preflight refuses any other version. The owner's own sessions
on the host are not: Claude Code there updates itself, often daily (2.1.337 on 2026-12-04, against the pin's 2.1.328).
Two consequences:
- The plugin's hooks guard the owner's sessions too (`/review`, `/ready`, `/plan-backlog`, `/accept`, the guards of
  the owner's own calls), and a release that changes what a hook receives (`agent_type`, `permission_mode`) changes them
  first on the host, unseen: `plugin-live.sh` catches hooks that do not run at all, not one that runs on other input.
- The spikes that decide a step's design were run on the host (spike 1 on 2.1.336, 4a.0 and 4a.2.0 on 2.1.336, 4b.0
  on 2.1.337), never on the pin the autopilot runs; only the live tests ran on the pin.

**Approach (to decide).**
- (A) The host on the pin too: updates off on the host (`DISABLE_AUTOUPDATER` and `DISABLE_UPDATES`, as the image),
  the pinned version installed there by the same `install-claude-code.sh` or `claude install <version>`, and a bump
  moves both (#0-322 makes it one command).
- (B) The factory's skills run only in the devcontainer: `plugin-live.sh` (or each skill's entry) refuses a Claude Code
  other than the pin's, so `/review` on the host stops with the reason.
- (C) Both: A for daily work, B as the check that holds it.

A rule either way: a spike that decides a design runs in the devcontainer, on the pin (`plugin.md`).

**Acceptance criteria (draft).**
AC1. A factory skill started on a Claude Code other than the pin's either does not happen (A) or stops with the
     reason (B), with a test of the check.
AC2. `docs/ai-factory.md` "Pinned versions" says how the host is kept on the pin and that design spikes run on it.

---

### 0-366. `/review`'s pre-read of someone else's branch names its paths by hand

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Medium · **Status:** Open. From review round 1 of #0-347 (2026-12-05, arc-4b21's rule gap).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** — · **Related:** #0-165, #0-347
**Touches:** `.claude/skills/review/SKILL.md`, `.github/scripts/` (a check and its test), `.github/workflows/ci.yml` (owner-only), ADR-0042

**Problem.** Before `/review` of a branch the owner did not write, the owner reads what it changes in the files that
steer the session (ADR-0042 decision 3): `git diff --stat refs/remotes/origin/main...<branch> -- .claude/ plugins/
CLAUDE.md .ai/context/`. The list is written by hand. #0-346 and #0-347 moved the hooks and every agent definition,
the reviewers and the verifier among them, to `plugins/autopilot/`, which Claude Code reads live from the working tree
(a directory marketplace), and the list kept naming `.claude/` only until round 1 of #0-347's review caught it. No
check ties the list to where Claude Code loads agents, skills, hooks and instructions from, so the next move of one
of them leaves it stale again, unseen.

**Approach (to decide).**
- (A) A check in Factory guards: the paths of the pre-read command cover every directory the session loads from:
  `.claude/`, each marketplace `source` of `.claude/settings.json` (`plugins/` today) and every `CLAUDE.md` / `AGENTS.md`;
  and whether code the clone runs on its own belongs there too (`.githooks/`, run on commit and push in the
  devcontainer since #0-156; review round 4 of #0-347).
- (B) The list lives once, in a file the skill and ADR-0042 point to, and the check reads it from there.

**Acceptance criteria (draft).**
AC1. A change that adds a place Claude Code loads from (a marketplace path, a plugin's directory) and leaves the
     pre-read command without it fails Factory guards, with a test of the check.
AC2. ADR-0042 names the check as what holds decision 3's list.

---

### 0-368. The gate does not render the k8s manifests a change touches, so claims about them go unsettled

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Medium · **Status:** Open. From the owner's decision on #0-367 (2026-12-05: the verifier
gets more evidence produced by trusted code, not more powers).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium · **Depends on:** —
**Touches:** factory (`plugins/autopilot/profiles/spring-boot/` or the core's `run-tests.sh`, the gate's artifact, the verifier's read scope, their tests: owner-only)

**First, whether it is needed (the owner, 2026-12-13).** Its analysis starts with one question: does the new product deploy
to Kubernetes? If it does not, the item is deferred, with the reason written here.

**Problem.** The verifier reads only the test gate's artifact (ADR-0037), and the artifact holds no rendered manifest.
#0-73's run stopped on four claims about what `kubectl kustomize` renders for the changed overlays (all true; the owner
rendered them by hand). Since #0-367 such a claim no longer stops the run, but it reaches the owner unsettled.

**Approach (to decide).** When a change touches `k8s/`, the gate renders each overlay the change reaches (`kubectl
kustomize`, CI's version, as `validate-k8s-manifests` does) into `.ai/runs/<item>/k8s-<overlay>-r<round>.yaml`, names the
files in the artifact, and the verifier's read scope gains them. The render is code of the base, run on the branch's
manifests: it reads, it runs nothing of the branch.

**Acceptance criteria (draft).**
AC1. A run whose change touches a k8s overlay has that overlay's rendered manifests in its artifact, readable by the verifier.
AC2. A claim about a rendered field of a touched overlay is answered `verified` or `refuted`, with the file as its source.

---

### 0-371. A `SAFE_PREFIXES` entry that no allow rule uses stays as a stale reason

**Type:** ci · **Priority:** Low · **Status:** Open. From the review of #0-347 step 4b.2 (PR #764; architecture, rule gap, rounds 1 and 2).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** factory (`plugins/autopilot/checks/check-agent-commands.rb`, `plugins/autopilot/checks/test-agent-commands.sh`: owner-only)

**Problem.** `check-agent-commands.rb` holds every `Bash(...)` allow rule of the two settings files, and of the
`allowed-tools` of every skill an autopilot agent preloads, to a prefix of `SAFE_PREFIXES` (each with why it removes
or moves no path it does not name) or to an entry of `EXEMPT_RULES` with its reason (backlog #0-235). A stale
exemption already fails (`EXEMPT_RULES names …, which no allow rule holds`); a stale prefix does not. When the allow
rule a prefix stood for goes away, the prefix and its reason stay: the record says a program is allowed, and why,
after nothing allows it, and the next rule that happens to start with it passes on a reason written for another
program. Found in #0-347 step 4b.2: the entry `plugins/autopilot/scripts/wait-merge.sh` outlived the rule
`Bash(.claude/scripts/wait-merge.sh *)` (its comment still said `.claude/`); the review caught it, no check did.

**Approach.** As for `EXEMPT_RULES`: after the rules are collected, fail on every `SAFE_PREFIXES` key that no
collected `Bash(...)` rule starts with, naming it. A prefix kept on purpose for a rule that is not there yet is not a
case: the rule comes in the same change.

**Acceptance criteria (draft).**
AC1. `check-agent-commands.rb` fails, naming the prefix, when a `SAFE_PREFIXES` key is the prefix of no `Bash(...)` allow rule it reads, with a test in `test-agent-commands.sh` (a prefix with no rule fails; the same prefix with its rule passes).
AC2. The check passes on `main` as it is (any stale prefix it finds is removed in the same change, with why in the commit).

---

### 0-373. `factory.md` has no rule for an agent's instruction in an agent-editable file, or a hook's copy of a configured value

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Medium · **Status:** Open. From the rule gaps of review rounds 1 and 2 of #0-348 step 4c.1
(2026-12-05, security and architecture).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** — · **Follow-up of:** #0-348
**Touches:** factory (`.ai/rules/review/factory.md`, `.github/scripts/check-rule-claims.rb` if a rule gets a label, their tests: owner-only)

**Problem.** Two kinds of drift the review rules do not name, both met in #0-348:
1. **An instruction an agent follows, in a file an agent may write.** 4c.1 moved how to run a test from the Owner-only
   `implementer.md` to `CLAUDE.md`'s `agent-editable` "Commands" block, which an autopilot branch may change and
   `changed-paths.sh` does not compare. Round 1 caught the prohibitions moving there too (they went back to
   `.ai/rules/implementation.md`); the rest stays there by the owner's D2, the test form included: an implementer
   could drop `-am` from it on its branch, seen only in the owner's review of the PR (an independent review of 4c.1). No FAC rule says which instructions may live
   in an agent-editable block, so a reviewer finds such a move only by chance.
2. **A hook's own copy of a value the configuration names.** `_lib.sh`'s `GH_LABELS_ALLOWED` holds this product's labels
   while the shipper now takes `.factory/autopilot.json`'s (#0-372 AC4 fixes this one); the base-branch pattern is in
   the workflow, `_config.sh` and the schema. Nothing compares them, and FAC-A01 ("one list per control") is read for
   lists, not for a value a hook hard-codes.

**Acceptance criteria (draft).**
AC1. `factory.md` has a rule (an `FAC-S` or `FAC-A` id) that an instruction limiting what an agent may run or change
     lives in an Owner-only file, never only in an `agent-editable` block, with what an agent-editable block may hold
     (command forms, paths).
AC2. `factory.md` has a rule that a value the product's configuration names is read from it by every guard and script,
     or compared with it by a check, never held as a second copy unchecked.
AC3. Each rule names how it is held ("Enforced by" a check, or "Backed by" review), as `check-rule-claims.rb` requires.
AC4. `factory.md` has a rule for a new GitHub App or a new bypass actor of a ruleset: the fewest permissions and refs that
     do the work, and where its key lies and what it can still reach listed in README "Infrastructure Hardening" (the
     security review of #0-330, its rule gap, 2026-12-13).
AC5. `factory.md` names ADR-0034's rule that an empty answer from an app's token proves nothing (#0-330), and the
     preflight's read of the base branch's CI follows it: it shows it can see the workflow's runs (e.g. counts them on
     any branch) before it takes "none" for "no run yet" (review round 4 of `factory` PR #43, architecture, ARC-05).
AC6. `factory.md` has a rule that a script of `factory`'s kept in a product, made after it rather than copied byte for
     byte, is compared by a check (`check-factory-copies.rb`) or named as a hand copy where it lives: the product's
     `.devcontainer/gh-app-token.sh` and `git-credential-app-token.sh` are such copies (review round 1 of #0-330's third
     pull request, architecture, its rule gap). The two lists of secret paths kept in the plugin are #0-211's.
AC7. `factory.md` says that a check over host paths (the product's devcontainer mounts: `check-autopilot-config.sh` rule
     6) holds them to an allow list of exact texts, not a list of refused forms: a deny list of paths was got past by
     `..`, a variable, letter case, `/.`, `//`, upper-case keys and an unread `workspaceMount` in the reviews of
     #0-330's third pull request (round 2, security, its rule gap; the independent review). And such a check reads
     every key of `devcontainer.json` that reaches the host or the container, as an allow list of keys:
     `privileged`, `capAdd`, `securityOpt`, `initializeCommand` (it runs on the host), `features`, `build.context`,
     `${localEnv:…}` in `containerEnv` and `build.args`; `check-autopilot-config.sh` rule 6 reads only the mounts,
     `workspaceMount` and `runArgs` (round 4, security, finding 2 and its rule gap).

---

### 0-374. The review panel does not try to get past a new check, nor compare a moved rule with its source

**Track:** Factory – migracja kompromisowa
**Type:** ci · **Priority:** Medium · **Status:** Open. From #0-348 step 4c.1 (2026-12-05): two rounds of
`/autopilot:review 1267` (four reviewers each) passed it; an independent review by a second session then found what
they had not.
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium · **Depends on:** #0-377 (judged again after its first uses) · **Follow-up of:** #0-348 · **Order:** `.ai/plan/queue.md` (the factory's plan, backlog #0-402)
**Touches:** factory (`.ai/rules/review/general.md`, `.ai/rules/review/factory.md`, `plugins/autopilot/skills/review-procedure/SKILL.md`, their tests: owner-only)

**Problem.** The panel judges a change against its rules, and reads code it cannot run (no Ruby, no shell). Two kinds
of defect passed it, each in the case below:
1. **A new check that is not tight.** `check-plugin-neutral.rb` honoured a command-list marker in any file, so prose
   wrapped in markers in a skill hid the stack from it; a list never closed exempted the rest of the file; its words
   were matched in one case only and missed `dependency:tree`, `ddl-auto`, `-pl`; its description claimed a history
   exemption the code did not make. It passed on the tree with eight names of the stack left in it: a false green on
   the item's own criterion (AC1). No reviewer tried an input that should fail it, nor searched the tree in another
   case than the check's.
2. **A rule moved, its meaning changed.** `implementer.md`'s unconditional ban on a new build dependency became a
   pointer to `.ai/rules/implementation.md`, whose ban holds "without the item asking for it": the move made it
   conditional, against the item's AC5. Security saw the prohibitions move, not that their text differed.

The rules ask for a test of each behaviour (GEN-01) and for a weaker layer to be named (FAC-A05), but not for a check's
test to try to get past it, nor for the old and the new text of a moved rule to be compared.

**Acceptance criteria (draft).**
AC1. A review rule (general or factory): a change that adds or changes a check names the inputs that should get past
     it (a marker or exemption out of place, another case or spelling, an unclosed block, the check's own description
     against its code), and each has a failing case in the check's test; a reviewer who finds one without a case
     raises it as blocking.
AC2. A review rule: a change that moves a rule, a prohibition or an instruction (to another file, or behind a pointer)
     quotes the old text and the new one; a reviewer compares them and raises any change of meaning as blocking unless
     the item asks for it.
AC3. `review-procedure` tells the reviewers to search the tree for what a new check refuses in more than the check's
     own spelling, when the check runs on the tree.
AC4. A replay of #0-348 4c.1's round 1 under the new rules finds the conditional ban (AC2) and at least the marker and
     case gaps (AC1).

**A third case (review round 1 of #0-348 step 4c.2, architecture's rule gap).** Moving a file leaves its readers'
paths behind where no check reads them: the moved `_common.md` still told reviewers to read it from the old
directory, `seed-scan.sh`'s exemption for the rules read from main named only the old one, three agent definitions
pointed at the old place, and a first wording of `ready.md` point 3 was narrower than the text it replaced. AC2 covers
the last; a rule for the first three (a moved file's readers are found with a search of its old path, in every case
and in prose, and each named in the change) belongs here too.
AC5. FAC-S01 says how the rule of two applies to a subagent a skill starts in the owner's session, with no guard of
     the plugin: whether the owner's own change lifts its first part (text someone else controls), as ADR-0076 decides
     for `/autopilot:challenge` (the security review of #0-377, its rule gap).

**A fourth case (#0-335, #0-201, profitbuild/factory#46).** A parser behind a gate that decides whether an item may
start (`_backlog.sh`, read by `check-queue.sh` and `next-item.sh`) is a check in AC1's sense: it took four review
rounds, and the fix of round 2's findings opened a new hole (a field line joined to Touches with ` · ` cut it, dropping
a protected path or a Depends on), found in round 3 only because two reviewers tried inputs against the parser by
hand, and fixed in a fourth commit with its own case. AC1's rule
names such a parser too: each odd form it reads (a wrapped line, another field's line under a field, a separator inside
a value) falls on the refusing side, with a case in its test.

---

### 0-375. The gate runs no test of the factory, so a factory change reaches the panel and the verifier unproven

**Type:** ci · **Priority:** Low · **Status:** Open. From #0-348 step 4c.1 (2026-12-05): the verifier answered
"unverifiable" in all four rounds, the gate having said "no Maven module changed: nothing to build" while the change's
Node, Ruby and shell tests never reached its artifact. Lowered 2026-12-07 by the owner: the factory is built only in
interactive sessions, and the autopilot never takes a factory item (`.ai/rules/protected-paths.md`), so the gap is left
only in `/autopilot:review` run by hand on a factory change, where the session and CI run these tests and
`/autopilot:challenge` (#0-377) hands them to a second session that can run them. There the panel's gate and the
verifier still see `tests: {}`, so a claim "this script passes" reaches the owner as a decision until #0-377 is used.
No longer a dependency of #0-376. A product of another stack needs a gate of its own: #0-333.
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium · **Depends on:** — · **Related:** #0-364, #0-368 (the same class: what the gate does not run, no reviewer can settle), #0-377, #0-333
**Touches:** factory (`plugins/autopilot/scripts/run-tests.sh`, the gate's artifact and its schema, `plugins/autopilot/agents/verifier.md`, their tests: owner-only)

**Problem.** `run-tests.sh` builds Maven modules only. A change to `plugins/`, `.github/scripts/` or `.claude/` gives
an artifact with `tests: {}`, and its own test scripts (`test-*.sh`, `.mjs`, the `check-*.rb` a step runs) run only
in CI, after the PR exists. The reviewers are read-only with no interpreter and the verifier reads only the artifact,
so every "this test passes" goes unsettled and, since #0-367, reaches the owner as a decision. In 4c.1 the author ran
them by hand and the owner had to take his word.

**Approach (to decide).** When the change touches the factory's paths, the gate also runs the steps of Factory guards
and Lint Workflows that CI runs for them (CI's own `run:` lines, as `ci-local-steps.rb` reads them), offline, on the
pinned Ruby and Node, and records each step's name, exit code and last lines in the artifact (`factoryTests`); the
verifier reads them as it reads the Maven counts.

**Acceptance criteria (draft).**
AC1. A change to a factory path makes the gate run the CI steps that test it; the artifact holds each one's name, exit
     code and summary. A change with neither factory nor Maven paths still runs nothing.
AC2. A failing factory test makes the gate `fixable`, as a failing Maven test does.
AC3. The verifier settles "`<script>` passes" from the artifact, with a test.
AC4. A step that needs a token or the network is skipped and named as skipped, never counted as passed.

---

### 0-376. The panel has no reviewer whose task is to get past the change

**Track:** Factory – migracja kompromisowa
**Type:** ci · **Priority:** Medium · **Status:** Open. From #0-348 step 4c.1 (2026-12-05): three rounds of the panel
passed it; a second session, told to find what the panel missed and able to run the check, then found a check that was
not tight and a ban made conditional (#0-374). Reframed 2026-12-07 by the owner: the autopilot works only on the product
(the factory's paths are protected, so its items never reach it), so the challenger reviews product changes.
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium · **Depends on:** — · **Related:** #0-377 (the same task, interactive), #0-374 (the rules), #0-259 (a model of another family: another axis, measured by the same benchmark), #0-333 (a frontend's gate: its evidence for a frontend change) · **Order:** `.ai/plan/queue.md` (the factory's plan, backlog #0-402)
**Touches:** factory (`plugins/autopilot/agents/` a new `review-challenger.md`, `plugins/autopilot/workflows/backlog-autopilot.js`, `plugins/autopilot/hooks/hooks.json` and its read-only guard, `plugins/autopilot/skills/review/SKILL.md`, the workflow's tests, an ADR: owner-only)

**Problem.** Every reviewer of the panel checks one dimension against its rule list. None reads the whole change to
break it: an input the change should refuse and does not, an acceptance criterion its code does not meet, one tenant's
data reaching another, a description its code does not do, a claim about the tree a case-insensitive search refutes.
Seen first on the factory (#0-348 4c.1: three panel rounds passed what a second session then found); once the factory
builds products unattended, nobody looks again before the owner. The second session's edge was not a fresh context
(every subagent has one) but its task and what it could run.

**Also (the reviews of profitbuild/factory#44, 2026-12-14).** A dimension that has approved is asked again only when the
verifier refutes a claim it raised, or after an acceptance fix; so a second migration that a review fix adds is read by
security, general and the reviewers that blocked, not by `migration`. Settle here whether the challenger covers it or the
dimension is asked again.

**Approach (to decide).** One more agent after the panel approves and before acceptance, `autopilot:review-challenger`:
a fresh context, the whole diff, the item's acceptance criteria and the gate's artifact (the product's test results), a
brief to find what the panel missed; read-only; its model chosen in its definition (Opus by default, Fable to measure);
it answers the panel's verdict JSON, and its blocking findings go through the same fix loop. What it cannot run, it
states as a test case (the test class, the input, the expected result) the fix round's implementer adds, so the gate's
next run settles it. Its brief is #0-377's, read from the same file, not a second text to keep in step (the owner,
2026-12-07). As built by #0-377, that file is the interactive brief (a worktree, the change's tests run, a
list of findings); this agent splits its core (find what the panel missed, try to get past every check) into a part
both read, and keeps its own answer (the verdict JSON, the test cases of AC5) apart (the review of #0-377,
architecture). In `/autopilot:review` a digit of its own (8).

**Acceptance criteria (draft).**
AC1. The workflow runs it once per item after the panel approves; its blocking findings reach the fix round like a
     dimension's, with tests of a clean answer and a blocking one.
AC2. It is read-only (the reviewers' guard), and its answer is the typed verdict, recorded in the PR.
AC3. A replay of a merged product change with a known escape (a defect found after the panel approved it, or one
     planted by `/autopilot:seed-bugs`) gives it the finding, or the item records why not.
AC4. An ADR: why a challenger beside the dimensions, and how the audit counts its findings.
AC5. A finding may carry a test case (class, input, expected result); a blocking one reaches the implementer, who adds
     that test in the same fix round, and the gate's result settles it. Tests: a test case that fails (blocking, fixed)
     and one that passes (recorded as refuted).

---

### 0-381. The rest of #0-379: incident-service's `IncidentWebSocketController` tests

**Type:** tech-debt · **Priority:** Low · **Status:** Open. Split out of #0-379 by its `/ready` (2026-12-07).
**Follow-up of:** #0-379

**Problem.** incident-service's `IncidentWebSocketController`: 5/30 lines (17%), 0/8 branches (figures of 2026-12-05,
#0-246).

**Approach.** As #0-246: measure again first. Its STOMP session and tenant checks are read first (likely Complexity
medium, and close to the tenant-isolation control: weigh `ready.md` point 3; it may be `Risk: high`, or not autopilot
work).

---

### 0-382. auth-service's `SlackWorkspace` Javadoc names the wrong reason for its `@Version`

**Type:** docs · **Priority:** Low · **Status:** Open. Split out of #0-379 by its `/ready` (2026-12-07); found in the
`/review` of `/ready #0-25` (2026-11-14).
**Autopilot:** not-ready · **Depends on:** —
**Follow-up of:** #0-379

**Problem.** `SlackWorkspace`'s Javadoc (`auth-service/.../domain/SlackWorkspace.java:36-38`) says "backlog #0-25 exists
only because `NotificationQueueEntry` skipped [`@Version`] on a mutable entity". #0-25 decided state-guarded conditional
UPDATEs instead, not `@Version`. The comment should say the class carries `@Version` as a row several places change over
time, and point to the criterion in `.ai/context/architecture.md` (#0-25 AC5). The same words in
`V17__create_slack_workspaces.sql` stay: a migration on `main` is never edited.

**Approach.** Not an item of its own for the autopilot: a comment alone has no test (`ready.md` point 1). Fixed with the
next change of `SlackWorkspace`, whichever item makes it, which names #0-382 in its Touches; or by the owner by hand.

---

### 0-383. Items of some size reach the autopilot without an architectural direction the owner saw

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Medium · **Status:** Open. The owner's question during `/ready #0-379` (2026-12-07).
**Autopilot:** human-only · **Depends on:** —
**Touches:** factory (`plugins/autopilot/agents/ready-checker.md`, `plugins/autopilot/rules/ready.md`, `plugins/autopilot/agents/architect.md`, the plugin's README: owner-only)

**Problem.** The design of an item is decided by `autopilot:architect`, inside the unattended run: it reads the item,
`.ai/context/architecture.md`, the ADRs and README "Design Decisions", works through CLAUDE.md "Working style" steps
1-5 and plans; the owner sees the direction it chose only in the PR, after the implementation. For an item of
`Complexity: medium` or `high`, a direction that misses the owner's intent costs a whole run. And the plugin knows where
this product keeps its architectural principles only from this product's text: a second product (step 6, #0-350), a
monolith say, needs one named place for its own style, or the architect may plan the microservice way.

**Approach (the owner's question, answered 2026-12-07; to decide at its `/ready` or its analysis).** No new agent or
stage (CLAUDE.md "Simple systems": the architect and `review-architecture` already judge this). Two changes:
- at `/autopilot:ready`, for `Complexity: medium` or `high`, the ready-checker drafts a short **Approach** (which existing
  mechanism, which service, what to avoid, against the product's architecture file, the ADRs and "Simple systems"); the
  owner confirms it in the item, and the architect follows it rather than choosing anew (stopping BLOCKED where the code
  says it cannot hold);
- the plugin's README (#0-349 step 5b) names where a product writes its architectural style and principles
  (`.ai/context/architecture.md`, or what its `CLAUDE.md` names), which the ready-checker and the architect read.

**Acceptance criteria (draft).**
AC1. `ready.md` and the ready-checker's definition ask for an Approach for `Complexity: medium` or `high`, and an item
without one is not ready.
AC2. The architect's definition says a confirmed Approach is followed, and a departure from it stops the item.
AC3. The plugin's README names the place of a product's architectural principles.

**Seen in the pipeline audit of 2026-12-08** (`.ai/audit/2026-12-08-pipeline.md`): the ready stage again introduced most
cases (3 of 4), which meets #0-121's trigger for a ready-stage analyst; this item is the owner's answer instead
(R-2026-12-08-pipeline-01, owner note).

---

### 0-386. No seeded pattern measures architecture, migration, k8s or docs on the changes the autopilot ships

**Track:** Factory – pomiary i audyt
**Type:** ci · **Priority:** Low · **Status:** Open. From the reviewers' audit of 2026-12-08 (R-2026-12-08-08); the owner
accepted it as an item only: the patterns are added and run later, not in this cycle.
**Autopilot:** human-only · **Risk:** low · **Complexity:** medium · **Depends on:** —

**Problem.** The autopilot ships changes on rules no seeded or clean pattern measures, and no seeded or clean run
happened in the period (2026-11-11's Observation 10, still open): architecture approved #749 (ARC-23/26), #645
(ARC-29) and #732 (ARC-24) with no pattern for ARC-24, 26 or 29; migration has a valid seeded row for MIG-04 only;
k8s's live panels hit K8S-03/04/05, which no pattern covers; docs has no pattern for DOC-01's "pattern → ADR and
architecture.md" branch nor a clean one for DOC-10's exception.

**Approach.** The owner adds to `.ai/audit/benchmark/patterns.md` (ids after #0-218's P-25/P-26 and P-27; renumber if
#0-219 takes a C- id first; check each host still reverts on `main` without touching the evaluator or a file the panel
reads) the defect patterns P-28 (ARC-26, host #749), P-29 (ARC-29, host #645), P-30 (ARC-24, host #732), P-31 (K8S-04,
host #755), P-32 (DOC-01, hosts #753, #767, #645), P-33 (MIG-03), P-34 (MIG-07), P-35 (MIG-06), a host for P-19
(MIG-05), and the clean patterns C-04 (K8S-08, host #755), C-05 (DOC-10), C-06 (MIG-05), with PR #645 as C-02's host.
The full rows are in `.ai/audit/2026-12-08-reviewers.md`, R-2026-12-08-08.

**Acceptance criteria (draft).**
AC1. One blind `/autopilot:seed-bugs` row each for P-28 to P-31, P-33, P-34 and two for P-32 in `results.md`, each
scanned clean.
AC2. One clean row each for C-02, C-04, C-05, C-06 in `clean.md`, alternating with the defect runs.

---

### 0-387. The plugin has no Gradle profile

**Track:** Factory – migracja kompromisowa
**Type:** ci · **Priority:** Low · **Status:** Open. From the `/research` of #0-350 (2026-12-08): the owner's recent Java
repositories (`github-proxy`, `country-api`) build with Gradle (Kotlin DSL), and the plugin's only stack profile is
`spring-boot`, which is Maven's.
**Autopilot:** human-only · **Depends on:** #0-350

**First, whether it is needed (the owner, 2026-12-13).** Its analysis starts with one question: does the new product build
with Gradle? If it does, this is done before the product starts, and decided before #0-395, whose command writes the
profile's starter files. If it builds with Maven, the item is deferred, with the reason written here.

**Problem.** A product built with Gradle cannot run the autopilot: the profile's gate is `./mvnw verify -pl <modules>
-am` with a JaCoCo report per module (`plugins/autopilot/profiles/spring-boot/build.sh`), its guard refuses Maven's
skip flags (`guard-maven.sh`), and its triggers read `pom.xml` and Maven's layout (`paths.sh`).

**Approach (to decide at its analysis).** A second profile, `profiles/spring-boot-gradle/` (or a build tool chosen inside
the one profile), with the same contract (`profile.json`: `build`, `paths`, `compile`, `preflight`, its `settings.json`
and hooks): `./gradlew check`/`test` of the subprojects a change reaches, JaCoCo's per-project report, a guard against
Gradle's ways to skip tests (`-x test`, `--exclude-task`), and the triggers for `build.gradle(.kts)` and
`settings.gradle(.kts)`. Not a sign that Gradle is better than Maven for the factory: it is the build the owner's newer
products use; the priority rises only if a Gradle product is to run the autopilot.

**Acceptance criteria (draft).**
AC1. A Gradle multi-project fixture runs one item through the plugin with the Gradle profile, recorded.
AC2. The profile's guard refuses each of Gradle's ways to skip the tests, with a case each in `test-hooks.sh`.

---

### 0-388. Nothing measures whether the autopilot ships better changes than a plain session

**Track:** Factory – pomiary i audyt
**Type:** ci · **Priority:** Low · **Status:** Open. From the analysis of 100x-engineer-skill
(github.com/DeadInternetStudios/100x-engineer-skill v0.1.7, 2026-12-09): its `100x-bakeoff` and `evals/PROTOCOL.md`.
**Autopilot:** human-only · **Risk:** low · **Complexity:** medium · **Depends on:** #0-350 (the fixture repository) · **Related:** #0-259 (another model: measured on seeds, not on whole items), #0-386 (seeds per dimension)
**Touches:** factory (the fixture repository `lukaszplawiak/autopilot-fixture-spring`, a protocol under `.ai/audit/benchmark/`: owner-only), docs (`docs/ai-factory.md`)

**Problem.** The audits measure the panel against seeds and the owner's labels (escapes, false alarms, rounds), and the
pipeline stage by stage. None asks whether the whole run beats the same model in a plain Claude Code session on the
same item, for its cost in tokens and minutes. The audit of 2026-12-08 counts 16 PRs and no escape, which says little
on a sample that small and with no comparison.

**Approach (to decide at its analysis).** 100x's protocol, scaled down: N ready items of the fixture repository, each
done twice from the same base (the autopilot; a plain session given the item's text and the same `CLAUDE.md`), one
model for both arms, the branches renamed so nothing names its arm; a blind judge (the acceptance-reviewer's criteria,
in a fresh session) reads each pair twice with the order swapped, and a pair counts only when both orders pick the same
arm; the key of which arm is which written and hashed before any judge starts; the result is "ahead" only past a
threshold fixed in advance (100x: at least 6 decisive pairs and an exact sign test under 0.05), otherwise "not shown",
with each arm's tokens and minutes beside it. Expect "not shown" at first: the value is in asking honestly, and in the
cost column.

**Acceptance criteria (draft).**
AC1. A protocol file fixes the question, the arms, the items, the blinding and the rule for the word before the first
     arm starts; a change after that is an amendment with its date.
AC2. A pilot of 3 items is recorded: each pair's verdicts in both orders, each arm's tokens and minutes, and the word.
AC3. The owner decides from it whether a full run is worth its cost, recorded in `.ai/audit/decisions.md`.

---

### 0-392. The plugin is installed as a copy in the product's tree, not from a marketplace

**Track:** Factory – migracja kompromisowa
**Type:** security · **Priority:** Low · **Status:** Open, deferred (the owner, 2026-12-13, after AC1's spike: the pinned
copy stays; was Medium). From the `/research` of #0-351 (2026-12-12, the owner: option C): step 8 moves the plugin to `profitbuild/factory` and keeps a pinned copy in each product; this item is the
install that takes the copy out of the product's tree.
**Autopilot:** human-only · **Risk:** high · **Complexity:** high · **Depends on:** #0-351 · **Follow-up of:** #0-351
**Touches:** factory (`profitbuild/factory`: `plugins/autopilot/` (agents, skills, workflows, hooks, scripts, rules),
its README; here: `.factory/settings.extra.json`, `.factory/plugin.pin`, `plugins/autopilot/` removed: owner-only)

**Problem.** A pinned copy in the product's tree is code a session can change: a guard of the plugin is a file of the
working tree (#0-391 closed the branch switches that swapped it; code run through `./mvnw` still can, #0-116), and only `autopilot-vendor --check` in CI sees a copy that drifted, after the session ran under
it. A marketplace install (`source: github`, pinned by `sha`) keeps the plugin in the user's cache, out of the tree,
but the plugin addresses its own files by the product's path (82 of its files name `plugins/autopilot/`; one,
`hooks.json`, addresses its files through `${CLAUDE_PLUGIN_ROOT}`), its agents run its scripts by allow rules on that path (`Bash(plugins/autopilot/scripts/*)`),
and `plugin_root_checked` refuses a plugin outside the project's tree on purpose (ADR-0070, 5b).

**Why deferred (the owner, 2026-12-13).** The spike (`.ai/context/migration/plugin.md`, "Spike #0-392 AC1") shows the
install works and fails open: after the pin moves, the first session has no hooks and the next ones run the old commit
without a word, and a commit that does not exist gives a session without the plugin, exit 0. The copy fails closed in
CI, and a pin's move is a pull request whose every line can be read. #0-391, the main reason for this item, is closed
without it. What is left is a smaller tree, for a launcher, a check outside the plugin, a rule per home directory and
over eighty files re-addressed (CLAUDE.md "Simple systems").
**Taken up again when** one of these holds, and not by a date:
- a new way past the copy's protection is found that no hook or rule closes: then at once, its priority raised. Known
  and accepted here: code run through `./mvnw` can write `plugins/` (#0-116); the spike did not check whether an
  install would stop that code either;
- three products run the factory, or moving the pin in them is a burden the owner names: after #0-395, whose command
  they start with;
- Claude Code refuses to start a session whose pinned plugin is missing or at another commit: then most of what it
  needs below falls away.
**What it then needs, from the spike:** a marketplace the product owns, with a `git-subdir` source and its `sha`; no
`version` in the plugin's manifest (a fixed one keeps the old code running); the install and `claude plugin update`
before the session, then the installed tree's git tree id compared with the pin's, by a check outside the plugin that
refuses to start; the generator writing the allow rule with the full path; and where CI and the gate of
`.factory/adapter.json` take the scripts from, which the spike did not look at.

**Acceptance criteria (draft).**
AC1. (done 2026-12-13) A spike first: how an agent of a dontAsk session runs a script of a plugin installed from a
     marketplace (an allow rule cannot name `${CLAUDE_PLUGIN_ROOT}`), recorded with what was run.
AC2. The plugin reads its own files by its own place (#0-351 AC4, moved here): `review`'s gates, the core rules,
     `review-procedure`'s fallback; a product's review-dimension rules stay at `.ai/rules/review/` or get a
     configuration key.
AC3. What proves a plugin is the product's own, replacing `plugin_root_checked`'s same-tree test, is decided in an
     ADR (the pin's `sha`, the marketplace's name).
AC4. (moved to #0-395 AC8, 2026-12-13: it does not depend on the install) The verifier's stack-specific hints.
AC5. With no copy in the tree to swap, what rests on one is looked at again: the hooks' reason for the single
     `git switch main` rule (#0-391, ADR-0054 amended; #0-236's reason stays) and `resume-item.sh`'s comparison of
     `plugins/` (#0-398).
AC6. (moved to #0-393 AC5, 2026-12-13) `autopilot-vendor`'s header.

---

### 0-394. A product has no place for the core rules' calibration

**Track:** Factory – migracja kompromisowa
**Type:** ci · **Priority:** Low · **Status:** Open. From the review of factory PR #34 (2026-12-12, architecture,
non-blocking).
**Autopilot:** human-only · **Risk:** low · **Complexity:** medium · **Depends on:** #0-351 · **Follow-up of:** #0-351
**Touches:** factory (`profitbuild/factory`: `plugins/autopilot/rules/` (acceptance, implementation, ready, planning,
`review/factory.md`, audit), the agents that read them (`agents/review-*.md`), `skills/apply-audit/`,
`skills/review-procedure/`)

**Problem.** A calibration for one review dimension is the product's `.ai/rules/review/<dimension>.md`, and one for
every dimension its `.ai/rules/review/_calibration.md` (#0-351 AC5). The acceptance-reviewer's, the implementer's, the
ready-checker's and the planner's rules are the plugin's core (`rules/acceptance.md`, `implementation.md`, `ready.md`,
`planning.md`), whose `## Calibration` sections a product's pinned copy may not change: until now an accepted
project-specific recommendation for those agents becomes a draft backlog item (`rules/audit.md`, `apply-audit`). The
sections are empty today. So is the core's `review/factory.md` `## Calibration` (the `FAC-*` rules, read for a change of
an Owner-only path), which `rules/audit.md`'s row does not list among the core's (the independent review of #0-351 8b).

**Acceptance criteria (draft).**
AC1. A product has a file of its own for each core rule's calibration (or one file with a section per rule), read by
     the agent from the base branch as the reviewers read `_calibration.md`, and written by `/autopilot:apply-audit`.
AC2. `rules/audit.md`'s routing and `apply-audit` name it, and the core rules' `## Calibration` sections point to it.
AC3. `review/factory.md`'s calibration has the same place, and `rules/audit.md`'s row names it among the core's.
AC4. `review-procedure` says that a product without `.ai/rules/review/_calibration.md` has nothing to report (no
     `unverified` entry for it, the noise R-2026-12-08-02 cut), and the review agents' definitions ("Common rules")
     name the file beside `_common.md` (the independent review of #0-351 8b).

---

### 0-395. Starting a product copies by hand what is the same in every product

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Medium · **Status:** Open. The owner, 2026-12-12: as many conventions and settings as
possible ready for a new product, as little redundant configuration as possible. Takes in #0-364 and #0-217 (the owner,
2026-12-13), whose files AC2 moves into the plugin; both close with this item. It keeps the pinned copy: the install
from a marketplace is deferred (#0-392).
**Autopilot:** human-only · **Risk:** high · **Complexity:** high · **Depends on:** #0-393 · **Related:** #0-333, #0-387 (a profile brings its starter files), #0-394 (a product file `init` would know), #0-383 (the architecture file the owner writes)
**Touches:** factory (`profitbuild/factory`: `plugins/autopilot/` (bin, a new templates/, schemas, scripts, profiles, README); the fixture; here the pin and the files that leave: owner-only)

**Problem.** A product is connected by the eleven steps of the plugin's README ("Starting a new product"), done by
hand. Compared on 2026-12-12, 17 of the fixture's factory files equal this repository's byte for byte (the devcontainer,
the git hooks, the work templates, `secret-scan-local.sh`; the Maven wrapper, equal too, is not counted) and 2 differ by
a few lines (`devcontainer.json`, `secret-scan.sh`); nothing keeps them equal afterwards. Its `.factory/autopilot.json` is 58 lines, most of them this
repository's values again (the labels, the branch prefixes, the queue, the gate).

**Not chosen.** A template repository: one more copy that ages, as the fixture did (its pin still names an old commit of
this repository). The fixture stays, as the test of the command below.

**Acceptance criteria (draft), AC1 to AC3 one pull request each.**
AC1. Less to write: a field of `autopilot.json` with one usual value has a default in the plugin or its profile; a
     product writes its profile, modules, shared modules and areas, and only what differs from the defaults.
AC2. Less to copy: the work templates, the ADR template and the secret scan's scripts are read from the plugin, not
     copied into the product; `.ai/decisions/` itself stays the product's. A branch that changes the scan then changes
     nothing the gate or the push guard runs (#0-364 AC1), each shown by a test: the gate runs through factory-ops,
     whose hook compares the plugin with the base (`factory_scripts_intact`); `guard-git-push.sh` does not, and runs the
     scan from the working tree, so it has to make that comparison itself before it scans. The template is the pinned
     commit's, with a test that `start-item.sh` refuses a symlink in it (#0-217).
     It changes two decisions, amended with it: ADR-0070 (step 8: the scan stays the product's script) and ADR-0075
     (point 1: one entry point with CI's script). One scan stays one: CI's Secret Scan job and the git hooks of the
     product and of the devcontainer run the plugin's script too, and no copy is left in `.github/scripts/`.
AC3. `bin/autopilot-init` writes the rest from `autopilot.json`: the devcontainer, the git hooks, the marketplace under
     the product's name, the session's settings, `.gitignore`'s lines, the CI job, and the profile's starter
     protected paths and review rules. It overwrites no existing file, and prints what is left to the owner: the
     labels, the bot, the ruleset, and the texts only they can write (the architecture, `CLAUDE.md`, the backlog).
AC4. Its `--check`, in the product's CI, fails when a file that must equal the plugin's differs. The starter files are
     the product's from the first commit on, and are not compared.
AC5. The CI job it writes, and the README's recipe, fail when the base branch has no `autopilot-vendor`
     (`set -o pipefail`): `git show … | bash -s -- --check` without it passes having checked nothing.
AC6. The fixture, made anew by the command and pinned to `profitbuild/factory`, runs one item from pick to pull
     request; the files still written by hand are recorded.
AC7. (#0-364) The gate's artifact says whether the secret scan ran, on which range, and with what result; the scanner is
     taken from a fixed path in the container, not from `$BETTERLEAKS` or PATH as an agent's environment sets them.
AC8. (#0-392 AC4, #0-351 AC8) The verifier's stack-specific hints have a home in the profile.

---

### 0-396. A commit does not say why, nor name its item in a form code can read

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Medium · **Status:** Open. The owner, 2026-12-12: a well-prepared commit template for the
factory, better structured and saying more. Takes in #0-212 and #0-363 (the owner, 2026-12-13): the three change the
same thing, how an agent may write `git commit`, in the same hooks and tests; both close with this item.
**Autopilot:** human-only · **Risk:** high (from #0-363: the pre-commit secret scan can be skipped) · **Complexity:** high · **Depends on:** #0-390 (the same `test-hooks.sh`) · **Related:** #0-204 (the stage and round of a commit, in the run's record), #0-302 (the paused dispatcher's commits), #0-397 (`ship` writes this format)
**Touches:** factory (`profitbuild/factory`: `plugins/autopilot/` (rules, the committing agents, `start-item.sh`, the architect's definition, the workflow, `hooks/` (a new `guard-commit.sh`, `_lib.sh`, `guard-tests.sh`, `readonly-bash.sh`, `guard-protected-bash.sh`'s hint, `hooks.json`, `test-hooks.sh`), a new `check-commit-message.sh`, `rules/review/factory.md`); here CLAUDE.md "Conventions", GEN-23, `.claude/skills/myship/`, `.github/`: owner-only)

**Problem.** Of the last 300 commits on `main` (2026-12-12, merges left out), 127 have a subject over 72 characters,
often for its `(backlog #0-N)`. The item is in the subject or in the body, with or without its `#`, so no script can
read it safely. An autopilot's code commit may say one line and no reason (#0-360's `ed45e8ee`), while an interactive
one runs to 591 words. A run adds four technical commits (start, plan, close, record PR) to one or two of code. Of the
bot's last 48 commits of code, 23 have a subject over 72 characters and 20 a body of at most 20 words; read without a
label to ask for it, their first paragraph says what changed, not why.

Two more gaps of the same command:
- **Who wrote it (#0-212).** Every commit of a run has the bot as its author, and its only attribution is a trailer the
  agent writes itself, which proves nothing.
- **The secret scan can be skipped (#0-363).** `guard-tests.sh` refuses `git commit --no-verify` and a separate `-n`, not
  combined flags (`git commit -anm x`) nor an abbreviation git accepts (`--no-veri`), and the allow rule
  `Bash(git commit *)` lets both through. Run on 2026-12-13: each skips the hook on git 2.43 (the devcontainer's) and 2.54,
  and `guard-tests.sh` lets each through.

**Approach (the owner, 2026-12-13, `/research`).** One closed form of `git commit` for every committing agent, as the
architect's is (`readonly-bash.sh --architect`), not a parser of git's options: `git commit`, `-m "…"` and
`--trailer "…"`, nothing else, so every spelling of `--no-verify` is refused. One function in `_lib.sh`
(`commit_unsafe`) holds it for a new `guard-commit.sh` and for `readonly-bash.sh --architect`, whose own pattern goes.
It reads the command as bash does (`shell_words`' parser), but not from `shell_words`' output: that is one word per
line, and a message here has lines, so `git commit -m "x" --no-verify` and a message whose second line is `--no-verify`
come out the same (run on 2026-12-13; the class of sec-4e1a, which the other callers avoid by refusing a newline in a
word). The words need a separator no message can hold. And what is a commit is decided before its form: every command
that runs `git commit`, not only one that begins with it. The message is judged by one script,
`check-commit-message.sh`, before the commit exists (the hook, `/myship`), and again in CI: found only there, a bad
message needs the branch's history rewritten, which no agent may do. The workflow gives each agent its `Factory-Run`
and `Factory-Agent` lines as text, and the hook compares them with the facts.
- **Accepted:** an agent commits in a command of its own (no `git add … && git commit …`), with no `$` and no backtick
  inside double quotes (`shell_words` refuses them).
- **Not chosen:** a better pattern in `guard-tests.sh` alone (it misses the next spelling); the hook adding the trailers
  itself (`updatedInput`: hooks run in parallel, and the documentation does not say whether the others see the changed
  command); a git `commit-msg` hook (it does not know the agent, `--no-verify` skips it too, and every product's image
  is rebuilt); CI alone.

**The format (the owner, 2026-12-13).** The example is #0-199's `1bd4d2a7`, shortened; its `Rejected` line is made up:

```
fix(shared): authenticate every OPTIONS but a CORS preflight

Why: an anonymous OPTIONS reached any explicit OPTIONS handler, because
the shared chain permitted the method on every path.

- CorsFilter answers a valid preflight; every other OPTIONS is authenticated.
- Constraint: the shared CORS source is matched by bean name, never by type.
- Rejected: permitting OPTIONS per path; each service would keep its own list.

Backlog: #0-199
Factory-Run: 20261102-113931
Factory-Agent: autopilot:implementer
Co-Authored-By: <name> <noreply@anthropic.com>
```

- **Subject:** what changes, at most 72 characters, with no `(backlog #0-N)` at its end. A number that is the content
  stays (`docs(backlog): add #0-395`).
- **`Why:`** the problem and its effect, one or two sentences. The label stays because without it the agents write what
  changed, and a script can see that it is missing. No `What:` label: the subject, the list and the diff say it.
- **The list:** at least one point, at most about five: what the diff does not show by itself. `Constraint:` (what the
  next change must not break) and `Rejected:` (what was not chosen, and why) only when there is one. One point at least,
  because git reads a one-line `Why:` with nothing after it as a trailer.
- **Trailers:** known keys only, read with `git log --format='%(trailers:key=Backlog,valueonly)'`; one `Backlog:` line per
  item. `Factory-Run` and `Factory-Agent` are on a run's commits only. No `ADR:` key: nothing would read it, and the text
  can name the ADR.
- **Not in it:** files, test results, review verdicts, rounds, the author's confidence: the diff and the pull request hold
  them, or they are a claim with nothing behind it (the stage and the round are #0-204's). What an ADR says is not
  repeated.
- **About 100 words** besides the trailers: the owner's choice, not a measured limit, so it is a warning.
- A `Constraint:` whose breach breaks the code also has its Javadoc or its test: an agent meets those every time, a
  commit only when it asks.

**What it rests on.** Commits written for agents are proposed (Lore, arXiv 2603.15566: constraints and rejected
alternatives; QAC: four fields, since most of Lore's would be empty), not measured; that the history of a change helps a
repair agent is measured (HAFixAgent, arXiv 2511.01047), its messages were not. And ours do not read them: of 5007 Bash
calls in the autopilot's transcripts, 43 were `git log` and none `git blame`, so the format comes with a reader (AC11)
and a check that it is used (AC12).

**Acceptance criteria (draft), in two pull requests: the plugin's in `profitbuild/factory` (AC1, AC2, AC4 to AC7, AC9, AC11),
then this repository's with the pin's move (AC3, AC8, CLAUDE.md, GEN-23, `/myship`); AC10 on its own.**
AC1. One file of the plugin holds the format; the committing agents, `/myship`, CLAUDE.md "Conventions" and GEN-23
     point to it and do not repeat it.
AC2. `check-commit-message.sh` refuses a code commit with no `Why:` or no point in its list, a subject over 72 characters
     or ending in `(backlog #…)`, and a trailer block with a key it does not know; a technical commit is a subject and its
     trailers. It warns past about 100 words. Its tests hold a one-line `Why:` with no list.
AC3. The same script runs in CI on a pull request's own commits only (the history, merges and Renovate's commits
     excepted): an error on the bot's pull requests, a warning on the owner's, whose fix would be a force-push. No
     commitlint: a Node dependency for what a short script decides.
AC4. The committing agents' command lists show the form, and `test-hooks.sh` lets each one's commit through, the
     architect's included, whose cases pass against the shared function.
AC5. (#0-363 AC1) In the autopilot's session a `git commit` outside the closed form is refused; `test-hooks.sh` has
     `git commit -anm x`, `git commit --no-veri -m x` and the other spellings of skipping the hooks. Refused too:
     `--no-verify` after a `-m` of several lines; `git add x && git commit …`; `env` or an assignment before `git`;
     `git -c core.hooksPath=/dev/null commit …`. Let through: a message with a line that begins with `--`.
     `guard-protected-bash.sh`'s hint, which names `git commit -F <file>` today, names the closed form.
AC6. (#0-363 AC2) `factory.md` holds a rule naming git configuration that runs a repository's content
     (`core.hooksPath`, `core.fsmonitor`, `include.path`, filter and diff drivers), which a reviewer can cite.
AC7. (#0-212 AC1) Every commit a run writes carries `Factory-Run` and `Factory-Agent`; one whose `Factory-Agent` is not
     the call's `agent_type`, or whose `Factory-Run` is not the run in the lock, is refused; `test-hooks.sh` shows both
     refusals and an allowed commit for each committing agent. `start-item.sh` writes its own commit, out of reach of
     the hook: what its `Factory-Agent` says is decided here.
AC8. (#0-212 AC2) AC3's run fails a pull request from the bot's account with a commit that lacks `Backlog`, `Factory-Run` or
     `Factory-Agent`.
AC9. The four technical commits of a run stay, each with its trailers: each records a stage of its own, and AC10 takes
     them out of the list a reader sees.
AC10. A merge commit's title on `main` is its pull request's (`merge_commit_title: PR_TITLE`, a repository setting, the
     owner's), tried on the fixture first, so that `git log --first-parent` reads as a list of changes. No script reads
     today's titles (checked 2026-12-13). Merges stay merge commits: a squash would drop the trailers (#0-204).
AC11. The architect reads, before it plans, the constraints and the rejected ways of the files it will change:
     `git log --grep='^- Constraint:' --grep='^- Rejected:' --format='%h %s%n%b' -- <files>`, which its guard lets through.
AC12. After ten runs, the count of the architect's calls that returned such lines and of the plans that used one is
     recorded; if no plan did, `Constraint:`, `Rejected:` and AC11 are removed.

---

### 0-397. The owner's research and ship skills live in one product

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Medium · **Status:** Open. The owner, 2026-12-12: both in the factory. It reverses #0-347
step 4b.2, which left `myship` and `research` in the product as the owner's own (`.ai/context/migration/plugin.md`).
`research` is done (2026-12-13, factory PR #38 and the pull request that moves the pin here: AC1, AC4, AC5 and AC6 for
it, and AC8); `ship` is left, and AC7.
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium · **Depends on:** — · **Order:** `research` any time; `ship` after #0-396, whose format it writes
**Touches:** factory (`profitbuild/factory`: `plugins/autopilot/skills/`, its README and the skills that name the ship step; here the pin, `.claude/skills/`, `.github/scripts/`), root (CLAUDE.md, README.md "Infrastructure Hardening"), docs (docs/ai-factory.md), .ai/README.md

**Problem.** The owner's way of working is research → ready → queue → autopilot or an interactive change → review →
ship. The plugin holds the middle: `/research` and `/myship` are in this repository's `.claude/skills/`, so a new
product has neither (the fixture has none), or a copy made by hand, which #0-395 is there to end. Both also name this
product: `research` its domain and the designs it rejected, `myship` Maven, the modules and "7 services".

**Decided (the owner, 2026-12-13, after `/research`).** Both move as skills of the plugin, with no new script: `research`
now, `ship` after #0-396. Not chosen: a copy in each product (what #0-395 ends), a script that commits and opens the
pull request (the text of both is the model's; the rest is a few commands), and the owner's `~/.claude/skills/` (no
version, no review, not in the devcontainer).
**Measured (Claude Code 2.1.346, a scratch repository, default mode).** With no allow rule, the plain forms of `git log`,
`git show`, `git diff` and `git blame` run unasked, and `git diff --output=<file>` and `git log --output=<file>` ask.
With `Bash(git diff *)` allowed, `--output` wrote a file outside the repository unasked. So the wildcards of
`/research` buy nothing, and #0-167's "`/research` then prompts for most git reads" does not hold. Not run on the
devcontainer's pin (2.1.328). By the documentation, a skill's `allowed-tools` grants without asking, forbids nothing,
and ends with the owner's next message.

**Acceptance criteria (draft), one pull request of the plugin per skill.**
AC1. `/autopilot:research` keeps the five steps and stays analysis only. What the product is, and what it decided and
     rejected, it reads where the product's `CLAUDE.md` says (the architecture, the ADRs); it names no year. It asks who
     uses the result. Its recommendation rests on current sources, the official documentation among them; a source it
     cannot reach is replaced by another it may use, never by getting past a refusal, and a part left without one is said
     at the top of the reply. A claim a test can settle is settled by one, outside the product.
AC2. `/autopilot:ship` (the plugin's namespace keeps it apart from Claude Code's own `/ship`) does what `myship` does,
     and stays the one step that commits, pushes and opens the pull request, only when the owner types it. Its test
     step is the plugin's gate (`scripts/run-tests.sh --working-tree`), which the profile already gives its build and
     the affected modules, not a build command in the skill.
AC3. It reads the base branch and the branch prefixes from `.factory/autopilot.json`, and the commit's form from
     #0-396's file. It also ships a branch whose change is already committed (PR #802 was one).
AC4. Neither pre-approves a git command with a wildcard that can carry `--output`, `--ext-diff` or `--textconv`
     (#0-167's gap, which would otherwise reach every product); `research` pre-approves `WebSearch` alone: not `WebFetch`,
     which with the pages it reads would open a way out for a secret (the security review of factory PR #38), nor
     `Read`, which then reads outside the repository unasked. `ship` pre-approves the
     commit, in #0-396's closed form, not the push nor the pull request, which leave the machine. #0-167 and README
     "Infrastructure Hardening" then say what is left of it.
AC5. Both have `disable-model-invocation: true`, and the plugin's neutrality check passes on them (on 2026-12-13 it refused
     both texts as they were).
AC6. The plugin's skills name `/autopilot:ship` as the ship step, unless a product's `CLAUDE.md` names its own. Here
     `.claude/skills/research/` and `myship/` are removed in the pull request that moves the pin, with every reference
     to the old names (CLAUDE.md, `.ai/README.md`, docs/ai-factory.md, the checks and their tests).
AC7. Each is used once here and once in the fixture, recorded.
AC8. (done) `check-hook-entries.rb`, which already parses every skill and command, refuses `WebFetch` in their
     `allowed-tools`, the plugin's and the product's, with its tests: no check read it, so the grant the review of
     factory PR #38 refused had passed them all, `/research`'s too.
AC9. `ship`'s pull request of the plugin also makes exact what `research` says of its one entry: each "must open
     nothing", but a `WebSearch` sends its query out unasked (factory PR #38, round 2, security, non-blocking).
AC10. The same pull request quotes the authors' check of `/autopilot:challenge`, in the skill's text and in its
     `allowed-tools`: `git log … --format=%ae %ce` is two arguments to a shell, so as written it always fails, and the
     skill then stops or is run by another command than the one it allows (met on 2026-12-13).

---

### 0-398. A resumed branch is compared with the base on `plugins/` alone

**Track:** Factory – migracja kompromisowa
**Type:** security · **Priority:** Low · **Status:** Open. From the independent review of #0-391 (2026-12-12, finding 2).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** — · **Follow-up of:** #0-391
**Touches:** factory (`profitbuild/factory`: `plugins/autopilot/scripts/resume-item.sh` and its test, then the pin
here; `factory_scripts_intact` in `hooks/_lib.sh`, its twin: owner-only)

**Problem.** `resume-item.sh` switches the autopilot to an item's earlier branch only when its `plugins/` equals the
base's (#0-253), but the other protected entries steer the session too: `.claude/settings.autopilot.json`, generated
from `.factory/settings.extra.json` and `.ai/rules/protected-paths.md` as well as the plugin's core, and `CLAUDE.md`. A
branch started before `main` narrowed one of them, with `plugins/` unchanged since, is resumed with the older file
checked out in the middle of the session. The session's own rules do not change by it: Claude Code read a `--settings`
file once, at its start (ADR-0052, the spike of 2026-11-12 on 2.1.295). Not measured: a later version, and the files
that spike did not cover (`.claude/settings.json`, `CLAUDE.md`, `.claude/skills/`).

**Acceptance criteria (draft).**
AC1. First measured, as in ADR-0052 and on the pinned Claude Code: which of these files a running session reads again
     after a switch. When none is, the item is closed with that record.
AC2. `resume-item.sh` (and its twin `factory_scripts_intact`) also compares with the base the entries AC1 shows to
     steer a running session, and refuses on a difference. Not every entry of `FACTORY_PROTECTED_ENTRIES`: `.ai/plan/`
     changes on `main` between a start and a resume, and the runtime state is not tracked. `CLAUDE.md`, which is not in
     that list, is compared outside its `agent-editable` blocks, as `changed-paths.sh` does (`claudeMdOutsideBlocks`).
AC3. Its test covers, with `plugins/` equal: a branch that differs in each entry of AC2 (refused), and one that differs
     only in an `agent-editable` block of `CLAUDE.md` or in `.ai/plan/` (resumed).
AC4. (done with #0-390) The comment of the plugin's `settings/core.json` named this item #0-395, the number it had
     until another item took it on `main` first, and said no agent can change `plugins/` without the exception
     ADR-0054 names (code run through the build, #0-116).

---

### 0-399. A pipe into `grep -q` can miss what it looks for in the build VM's scripts

**Track:** Factory – bug naprawa
**Type:** ci · **Priority:** Low · **Status:** Open. From the `/research` of #0-390 (2026-12-13).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** scripts/factory-admin/ (`build-vm/create.sh`, `build-vm/provision.sh`, `build-vm/verify-pins.sh`, `local-implement.sh`: owner-only)

**Problem.** Under `pipefail`, `<writer> | grep -q` can fail although it matched: `grep` ends at the first match, the
writer's pipe breaks and its status wins (#0-390). Read, not run, on 2026-12-13. Two uses then err quietly:
`provision.sh`'s `iptables-save | grep -q -e DOCKER -e docker0` skips the removal of the rootful daemon's chains, and
`create.sh`'s `vm ip -4 route show default | grep -qw factory-proxy0` misses a default route through the proxy's
interface (unlikely: its output is a line or two). Two in `verify-pins.sh` (the `VALIDSIG` line, `apt-cache madison`)
fail a pin that is good, and `local-implement.sh`'s `grep -A3 … | grep -q 'Complexity…'` would stop an item with a
wrong reason. `create.sh` already avoids it for `limactl list`, and says why.

**Acceptance criteria (draft).**
AC1. These five read their writer's output from a variable or a here-string, a writer's own failure still failing the
     script; `grep -rnE '\| *grep -[a-zA-Z]*q'` over tracked scripts with `pipefail`, tests aside, finds no other use
     whose miss matters, or each one left says why.
AC2. Seen on a VM made new by `create.sh`: no DOCKER chain is left and its checks pass.

---

### 0-403. Nothing shows the queue, its progress and what can start now

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Medium · **Status:** Open. From the same `/research` as #0-402 (2026-12-13).
**Autopilot:** human-only · **Risk:** low · **Complexity:** medium · **Depends on:** — · **Related:** #0-204 (measures of a run), #0-291, #0-414
**Touches:** factory (`profitbuild/factory`: new `plugins/autopilot/bin/autopilot-backlog`, `plugins/autopilot/scripts/_backlog.sh`, `plugins/autopilot/scripts/next-item.sh`, a new test and its fixtures in `plugins/autopilot/tests/`, `plugins/autopilot/README.md`, `CONTRIBUTING.md`; here `.factory/plugin.pin` and the pinned copy `plugins/autopilot/`: owner-only; no frontend, API or migration), docs (`docs/ai-factory.md`, `.ai/context/migration/plugin.md`)

**Problem.** The owner runs up to two sessions beside each other and cannot see what is done, what another session works
on, what can start and what waits. The queue is a list, its dependencies are in the items, and the work in progress only
in branches and pull requests.

**Approach.** `/autopilot:backlog <n>` prints the next `n` tens of the queue as a tree: a script reads the files and draws,
the skill only prints its output. In the plugin, since products need it too. A prototype on the real data
(2026-12-13, not kept) showed:
- 10 packages take 37 lines, at most 67 columns wide; reading took 1.6 s, with two calls to GitHub;
- a skill on Haiku printed the text unchanged in 2 runs of 2 (6 to 7 s, 840 and 1,782 output tokens);
- of three packages in progress it saw two: the third had no pull request, and no item number in its branch's name.
Considered: the model drawing the tree itself (another picture every time, and it can get a dependency wrong); a command of
Claude Code's own interface (a mod: no tokens, 21 ms in a test, but a separate part on an API of its own; the same script
could serve it later).

**Acceptance criteria.** The decisions of 2026-12-21 (in **Ready check** below) replace the Approach's tree and skill.
AC1. `plugins/autopilot/bin/autopilot-backlog [n]` runs with no model (the owner types it with `!`). It reads the queue
     and the backlog through `_backlog.sh` only, from `origin/main` (the approved queue, as `next-item.sh` reads `base`),
     and says which commit it read. It writes nothing and names no product. One test covers it on a made-up queue and
     backlog, with `gh` stubbed the way the other test scripts do.
AC2. The output is a flat list, not a tree. `n` counts open groups (default 1); a row with no Group counts as a group of
     its own. The done rows of those groups, and the total progress, stand above them.
AC3. Four states, worked out at run time and never written anywhere: done, in progress (with the branch or pull request),
     can start, waits (with what on). A legend explains them and names what the view cannot see: a branch with no item
     number, and work in another clone (the autopilot's) not yet pushed.
AC4. For a `ready` item, "can start" is `why()`'s answer. `why()` moves from `next-item.sh` to `_backlog.sh` as a shared
     jq definition, as `LOCKED_BY_JQ` did, and both use it; `tests/test-queue.sh` passes unchanged, so the move changes no
     choice of `next-item.sh`.
AC5. For a `human-only` item, "can start" means: status Open, every dependency done, not in progress.
AC6. In progress means an open pull request's head or a local branch (worktrees included) that matches `/0-N-`, by the
     `LOCKED_BY_JQ` rule; and an open pull request's title, in the repository `.factory/plugin.pin` names, that carries
     "backlog #0-N". No new configuration field. `profitbuild/factory`'s `CONTRIBUTING.md` asks for the item's number
     ("Conventions of commit messages and pull request descriptions": "the number from incident-platform's backlog") but
     not its form; it gains the form the view matches, today's practice: a pull request's title names the item as
     "(<product> backlog #0-N)".
AC7. The title match is its own jq definition with a boundary (`#0-4` never matches `#0-40`), with its own fixture of cases,
     as `item-lock-branches.tsv` is for the lock. Only the view uses it, never `next-item.sh`'s lock.
AC8. When `gh` or the factory's repository does not answer, every item reads "in progress: unknown", never "can start". A
     row or item it cannot read is an error that names it.
AC9. `backlog_json` gains `files`: the paths inside an item's Touches parentheses, as they are written. No required form
     and no check of Touches (`field()` strips backticks, so the paths are read as bare tokens).
AC10. `files` leaves out the repository name that opens a `factory (`profitbuild/factory`: …)` entry, and the paths every
     item writes (`BACKLOG.md`, `.factory/plugin.pin`). Two paths overlap when they are equal or one is a directory prefix
     of the other.
AC11. Two items that are in progress or can start and share a file are named in a warning, never an error.
AC12. The pin here moves to the factory commit that has it, and `autopilot-vendor --check` passes.

**Owner's check.** After the pin's pull request merges, in this clone, run `! plugins/autopilot/bin/autopilot-backlog`: it
names the commit it read, the done rows above the next open group, and each row as done, in progress (with its branch
or pull request), can start, or waits (with what on). Push a branch `docs/0-NNN-x` for an open item NNN and run
`! plugins/autopilot/bin/autopilot-backlog 3`: that item shows in progress with that branch. Run it with `gh` logged out:
every item reads "in progress: unknown", none "can start".

**Ready check.** `/autopilot:ready #0-403` (2026-12-24), group 4a of `.ai/plan/queue.md`. Before it, the owner decided in
`/autopilot:research` (2026-12-21; options: A the full draft, B a command with no model, C B as a skill, D wait for M5;
B taken): (1) a command, no skill; (2) a flat list, not a tree; (3) Touches read as written, no form or check (the
draft's AC7 "one form, checked" dropped); (4) in progress also from "backlog #0-N" in the factory's pull request titles,
with the rule written in its `CONTRIBUTING.md`; (5) #0-413 first (done). The checker: points 3, 5 and 7 hold (owner-only
writes in factory, the pin and the pinned copy make it `human-only`; #0-402 is Done, PR #824); 1, 2, 8, 9 and 11 did not
and are drafted above; 4 borderline (about 400 lines); 6 it could not check (ADR-0070 is the area); 10 does not apply
(ci). Impact: the factory plugin only; no frontend, API or migration; `next-item.sh`'s output unchanged (AC4). Its
questions, answered by the owner: which commit: `origin/main`, named in the output (AC1); a row with no Group: a group of
its own (AC2); the kind symbol and `**Track:**` of the old AC2: dropped (no script reads Track, nobody asked for the
symbol, and the "Conventions" sentence the old AC2 would change does not exist); blind spots of decision 4: named in the
legend (AC3); factory's CONTRIBUTING.md asks for the backlog number but gives no form of it in a pull request's title
(checked, its lines 70-71; review round 1 found the first draft's "no rule" half true): AC6 adds the form, so Touches
names it (the same paragraph's dead link to `/ship`, now `/myship`, is fixed on its own, before this item); AC7 and AC10
taken (without AC10 every factory item shares `profitbuild/factory` and `BACKLOG.md`, and the warning is noise); a line
in `.ai/context/migration/plugin.md`: yes, each package's step is recorded there. A new test needs no CI change:
factory's `tests/run.sh` finds `test-*.sh` by name. #0-414 stays separate (in Related): it changes `skipped`, which
`backlog-autopilot.js` reads, a change of a run's output that a view should not carry; the two touch different parts of
`next-item.sh`. If the first read shows much more than about 400 lines, AC9 to AC11 move to a new item.

---

### 0-404. The shipper holds the product's Type to commit-type table as prose

**Track:** Factory – ulepszenia
**Type:** tech-debt · **Priority:** Medium · **Status:** Open. From review round 4 of `factory` PR #43 (architecture, ARC-02; owner, 2026-12-15).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** — · **Follow-up of:** #0-330
**Touches:** factory (`profitbuild/factory`: `plugins/autopilot/agents/shipper.md`, `plugins/autopilot/README.md`, `plugins/autopilot/scripts/_config.sh`, `plugins/autopilot/schemas/autopilot.schema.json`, `plugins/autopilot/workflows/backlog-autopilot.js`, `plugins/autopilot/scripts/preflight.sh`, their tests; here the pin, `.factory/autopilot.json`: owner-only)

**Problem.** Since #0-330 every item's branch is `factory/…`, so the prefix no longer tells the commit's type, and
`shipper.md` maps the item's **Type:** to it in prose (`bug` and `security` → `fix`, `tech-debt` → `refactor`, …). That
table is this product's Types in a plugin that names no product, and nothing checks it: a product whose Types have
other names (`enhancement`, `chore`) gets a pull request title that is not a Conventional Commit, silently.

**Acceptance criteria (draft).**
AC1. The product's configuration holds the map from a Type to a Conventional type, checked by `_config.sh` (every Type of
     `branchPrefixes` has one, each a Conventional type), and the workflow hands the item's to the shipper, as it hands the
     labels and the base branch; `shipper.md` names no Type.
AC2. A test: an item of a Type the map lacks is refused before it starts, not shipped under a made-up type.
AC3. In the same `factory` pull request, the review's notes of PR #43: `preflight.sh`'s header names its refusal of a
     login `gh` keeps beside the app's token; its comment citing "review round 1 of factory PR #43" cites the backlog
     item instead; `shipper.md`'s example branch is `factory/0-25-…`, not `fix/0-25-…`.
AC4. In the same pull request, the plugin's `README.md` (about line 93) stops saying to share "the projects and the
     token's directory" with Docker Desktop: it points to the product's setup, which shares only what the owner's
     containers mount and says what Docker still reaches until a VM (the independent review of #0-330's Setup 1
     correction, 2026-12-18; the copy here follows at the pin's next move).

---

### 0-405. The fixture product cannot run the autopilot on an app token

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Low · **Status:** Open. Found while planning #0-330's third pull request (owner, 2026-12-15).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** — · **Related:** #0-330, #0-389
**Touches:** factory (the fixture repository `autopilot-fixture-spring`, `.ai/context/migration/plugin.md`: owner-only)

**Problem.** Since #0-330 the plugin's preflight runs only on a GitHub App's installation token that reaches the
product's repository alone. The fixture product of step 6 (`autopilot-fixture-spring`, on the owner's personal account)
has no app: its devcontainer still logs `gh` in with a PAT, so its next run is refused at the preflight.

**Acceptance criteria (draft).**
AC1. The fixture runs the autopilot on an app's token: its own app on its account, or the fixture moved under
     `profitbuild` (#0-389) with an installation there, minted by `dev-token.mjs` with its options.
AC2. Its devcontainer mounts the token as this product's does, and keeps no `gh` login; one run on it is recorded in
     `plugin.md`.

---

### 0-406. A ` · ` inside Touches cuts it, so a protected path after it is not seen before the start

**Track:** Factory – bug naprawa
**Type:** security · **Priority:** Medium · **Status:** Open. From the security review of #0-335 and #0-201's pin move
(round 1, 2026-12-17: non-blocking, and its rule gap).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** — · **Related:** #0-335, #0-201, #0-374
**Touches:** factory (`profitbuild/factory`: `plugins/autopilot/scripts/_backlog.sh`, `plugins/autopilot/tests/test-queue.sh`,
`plugins/autopilot/rules/review/factory.md`; here: `.factory/plugin.pin` and the pinned copy: owner-only)

**Problem.** `_backlog.sh`'s `field()` ends a field's value at the first ` · `, the separator of the Autopilot line's
fields, and `backlog_json` reads Touches through it too. A ` · ` inside the text of a Touches line or of its
continuation drops everything after it: `**Touches:** incident-service · .github/workflows/ci.yml` reads as
`incident-service`, a known module with no protected path, so `check-queue.sh` and `next-item.sh` let the item start
and only the implementer's protected-path guard stops it. #0-335 made the joined continuation lines safe (a field line
under Touches is joined with a space, not with ` · `), but not a ` · ` written in the value. No Touches line of
`BACKLOG.md` holds one today (2026-12-17), so the hole is latent.

**Acceptance criteria (draft).**
AC1. A ` · ` inside an item's Touches (its first line or a continuation) falls on the refusing side: Touches is read to
     the end of its joined lines, or the separator is a `touchesErrors` entry that names the item.
AC2. `test-queue.sh` shows it: a protected path after a ` · ` in Touches refuses the item in `check-queue.sh` and in
     `next-item.sh`, and a Touches without one still passes.
AC3. `factory.md` holds the security review's rule gap as a FAC-S rule (or #0-374 AC1 names it): a parser behind a
     pre-start gate that drops part of a gated field is a finding.
AC4. This product moves its pin to the merge of AC1-AC3's `factory` pull request.

---

### 0-408. A plugin test that checks an answer with `jq -e` passes when the answer is empty

**Track:** Factory – bug naprawa
**Type:** ci · **Priority:** Medium · **Status:** Open. Found with #0-407 (2026-12-17).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** #0-407 · **Related:** #0-374
**Touches:** factory (`profitbuild/factory`: `plugins/autopilot/tests/`; here: `.factory/plugin.pin` and the pinned copy:
owner-only)

**Problem.** `jq -e <expr>` exits 0 when it gets no input at all (jq 1.6, 1.7 and 1.8), so a helper that pipes a
script's captured answer into it passes any expression when the script printed nothing, a crash included. #0-407 hid
behind it in `test-queue.sh`, whose helper it fixes. The same form is in `test-preflight.sh`, `test-seed-branch.sh`,
`test-changed-paths.sh`, `test-factory-state.sh`, `test-run-tests.sh` and `test-audit-data.sh` (2026-12-17).

**Acceptance criteria (draft).**
AC1. Every helper of the plugin's tests that judges an answer with jq fails on an empty answer (`jq -n -e "input | (…)"`,
     or a check that the answer is not empty).
AC2. A check of the plugin's (`checks/`) or a case refuses the bare form, so a new test does not bring it back.
AC3. Each test file still passes after AC1, or the case it uncovers is fixed in the same pull request.
AC4. (The security review of factory PR #48, non-blocking FAC-S04.) A script reads another's answer the same way:
     `next-item.sh` checks `check-queue.sh`'s with `jq -e '.valid'`, which an empty answer passes. Not a start today
     (next-item.sh's own jq then reads no items and prints nothing), but it reads `jq -n -e 'input | .valid'`, and the
     plugin's other scripts are read for the same form.
AC5. (The architecture review of factory PR #48, its rule gap.) A check of the plugin's (`checks/`), or a rule of its
     scripts, keeps a value as large as a whole file (a backlog's items, a diff, a list of pull requests) out of one
     argument (`jq --argjson`/`--arg`): stdin or `--slurpfile` (#0-407).
AC6. (Found running the plugin's tests on a Linux without a git identity, 2026-12-20.) `test-audit-data.sh:271` makes its
     forged commit with `git commit-tree` without `-c user.email=… -c user.name=…`, unlike its neighbours: where git has
     no identity the commit fails, `git replace` gets an empty name, and "a replace ref cannot make the owner's commit
     add the bot's marker" passes on a history without the replacement. The setup gives the identity and fails the
     case when the replace ref is not there.

### 0-409. The WebFetch guard's refusal names another way out, and reads the session's marker by itself

**Track:** Factory – bug naprawa
**Type:** security · **Priority:** Low · **Status:** Open. Found by the review of PR #820, round 3 (2026-12-18).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** — · **Related:** #0-401
**Touches:** factory (`profitbuild/factory`: `plugins/autopilot/hooks/webfetch-allowlist.sh`, `hooks/_lib.sh`,
`hooks/test-hooks.sh`; here: `.factory/plugin.pin` and the pinned copy: owner-only)

**Problem.** Two non-blocking findings on factory PR #47's code (#0-401), as pinned by PR #820:
1. (Security, FAC-S01.) When an agent other than the verifier fetches outside the autopilot's session, the refusal
   ends "start the agent again, or search with WebSearch". An agent that reads untrusted text is told of another tool
   that sends data out. Harmless today (the autopilot's settings deny WebSearch, the owner's session asks for it), but a
   refusal names no other way out of a guard.
2. (Architecture, ARC-02.) `webfetch-allowlist.sh:63` compares `FACTORY_SESSION` itself instead of reading it through
   `_lib.sh`, where `autopilot_only` reads it: a change of the marker is two edits. It decides only the refusal's text,
   not the guard's answer. `autopilot_only` cannot be called as it is (it exits on the owner's session).

**Acceptance criteria (draft).**
AC1. The refusal names no other tool; it says to start the agent again (and why), nothing more.
AC2. The marker is read in one place of `_lib.sh` (a helper that `autopilot_only` and the WebFetch guard both call).
AC3. `test-hooks.sh` checks the refusal's text in both sessions (the marker set, and dontAsk without it), and that it
     does not name WebSearch.
AC4. The pin moves here to the factory commit that does it.

---

### 0-410. Nothing checks the `@Index` annotations of incident-, escalation-, oncall- and postmortem-service

**Type:** tech-debt · **Priority:** Low · **Status:** Open (split from #0-36 in its `/ready`, 2026-12-20)

**Problem.** #0-36's problem, in the four services it left out: `Incident`, `IncidentHistory` and `AuditEvent`
(incident-service), `EscalationTask` (escalation-service), `OncallSchedule` (oncall-service) and `Postmortem`
(postmortem-service) list indexes in `@Table(indexes = ...)` that no test compares with the migrations.

**Approach.** As #0-36 did in notification-service (its test, `NotificationIndexSchemaIntegrationTest`, once merged): one
Testcontainers test per service that reads `pg_indexes` and the entities' annotations. Split per service at `/ready`.

### 0-411. Nothing checks a stored enum's values against its column's `CHECK`

**Type:** bug · **Priority:** Medium · **Status:** Open (found by the analysis of #0-384, 2026-12-20)
**Related:** #0-384, #0-36, #0-410

**Problem.** Most columns that store an enum (`@Enumerated(EnumType.STRING)`) carry a `CHECK (… IN (…))` listing its
values. `ddl-auto: validate` compares tables, columns and types only (Hibernate 6.6's `AbstractSchemaValidator`), so an
enum value its `CHECK` lacks passes the start and fails every INSERT of it at runtime. It happened: `AuthToken.Type`
gained `MFA_SESSION` and `MFA_SETUP_REQUIRED` without a migration, and sign-in with MFA failed with a 500 until V18
(backlog #0-51). Since then `AuthRepositoryIntegrationTest` stores every value of `AuthToken.Type` and of
`AuthEmailType`; no other enum is tested. #0-384 now puts the migration reviewer on the panel for every enum change, and
MIG-03 asks it to compare the values: a review, not a test.

**Approach (to decide at `/ready`).** One test per service with a database, on the migrated schema: for each entity
attribute stored as an enum, every value is accepted by its column's `CHECK` (an INSERT per value, or the constraint's
definition read from `pg_constraint`). The same setup as #0-36's index test; whether the two share it is decided then.
A column without a `CHECK` (user_roles.role since V8) is skipped and named.

---

### 0-412. The path gate does not see a file whose name git quotes

**Track:** Factory – bug naprawa
**Type:** bug · **Priority:** Low · **Status:** Open (found by the security review of profitbuild/factory#49, 2026-12-20)
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** — · **Related:** #0-384
**Touches:** factory (`profitbuild/factory`: `plugins/autopilot/scripts/changed-paths.sh`,
`plugins/autopilot/profiles/spring-boot/paths.sh`, their tests; here: `.factory/plugin.pin` and the pinned copy:
owner-only)

**Problem.** `changed-paths.sh` and the profile's `paths.sh` read file names from `git diff --name-only` and
`git grep -l`, which quote a name with a byte outside ASCII (`core.quotePath`, on by default):
`"m/src/main/java/n/Za\305\274\303\263\305\202\304\207.java"`. The patterns that end in `\.java$`, `\.sql$` or a
directory then do not match it, so such a file calls no reviewer (an entity, an enum, a migration) and is in no area
(tested 2026-12-20). Rare in Java, where a class's name is its file's, but the gate must not depend on it.

**Approach.** Read every list with `-z` (or `-c core.quotePath=false`) in both scripts, the same way; a case per script
with such a name.

**Acceptance criteria (draft).**
AC1. A changed entity, enum and migration with a non-ASCII name call the migration reviewer; a changed file with one
     is in its area.
AC2. The path lists of `changed-paths.sh` and `paths.sh` are read the same way.
AC3. `paths.sh`'s comment on `git grep`'s exit code says 1 is "no match" (it says "no such file"; the architecture
     review of PR #823).
AC4. The pin moves here to the factory commit that does it.

---

### 0-414. Every run names each of the owner's queue rows it passes over, about 52 on today's queue

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Low · **Status:** Open. From the architecture review of #0-402's pin pull request (2026-12-20).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** — · **Follow-up of:** #0-402
**Touches:** factory (`profitbuild/factory`: `plugins/autopilot/scripts/next-item.sh`, `plugins/autopilot/tests/test-queue.sh`; here: the pin and the pinned copy: owner-only)

**Problem.** Since #0-402 `next-item.sh` names in `skipped` every `human-only` row it passes over before the row it takes,
so that a run's record says why it took a later row. The factory's plan stands first in `.ai/plan/queue.md`: 52 open
`human-only` rows before the product's. `backlog-autopilot.js` (lines 754 and 767) joins every entry of `skipped` into the
run's log line and into a NOTHING_TO_DO reason, so each one carries about 3 to 4 KB of one repeated sentence.

**Approach.** One entry for the owner's rows: their count, and the first and last of them (`#0-403 … #0-368: 52 human-only
rows, the owner's`), not one per row; a High bug passed over stays named on its own.

**Acceptance criteria (draft).**
AC1. With any number of `human-only` rows before the row taken, `skipped` holds one entry for them, naming their count and
     the first and last item; a test checks it with one and with three.
AC2. The other entries of `skipped` (a High bug passed over, the head that cannot start) are unchanged.
AC3. The pin moves here to the factory commit that does it.

---

### 0-415. An unverifiable claim reaches the owner without anyone trying to settle it

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Medium · **Status:** Open. From the analysis of package 6 (#0-356, #0-334; the owner,
2026-12-21). It takes over #0-356 (whose stop #0-367 removed) and #0-369 (a claim about the change's own behaviour
becomes a test: one round for both, review round 1 of this reshaping, ARC-02). Narrowed to a test by its
`/autopilot:research` (the owner, 2026-12-22): a dependency's sources, #0-355's option B, are #0-418, after this round's
counts.
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** —
**Touches:** factory (in `profitbuild/factory`: `plugins/autopilot/workflows/backlog-autopilot.js`,
`plugins/autopilot/agents/implementer.md` and `implementer-light.md`, a script under `plugins/autopilot/scripts/` that
resets the branch, `plugins/autopilot/profiles/spring-boot/profile.json` and `plugins/autopilot/schemas/profile.schema.json`
(the profile's test paths), `plugins/autopilot/skills/ship-record/SKILL.md`, `plugins/autopilot/rules/audit.md`, their
tests under `plugins/autopilot/tests/`; `.factory/plugin.pin` here: owner-only), docs (`docs/ai-factory.md`, ADR-0037
amended)

**Problem.** Since #0-367 a claim the verifier answers `unverifiable` no longer stops the run: it goes on to acceptance
and ships a ready PR labelled `needs-decision`, the claim quoted first. Nobody tries to settle it before: the implementer
never gets it, acceptance does not see it, and the owner settles it alone at review. Every such claim so far was about
how a dependency's code behaves (#0-86: three about Spring Boot's classes; #767: Spring Boot's listener order), and the
owner settled each with a test or the dependency's code (`javap`, a real start); #767's own tests already showed it.
The verifier has no source for that (#0-355): it reads the gate's artifact and six advisory hosts.

**Decided (the owner, 2026-12-21).** Before the run ships a claim as a decision, the implementer tries to settle it,
with no new network. An agent with web search is not part of it: a page or a search result is anyone's text, so it
could at most add evidence for the owner, never settle a claim; it comes only if this round settles too few (to measure
on the runs).

**Decided (the owner, 2026-12-22, its `/autopilot:research`).**
- **A test only.** A test shows the behaviour of the version the change resolves, in this product, which a source can
  only suggest, and each of the four claims so far could be (PR #767's own tests already showed its claim). A dependency's sources (#0-355's option B)
  are #0-418, started only when this round's counts (AC4) show claims a test did not settle: they add a download, a
  checksum, files the verifier reads and a wider read scope, for a case not seen yet.
- **The round is outside the limit of three**, after the panel approves in any round, and the delta is judged under the
  round-3 rules (only correctness and security can still block), with no fix after it: the precedent of the acceptance
  fix (`backlog-autopilot.js`, its `fix-acceptance` branch), not a second kind of round.
- **The dimensions that raised the claims, plus security and general**, judge the delta, as in every round 2+: the
  new test runs in the gate.
- **Who decides that a test settles a claim:** the dimension that raised it, by leaving it out of `unverified` on the
  re-run; `openClaims()` already reads each dimension's latest word, so no new mechanism. The verifier reads only the
  gate's files, not the branch's test code. A claim counts as settled only when both hold: the implementer named a test
  for its id and the dimension left it out; either alone ships it as the owner's decision (fail closed, review round 1
  of this narrowing, FAC-A02).
- **Never worse than today.** The delta may change only the profile's test paths. Any other path, a red gate, a
  blocking finding, or an implementer that gives no answer, a malformed one or throws: a script resets the branch to
  the head before the round (it is not pushed yet) and the claims ship as `needs-decision`, as today (#0-367). So do a
  reviewer's `NEEDS_HUMAN`, an upheld dispute or an invalid verdict on the round's delta, and a verifier with no answer
  in the round: the delta is dropped, so what they objected to is gone (review round 3 of this narrowing, FAC-A02).
  After a reset the claims that ship are those of the verification before the round: the round's verdicts do not count
  for `openClaims()`, or a claim a dimension dropped for the test the reset removed would be lost (review round 4). A claim
  the verifier refutes in the round stops the item, as after the acceptance fix (`backlog-autopilot.js`, its
  verification after `fix-acceptance`): the change rests on a fact shown false, which a reset would hide (review
  round 2 of this narrowing, FAC-A02).
- **Once per item, before acceptance.** The round runs after the panel's approval only; claims the verification after
  an acceptance fix leaves unsettled ship as today, with no second round (the agent budget, AC7), and the acceptance
  fix's review sees the round's tests as part of the change (review round 2, ARC-02).
- Measured for it: the local Maven repository holds no `-sources.jar` (a build never downloads one), so option B
  downloads, never copies (#0-418).

**Acceptance criteria.**
AC1. When the verifier answers `unverifiable` on an approved round, the run gives those claims, by id, to the
     implementer once (a mode of its own), then runs the gate, the dimensions that raised them plus security and
     general on the delta under the round-3 rules, and the verifier; a claim still `unverifiable` reaches the PR's
     decision. The round does not count toward the limit of three rounds, and runs after an approval in round 3 too;
     it runs once per item, before acceptance, never after an acceptance fix (a test of the workflow with a fake
     agent()).
AC2. The implementer settles a claim only by a test the gate runs, or leaves it with a reason; it never rewrites a claim.
     Its answer names, per claim id, the test or the reason. A claim is settled only when the implementer named a test
     for its id and every dimension that raised it left it out of `unverified` on the re-run; a test named for a claim
     a dimension still lists, or a claim dropped with no test named, ships as the owner's decision. A reworded claim cannot be
     told from a new one, so a dimension whose re-run adds any claim settles none of its old ones: a claim it rewords
     reaches the decision in both wordings, never as settled by the test named for the old one. After the round, every
     later `openClaims()`, the verification after an acceptance fix included, applies this rule: a claim a dimension
     dropped counts as settled only with a test named for its id (review round 5 of this narrowing, FAC-A02; a test of
     each).
AC3. The round's delta touches only the profile's test paths (a field of `profile.json`, `src/test/` for spring-boot);
     on any other path, a gate that does not pass, a blocking finding, or an implementer's answer missing, malformed or
     thrown, a reviewer's `NEEDS_HUMAN`, an upheld dispute or an invalid verdict on the delta, or a verifier with no
     answer in the round, a script resets the branch to the head before the round and the run ships the claims as
     today, the claims of the verification before the round, never fewer (the round's verdicts do not count for
     `openClaims()` after a reset); a claim the verifier refutes in the round stops the item (a test for each).
AC4. The PR's record (`ship-record`) says, for each claim, whether the round settled it and by which test, or why not,
     and the audit's stage table (`plugins/autopilot/rules/audit.md`) has the round, so the audit counts how many
     claims it settles (what decides #0-418 and an agent with web search).
AC5. #767's claim (`ver-65689f6d`, Spring Boot's listener order) is settled by a test of the round, in a replay of its
     claims.
AC6. #0-361's `ver-e9fab8e2` (the class's own `@TestPropertySource` wins over a composed one on a conflicting key, a
     claim about the change's own behaviour, #0-369's AC2) is settled by a test of the round, in a replay of its claims.
AC7. The agent budget (`MAX_AGENT_CALLS`, 45) still holds a run with three review rounds, an acceptance fix and this
     round, or is raised with the reason.
AC8. ADR-0037 and `docs/ai-factory.md` say it; the pin moves here to the factory commit that does it.

---

### 0-416. One long command stalls a guard until its timeout, and no guard's entry sets a timeout of its own

**Track:** Factory – bezpieczeństwo
**Type:** security · **Priority:** Medium · **Status:** Open. Found 2026-12-21 while measuring the factory's CI for
#0-413; the owner, in an interactive session (the first entry of #0-417's log).
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** — · **Related:** #0-413, #0-162 (ADR-0039: the guards fail closed), #0-417
**Touches:** factory (`profitbuild/factory`: `plugins/autopilot/hooks/hooks.json`, `plugins/autopilot/hooks/_lib.sh`, `plugins/autopilot/hooks/test-hooks.sh`, `plugins/autopilot/checks/check-hook-entries.rb` and its cases, `plugins/autopilot/tests/_run.sh` and `test-runners.sh` (#0-413's leftovers); here: the pin and the pinned copy: owner-only)

**Problem.**
- **The guards' tokenizer is quadratic.** `shell_words` (`plugins/autopilot/hooks/_lib.sh:167`), which every Bash guard
  uses to read a command, walks it one character at a time (`${s:$i:1}`, `tok="$tok…"`). Its time grows with the
  square of the command's length.
  - Measured on Linux with `git_path_unsafe` on one word of 10,000 / 20,000 / 40,000 / 70,000 characters: 5.6 / 14.5 /
    47 / 70 s. `LC_ALL=C` changes little: 4.6 / 11 / 31 s.
- **No guard's entry sets a `timeout`**, so each runs for up to Claude Code's default of 10 minutes
  ([hooks reference](https://code.claude.com/docs/en/hooks)).
- **What it allows: a stall, not a bypass.** Every one of the 21 entries of `hooks.json` has `"onFailure": "block"`
  (ADR-0039, #0-162; `check-hook-entries.rb` fails an entry without it; `preflight.sh` refuses a Claude Code older than
  2.1.295, which honours it). A guard that runs out of time therefore blocks the call.
  - An agent that writes one command a few hundred kilobytes long, by mistake or led by text it did not write, holds
    the run for up to 10 minutes on that call, then is refused.
  - The same code slows CI: `test-hooks.sh`'s case of #0-400 alone takes 71 of its 95 s, and #0-413's parallel runner
    gained little because of it.
- **Confirmed, not found broken:** on Claude Code 2.1.353 (`claude -p`, a scratch directory, 2026-12-21):
  - a hook that runs past its `timeout` without `onFailure` → the Bash call ran;
  - the same with `"onFailure": "block"`, as every entry here has → blocked.

  This was first reported as a bypass by mistake. A search that never ran was read as "no entry sets it", and
  #0-417's review caught it before anything shipped (SF-2026-01 tells it).

**Approach.**
- A bound on the command's length in `shell_words`: a command longer than the bound is refused at once, as fail-closed
  as any other refusal.
- `shell_words` reads each run of plain characters at once, with one regular expression, in place of one character at a
  time.
- An explicit `timeout` on every entry, short enough that a stall cannot hold a run for long, and checked.

**Acceptance criteria (draft).**
AC1. A Bash command longer than a stated bound is refused by the guards with a reason that names the bound; a case in
     `test-hooks.sh` checks it, and the bound is above any command the agents' definitions ask for.
AC2. `shell_words` takes time linear in the command's length: a test reads a command just under the bound in under 2 s,
     and every existing case of `test-hooks.sh` passes unchanged.
AC3. Every entry of `hooks.json` has an explicit `timeout`, and `check-hook-entries.rb` fails an entry without one, with
     cases. `"onFailure": "block"` stays on every entry.
AC4. #0-413's leftovers in `tests/_run.sh` and `test-runners.sh` (review round 2 of factory#51):
     - the "stopped" case's wait loop ends as soon as the hanging file has started;
     - a TERM exits 143;
     - the header says that a signal ends the caller's shell.
AC5. The time of `Test` and `Test (git 2.43)` on the factory pull request is recorded here and in #0-413's section.
AC6. SF-2026-01 in #0-417's log is marked fixed with this item's pull requests.
AC7. On the Claude Code the autopilot runs (the devcontainer's pin, 2.1.328 on 2026-12-21), a guard's hook that runs
     past its new `timeout` blocks the call: checked once in the devcontainer, the way SF-2026-01's cases were, and
     recorded here (the review of #0-417, round 2: the preflight's 2.1.295 floor only implies it).
---

### 0-417. Nothing records the factory's security findings: what was found, in what situation, and what was decided

**Track:** Factory – bezpieczeństwo
**Type:** security · **Priority:** High · **Status:** Open. The owner, 2026-12-21, after #0-416's finding: "every
observation about the factory's security, its approach and how its security features are built, in one file of its own".
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** — · **Related:** #0-416 (its first entry), README "Infrastructure Hardening"
**Touches:** factory (`profitbuild/factory`: a new `docs/security-findings.md`, `README.md`, `CONTRIBUTING.md`; here: `README.md` "Infrastructure Hardening" (its "AI factory" part points there), `BACKLOG.md`)

**Problem.** The factory's security is spread over places that each keep a part, and none keeps a finding whole:
- README "Infrastructure Hardening" ("AI factory (unattended agents)") lists the controls and known gaps as they are
  now, without how one was found, the situation it was found in, or why it was decided so;
- the review rules (`factory.md`, FAC-S01..S06) say what a change must keep;
- the backlog keeps a finding only until its item is done, then it is a closed item among hundreds in BACKLOG-DONE;
- review records and this conversation's memory keep the rest, where nobody looks.

What would get lost is the reasoning. #0-416's finding (one long command stalls a guard until its timeout; ADR-0039
keeps the call blocked then) was first reported as a bypass by mistake, and the review that caught it is the lesson:
the next session working on the guards should find both, with their tests, without knowing to look for them.

**Approach.** One file in the factory's repository, `docs/security-findings.md`, since the findings are about the
factory's code and serve every product it runs. It is a log, newest first, one entry per finding or observation, each
with:
- **an id and a date**: `SF-<yyyy>-<nn>`;
- **the context**: what was being done when it was found, and by whom;
- **the situation**: the threat, who can act and with what input, and what they reach (a scenario, not a rule);
- **the evidence**: the commands and results, measured or only reasoned, said which;
- **the assessment**: severity, what holds it today, what does not;
- **the decision and its state**: the item that fixes it ("to be fixed by", then "fixed by" with its pull requests), or
  "accepted" with why.

README's inventory stays the state of the controls and points to the entries. An entry is never removed, only marked
fixed or superseded.

**Disclosure** (review round 1): the factory's repository is public. A finding that would let someone get past a
control goes into the log only with its fix or after it; until then it lives in its backlog item, described without a
recipe. A finding that does not (a stall that fails closed, a control confirmed, a false alarm) may go in at once.

At first only the owner's sessions write it, as part of the pull request that finds or fixes the issue. Agents that
propose an entry are later work (the owner, 2026-12-21: wanted, not now).

**Acceptance criteria (draft).**
AC1. `docs/security-findings.md` exists in `profitbuild/factory` with its rules at the top (what an entry holds, who
     writes it, never removed, the disclosure rule), and its first entry SF-2026-01 is #0-416's finding, whole: the
     context (measuring CI for #0-413), the situation (a long command stalls a guard; ADR-0039 keeps the call blocked),
     the evidence (the timings and the cases of 2026-12-21), the false alarm and how review caught it, the assessment
     and the decision (#0-416).
AC2. Factory's `README.md` and `CONTRIBUTING.md` point to it; this repository's README "Infrastructure Hardening"
     ("AI factory") says where the findings are.
AC3. An entry names no product's customer data, no secret and no exploit beyond what its fix needs to be understood
     (the factory's repository is public).
AC4. A follow-up item is written for agents to propose entries (the owner's wish, 2026-12-21), not done here.

---

### 0-418. A claim about a dependency's code has no source the verifier can read

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Low · **Status:** Open, deferred (the owner, 2026-12-22, the `/autopilot:research` of
#0-415): #0-355's option B, split off #0-415. It starts when #0-415's counts (its AC4) show claims about a
dependency's code that a test did not settle; none so far.
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-415
**Touches:** factory (in `profitbuild/factory`: `plugins/autopilot/workflows/backlog-autopilot.js`,
`plugins/autopilot/agents/verifier.md`, a script under `plugins/autopilot/profiles/spring-boot/` that downloads sources,
`plugins/autopilot/hooks/read-scope.sh` and its entry in `plugins/autopilot/hooks/hooks.json`, their tests;
`.factory/plugin.pin` here: owner-only), docs (`docs/ai-factory.md`, ADR-0037 amended)

**Problem.** A claim about how a dependency's code behaves that a test cannot show well (thread safety, a path no test
reaches) still ships as the owner's decision after #0-415's round: the verifier reads only the gate's artifact and six
advisory hosts (#0-355).

**Found by #0-415's analysis (2026-12-22, measured).** The local Maven repository holds no `-sources.jar` (a build never
downloads one), so the sources are downloaded, not copied. Maven Central publishes a `.sha1` beside the sources jar
(`spring-boot-3.5.16-sources.jar`: equal to the file's own; no `.sha256`). Maven 3.9's default checksum policy is
`warn`, so `dependency:get` would only warn on a mismatch: a script compares the sums itself. Both Maven Central hosts are
already in the container's firewall and `repo1.maven.org/maven2/` in the verifier's allow-list: no new network.

**Approach (draft).** The verifier, answering `unverifiable`, may name the artifacts (`groupId:artifactId`) whose
sources would settle a claim; a script of the gate takes only those in the head's `dependency-tree`, at its version,
downloads the sources jar and its `.sha1` from Maven Central into a new directory (one that exists is refused), never
from the local repository, compares the sums, unpacks it with an index of its files (the verifier has no Glob), and the
verifier answers again. No agent chooses the classes for it.

**Acceptance criteria (draft).**
AC1. The script downloads only artifacts of the head's dependency tree, at its version, and refuses a sum that differs,
     a missing `.sha1` and an existing directory (a test for each).
AC2. `read-scope.sh`'s verifier scope names the new files, and `test-hooks.sh` shows the verifier still reads nothing
     else.
AC3. #767's claim (`ver-65689f6d`) is answered `verified`, with a source and a quote, in a replay of its claims.
AC4. ADR-0037 and `docs/ai-factory.md` say it; the pin moves here.
