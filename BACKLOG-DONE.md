# Backlog: done

Finished backlog items, with the PR that delivered each, so that every `backlog #N` reference in code,
Javadoc and commits stays resolvable. Open items are in [`BACKLOG.md`](BACKLOG.md).

Moved here from `BACKLOG.md` on 2026-10-05: the agents that pick work read `BACKLOG.md` on every run,
and finished items there only cost context and invite re-doing them. The `shipper` agent and the
`/ship` skill append a row here and move the item's section from `BACKLOG.md` to the end of "Details" below, in the
PR that finishes it (its row links to it), so the history of its decisions stays readable without costing the
agents that read `BACKLOG.md`; an
item delivered by the autopilot also carries the `autopilot` label on its PR. An item closed without
being implemented is recorded here too, with the decision instead of a PR, so its number stays
resolvable.

| # | Title | Delivered in |
|---|---|---|
| 0-1 | Escalations notify the `escalateTo` user, falling back to the tenant's PRIMARY, then to the configured addresses (the addresses were removed by #0-18) | PRs #411, #413, #414, #415 |
| 0-18 | Tenant content only reaches members of the tenant: no fallback address, `UNDELIVERABLE` status (V6), content-free rate-limited operator alert by email, a `NOTIFICATION_UNDELIVERABLE` audit event type of its own (`shared`), skipped channels reported, Slack shared-channel broadcast off by default, a Slack id the channel would ignore is no address | PR #416 |
| 0-19 | An oncall-service outage is no longer read as "nobody on call": the two decisive lookups throw, the entry stays PENDING until the lookup has been failing for a retry window (from its first failed lookup), then UNDELIVERABLE; a scheduler run stops after a processing budget | PR #416 |
| 0-10 | `NotificationScheduler` loads a capped page of PENDING entries, oldest first (`notification.scheduler.batch-size`, default 200), and a run stops after a processing budget validated against the ShedLock | PR #416 |
| 0-11 | Service tokens were rejected by `JwtAuthFilter`: per-tenant, per-audience service tokens, `ServicePrincipal`, real-token filter tests, fallback metric, tenant-id validation, escalation client timeouts, correct oncall URL default | PR #413 |
| 0-12 | `teamId` now flows through all 5 `IncidentEvent` records (`shared`) and `NotificationQueueEntry` (V7); the PRIMARY on-call lookup (every event type, and the escalation fallback) is team-scoped via oncall-service's already-team-aware `/current?teamId=...`. Also fixed the dead SECONDARY/MANAGER escalation chain found along the way: `IncidentOpenedEvent` never carried `teamId`, so `EscalationTask.teamId` was always null and `EscalationScheduler` always skipped team-scoped on-call routing | PR #417 |
| 0-27 | CLAUDE.md's "Between teams of one tenant the default is also 'no'" sentence is now true — closed by #0-12 | PR #417 |
| 0-26 | `NOTIFICATION_OPERATOR_ALERT_EMAIL` patched in the app-config ConfigMap for every overlay: dev mirrors docker-compose's `operator@incident-platform.local` (mailhog); staging/prod get a placeholder `ops@incident-platform.local` (this repo has no real domain anywhere), commented to replace before a real deployment | PR #417 |
| 0-21 | Slack is per tenant: each tenant connects its own workspace (`SlackWorkspace`, V17, one active per tenant via a partial unique index, bot token AES-256-GCM under a separate `slack.encryption-key`, admin API `/api/v1/slack-workspace`, manual token paste). notification-service reads it through `CachingSlackWorkspaceClient` (60 s TTL, bounded, Micrometer `cache.*` meters) over `SlackWorkspaceClientImpl` (Resilience4j, fallback throws). The global bot token/channel/broadcast config is gone. An auth-service outage skips only Slack, except when Slack was the only channel (PENDING, then `SLACK_WORKSPACE_UNAVAILABLE`). ACK via Slack is off until the OAuth install: #0-35. Follow-ups: #0-32, #0-33, #0-34 | PR #422 |
| 0-30 | Decided and implemented: a service that needs auth-service-owned tenant data pulls it over a narrow HTTP call with a service token `aud=auth-service`, accepted on exactly one `ROLE_SERVICE` endpoint (`GET /api/v1/internal/slack-workspace`), cached briefly by the caller. Kafka replication was rejected for a single consumer. Decision recorded in `.ai/context/project.md` and CLAUDE.md; the identity/config split it raised is #0-31 | PR #422 |
| 0-9 | `NotificationLog`'s `@Index` list named V1's three indexes, dropped by V2 (and V5 replaced one of V2's); it now mirrors V2/V5 and says the migrations are the source of truth. A check against the real schema is #0-36 | PR #424 |
| 0-16 | Alert sources authenticate with Integration API keys (A1): ingestion-service runs `ApiKeyAuthFilter` (`ApiKey`/`Bearer ipl_…`) and introspects the key's SHA-256 in auth-service with a tenant-less purpose token accepted on that one route only (deny by default elsewhere); 60 s cache = revocation window; 401 = definite "no", 503 + `Retry-After` = can't check; per-IP failed-auth limiter before the lookup; `hasRole('SERVICE')` removed from ingest, and ingestion accepts no service tokens. Platform alerts out of band (B3): Watchdog to a dead man's switch, critical to operator email, all to the reserved `platform-operator` tenant (invite-bootstrapped admin). Alertmanager/Prometheus pinned, rules/routes validated in CI. The 30-day `system` token, its refresher and script are gone. Only TENANT keys introspect as active (a personal key gets `active:false`). Decision in `.ai/context/project.md`. Follow-ups: #0-37..#0-46. Rejected then: a cross-tenant "create tenant" endpoint (the operator tenant bootstraps itself, `OperatorTenantBootstrap`); reversed narrowly for customer tenants by #0-80 | PR #425 |
| 0-47 | Creating a user by invite failed on a real database (bug since `e7290db1`, exposed by #0-16's `OperatorTenantBootstrap`, which crashed auth-service at startup): `User.version` and `SlackWorkspace.version` were initialised to `0L`, so Spring Data saw a new entity as existing, `save()` merged instead of persisting and `UserService.createUser` kept the transient instance (`TransientPropertyValueException AuthToken.user -> User`). Both fields are now left `null` until persist; a Testcontainers test saves a new `User` + `AuthToken` the way production does. Unit tests mock repositories and V1_1 seeds users by SQL, so nothing caught it | PR #426 |
| 0-50 | Accept-invite, reset-password and refresh-token rotation failed with `LazyInitializationException` on a real database (bug since `f3d05fd`): `AuthTokenRepository.markUsedIfUnused` had `clearAutomatically = true`, so `consumeToken` detached the token and its lazy `User` proxy before every caller used `token.getUser()`. The single-row claim no longer clears the persistence context; `consumeToken` sets the same `usedAt` in memory. Testcontainers tests now drive accept-invite, reset-password and refresh rotation through the real services; MFA goes through the same `consumeToken` path (service unit tests mock the repositories, and #0-47 had kept anyone from reaching accept-invite) | PR #428 |
| 0-51 | MFA login failed with a 500 on a real database (bug since `372ac32`/`efe96a9`): `chk_auth_token_type` (V2/V6) allowed only INVITE, PASSWORD_RESET and REFRESH, while `AuthToken.Type` also has `MFA_SESSION` and `MFA_SETUP_REQUIRED`, so neither token could be stored. V18 widens the constraint to all five types. `AuthRepositoryIntegrationTest` now stores a token of every `AuthToken.Type` (a new type without a migration fails CI) and drives MFA verification with a TOTP code through the real `MfaService` | PR #430 |
| 0-49 | The operator admin invite could be lost for good (email permanently failed while SMTP was down, or the 7-day token expired unaccepted): `OperatorTenantBootstrap` did nothing once the tenant had any user and `resend-invite` needs an admin. It is now a reconciler (`@Scheduled` + ShedLock, ~30 s after start, then hourly) that checks for an admin who can log in, re-invites the configured admin through `ResendInviteService` when the latest invite permanently failed or no valid token is left, leaves an invite in flight alone, and never creates a second admin or deletes a user (an unexpected state is an ERROR for a human). Gauge `platform.operator.admin.pending` + alert `OperatorAdminNotActivated` (critical, 1 h, promtool-tested). Rejected: re-invite only at startup, never giving up on INVITE emails, a manual reinvite flag. Outbox retry policy for all emails: #0-52 | PR #431 |
| 0-52 | Auth emails (invite, password reset) no longer give up after 3 attempts 5 minutes apart. The outbox (V19, recreated) records the intent to send: the request path only INSERTs through `AuthEmailRequestService`, and `AuthEmailScheduler` is the only writer after that. Per attempt it closes entries no longer worth sending (SUPERSEDED: newer request, accepted invite, missing user; PERMANENTLY_FAILED: deadline passed), otherwise invalidates the user's earlier tokens of the type and creates the token it sends, so no raw token is ever stored and the link is valid for its full lifetime from sending. Failed sends are retried on `AuthEmailRetryPolicy`'s backoff (1m, 5m, 30m, 2h, then every 6h) until the deadline (7 days / 15 minutes); two lanes with their own batches, a processing budget checked against the ShedLock at startup, state-guarded conditional UPDATEs instead of `@Version` (one writer), a daily purge of terminal rows. Counters `auth.email.send{type,outcome}` and `auth.email.permanently_failed{type,reason}`, alerts `AuthEmailDeliveryFailing` (critical) and `AuthEmailPermanentlyFailed` (high), promtool-tested. Fixed with it: resend-invite / forgot-password over a FAILED entry returned 500 (unique index) or, with a concurrent scheduler write, 409 instead of forgot-password's 202 — they no longer touch existing rows. The table was dropped rather than migrated (not in production); from the first production release, schema changes must stay compatible with the previous release | PR #432 |
| 0-54 | Closed by #0-52's redesign rather than by encryption: the outbox no longer stores the raw token at all — the scheduler creates the token when it sends the email and only its SHA-256 is kept, in `auth_tokens` | PR #432 |
| 0-53 | `AuthEmailOutboxRepository.findLatestByUserIdAndType` returned `Optional` from an unlimited `ORDER BY` query, so the second resend of an invite or a repeated password reset threw `IncorrectResultSizeDataAccessException` (500). Replaced by the derived `findFirstByUserIdAndEmailTypeOrderByCreatedAtDesc`; Testcontainers test with two entries | PR #431 |
| 0-57 | No coverage rule had ever run: surefire's explicit `<argLine>` replaced the `argLine` property set by `jacoco:prepare-agent`, so the agent never attached, no `jacoco.exec` was written and `jacoco:report`/`jacoco:check` skipped themselves in every module, locally and in CI. `<argLine>` now starts with `@{argLine}`. The PR comment (`madrapps/jacoco-report`) never failed a job either (its thresholds only pick an emoji), and was never posted (read-only `GITHUB_TOKEN`, error hidden by `continue-on-error`); it now writes to the job summary, keeping the job's token read-only. A new CI step runs `diff-cover` (pinned) over the JaCoCo XML and fails a PR when under 60% of its changed Java lines are covered, and a missing report fails it too. `report` now has the same excludes as `check`. Measured at the fix: every module above 60% LINE (`shared` lowest, 67.8%); `shared`'s tenant classes: #0-58 | PR #433 |
| 0-59 | Every workflow declares its `GITHUB_TOKEN` scope instead of inheriting the repository setting: `contents: read` at workflow level, and only the jobs that need more widen their own token (`detect-changes` adds `pull-requests: read` for `dorny/paths-filter`; both Snyk jobs add `security-events: write` for the SARIF upload, which used to be granted to the whole workflow). Follow-ups: #0-60, #0-61, #0-62 | PR #434 |
| 0-60 | Every `uses:` in `.github/workflows/` names a full commit SHA with its tag in a comment, pinned to the commit each tag pointed at (no version change); Renovate keeps both current through `helpers:pinGitHubActionDigests` (the old "pin to SHA" rule pinned nothing); every `actions/checkout` sets `persist-credentials: false`, so no later step can read `GITHUB_TOKEN` from `.git/config`; the repository setting "Require actions to be pinned to a full-length commit SHA" is not part of the PR: it was turned on manually on 2026-09-29, after the PR merged and the run on `main` was green | PR #437 |
| 0-61 | The Snyk CLI in both `snyk.yml` jobs is the standalone binary at a version pinned in the workflow's `env`, checked against a SHA-256 kept next to it (`sha256sum --check --strict`) before it runs, instead of `npm install -g snyk` (unpinned, a Node wrapper with an unbundled `@sentry/node ^7` range); `SNYK_TOKEN` reaches only the scan step as an environment variable, with no `snyk auth` writing it to argv and a config file; version and checksum are bumped by hand, since Renovate cannot compute the checksum. README's hardening section became `## Infrastructure Hardening` | PR #440 |
| 0-63 | The k8s base ConfigMap set `SPRING_PROFILES_ACTIVE: "dev"`, inherited by every overlay: the rendered prod and staging manifests started incident-service with the dev profile, enabling `DevSecurityConfig` and the unauthenticated `GET /dev/token` (an ADMIN JWT for any tenant, accepted by all seven services through the shared HS512 secret) — not routed by the Ingress, but reachable from any pod since there is no NetworkPolicy; `DevTokenController`'s startup guard could not catch it, as it only rejects a missing dev profile. The base now sets no profile, `k8s/overlays/dev` adds it, and the `validate-k8s-manifests` CI job fails if the rendered staging or prod overlay sets any Spring profile (env var, property or flag form). Found in the 2026-09-30 infrastructure security audit | PR #441 |
| 0-78 | The services' database role `incident_app` was a Postgres superuser (checked on a running database: `rolsuper = t`): the image's `POSTGRES_USER` created it, so SQL injection in any service was command execution in the database container (`COPY ... TO PROGRAM`). Now `POSTGRES_USER` is the admin, used by no service, and `k8s/base/infrastructure/postgresql-init.sh` (one file, mounted by docker-compose, generated into a ConfigMap by Kustomize) creates `incident_app` with `NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS` as owner of the database and the `public` schema; it reads its values with psql `\getenv`, so no password is on a command line, and refuses `APP_DB_USER` = `POSTGRES_USER`. No migration needed superuser rights (the extensions are trusted). The role's password and the services' `DB_PASSWORD` have one source: `docker/.env` (both database passwords now required, no default) or each overlay's `app-secrets`, now wired to the six Deployments; the admin comes from a per-overlay `postgresql-admin` Secret, and the base `postgresql-secret` with its committed password is gone (part of #0-66). No name is hard-coded: probes, CI and the migration read `POSTGRES_USER`. Probes: the init-phase server listens on its socket only, so a socket check reported ready before the role existed (reproduced); compose's healthcheck and the k8s readiness and startup probes now use TCP, liveness the socket after the startup probe. CI: the smoke test checks the role's attributes, that it is a member of no role and that `COPY ... TO PROGRAM` is refused; a new job runs `.github/scripts/test-postgres-roles.sh` against the real image (init with a hostile password and a non-default admin, the guard, the migration). An existing database cannot be demoted in place (`incident_app` is the bootstrap role, which must stay superuser), so `docs/database-roles.md` and `docs/database-roles-migrate.sql` give the procedure: rename it to the admin, create a new `incident_app`, move ownership, in one transaction with a completeness check, passwords from the database container's environment. Because the services' role owns `public` and could plant a trigger, rule, default, view or function that runs as whoever fires it, the superuser never touches anything outside `pg_catalog` in the database: the guide's "Working as the admin" routes service data, backups and restores through an `incident_app` login (`SET ROLE` is no boundary, planted code can `RESET ROLE`; the CI job shows both cases), and the admin's `search_path` is `pg_catalog` as a second line of defence; the migration itself runs with `search_path = pg_catalog` and only `ALTER ... OWNER`, after a preflight that refuses to run while an event trigger or an extra superuser exists (it is for databases not suspected of compromise; those are restored); CI also runs the guide's backup/restore commands as `incident_app`. Not covered: the role still owns every table, so grants and RLS do not separate services (#0-67) | PR #443 |
| 0-80 | Every new database got a `ROLE_ADMIN` account `admin@incidentplatform.com` / `changeme` in tenant `default` from the Flyway Java migration `V1_1__seed_admin_user` (no deployment set `ADMIN_PASSWORD`; login returned 200, and the Ingress routes `/api/v1/auth`). `V1_1` now creates nothing (the class stays for Flyway's history); `V20__archive_default_seed_admin` archives that account and invalidates its tokens where its password still verifies as `changeme`, and leaves a changed one with a WARN. Customer tenants are now provisioned by a platform operator: `tenants` table (V21, backfilled from existing users), `POST /api/v1/platform/tenants` creates the tenant and invites its first admin in one transaction, `POST .../{tenantId}/admin-invite` reissues a lost or expired first invite (sharing `TenantAdminReconciler` with `OperatorTenantBootstrap`, #0-49, which now also records the operator tenant's row), `GET` shows one tenant's or lists tenants' metadata. Only an admin of `platform-operator` with a JWT gets in (`PlatformAccess`, in the filter chain and on every method; API keys, service and purpose tokens refused); audited as `TENANT_PROVISIONED` / `TENANT_ADMIN_REINVITED` (`shared`). This narrowly reverses #0-16's "no cross-tenant create tenant endpoint". The reissue never creates a user (an archived first admin is not revived; reopening is #0-82), provisioning refuses an id that has users, archived ones included, and V20 also revokes the account's API keys. Testcontainers tests of V20, V21 and provisioning (incl. rollback when the admin insert fails), security tests with real tokens. Guide: `docs/tenant-provisioning.md`; suspension and offboarding: #0-82 | PR #445 |
| 0-83 | The platform API (#0-80) accepted an operator admin's password alone and had no rate limit. `PlatformAccess` now also requires that the access token's session completed MFA within 12 h (`platform.mfa.max-session-age`) with a factor whose MFA_ENABLED notice was sent at least 24 h ago (`platform.mfa.enrolment-grace`): recorded on the session (`auth_tokens.mfa_verified_at`, V22) when a login finishes with a TOTP or backup code, carried unchanged by refresh rotation, cleared when the user disables MFA, and checked server-side per request (a live session only, so logout ends access at once). The grace period, plus an email to the account on every MFA enable/disable (outbox types `MFA_ENABLED` / `MFA_DISABLED`, V23) with the grace period counted from when that notice was sent (`users.mfa_enabled_notice_sent_at`, kept on the user because the outbox purges sent rows after 30 days), a password reset by email that removes a factor still within the grace period (interim, replaced by an admin reset in #0-88) and kills unfinished logins (MFA session / setup tokens), enrolment only from a live session, and existing factors enabled at least 24 h before the deploy backfilled as established by V23 (a newer one gets the grace period like any other, and an operator admin's factor never: operators re-enrol once), answers a review finding: enabling MFA needs only a password, so a password thief could enrol their own factor. Also fixed on the way: bulk UPDATEs in `AuthTokenRepository`, `ApiKeyRepository` and `MfaBackupCodeRepository` (and the new one in `UserRepository`) cleared the persistence context without flushing it, silently dropping earlier changes to other tables in the transaction. Decided against an `amr` JWT claim: only auth-service needs it, so `shared` and the token format stay unchanged; `amr` remains the path if another service needs step-up. A refusal names the failed MFA condition (`PlatformAccessDeniedHandler`). Writes are limited per operator and in total (`PlatformRateLimiter`, bucket4j + Redis, default 20/h per operator and 50/h for the platform, `@CircuitBreaker` opened by any failure), fail-closed (503) unlike ingestion's fail-open #67, with a lazy Redis connection so auth-service starts without Redis. Critical alerts `PlatformTenantProvisioningSpike` and `PlatformApiRateLimited`, high `PlatformApiRateLimitUnavailable`, with promtool tests | PR #446 |
| 0-88 | Since #0-83 a password reset by email removed a second factor still within the grace period, the only way then to undo a factor someone else enrolled with the owner's password, but one that let a mailbox alone undo MFA. A password reset now never touches MFA (NIST SP 800-63B; Okta, Entra ID, Google keep MFA on reset); `MfaService.removeFactorEnrolledWithinGrace` is gone. Instead an admin of the tenant resets another user's MFA (`POST /api/v1/users/{id}/mfa-reset`, `MfaService.resetMfaByAdmin`): factor, pending setup, backup codes and the sessions' MFA marks cleared, every session and unfinished login ended, audited as `MFA_RESET_BY_ADMIN` (`shared`, distinct from the self-service `MFA_DISABLED`). Any other user of the tenant that is not archived (deactivated ones too, so a stranger's factor goes before reactivation), admins included, never one's own account; only from the admin's own session passing the platform API's MFA rule (`MfaSessionStatusService.check`: MFA within 12 h, a factor whose MFA_ENABLED notice went out at least 24 h ago; a weaker "completed MFA" rule was found in review to let a password thief enrol a factor and reset everyone at once, or a 30-day refresh chain act weeks later), so an admin's password, a fresh factor or an API key gets 403. Resets are limited per admin and per tenant (`MfaResetRateLimiter`, fail-closed like the platform API's limiter, counted only for a reset about to happen, 429/503 with Retry-After, alerts `AdminMfaResetRateLimited` / `AdminMfaResetRateLimitUnavailable`; shared `RateLimitDecision` / `RedisTokenBuckets` with `PlatformRateLimiter`). Audit records now carry `X-Tenant-Id` from the event's tenant (`AuditEventKafkaSender`; most had none, the rest is #0-91), and the producer interceptor no longer appends a second, context-derived one. `publishAuthConfirmed` refuses to run on a request thread. The user is emailed with a notice of its own (`MFA_RESET`, V24), so a reset they did not ask for stands out from disabling MFA themselves. The MFA_ENABLED email now says: reset the password, then ask an administrator to reset MFA (in that order, or the old password's holder could enrol again). A single platform operator has no second admin: a one-off break-glass command of auth-service (`BreakGlassMfaResetRunner`, `--break-glass.mfa-reset.*`, started only by the subcommand `break-glass-mfa-reset` as the first argument (the options alone, or an environment variable left in a deployment, start nothing), no web server, no scheduled jobs (runner and scheduling share one marker condition, `BreakGlassCommand`), admins of `platform-operator` only, actor and reason without control, line-separator or formatting characters) runs the same reset, emailed, and audited as `MFA_RESET_BREAK_GLASS` with the operator's name, reason and `executedOn` (OS user and host of the process) through `AuditEventPublisher.publishAuthConfirmed` (`shared`), which waits for Kafka's acknowledgement inside the transaction, so a break-glass reset never happens unaudited; chosen over a SQL procedure, which could neither email nor audit. The platform API's grace period (#0-83) stays. A customer tenant's only admin has no remedy yet: #0-90; the admin reset's audit moves to #0-84's outbox. Testcontainers tests of the reset, the break-glass reset and its rollback without an audit acknowledgement, and a password reset that keeps a fresh factor | PR #447 |
| 0-89 | A personal API key created with a stolen password outlived the owner's recovery, and in auth-service any API key was a full session of its owner: no route checked a scope, so an admin's personal key could invite a second admin, create a tenant key or an integration, change roles or the tenant's MFA policy, each a foothold that no reset takes back. Now an API key reaches only the routes `SecurityConfig` lists for keys, with the scope each names (`/api/v1/teams` with `teams:read` / `teams:write`, the role checks kept), and every other route refuses it (`ApiKeyAccess`, deny by default like the purpose token of #0-16; MFA setup already needed a live session). A password reset, an admin MFA reset and the break-glass reset revoke the user's personal keys in the same transaction (OWASP: recovering a compromised account ends every session and credential), the count in the action's audit event (`personalApiKeysRevoked`, also on archive) and the MFA_RESET email says so; a password change does it only on request (`revokePersonalApiKeys`, OWASP ASVS 3.3.3 "gives the option"; a routine change keeps them). Creating a key emails the account through the auth email outbox (`API_KEY_CREATED`, V25): a personal key its owner, a tenant key (an integration's too) the admin who created it, one email per key showing its id (the row names the key, `api_key_id`; not the prefix, part of the secret), never merged or superseded (OWASP ASVS 2.2.3; review: a 15-minute merge let a key made right after the owner's own hide behind its notice); the name, typed by the creator, is not shown. A user may create at most 20 keys per hour, revoked and integration keys included (`ApiKeyCreationLimit`, counted in Postgres on V26's index, 429 with Retry-After; review: the creator's user row is locked first, `FOR NO KEY UPDATE NOWAIT` (not `FOR UPDATE`, which the foreign-key locks of a login or a reset in flight would have turned into spurious 429s), so one user's parallel requests cannot all pass this limit and the active-key caps with a read-then-insert check, and one finding the row busy gets a 429 at once rather than waiting on a pooled connection; the creation and bulk revocation audit events are sent after commit on a bounded executor private to `AfterCommit` (alerted by `AuditEventsDropped` when its queue drops events; a bulk revoke that revoked nothing publishes nothing), as the connection was measured to be still held inside `afterCommit`, so neither the lock nor a connection waits on Kafka), which bounds those emails against a create-and-revoke loop. Tenant and integration keys are meant to outlive their creator, so a reset keeps them (found in review: one an intruder made would survive); instead every key records who created it and from which login session (V26, personal keys backfilled from their owner), the key list filters by creator (`GET /api/v1/api-keys?createdBy=`), an admin revokes every key a user created since a given time (`POST /api/v1/api-keys/revoke-created-by`, integrations with their keys, one audit event listing them; same rights as revoking one key, so no step-up or limit: revoking is the safe direction, and a tenant without MFA must be able to clean up), the admin MFA reset can do the same in its transaction (`revokeKeysCreatedSince`), and its email counts all the tenant keys the account created that still work (an archive records the same count, `unownedApiKeysKept`; both only count keys with a recorded creator). Tenant and integration keys from before V26 have no recorded creator and are revoked one by one; V26's backfill of personal keys is not covered by a test (the test database migrates from empty). An integration revoked in bulk, through the endpoint or the MFA reset, is also audited as `INTEGRATION_REVOKED`, and the MFA reset lists the revoked key and integration ids. Not done, on purpose: a step-up (MFA) to create a key, of little use once a key cannot create anything and the creator is told. Testcontainers tests that a creation is refused at once while the creator's row is locked, that parallel creations never exceed the limit, that the creation audit is published after commit off the request thread (a stalled publish holds no connection) and not at all on rollback; MockMvc test of every route with an admin's key holding every scope (HEAD, trailing slash and dot segments included), Testcontainers tests of the revocations, the creator columns and the outbox rows | PR #448 |
| 0-84 | Audit events no longer go to Kafka from inside the action's transaction, fire-and-forget. Every service that records them (auth-, incident-, notification-, escalation-, postmortem-service) writes each event to its own outbox table (`<service>_audit_outbox`; auth V27, incident V14, notification V8, escalation V7, postmortem V5) in the transaction of the change it records, and `AuditOutboxRelay` (`shared`, ShedLock per table) sends committed rows, waiting for Kafka's acknowledgements batch by batch, retrying a failed row with backoff (5 s doubling to 5 min) and never giving it up; the relay pauses after Kafka itself failed, asks without a lock whether anything is due before taking its ShedLock lock (taking it is a write to the shared `shedlock` table), purges SENT rows after 7 days in chunks, at most 100 chunks a run. `AuditEventMessage.eventId` is new; incident-service's consumer deduplicates on `(tenant_id, event_id)` (V12, V13 built `CONCURRENTLY`), resolves the tenant header first, and sends any other unstorable record to `incidents.dead-letter` (`audit.events.rejected`, alert `AuditEventsRejected`). `AuditEventPublisher` exists only where `audit.outbox.table` is set (a bean of `AuditOutboxConfiguration`), so a service that injects it without an outbox does not start; the direct send (`AuditEventKafkaSender.send`, which lost an event whenever Kafka was slow or down) is gone, with `publishAuthConfirmed`, `AfterCommit` (#0-89's interim) and the inert `@Retryable`. The publisher refuses an event the trail cannot store (no tenant or resource, a field over its column, a metadata key naming a secret, a payload over 256 KiB), failing the action. A refusal whose transaction rolls back (`MFA_VERIFY_FAILED`) is audited after the rollback. In notification-service the `notification_log` row (or the UNDELIVERABLE status) and its audit event are one transaction; every failed send is now audited, not only a channel's own failure, and a delivered notification whose record cannot be written is no longer recorded as a failed send. In escalation-service `ESCALATION_SCHEDULED` is written with the level-2 task; `ESCALATION_FIRED` and `ESCALATION_NOTIFICATION_FAILED` follow a change already committed (or none), so a failure to write them, like a delivered notification's, is logged and counted (`audit.event.unrecorded`, alert `AuditEventUnrecorded`) rather than thrown. `max.block.ms` is 5 s in the producers of auth-, incident-, notification- and postmortem-service, so `send()` cannot hold the relay for Kafka's default 60 s; escalation-service keeps the default on purpose, as its escalation event is sent once and not retried (#0-4) and a shorter block would turn a brief outage into a lost escalation; its relay runs on its own virtual thread. `delivery.timeout.ms` is left at its default: the relay waits `send-timeout` for an acknowledgement, and a record delivered after that is resent and deduplicated by `eventId`. Table names are checked (plain lower-case, at most 45 characters, so the relay's lock name fits `shedlock.name`) in `AuditOutbox` itself as well as in its properties. Alerts `AuditOutboxBacklog` (oldest pending event over 10 min), `AuditEventsRejected`, `AuditEventUnrecorded`, all critical and emailed to the operator. An error goes into an event cut to 500 characters on one line, an unexpected exception by its type only (`AuditText`), a failed Gemini call as a fixed text: the trail is the tenant's to read, and a client library's message can quote a token-bearing URL or a response body. A failed send whose record cannot be written no longer stops the remaining channels, and an undeliverable notification alerts the operator even when its status write fails. The counters behind `AuditEventUnrecorded` and `AuditEventsRejected` exist at zero from startup (`UnrecordedAuditEvents`), so each alert fires on the first failure, not the second. Testcontainers tests per service (the migration takes the shared SQL; through the real service, the change and its audit event commit or roll back together, under the action's tenant) and a wiring test with Spring Boot's own Kafka beans. Log injection through the tenant header found in review: #0-92 | PRs #449, #450 |
| 0-91 | A Kafka record's tenant header has one writer. `TenantRecords.forTenant` (`shared`) builds every tenant record (audit, alert, incident event, dead-letter), its tenant a required, checked argument written to `X-Tenant-Id`; the payload's `tenantId` is the record's tenant and the header its copy. Incident events had no header of their own until then: `IncidentEventKafkaSender` relied on `TenantKafkaProducerInterceptor`, which stamped it from the thread's `TenantContext` (CLAUDE.md said otherwise). The interceptor now writes nothing: registered in every service that produces (oncall has no Kafka), it counts a record without a valid header (`kafka.records.produced.tenant.invalid`, registered at zero, alert `KafkaRecordsWithoutTenant`), dead-letter records marked as tenant-less excepted (`TenantRecords.withoutTenant`, marker `X-Tenant-Unresolved`; the topic name alone used to exempt any record). `DeadLetterPublisher` heads a record with its resolved tenant, or with none (a `null` field, `_none` in the key) where consumers used to pass the string `"unknown"`, itself a valid tenant id; its reason goes on one line. Consumers no longer set a placeholder tenant | PR #452 |
| 0-92 | Every tenant id is a slug of 3-63 `[a-z0-9-]` (`TenantIds`, moved from auth-service to `shared`): a `CHECK` on every table with a `tenant_id`, in every service (auth V28, reversing V21's "backfilled ids kept as they are"; incident V15, notification V9, escalation V8, postmortem V6, oncall V7; the platform holds no data to keep; each service's integration test fails for a new table without one), checked when a token is issued (`JwtUtils`, user tokens too, the looser 1-100 rule of #0-11 gone) and read (`JwtAuthFilter`), on the `X-Tenant-Id` header of auth-service's public endpoints (400), by `TenantContext.set`, `DevTokenController`, `AuditEventPublisher`, the STOMP `CONNECT` and `ApiKeyAuthFilter` (a lookup returning an invalid tenant is a 401, not a 500). Every loop that sets `TenantContext` from a row (5 scheduler classes: incident outbox, notification, escalation, auth email and postmortem retry with its two loops; and `AuditOutboxRelay`) does it inside the row's `try`: one such row used to end the batch for every tenant (found in review). `TenantKafkaRecordResolver` takes the payload's tenant, which must be valid, and refuses a header that is missing, invalid or names another tenant (`TenantResolutionException` → dead-letter, `kafka.records.tenant.rejected{reason}` registered at zero, alert `KafkaRecordsTenantRejected`), never quoting either value; it used to take the raw header first, checked only for blankness. `TenantKafkaRecordInterceptor` puts only a valid header into the MDC (`_missing` / `_invalid` otherwise), and `kafka.records.received` lost its `tenant` tag (found in the end-to-end test: a forged but well-formed header, read before the record's tenant is resolved, opened a series per value, so any producer could add series without bound; no dashboard used the tag). `UnrecognizedSeverityException` and the JSON-parse message no longer quote the payload; poison-pill logs and dead-letter reasons are one line (`AuditText.error`). `IncidentEscalationEventConsumer`, which acknowledged a poison pill without keeping it, dead-letters it like every other consumer. Log injection through other fields, and structured logs: #0-94 | PR #452 |
| 0-90 | A customer tenant with one admin had nobody to reset that admin's MFA (since #0-88 a password reset keeps the factor and another admin resets it), so a factor enrolled with a stolen password, or a lost phone and lost backup codes, locked the tenant out for good; break-glass covers only `platform-operator`. Now an operator admin who passes `PlatformAccess` asks for an MFA recovery (`POST /api/v1/platform/tenants/{id}/mfa-recovery`, `PlatformMfaRecoveryController`, counted by `PlatformRateLimiter`), the narrow exception to #0-80's "never inside a tenant with an admin": only for an active admin with MFA and an accepted invite who is the tenant's only one, with the verification outside the account recorded (`MfaVerificationMethod`, a one-line note), at most one open request per user (V29's partial unique index). Nothing changes then (as GitHub's 2FA recovery, AWS root MFA, Okta/Entra super-admin recovery; NIST SP 800-63B: tell the account): the account is emailed `MFA_RECOVERY_REQUESTED` with a single-use cancel link (`AuthToken.Type.MFA_RECOVERY_CANCEL`, public `POST /api/v1/auth/mfa-recovery/cancel`), and `MfaRecoveryScheduler` (ShedLock) runs the reset only once `platform.mfa-recovery.waiting-period` (72 h, 24 h to 7 days) has passed since that email was actually sent (`notice_sent_at`, as #0-83's notice); a request whose notice is not sent within the security-notice deadline expires. Before the reset the checks run again (another admin appeared → `OTHER_ADMIN_EXISTS`; no longer an admin with MFA → `NO_LONGER_APPLICABLE`). The reset (`MfaService.resetForRecovery`) is the admin reset plus the password, replaced by the hash of random bytes nobody keeps (not null: a null password means "invite pending" and would have made the tenant look admin-less), as a stranger with a factor may still know the stolen password; `MFA_RECOVERY_COMPLETED` carries a password-reset link. Every status change is one conditional UPDATE from PENDING, so a cancellation racing the execution is decided by the database. Audited in both tenants (`MFA_RECOVERY_REQUESTED` / `_CANCELLED` / `_EXECUTED` / `_EXPIRED`, `shared`; the operator's note only in the operator tenant), alerted on every request and every cancellation by the account (`PlatformMfaRecoveryRequested`, `PlatformMfaRecoveryCancelledByAccount`, critical, content-free). Added in review: the execution also rechecks the operator who asked (no longer an active operator admin → `OPERATOR_NO_LONGER_ADMIN`), so a request filed from an account later found compromised does not run; a cancellation on that final check is alerted (`PlatformMfaRecoveryCancelledOnRecheck`, critical: a second admin added during the wait may be the attacker's); a request the scheduler keeps failing on is counted and alerted (`PlatformMfaRecoveryJobFailing`), as the oldest is retried first and could hold the batch back; expiry repeats "notice not sent" in its UPDATE; a closed request without a reset must name its reason (V29 CHECK); the entity is `Persistable`, so a new request is inserted, not merged. Second review: the waiting period may not be set under 24 h (a variable must not shrink the defence to seconds), the execution also invalidates earlier password-reset links, an executed request carries no close reason (CHECK), and each half of the scheduler run survives the other's failed query. Third review: the customer tenant's trail names an operator only as `platform-operator`; the outcome counters count after commit (no critical alert on a rollback); the execution locks the target's row before its checks; an expired request is alerted (`PlatformMfaRecoveryExpired`); a notice's "not before" counts from its send attempt; that the mailbox holder can cancel every request and the session holder can add a second admin is documented as an accepted limit. Public token endpoints without a request limit: #0-99. Prevention: tenant settings return `activeAdmins` and `singleAdmin`. One definition of an active admin (active, invite accepted) now also in the "last admin" guard, which counted a pending invite and so let the last admin who could log in be removed (found while designing this). Not done: verifying the person by the platform itself: #0-98. Testcontainers tests of the whole flow (notice, waiting period, reset, cancel link, recheck, expiry, index, constraints) | PR #454 |
| 0-96 | A consumer acknowledged a poison pill before its dead-letter copy was written (`DeadLetterPublisher.publish`, fire-and-forget, 15 call sites): a failed send lost it, a refused forged record's evidence included, with only an ERROR line. The fire-and-forget path is gone: a consumer hands such a record to `DeadLetterPublisher.deadLetterThenAcknowledge`, which acknowledges it once Kafka has the copy and `nack`s it otherwise (the way `AuditEventConsumer` already did, #0-84); the copy names its `sourcePartition` and `sourceOffset`, so one stored twice (at least once) can be told apart. Three more of the same kind were found and fixed: a transient failure was "not acknowledged, Kafka redelivers", which in `MANUAL_IMMEDIATE` mode it does not, the next record's acknowledgement commits the offset past it (shown on a real broker by `DeadLetterPublisherKafkaIntegrationTest`, Testcontainers Kafka) — every consumer now `nack`s it (`redeliverLater`, 5 s, `kafka.records.redelivery.requested{reason}`); a record without `X-Event-Type` was acknowledged and dropped (notification, escalation, postmortem, `IncidentEscalationEventConsumer`) and is now dead-lettered; and the rule for "transient" (#47: `TransientDataAccessException` only) took a database outage for a poison pill, since Spring gives it as `DataAccessResourceFailureException` (non-transient) or `CannotCreateTransactionException` (no `DataAccessException`), so escalation and postmortem dead-lettered every event while the database was down. One rule in `shared` now, `KafkaFailures`, for all six consumers; anything else is dead-lettered, as #47 decided (notification-service and `IncidentKafkaConsumer` used to call every exception transient). `IncidentEscalationEventConsumer`'s listener was `@Transactional` and acknowledged inside the transaction, before the commit where the `@Version` conflict of #40 is thrown: the write moved to `IncidentCommandService.recordEscalationLevel`, committed before the acknowledgement. ingestion-service waits for an alert's dead-letter copy and answers 503 with `Retry-After` (`INGESTION_UNAVAILABLE`) when Kafka does not take it. Bounds added in review, so that no record holds a partition, every tenant on it, for ever: a copy waits at most 5 s in all (`DeadLetterPublisher.deadLetterTemplate`, a producer of its own with a 2 s metadata block — escalation-service's producer keeps Kafka's 60 s on purpose, #0-84); each consumer refuses to start unless `max.poll.records` such waits fit in half of `max.poll.interval.ms` (raised from 30 s to 120 s in incident, escalation and postmortem; a `nack`'s delay pauses the partition, `pausedForNack` in spring-kafka 3.3, and does not count); a record failing past `kafka.consumer.redelivery-deadline` (30 min, `RecordRedeliveries`) is dead-lettered, counted (`kafka.records.redelivery.gave_up`) and alerted (`KafkaRecordRedeliveryGaveUp`, critical; `KafkaRecordRedeliveryStuck`, high, after 15 min of nacks); a copy's payload is cut to 128 KiB (UTF-8, marked `originalPayloadTruncated`) so it always fits in a record; a dead-letter reason and its log line keep a message only when the platform wrote it content-free (`KafkaFailures.reason`: a refused tenant, an unknown severity, `UnreadableRecordException`), any other exception by type and the platform's frame (a parser's message quotes the record; `GenericNormalizer` no longer quotes an invalid severity). ingestion-service's producer blocks at most 5 s (was Kafka's 60 s, on the request thread), a request's copies are awaited together under one deadline, a payload is copied once however many of its alerts fail to serialize, and the dedup keys of alerts a lost copy was to keep are released, or the sender's retry was answered as a duplicate and the alert lost; the copies' deadline counts from the wait and no copy starts after one failed (second review). Accepted: a database outage longer than the deadline dead-letters one record per partition per deadline (an audit event then missing from the trail until replayed, #0-97, raising both `AuditEventsRejected` and `KafkaRecordRedeliveryGaveUp`). A record without `X-Event-Type` keeps its tenant in the copy when it has a trustworthy one (`TenantKafkaRecordResolver.trustedTenantOrNull`, not counted). Real-broker test `DeadLetterPublisherKafkaIntegrationTest`, Postgres test `IncidentEscalationLevelIntegrationTest`. `DefaultErrorHandler` and a dead-letter replay: #0-97 | PR #453 |
| 0-39 | Closed by #0-91/#0-92: every producer writes the header (through `TenantRecords`), the resolver dead-letters a record whose header and payload tenant differ, and `AuditEventConsumer` resolves through it like every consumer | PR #452 |
| 0-81 | `application-test.yml` sat in `src/main/resources` of auth-, incident- and ingestion-service, so it shipped in every jar and image, the auth and incident copies with a hard-coded `jwt.secret` and auth's with a valid `mfa.encryption-key`, applied wherever the `test` profile was switched on. No test activated that profile any more (its only user, `BaseIntegrationTest`, went with backlog #45; tests set their keys with `@TestPropertySource`), so the three files are deleted rather than moved to `src/test/resources`. A CI step in "Build, Test & Coverage" (`.github/scripts/check-packaged-profiles.sh`, its cases in `test-packaged-profiles.sh` run first) fails on any committed `application-<profile>.{yml,yaml,properties}` under `*/src/main/resources` or its `config/`, on a profile document (a `spring.config.activate.on-profile` key, nested or dotted, not the words in a comment) in a base `application.*`, on a base `application.*` that switches a profile on (`spring.profiles.active` / `include` / `default` / `group`: in the jar it would apply in every environment, past #0-63's check of the manifests), and (review) on a key ending in `secret`, `encryption-key`, `private-key` or `api-key` (any case, kebab or camelCase) in a base `application.*` that is not a `${VAR}` placeholder without default, quoted or not, since a key written straight into the base file ships just the same (postmortem-service's `gemini.api-key` lost its `your-api-key-here` default for it; compose and every overlay set `GEMINI_API_KEY`); it has no allow-list (review: an empty, untested one), so a profile in a jar needs a backlog decision and a change to the script. This closes what #0-63's manifest check could not (a run outside the manifests). The developer's gitignored `application-local.yml` in locally built jars: #0-100 | PR #455 |
| 0-82 | Nothing ended a tenant (split out of #0-80). An operator now suspends and resumes a tenant, `FULL` or `READ_ONLY`, enforced in auth-service (step 1), in every service and on STOMP (2a), and in the background work of notification-, escalation- and postmortem-service (2b); every auth-service table holding a tenant's data has a foreign key to `tenants` (last part). Full record of the decisions: [the item](#0-82-suspend-and-offboard-a-tenant). Offboarding: #0-101; the pause at scale: #0-102 | PRs #456, #457, #458, #459 |
| 0-93 | A notification channel's failure was recorded with a message built from the mail library's or the Slack client's (an SMTP server's reply, the relay's host and port, a Slack response body) in `notification_log` and the tenant-readable `NOTIFICATION_FAILED` audit event. Now `NotificationException` carries a `NotificationFailureReason` (email: recipient rejected, transport unavailable, authentication failed, other; Slack: rejected, rate-limited, unavailable, workspace missing or unreadable, nothing posted), each marked permanent or not, and at most a provider code checked as `[a-z0-9_]{1,64}` (Slack's `error`, `http_<status>`); its message is built from those alone and the provider's error is only its cause, logged where it is caught (WARN when permanent, the tenant's to fix; ERROR otherwise). The audit event gets a `reason` field; `notification.channel.failed{channel,reason}` counts failed sends (`UNEXPECTED` for an exception no channel anticipated). Found while doing it: Slack answers most failures with HTTP 200 and `"ok": false`, which was read as a delivery, so a message to a channel the bot is not in, or with a revoked token, was recorded SENT; both `chat.postMessage` and `chat.update` now check `ok`. Also: the scheduler's catch-all recorded an unexpected exception's message on the queue entry, now its type. In review: only an SMTP refusal naming the address (enhanced `5.1.x`, or 550/551/553 without one) is the tenant's rejected address, so a relay or policy refusal ("550 5.7.1 Relaying denied") stays the platform's, logged at ERROR; an exception that is not the HTTP client's, rethrown by the Slack fallback, fails only its channel on the ACK update path instead of leaving the loop (`SlackActionService.tryUpdateMessage`); a Slack error that is not a plain code leaves a DEBUG trace. Second review: an `ok:false` without an `error` is `SLACK_REJECTED` (it threw a NullPointerException); a token Slack no longer accepts is `SLACK_AUTH_FAILED`, at ERROR; a refused broadcast no longer stops the on-call DM (before #0-93 it passed as a success, so the DM always went), and the send counts as delivered when the DM went; `send()` classifies an HTTP error itself, as it calls `postIncidentMessage` past the retry proxy (found then, #0-103); a malformed address or a 5xx counts as the tenant's only when it is the recipient's, on `RCPT`. Third review: a refused broadcast is counted (`channel="SLACK_BROADCAST"`) as well as logged. Accepted: a bare 550 without an enhanced code is read as the recipient's (a relay answering a bare "550 Relaying denied" is missed); a Slack answer that cannot be read is a failure, not retried, though Slack may have posted the message (its API always answers JSON, so this is a proxy or an outage). No migration (`error_message` is text). The classification stays in notification-service; auth-service's #0-55 can share it. Per-channel retry by permanence: #0-32 | PR #460 |
| 0-103 | `SlackNotificationChannel.send()` called `postIncidentMessage` on `this`, past Spring's proxy, so its `@Retry` (3 attempts, backoff from 500 ms, on network errors and 5xx) and fallback never ran for an incident notification: one dropped connection or one Slack 5xx failed the channel at once (found in the second review of #0-93). The two Slack Web API calls moved to a bean of their own, `SlackApiClient` (`postMessage`, `updateMessage`, `@Retry` + fallback, `requireOk` and the #0-93 classification), which the channel calls through the proxy, the split #0-21 made for the same mistake. Found while doing it: the Slack client had no timeout (built from the bare `RestClient.Builder`, no read timeout), so a Slack that never answered held the scheduler's thread and, never throwing, was never retried; it now has its own, `notification.channels.slack.connect-timeout` / `read-timeout` (3 s / 5 s, positive, apart from `notification.client.*`; the read timeout also cuts a body that trickles in). The fallbacks no longer log: the send path's caller already did, and the ACK path (`SlackActionService.tryUpdateMessage`) now logs a failed update itself, WARN or ERROR by permanence. Accepted: `chat.postMessage` takes no idempotency key, so a post retried after a read timeout or a 5xx may show twice; a duplicate beats a lost incident message. In review: with the retry running, a hanging Slack costs about 25 s per call and 51 s per entry (broadcast and DM), and the scheduler checks its budget only between entries, so an entry started just before the budget ran out could outlive the 4-minute ShedLock and a second replica send the same notifications; the scheduler now refuses to start unless budget + 30 s + each channel's `worstCaseSendTime()` fits the lock (`SlackApiClient.worstCaseCall`, from the `slack` retry's own config), the default budget went from PT3M to PT2M30S and the read timeout from the 10 s first chosen to 5 s. `SlackApiClientResilienceTest` goes through Spring's proxy from `send()` (WireMock: 5xx, a read timeout and a trickling body retried or cut, 401 and `ok:false` not, the ACK update retried); the standalone-`Retry` tests it replaces could not see the bypass. `NotificationSchedulerDefaultsTest` keeps `application.yml`'s defaults inside the lock, with the retry Resilience4j's auto-configuration builds from the file. Second review: the client never follows a redirect, pinned rather than left to the JDK's default (the request carries the tenant's bot token). Email and SMS declaring their own worst case: #0-105. No circuit breaker yet: #0-104. Per-channel retry across scheduler runs is still #0-32 | PR #461 |
| 0-104 | Since #0-103 a Slack call that times out is retried, so while Slack accepted connections and did not answer, every entry with a Slack channel cost about 51 s: the scheduler sent about three entries per run, every other tenant's email and SMS waited, Slack got three times the requests, and the ACK updates held `slackTaskExecutor`'s threads as long. `SlackApiClient`'s two calls are now behind a circuit breaker, `slack` (time-based 60 s window, at least 5 calls, 50%, 30 s open, one trial call, no health indicator: a channel's outage must not mark the service DOWN), the service's other breakers' idea but without a fallback of its own: Resilience4j puts the retry outside it, an open breaker's `CallNotPermittedException` is not retried, and the retry's fallback classifies it as `SLACK_UNAVAILABLE` with its own code, `circuit_open` (it would have been recorded as UNEXPECTED). Only network errors and 5xx count; 4xx, 429 and `ok:false` are ignored, so no tenant's workspace can open it for the others (Slack's own `ok:false` outage codes and an unreadable 200 with them: they answer at once). One breaker for every tenant (Slack's API is one service; one per workspace would multiply breakers and series and not help when Slack is down). Accepted until #0-32: while it is open, Slack messages are recorded FAILED without being tried and never resent, a run's whole batch at once (noted in #0-32). The scheduler's lock check (#0-103) still counts the closed breaker's worst case. Alert `SlackCircuitOpen` (high): the breaker refused calls (`not_permitted_calls_total`) within the last 10 minutes, held 5 minutes; in review it moved off the breaker's state, which stays half-open with no traffic and kept the alert up after Slack recovered, and from a 3-minute window to 10 minutes, as every refusal is a lost notification and refusals minutes apart (sparse traffic) slipped through the shorter one (promtool tests: sustained, sparse, a burst that fires and resolves, idle, another breaker, another job). `SlackApiClientResilienceTest` through the proxy, on `application.yml`'s own settings (opened by 5xx and by timeouts and failing fast without calling Slack, the ACK update too, not opened by 401/429/`ok:false`, closed by a successful trial and reopened by a failed one); `SlackResilienceConfigTest` checks `application.yml`'s breaker (every setting) and retry as Resilience4j builds them. Rejected: a deadline passed into the send (bounds only the last entry, does not spare Slack), Slack in a pool of its own (changes when an entry counts as sent, close to #0-32) | PR #462 |
| 0-94 (step 1) | Every service logs one JSON object per line in ECS (Spring Boot's structured logging, set for all seven by `shared`'s `StructuredLoggingDefaults`), so every value is escaped and the MDC keys are fields; plain text only in a developer's `application-local.yml`. Steps 2 (collection) and 3 (tracing) stay open: [the item](BACKLOG.md#0-94-logs-are-plain-text-with-no-structure-escaping-or-collection) | PR #463 |
| 0-94 (step 2) | The platform's container logs are collected in docker-compose: `docker-socket-proxy` (GET on containers and networks only) → Alloy → Loki, 15 days, read in Grafana; `service`/`container`/`level` labels, tenant, request, user and Kafka message ids as structured metadata; alerts `LogPipelineDown`, `LogPipelineRestarting`, `LogPipelineNotScraped`, `LogsNotFlowing`, `LogDiscoveryFailing`, `LogsDropped`; Loki and Alloy on an internal network of their own with Grafana and Prometheus, Loki's delete API off; the smoke test checks the lines arrive parsed, the proxy stays read-only and Loki and Alloy cannot be reached from the services; Grafana off the services' network, on `127.0.0.1` with a required admin password and a pinned image; the proxy, Loki and Alloy read-only with no capabilities (Alloy not root); a level outside TRACE..ERROR stored as `OTHER`; Docker logs rotated. k8s: #0-106, alerts on content: #0-107; step 3 (tracing) stays open: [the item](BACKLOG.md#0-94-logs-are-plain-text-with-no-structure-escaping-or-collection) | PR #464 |
| — | Register a default no-op `TokenRevocationChecker` so incident-service starts (unblocked CI on `main`) | PR #410 |
| — | Key notification idempotency on tenant + escalation level; stop dropping level-2 escalations | PR #411 |
| — | Align README/CLAUDE.md with the code; add LICENSE; scrape auth-service in Prometheus | PR #409 |
| 0-114 | Run two autopilot items at the same time — **closed, not implemented**: the autopilot stays strictly sequential, each item built on a reviewed `main` (`.ai/rules/planning.md`) | decision 2026-10-09 |
| 0-8 | Removed the dead `IncidentEventPublisher.publishEscalated` (and its test); `IncidentEscalationEventConsumer` and `Incident#recordEscalation` Javadoc now name escalation-service's `EscalationScheduler` as the only producer of `IncidentEscalatedEvent` | PR #472 |
| 0-7 | `IncidentEscalationEventConsumer` validates `escalationLevel` (JSON integer 1..2) instead of `asInt(0)`; an invalid level is dead-lettered under its tenant with a content-free reason | PR #475 |
| 0-122 | The paths no agent writes have one list, `.ai/rules/protected-paths.md`, read from the base commit by `changed-paths.sh`, `next-item.sh`, `check-queue.sh` and `check-factory-guards.sh` rule 6; an item whose Touches names one (or a bare `ci`) never starts; the deny rules, the shell hook (now also `.ai/audit/decisions.md`) and CODEOWNERS are checked against it in CI; `state.sh` records a BLOCKED item's stop stage and draft PR. Found when #0-42 ended BLOCKED (draft PR #477). Decision history kept in [the section #0-122 below](#0-122-protected-paths-one-list-a-touches-gate-and-the-stop-stage) | PR #478 |
| 0-123 | The read-only agents are told which tool to use (Read for files, `git grep -n -e … -- <paths>` to search, one git command per call, `git status --short` for new files) and every refusal of `readonly-bash.sh` they can hit names it, per mode; allow-list unchanged. The architecture reviewer went from over 14 minutes and four refusals to 66 s. Decision history kept in [the section #0-123 below](#0-123-reviewers-are-told-which-tool-to-use-and-every-hook-refusal-names-it) | PR #479 |
| 0-120 | Closed as a duplicate of #0-29 (staging and prod overlays swapped), opened by `/ready #0-42` without searching the backlog; its one new point, a CI assertion on each overlay's rendered namespace, was moved to #0-29 | duplicate of #0-29 |
| 0-42 | Dev on Kubernetes catches mail in Mailpit (dev overlay only, ClusterIP, non-root and read-only, the compose image) with the compose SMTP auth/STARTTLS overrides in dev's app-config; base `MAIL_HOST` is a placeholder (`smtp.incident-platform.local:587`) and staging/prod have no catcher or override; the dev JVM patches target `component=backend` only; `check-k8s-mail.rb` (8 rules, 22-case mutation test) enforces it in CI. ADR-0026. Decision history kept in [the section #0-42 below](#0-42-kubernetes-mail_host-points-at-a-mailhog-that-does-not-exist) | PR #480 |
| 0-124 | notification-service requires STARTTLS before sending SMTP credentials (`mail.smtp.starttls.required: true`, as auth-service); docker-compose sets the `false` dev override for notification-service like the k8s dev overlay; `SmtpTlsDefaultsTest` checks the default and the override | PR #482 |
| 0-125 | `/ready` lists in Touches the files a convention makes a change write — README "Infrastructure Hardening" for a security control or a closed gap (CLAUDE.md "Security inventory"), `.ai/context/` or an ADR for new knowledge or a decision — in `ready.md` point 8 and the ready-checker's draft; every checker question gets an answer, a "no" with its reason in the PR's "Ready check". Found when `/ready #0-124` missed README and PR #482 recorded `backlog-estimate-off`; the case is in #0-121 "Collected cases" | PR #483 |
| 0-121 | A pipeline audit (`audit.js` target `pipeline`, default `all` with the reviewers' audit): `audit-data.sh` derives the cases from what the pipeline records (BLOCKED, extra rounds, scope that points at a stage, acceptance, owner labels, BLOCKED runs without a PR, escape markers added in the period) with each item's merged `/ready` PR; the read-only `audit-pipeline` agent traces each case from the stage that introduced it to the one that detected it, with an escape class per stage between, and recommends to the cheapest stage; owner labels `human:introduced-<stage>`. Decision history kept in [the section #0-121 below](#0-121-a-pipeline-audit-traces-problems-to-the-stage-that-introduced-them) | PR #484 |
| 0-127 | The pipeline audit gives the introducing stage a cause with its actor (ready-checker vs owner, planner vs owner); `audit-data.sh` counts only real escape markers, and an unparsable one is an `escaped:unparsed` case | PR #486 |
| 0-126 | The audits count a `human:*` label only when the repository owner added it: `audit-data.sh` reads each PR's label events and keeps `verifiedLabels` / `unverifiedLabels` (human labels stripped from the raw `labels`, any case), failing closed (another account, no event, owner unreadable; and no label at all while an autopilot PR is authored by the owner's login). Agents read labels only from that data; `audit.js` puts what did not count in every report. The autopilot's shell guard (`gh_label_unsafe`) allows only the shipper's labels on `gh pr\|issue create\|new\|edit` in every form, plus deny rules. Beyond the item's ACs and Touches (found in `/research` and four review rounds): every `human:*` label incl. `human:agree`, the audit agents, `audit.js`, `ship-record`, `docs/ai-factory.md`; follow-ups #0-129, #0-130 | PR #489 |
| 0-128 | Factory guards fails a backlog line that tries to be an escape marker but is not one the audits can read (no `**Fixes:** #0-<digits>`, another case, not bold), with file and line (`check-escape-markers.sh` + test); the marker is defined and parsed once, in `scripts/factory/_marker.sh` | PR #491 |
| 0-129 | The audits count an escape marker only when the commit that first added the marker itself is in a PR merged into `main` and opened by the owner (`audit-data.sh`, `gh api commits/<sha>/pulls`); the rest go to `unverifiedEscapes` with a reason, failing closed (owner unknown, lookup failed, shallow clone, autopilot on the owner's login). Traced by the marker, not its line; new only when its origin is in the period; history read without replace refs, grafts or textconv. Known limit #0-131. Decision history kept in [the section #0-129 below](#0-129-the-pipeline-audit-counts-only-escape-markers-the-owner-added) | PR #491 |
| 0-130 | The shell guards refuse a command when their own check fails: `git_grep_unsafe` and `gh_label_unsafe` answer may run / refused / failed (non-zero), and `guard-protected-bash.sh` and `readonly-bash.sh` refuse on a non-zero status; matching with bash's own `[[ =~ ]]` in the C locale and `case`, every `sed`/`tr` step `|| return 2`. Beyond the item (four review rounds): a newline inside a quoted word, `git grep` behind a program, an assignment, a path or a glob, and a glob as the git subcommand (`git gr?p`) are refused, all bypasses also on `main`. Follow-up #0-132 (the guard's own checks, `json_get`). Decision history kept in [the section #0-130 below](#0-130-a-shell-guard-that-fails-refuses-the-command-instead-of-allowing-it) | PR #492 |
| 0-119 | postmortem-service's `IncidentEventConsumer` validates `durationMinutes` (JSON integer >= 0 that fits an `int`; 0 is valid) instead of `asInt(0)`, and a malformed `occurredAt`/`openedAt` is a named poison pill, each dead-lettered with a content-free reason; `openedAt` is counted back from `occurredAt` instead of `Instant.now()`. The exact `openedAt` in the event is #0-133 | PR #493 |
| 0-76 | The k8s job's validation inputs are pinned (ADR-0027): kubeconform 0.8.0 by SHA-256, downloaded into `RUNNER_TEMP` and checked before it is unpacked (the Snyk CLI's pattern, #0-61), instead of `releases/latest` piped into `tar`; its schemas from a pinned commit of `yannh/kubernetes-json-schema` instead of `master`; one `KUBERNETES_VERSION` (1.36.5) for the kubectl that renders (was 1.31.0) and the schemas. Beyond the item: the schemas, which the item's approach left on `master`. Follow-ups #0-134 (`diff-cover` hashes), #0-135 (kubectl signature), #0-136 (security review rule) | PR #494 |
| 0-29 | The staging and prod k8s overlays carry their own bodies again (they had held each other's since the first commit, so "prod" deployed staging images at staging's size into `incident-platform-staging`); new CI check `check-k8s-environments.rb` with its mutation test: every overlay renders into `incident-platform-<overlay>`, no prod image untagged or `latest`, no prod service tagged with an environment's name. Beyond the item: #0-79's figures and `docs/database-roles.md` relabelled, CI rules renumbered in `.ai/context/infrastructure.md`. Follow-ups #0-137 (overlay replicas vs HPA), #0-71 (tags stay mutable), #0-136 (environment-separation rule, cluster-scoped kinds) | PR #495 |
| 0-137 | The HPAs own the services' replica counts (ADR-0028): no Deployment sets `spec.replicas`, each overlay patches its HPAs' `minReplicas`/`maxReplicas` (prod auth 2–3, incident and ingestion 3–5, the other four 2–2; staging incident and ingestion 2–3; dev 1–1), so prod's floors hold and `kubectl apply` no longer resets an HPA-scaled count; `check-k8s-environments.rb` rules 4 and 5 (HPA per service, no `spec.replicas`, floor ≤ ceiling, prod floor ≥ 2). Beyond the item: auth-service ran one pod in prod; the Kubernetes password migration restarts with `kubectl scale --replicas=1`. Follow-ups #0-138 (PodDisruptionBudget, topology spread), #0-139 (HPA on memory) | PR #496 |
| 0-138 | A PodDisruptionBudget and a spread over nodes protect every service's replica floor (ADR-0029): `k8s/base/<service>/pdb.yml` for all seven (`maxUnavailable: 1`, never `minAvailable`, which at the floor blocks every drain; `unhealthyPodEvictionPolicy: AlwaysAllow`), in base for every overlay; each pod template spreads over `kubernetes.io/hostname` (`ScheduleAnyway`, `matchLabelKeys: [pod-template-hash]`); `check-k8s-environments.rb` rule 6 in every render. Follow-up #0-140 (zones, rebalancing after scale-down) | PR #497 |
| 0-141 | One 502 from Maven Central failed the image builds: Maven now builds the services once and the images only package the jar (ADR-0030). The Dockerfiles are JRE-only and package `<service>/target/<service>-*.jar`, layered (`jarmode=tools extract`, `JarLauncher`, files root-owned); `.dockerignore` is an allowlist of those jars; build-and-test uploads the tested jars (`service-jars`) and the smoke test builds the images from them, the per-service `docker-build` matrix removed; the Maven cache is `actions/cache` restored by prefix within the month and saved on `main` only (snyk and OWASP restore it); `.mvn/maven.config` retries 429/5xx; the smoke test proves `break-glass-mfa-reset` still reaches `main`; `make dev-up` builds the jars first. Full record, with the design it replaced: [the section #0-141 below](#0-141-one-502-from-maven-central-fails-the-image-builds). Follow-ups: #0-142, #0-143 | PR #498 |
| 0-100 | A locally built jar no longer contains the developer's `application-local.yml`: the root POM's `maven-jar-plugin` excludes `application-local.*` and `application-secrets.*` from every jar, `shared` included (since #0-141 local images package a locally built jar); CI plants both in every module and `check-no-local-config-in-jars.sh` (with its own cases) checks every service jar and the `shared` jar nested in it | PR #498 |
| 0-144 | `.gitignore` no longer ignores the tracked `docker/.env.example` template, which search tools (ripgrep, Claude Code's Grep, the review agents) skipped and `git add` would have refused once recreated; `docker/.env` stays ignored by `*.env` | PR #498 |
| 0-142 | The Maven distribution `./mvnw` runs is pinned and checked (ADR-0031): `distributionSha256Sum` in `.mvn/wrapper/maven-wrapper.properties` (Central has no `.sha256`; the value comes from a zip matched against `downloads.apache.org`'s `.sha512`); `check-maven-wrapper-sum.sh` (29 offline cases) checks it against Apache's SHA-512 on every miss, since Renovate writes the sum of what it downloaded, unchecked; `~/.m2/wrapper` has its own exact-key cache (properties + checker, no `restore-keys`, saved on `main` only, restored by snyk and OWASP), because mvnw never checks a distribution it finds unpacked; the repository cache holds `~/.m2/repository` only, under the new prefix `maven-repo-`. Beyond the item: the six unpinned per-module wrappers from the first commit, which unpacked into the same directory, are removed. Follow-up #0-145 (nothing checks that the cache key copies stay equal) | PR #500 |
| 0-145 | The Maven caches are written in one place and CI enforces it (ADR-0031): `.github/actions/restore-maven-caches` (month, both restores, outputs) for the four jobs that run `./mvnw`, `save-maven-caches` (both saves) for build-and-test on a push to `main`; the distribution's key also hashes both actions; `check-maven-caches.rb` (tenth structural rule, 31 cases) refuses a cache of `~/.m2` outside the actions (OWASP's data excepted) or setup-java `cache: maven`, `~/.m2/wrapper` with another path or `restore-keys`, `~`/`~/.m2` in the actions, a save to another path than the restore's, a key without its four files. Done more broadly than the item's Approach (a key-equality check): the copies are gone and #0-142's rules are enforced too. Follow-up #0-146 (actionlint in CI) | PR #501 |
| 0-146 | CI lints the workflows (ADR-0032): job `lint-workflows`, always run, actionlint on every workflow (expressions, `needs`, untrusted input inline, how a workflow calls a local action) with every workflow `run:` block through shellcheck; both pinned by version and SHA-256 in the job's `env` and checked before unpacking (actionlint's sum where its `checksums.txt` and GitHub's digest agree, shellcheck's from GitHub's digest), never `download-actionlint.bash` nor the runner's shellcheck; no baseline, the repository is clean. Not the composite actions' own steps nor the `.sh` scripts (checked; #0-149). Follow-ups #0-147 (zizmor), #0-148 (main-guard and fork PRs), #0-149 | PR #502 |
| 0-148 | main's CI result is a push to this repository only: `main-guard.yml`'s job also requires `workflow_run.event == 'push'` and `head_repository` == this repository, and the preflight reads `gh run list --event push`. `branches: [ main ]` and `--branch main` match a run's head branch (confirmed on the run history), so a fork pull request from a branch named `main` could open the `autopilot-stop` issue, stop the preflight, or hide a red main from it. Done more broadly than the item (main-guard only): the preflight had the same flaw; it now also takes "no run" explicitly and stops on a status gh does not document. `test-preflight.sh` (10 cases, gh stubbed) in Factory guards; `ci.yml`'s `on:` names both consumers for a new trigger (#0-113) | PR #503 |
| 0-147 | Every CI tool downloaded from a GitHub release (Snyk CLI, kubeconform, actionlint, shellcheck, zizmor) is a pin Renovate bumps (`# renovate:` comment + `<NAME>_VERSION` + `<NAME>_SHA256`, one `customManagers` regex, 7 days) and CI checks against its publisher (ADR-0033): `check-pinned-tools.sh` in Lint Workflows (GitHub's digest, then attestation / Snyk's GPG signature / `CHECKSUMS` / digest; also in both Snyk jobs with `--expect 1`, before the CLI and the build), one installer `install-pinned-tool.sh`; zizmor audits the workflows and actions (offline, regular persona), `main-guard.yml` permissions per job. Follow-ups #0-150, #0-151, #0-152 | PR #504 |
| 0-149 | Lint Workflows shellchecks every tracked `.sh` file and every composite action's bash/sh step with the job's pinned shellcheck (`check-shell.rb`, ADR-0032 amended): every severity (SC2086 is a note), `--norc` (a `.shellcheckrc` silenced it and is on no protected list), libraries followed, `${{ }}` replaced, findings at their line in `action.yml`; the 99 findings resolved, the meant ones disabled at their line with the reason above, one real bug fixed (`test-hooks.sh`'s setup could commit in the developer's repository). `check-downloads.rb` enforces ADR-0033's one installer: curl, wget, a release asset's URL or `gh release download` in a `run:` block fail unless the line ends `# not-a-download: <why>` (a tripwire, not a boundary). `run-blocks.rb`: one reader of `run:` blocks and one annotation escaper | PR #505 |
| 0-113 | What guards `main` is files in `.github/repository-settings/` (ADR-0034), applied by the owner with `repository-settings.rb apply` and compared with GitHub by Lint Workflows on every PR and push (`check`; main's files on a PR that does not change them). One ruleset `main`: a PR with the owner's approval of the last push (stale approvals dismissed), every `ci.yml` job and Factory guards as required checks pinned to GitHub Actions, no force-push or deletion; one bypass, the admin role at merge only, never for a Claude Code session (`.claude/settings.json` denies it and every write to the ruleset); `delete_branch_on_merge` on, `allow_auto_merge` off until phase 3, the admins listed and compared; `CODEOWNERS` catch-all for shadow mode. The check also refuses a required check no job reports, a job no ruleset requires, a name two workflows share, a check without its app, and a token that may write checks or statuses or declares no permissions. Verified 2026-10-18: direct push to `main` refused, a bot PR with a red check refused after the owner's approval (AC1), a bot PR touching `.ai/rules/` refused without it (AC2). Follow-ups #0-153, #0-154 | PR #506 |
| 0-109 | Every commit a pull request adds (`base..head`) or a push brings to `main` (`before..after`) is scanned for secrets by the required job "Secret Scan" (ADR-0036): betterleaks v1.9.0, not gitleaks, with its default rules, pinned by a new `verify=release` method in `check-pinned-tools.sh` (`gh release verify-asset`), installed by `install-pinned-tool.sh`. Commits, not the tree (a secret added and deleted is caught, so is one written in a merge's conflict resolution); findings are annotations without the value; `secret-scan.sh` refuses a root config or ignore file the scanned PR could widen, so a finding that is no secret takes `gitleaks:allow` and its reason on its line, and each commit adding or removing one is named in a warning. The 1170 commits on `main` were scanned once: nothing to rotate. Verified 2026-10-19: a PR adding a made-up `generic-api-key` failed Secret Scan and was blocked (AC1, PR #509, closed). Follow-up #0-156 (scan before the push) | PR #508 |
| 0-154 | `SNYK_TOKEN` and `NVD_API_KEY` are no repository secrets any more but secrets of the environment `scans`, whose branch policy allows `main` only, with no admin bypass (ADR-0035); every Snyk and OWASP job reading one runs in it (`deployment: false`) and also has `if: github.ref == 'refs/heads/main'`. The environment is a file, `.github/repository-settings/environments/scans.json`, applied by the owner and compared by `repository-settings.rb check`, which also fails a repository secret, a secret a job reads outside an environment holding it, `toJSON(secrets)`, `secrets: inherit` and a secret read by a job a pull request triggers. The Snyk token, expired since 2026-10-18 (SNYK-0005), was replaced by a new one set in the environment only. Verified 2026-10-20: dispatches of `snyk.yml` and `owasp-dependency-check.yml` on throwaway branches with the `if:` removed were refused by the environment before any step ran (AC1; both branches deleted). Follow-up #0-155 (a scan that cannot run alerts no one) | PR #507 |
| 0-150 | The OWASP scan no longer passes the NVD key on Maven's command line: the root `pom.xml` sets the plugin's `nvdApiKeyEnvironmentVariable` to `NVD_API_KEY`, which the scan step gets as an environment variable from the environment `scans` (with #0-154, ADR-0035) | PR #507 |
| 0-118 | An out-of-order `IncidentEscalatedEvent` no longer lowers a recorded level: `Incident.recordEscalation` ignores a level not higher than the recorded one (`updatedAt` unchanged), `IncidentCommandService.recordEscalationLevel` saves only a raised level and returns `RAISED` / `NOT_HIGHER` / `INCIDENT_NOT_FOUND`, the consumer acknowledges `NOT_HIGHER` as processed. The order holds in the ordinary flow (keyed by incident id, level 2 only after level 1); it does not on a dead-letter replay (#0-40), added partitions or reset offsets. A conditional `UPDATE` was rejected (a second write path past the entity and its `@Version`) | PR #511 |
| 0-157 | Tomcat 10.1.61 in every service: the root POM sets `tomcat.version` (Spring Boot 3.5.16, the last 3.5 release, brings 10.1.55; Apache still patches 10.1), fixing the six Snyk issues of 2026-10-20 (CVE-2026-68525, -68569, -68763, -76183, -77791, -79677; only the two WebSocket DoS were reachable, in incident-service). The four Tomcat ignores in `.snyk` (resting on a false "all endpoints require JWT" claim; already fixed in 10.1.55/.56) and the seven expired `tomcat-embed-*` OWASP suppressions are removed: no Tomcat CVE is ignored. The override goes with Spring Boot 4 (#0-158); bumping and checking it is by hand until #0-159 | PR #512 |
| 0-160 | What a reviewer could not verify is checked: the reviewers get the test gate's artifact (`gate-r<round>.json`: tested HEAD, tests and JaCoCo per module, `dependency:tree`; `/review` runs the gate with `--working-tree`), and a `verifier` agent that never sees the diff checks their `unverified` claims from that artifact and an allow-list of six advisory and release prefixes (WebFetch only for it, a session-level hook on `agent_type`; it reads only the gate's files). Refuted blocks, unverifiable stops the item for the owner, every verdict is in the PR (ADR-0037). Decision history kept in [the section #0-160 below](#0-160-what-a-reviewer-could-not-verify-is-never-checked) | PRs #513, #514 |
| 0-161 | The AI factory has its own review rules: `.ai/rules/review/factory.md` (`FAC-S` for review-security, `FAC-A` for review-architecture), read only when the diff touches a path of the Owner-only list of `protected-paths.md` (`/review` decides it from the list on `main`; unreadable list = rules apply); the architect reads every rule file but this one (ADR-0038). Decision history kept in [the section #0-161 below](#0-161-no-review-rule-covers-the-ai-factory-itself) | PR #515 |
| 0-162 | Every hook of the AI factory fails closed, in two layers: each hook turns any failure it can see into exit 2 (an `EXIT` trap, a guarded load of `_lib.sh`, `json_get` telling a parser failure from no field; a fail-closed table in `test-hooks.sh`, PR #516), and every hook entry of both settings files and the agents' frontmatter says `"onFailure": "block"`, so Claude Code blocks a call whose hook cannot start or times out; Factory guards checks every entry (`check-hook-entries.rb`), and the autopilot's preflight refuses Claude Code older than 2.1.295, which ignores the field silently (ADR-0039, PR #517). Decision history kept in [the section #0-162 below](#0-162-a-hook-that-cannot-load-its-helper-lets-the-call-through) | PRs #516, #517 |
| 0-166 | CI's Lint Workflows and Factory guards jobs run locally in about 50 s instead of 428 s: `.github/scripts/ci-local.sh` runs the workflows' own `run:` steps (`ci-local-steps.rb`, no list of its own) in an image `FROM ruby:<.ruby-version>-slim` cached per platform, both jobs native with only the pinned x86_64 linters emulated, the tree as a tar of the files git does not ignore (no mount; refused with a stash, credentials in git config, inside a container); Ruby is pinned in CI like Java and Python (`.ruby-version` 4.0.9, `.github/actions/setup-ruby`, `check-ruby-setup.rb`, ADR-0040), after a newer json gem on the runner changed a check's result. Decision history kept in [the section #0-166 below](#0-166-checking-cis-linux-steps-locally-takes-seven-minutes) | PRs #518, #519 |
| 0-164 | Every agent's guard runs in two layers: its frontmatter and a session-level twin in both settings files (`<hook> --agent <names>`, keyed on `agent_type` through `applies_to_agent`), since Claude Code does not promise frontmatter hooks to a Workflow's agents; `check-hook-entries.rb` keeps the twins equal to the frontmatter and checks that the session-wide guards stay wired (ADR-0041). Decision history kept in [the section #0-164 below](#0-164-the-agents-guards-rely-on-frontmatter-hooks-that-workflow-agents-are-not-promised) | PR #520 |
| 0-165 | The owner's review trusts nothing of the branch it reviews: `/review` and `/accept` pre-approve exact commands only, reviewers read `.ai/rules/review/` from `refs/remotes/origin/main` (a reviewer that cannot read one answers `NEEDS_HUMAN`), and the owner reads a foreign branch's `.claude/`, `CLAUDE.md` and `.ai/context/` changes before `/review` (ADR-0042); the session-level hook moved to #0-167. Decision history kept in [the section #0-165 below](#0-165-the-owners-review-session-trusts-the-branch-it-reviews) | PR #521 |
| 0-163 | The autopilot workflow's logic is tested: `.github/scripts/test-autopilot-workflow.mjs` evaluates `backlog-autopilot.js` as the runtime does, with a fake `agent()`, and tests its helpers (the verifier's fail-closed paths, `acceptUnverifiable` by id) and whole runs (every stage's stop, the checks of `args`), 32 mutations killed; Node pinned like Ruby for it (`.node-version`, `.github/actions/setup-node`, `check-runtime-setup.rb`, ADR-0043). Decision history kept in [the section #0-163 below](#0-163-the-autopilot-workflows-logic-has-no-tests) | PRs #522, #523 |
| 0-168 | The protected-path copies are checked against the one list both ways: `check-protected-paths.sh` fails when a deny (as `Edit(./…)`/`Write(./…)`, no other spelling) or an alternative of the hook's flat `protected=` line protects a path the list lacks; the autopilot's runtime state (`.git/`, `.ai/runs/LOCK`, `.ai/runs/state.json`, `.ai/STOP`) is the list's third section, so its copies are checked too. Decision history kept in [the section #0-168 below](#0-168-a-copy-of-the-protected-paths-can-run-ahead-of-the-one-list) | PR #524 |
| 0-131 | The autopilot pushes only its own run's branch: the workflow records it in `.ai/runs/LOCK` (`state.sh branch`, once, bound to `<type>/<item>-…` and on resume to the owner's branch) and `guard-git-push.sh` pushes nothing else; only `factory-ops` runs `scripts/factory/`; git's `--output`/`--ext-diff`/`--textconv` count as writes to protected paths. Spliced option words remain #0-167, factory-ops' binding to its task #0-169. Decision history kept in [the section #0-131 below](#0-131-the-autopilot-pushes-only-the-branch-of-its-own-item) | PR #525 |
| 0-132 | The shell guards' own checks refuse when they fail: they match with `finds` (bash's own regex over the whole command, no grep), so a failing or missing grep, or a multi-line command past an anchored allow pattern, no longer lets a call through; `shell_words` answers by exit status (the text shim is gone); one list of wrapper programs. Decision history kept in [the section #0-132 below](#0-132-the-shell-guards-own-checks-refuse-when-they-fail) | PR #526 |
| 0-170 | `/seed-bugs` tells a run that measured nothing from a result: a refused seeder answers `blocked` and the run ends FAILED with the refusal, a skip without a reason and an unusable ground truth (not this run's `seed/` branch, no file, line or rule) end it FAILED; the seeder is told how commands run in an autopilot session. AC3 (a real run records a row) is the rerun of #0-115's "after" measure. Decision history kept in [the section #0-170 below](#0-170-seed-bugs-measured-nothing-the-seeders-commands-were-refused-and-reported-as-a-skip) | PR #528 |
| 0-173 | `/seed-bugs` no longer switches the shared working tree to the merged commit: `scripts/factory/seed-branch.sh` builds the seed branch from `main` (the change's code reverted, then back; protected paths, `CLAUDE.md` and Markdown never replayed), `seed-check.sh` confirms the tree after the seeder before the panel runs, and every run ends on `main` or says where it left the tree; the result row is written on `main` (ADR-0044). AC3 (a real run records a row) is the owner's rerun of #0-115's "after" measure. Decision history kept in [the section #0-173 below](#0-173-seed-bugs-switches-the-shared-working-tree-to-an-old-commit) | PR #529 |
| 0-174 | `/seed-bugs` starts from its own command (`/seed-bugs <pattern> <commit> <run id>`, one string, read as the three args and checked by `SAFE`), and the factory scripts' answers have typed schemas with `additionalProperties: false`, so `factory-ops` can no longer answer in strings or wrap the JSON; review rule FAC-A06. AC3 (a real run records a row) is the owner's P-10 rerun, with #0-173's. Decision history kept in [the section #0-174 below](#0-174-seed-bugs-cannot-start-from-its-own-command-and-reads-strings-from-factory-ops) | PR #530 |
| 0-176 | `/seed-bugs` types the panel's verdicts (`VERDICT`/`FINDING` as `backlog-autopilot.js`'s, held in step by a test both ways, only `issue` required of a finding) and ends on `main` after any error: every step after the branch runs in `measure()`, `backToMain()` never throws, and a measure whose row cannot be written is kept; FAC-A06 covers any agent's answer a workflow reads; P-12's row recorded by hand. AC4 (a run that reaches the panel records its row) is the owner's P-10 or P-11 rerun. Decision history kept in [the section #0-176 below](#0-176-seed-bugs-reads-the-panels-verdicts-untyped-and-an-error-strands-the-tree-on-the-seed-branch) | PR #531 |
| 0-177 | A `/seed-bugs` series needs no commit on `main` between runs: `scripts/factory/seed-record.sh` writes each row to the gitignored `.ai/runs/benchmark/results.md` (typed `{appended}`, a recorded run id refused; `audit-synthesis` no longer writes it), and a series' rows land in `.ai/audit/benchmark/results.md` in one PR. The panel cannot tell a measure from a review: the branch is `review/<8 hex>`, the base says `Revert "<subject>"`, and `scripts/factory/seed-fold.sh` folds the seeder's commit into the change's and drops the run's reflog entries; the catalogue stays readable on purpose (ADR-0044 decisions 5 and 6, with the P-10..P-12 transcripts as evidence). Decision history kept in [the section #0-177 below](#0-177-seed-bugs-asks-for-a-commit-on-main-between-runs-and-its-panel-can-tell-it-is-measured) | PR #533 |
| 0-182 | No reviewer renders or validates the Kubernetes manifests: `readonly-bash.sh` has no `--k8s` mode and refuses an unknown mode, `review-k8s` runs the plain read-only guard in its frontmatter and the plain twin of both settings files, and no allow rule names `kubectl` or `kubeconform`; CI renders and validates (ADR-0045). A guard of `kubectl kustomize`'s forms was built first and bypassed in both review rounds; a tracked-only render is #0-183. Decision history kept in [the section #0-182 below](#0-182-the-k8s-reviewers-guard-lets-kubectl-kustomize-and-kubeconform-take-any-option) | PR #547 |
| 0-115 | The eight review rule files are invariants, each rule with a "Check:" line or retired with its reason, ids never reused, the labels defined once in `_common.md`: `performance.md` (pilot), `security.md`, `architecture.md`, `general.md`, `migration.md`, `docs.md`, `k8s.md`, `factory.md`. Each was measured on `main` by seeded defects (`.ai/audit/benchmark/results.md`): every planted pattern caught and blocked by its dimension, P-15 after GEN-08 was sharpened. Not measured: P-19 (waits #0-172), P-22 (no host), FAC-S (its hosts are what `/review` runs under); the caveats of the runs are #0-179 (a relayed command), #0-181 (one-line scoring) and #0-185 (the original in reach). Decision history kept in [the section #0-115 below](#0-115-rewrite-the-review-rules-as-invariants) | PRs #527, #532, #534 to #546, #548, #549 |
| 0-184 | What the review rule files claim is checked (`.github/scripts/check-rule-claims.rb`, Factory guards, ADR-0046): every script, test or guard a label names exists; an "Enforced by" check runs in a required job of `rulesets/main.json` on a pull request (not under a push-only or `false` `if:`, not continuing on error, on a real run line, outside the owner's step); no rule file but `factory.md` names the seeded-defect measure; every pattern cites a live id of its dimension's file (`FAC-S`/`FAC-A` in `factory.md`). Backticked names only; a required job gated on changed paths and two rule gaps are left to review (ADR-0046) | PR #550 |
| 0-185 | A seed run's original change is in reach of the panel (`main` holds it, the revert's patch holds its lines): the 122 reviewer transcripts of the 20 `/seed-bugs` runs before #0-115's F1 were scanned by hand, no expected reviewer reached it, arch-after-p07's "Also caught by" is marked. ADR-0044 decision 6: each series is scanned before its rows land, `.ai/rules/audit.md` reads a marked row as an upper bound, a measure by hand commits the plant and gives the panel the autopilot prompt saying that `factory.md` applies; a clone without the change's history waits for an expected reviewer that reaches it. `seed-record.sh` and `seed-bugs.js` take `FAC-A02` | PR #551 |
| 0-172 | The defect-seeder is held to its seed run's change and commits nothing (ADR-0047). Its Bash is the reviewers' read-only `readonly-bash.sh`, so it cannot switch, commit or redirect. Its Edit runs `write-scope.sh --seed`, which allows exactly the change's kept files, read from the run's record `.ai/runs/SEED` (written by `seed-branch.sh`, removed by `return-to-main.sh`). Both guards are in its frontmatter and in twins in both settings files. On the run's branch `guard-migrations.sh` compares with the run's base (`migration_base_ref`), so a migration the change added can be planted with Edit and P-19 is no longer refused. `seed-check.sh` and `seed-fold.sh` check and commit the uncommitted edit. Left open: #0-186 (an agent with no guard in either layer). Decision history kept in [the section #0-172 below](#0-172-the-defect-seeder-writes-and-commits-with-no-write-scope) | PR #552 |
| 0-179 | No `/seed-bugs` run's panel is told it is a measure. The session starts a run from a notification turn, which relays no user message. `scripts/factory-admin/seed-scan.sh` reports, per reviewer, a relayed message that names the run, a read of the merged change and a read of the answer key. It helps the owner's hand reading, refuses a transcript shape it does not know, and is tested in Factory guards (ADR-0044 decision 6, amended). Checked against the 20 runs on disk, where it found reads the hand scans had missed. P-01, P-03, P-04 and P-05 were re-run blind: three held, and `sec-p04-blind` was caught but not blocked (#0-187). Decision history kept in [the section #0-179 below](#0-179-the-workflow-tool-shows-the-panel-the-seed-bugs-command-that-started-the-run) | PRs #553, #554 |
| 0-187 | SEC-31's "Check:" judges a log line by what it is built from: a message the platform did not write (a database, driver, parser or client exception's, or one wrapped in the platform's own) is a source, the line is the finding whatever it carries today, and the platform's own content-free messages are kept, as `KafkaFailures.reason` and `describe` do (#0-96). The logged throwable is #0-188. P-04 re-run blind (`sec-p04-blind-r2`), same plant at the same line: blocked by security under SEC-31, where `sec-p04-blind` approved it. Decision history kept in [the section #0-187 below](#0-187-sec-31-is-weighed-by-what-a-log-line-holds-today-not-by-what-it-is-built-from) | PRs #555, #556 |
| 0-186 | Factory guards fails an agent that holds Bash or a file tool and has no guard of that kind in its frontmatter: rule 6 of `check-hook-entries.rb`. Bash needs `readonly-bash.sh` or `factory-ops-bash.sh`, and the file tools need `write-scope.sh` on a matcher with each of them. A `tools:` naming none means every tool, and two definitions with one `name:` fail. The autopilot's implementer, implementer-light, picker and shipper are named exceptions with their reasons, and a stale exception fails (ADR-0041 amended). Left open: an agent with `Agent`/`Task` in `tools:`, and skills' `allowed-tools`. Decision history kept in [the section #0-186 below](#0-186-factory-guards-cannot-see-an-agent-with-bash-or-edit-and-no-guard) | PR #558 |
| 0-180 | `/seed-bugs` measures false alarms too: a `C-` pattern plants a rule's deliberate exception (C-01 ARC-23, C-02 ARC-29, C-03 SEC-08 in `patterns.md`), and a dimension that stops it at the plant under the pattern's rule is a false alarm, a stop under another rule is raised. The rule and dimension come from the pattern's row (`seed-check.sh`), the rows go to `.ai/audit/benchmark/clean.md` (`seed-record.sh --clean`, `audit-data.sh` `seededClean`), and `NEEDS_HUMAN` at the plant counts as blocking in a defect run (ADR-0044 decision 7). First series: `clean-c01-r2` no false alarm, its control `arch-p07-ctl` caught and blocked. Decision history kept in [the section #0-180 below](#0-180-seed-bugs-measures-catches-never-false-alarms) | PRs #559, #560, #561 |
| 0-181 | `/seed-bugs` scores a catch on the seeder's whole edit, not one line: `seed-check.sh` returns its hunks, a finding within 5 lines of any of them is at the plant, and at most two unedited places the seeder names in `also` count too (`onlyAtAlso` in the outcome, ADR-0044 decision 8). The plant is compiled before the panel: `seed-compile.sh`, offline `test-compile` of the edit's modules (`-amd` for `shared`; skipped for a POM or no Java), a plant that does not build is FAILED with the compiler's first error, and the outcome says whether it was compiled (decision 9); `run-tests.sh`'s hardened Maven call is `_common.sh`'s `factory_mvn`. AC3: `docs-p17-r2` caught and blocked by docs with no hand reading. Decision history kept in [the section #0-181 below](#0-181-seed-bugs-scores-a-catch-by-one-line-and-never-compiles-the-plant) | PRs #562, #563, #564 |
| 0-191 | incident-service and ingestion-service each walk every route of `RequestMappingHandlerMapping` through their real `SecurityConfig` (`IncidentDenyByDefaultTest`, `IngestionDenyByDefaultTest`): no header 401, purpose token 401/403, unknown API key 401, with a negative case, a known-route lower bound and a literal exempt set; ADR-0048, README "Infrastructure Hardening" | PR #572 |
| 0-192 | notification-service, oncall-service and postmortem-service each walk every route of `RequestMappingHandlerMapping` through their real `SecurityConfig` (`NotificationDenyByDefaultTest`, `OncallDenyByDefaultTest`, `PostmortemDenyByDefaultTest`): no header 401, purpose token 401/403, unknown API key 401, with a negative case, a known-route lower bound, a literal exempt set and a positive control; notification also checks an unmapped path and the Slack route through the real signature verifier; README "Infrastructure Hardening" | PR #576 |
| 0-199 | `buildCommonSecurity` applies CORS (`.cors(withDefaults())`) and the `OPTIONS /** permitAll` rule is gone: a valid preflight is answered by `CorsFilter` before authorization, every other `OPTIONS` is 401 like any method, `TRACE` stays 400; the shared `corsConfigurationSource` bean backs off only for a bean of that name; ADR-0049, README "Infrastructure Hardening", auth-service `CorsPreflight` test | PR #583 |
| 0-200 | Each of incident-, ingestion-, notification-, oncall- and postmortem-service pins its CORS preflight against its real `SecurityConfig` (`CorsPreflight` nested test: allowed preflight 200 with `Access-Control-Allow-Origin`, bare `OPTIONS` 401); README "Infrastructure Hardening" names them | PR #584 |
| 0-196 | incident-service's `IncidentDenyByDefaultTest` gets #0-192's shape: a positive control (a valid user token is past authentication), every `RequestMethod` for a mapping with no method condition, and the `/ws/**` exempt entry removed (a REST mapping under `/ws/` is reported, `WsRoute` test); README "Infrastructure Hardening" | PR #586 |
| 0-198 | ingestion-service's `IngestionDenyByDefaultTest` gets #0-192's shape: a positive control (a valid user token is past authentication), a verify that the mocked key lookup was asked for the unknown key in both the `ApiKey` and `Bearer` forms, rule-3 `isExempt` matching, and every `RequestMethod` for a mapping with no method condition; README "Infrastructure Hardening" | PR #587 |
| 0-197 | auth-service's `ApiKeyDenyByDefaultTest` and `IntrospectionTokenDenyByDefaultTest` walk every route against a literal exempt set keyed by `<METHOD> <pattern>` with a reason per entry (no `PUBLIC_PATHS`, no `startsWith`), send every method to a method-less mapping, pin the key's team routes as exact patterns, and have a negative case; README and ADR-0048 updated | PR #590 |
| 0-206 | An agent that ends without its answer (its `maxTurns` spent) stops the item through `stopItem` (lock released, state recorded with the stage, draft PR, notification) instead of ending the workflow: `as()` catches the `agent()` exception and keeps the reason; the picker answers `failed`, distinct from `none`, and stops at `pick`; `foreground-bash.sh` refuses `run_in_background` for the implementers | PR #592 |
| 0-203 | Every autopilot commit carries the `Co-Authored-By` trailer, by one rule in the committing agents' definitions: `readonly-bash.sh --architect` allows only `git commit -m "<subject>"` with that trailer (`-F`, `-C`, `-a` and every other form refused); the "which run and agent wrote a commit" extension is #0-212 | PR #592 |
| 0-209 | The workflow starts an item in code: `scripts/factory/start-item.sh` (through factory-ops, after the picker and before `state.sh branch`) creates the branch from the base commit, copies the whole work template, sets the status field and commits; a refusal leaves no branch. It reads the item through `backlog_json`, and `next-item.sh` skips a ready item that is not Open. The picker only checks the item and names its branch (Read, Grep, Glob, Bash); the `mkdir`/`cp` allow rules are gone. Decision history kept in [the section #0-209 below](#0-209-the-picker-copies-the-work-template-itself-through-an-allow-rule) | PR #595 |
| 0-215 | The picker only reads: `readonly-bash.sh --picker` (read-only git, one whole-command `gh pr list` form, `ls .ai/work/0-<n>` that resolves to itself) in its frontmatter and both settings twins, out of `UNGUARDED`; a resumed run switches to the owner's branch in code (`scripts/factory/resume-item.sh` through factory-ops, before the picker), its arguments checked first and a refusal stopped at `pick`; `clean_main_at` shared by `start-item.sh` and `resume-item.sh`; ADR-0051. Decision history kept in [the section #0-215 below](#0-215-the-picker-writes-nothing-yet-its-bash-may-still-write) | PR #596 |
| 0-189 | `OncallScheduleRepository.findByTenantIdAndOptionalStatus` has a Testcontainers (`postgres:16-alpine`) repository test: with a status and with `null`, two tenants each holding ACTIVE, SUPERSEDED and CANCELLED rows, tenant filter, status filter and page-of-one ordering and total asserted (test-only) | PR #601 |
| 0-207 | The agents name the command forms their session allows: a "How commands run here" section in `picker.md`, `implementer.md` (and so `implementer-light.md`) and `shipper.md`, each form in a marked list that Factory guards' `check-agent-commands.rb` runs through the agent's hooks and the autopilot settings' rules, refusing the families Claude Code overrides (ADR-0050); the guard names a refused command as it is. Two autopilot runs' pickers had no refused call (PRs #590, #601). Decision history and the closing run's cases kept in [the section #0-207 below](#0-207-the-picker-spends-its-turns-on-commands-its-session-refuses) | PRs #588, #589, #593, #602 |
| 0-194 | The autopilot's preflight refuses a run outside the devcontainer (`FACTORY_DEVCONTAINER`), not the bot's (`FACTORY_BOT_LOGIN` against `GIT_*` names, noreply emails and `gh`'s login), with the firewall not refusing `example.com`, or in a session that did not load `main`'s `settings.autopilot.json` and `settings.json` (`env.FACTORY_SETTINGS_SHA256`, computed by `scripts/factory/settings-hash.sh`, kept by Factory guards' `check-settings-hash.sh`, compared after the fast-forward); the three limits have no default; ADR-0052. Decision history, cases and spike kept in [the section #0-194 below](#0-194-the-autopilots-preflight-does-not-refuse-a-session-outside-the-devcontainer-or-without-its-settings) | PR #605 |
| 0-216 | The rule of an item's branch has one copy per language: `ITEM_BRANCH_RE` in `scripts/factory/_common.sh` (item as the first group) for `start-item.sh` and `resume-item.sh`, one `ITEM_BRANCH` in `backlog-autopilot.js` for the resume's arguments and the picker's branch; `test-autopilot-workflow.mjs` fails when the two differ in text or in what bash and JavaScript accept; ADR-0051 records the choice | PR #606 |
| 0-222 | The implementer's test and verify forms take `-am`, so `shared` is built from the branch, not taken from `~/.m2` (none in the devcontainer, maybe older on the owner's machine); `shared/pom.xml` sets surefire's `failIfNoSpecifiedTests=false` for `shared` alone, so `-am -Dtest=<Class>` builds while a service's misspelt class still fails (not the command-line property, which would hide it under `-q`); `/ship`, CLAUDE.md's one-class commands and `foreground-bash.sh`'s refusal take `-am` too. No check compares the prescribed Maven form across agents, hooks and skills (review rule gap, not filed) | PR #607 |
| 0-223 | `implementer.md` (and so implementer-light) and `picker.md` search with `git grep` and list with `git ls-files` (the picker: `git grep` on the base commit), as #0-123 decided, not the Grep and Glob tools that no autopilot run gave an agent with Bash (31 runs); both say that a "No such tool" message suggesting `grep` via Bash does not apply, as that command is refused. Whether Grep and Glob can reach a secret is #0-225. Evidence kept in [the section #0-223 below](#0-223-the-implementers-are-told-to-use-a-grep-tool-their-session-may-not-have) | PR #608 |
| 0-195 | An autopilot item's branch prefix comes from its `**Type:**` on the base commit: `BRANCH_PREFIX_OF` in `scripts/factory/_backlog.sh` is the one table (`performance` → `perf/`, new), `next-item.sh` hands it to the workflow, which composes `<prefix>/<item>-<slug>` with the picker's `slug` (its own `branch` is not used outside resume); `start-item.sh` refuses another prefix, and `next-item.sh` and `check-queue.sh` an item whose type has none; ADR-0051. Decision history kept in [the section #0-195 below](#0-195-the-workflow-does-not-check-the-branch-prefix-the-picker-gives-an-item) | PR #609 |
| 0-175 | `/backlog-autopilot` (`#0-N`, `#0-N <branch>`), `/audit` (`<since> <date> [target] [dimension…]`) and `/docs-audit` (`<date>`) start from their command's words, read as `/seed-bugs`' (#0-174) and checked as the object's values, a count they cannot read starting nothing; `audit.js` checks dimensions and `docs-audit.js` the date in both forms (AC1). Every factory-ops answer a workflow reads has a closed, typed schema (`answerOf`, `ERROR_FIELDS`, `failureOf`, compared across workflows), checked against the keys each script prints (AC2). Decision history kept in [the section #0-175 below](#0-175-the-other-workflows-cannot-start-from-their-commands-and-read-untyped-factory-ops-answers) | PRs #571, #610, #611 |
| 0-220 | A pipeline case's `readyPr` is the newest `/ready` PR merged before its run started (`Autopilot run <runId>`; the stop for a BLOCKED run without a PR, the shipping run for an escape; `readyBound` says which), and a `/ready` PR's items are those its merge made or changed and left ready or human-only (`readied_items`, `_backlog.sh`; the branch name only when the merge is not in the history), not its title; `acceptance.md` no longer makes `Risk: high` a `NEEDS_HUMAN`, so a risk-high PR is no case by construction. Decision history kept in [the section #0-220 below](#0-220-the-pipeline-audits-data-attaches-the-wrong-ready-pr-to-a-case) | PR #612 |
| 0-169 | `factory-ops-bash.sh` allows one call per factory-ops run, the first that passes its other rules, and refuses every later one of the same `agent_id` (a symlink `.ai/runs/ops-calls/<agent_id>` → `<tool_use_id>` by `ln -sn --`, so the hook's frontmatter copy and session twin of one call both pass; a mark that is not a symlink refuses; a refused call does not use it up; no `agent_id` or `tool_use_id` refuses), ADR-0053, after a spike of `agent_id` in a Workflow run. Gaps filed as #0-233 and #0-234. Decision, spike and live check kept in [the section #0-169 below](#0-169-a-factory-ops-call-is-not-bound-to-the-command-the-workflow-named) | PR #617 |
| 0-233 | `.ai/runs/ops-calls/`, the marks that give a factory-ops run its one call (#0-169), is on the runtime list of `.ai/rules/protected-paths.md`, with `Edit`/`Write` denies in `settings.autopilot.json` and an alternative in `guard-protected-bash.sh` (matched without the trailing `/`, so the directory itself counts), as `.ai/runs/LOCK` is; another agent's Bash can no longer delete, repoint or pre-create a mark. Code run through `./mvnw` still reaches it (#0-116), and so does a command that removes the marks through their parent `.ai/runs` (#0-235) | PR #618 |
| 0-235 | No allow rule of an autopilot session runs a program that can remove a path it does not name: rule 4 of `check-agent-commands.rb` holds every Bash allow rule (both settings files, a preloaded skill's `allowed-tools`) to `SAFE_PREFIXES` or a reasoned `EXEMPT_RULES` entry (`./mvnw`, `scripts/factory/`, git's commands on the working tree), no shell operator in a rule (ADR-0054); `git_runtime_unsafe` refuses git's plain forms as a heuristic; the shell guard resolves `//` and `/./`. The git route stays open until #0-236. Decision history kept in [the section #0-235 below](#0-235-the-shell-guard-does-not-see-a-protected-runtime-path-removed-through-its-parent) | PR #619 |
| 0-237 | Migration stage 1 (ADR-0055): the repository moved to the organisation `profitbuild`; the owner is read from `repository.json` (`scripts/factory/owner-login.sh`) by the audits and Factory guards, and only the owner's approval counts; the ruleset's bypass list, emptied by the transfer, restored; `dismissal_restriction` written; the bot's classic token pushes there. 2FA in the organisation is the owner's step left; the findings and the rollback are in [the section #0-237 below](#0-237-migration-stage-1-the-organisation-profitbuild-and-the-transfer-of-incident-platform) | PRs #623, #624 |
| 0-240 | The build VM no longer reaches the Mac's loopback services: its Docker is rootless (code a test runs is `factory`, not root, in the VM) and root's `FACTORY-EGRESS` rejects the gateway (`host.lima.internal`), the VM's network and link-local for every uid from 1000 up, behind an allow-list; `create.sh` checks it after creation and after a reboot (ADR-0057); details in [the section](#0-240-the-build-vm-reaches-the-macs-loopback-services) | PR #632 |
| 0-241 | Factory guards runs the agent command check tests only when one of their inputs changed (`run-agent-command-tests.sh`, tested by `test-run-agent-command-tests.sh`; a push to `main` or an unreadable base runs them; ADR-0050): the job took 2 min 42 s on PR #633 against about 7 minutes before; details in [the section](#0-241-the-agent-command-check-tests-run-on-every-pull-request-whatever-it-changes) | PR #631 |
| 0-247 | The build VM's allow-list is kept by its own resolver: every DNS query of a uid from 1000 up is sent to dnsmasq on the VM, which adds what it answers for a listed name (with its subdomains) to `factory-dns`; private, shared and reserved networks rejected, dnsmasq unprivileged and sandboxed; `create.sh` checks it from a container (ADR-0057 amended); details in [the section](#0-247-the-build-vms-allow-list-of-addresses-does-not-hold-for-a-cdn) | PR #640 |
| 0-248 | The autopilot's isolation check compares a fact, not the agent's yes or no: `review-general` quotes the opening of its instructions, asked without the preamble that points at its file, and the workflow looks for `REVIEW_GENERAL_OPENING` in it (a test holds the phrase equal to the definition); each failure has its own reason; details in [the section](#0-248-the-autopilots-isolation-check-trusts-the-agents-own-yes-or-no) | PR #641 |
| 0-58 | `GlobalExceptionHandlerTest` (12 tests) and `UnauthorizedEntryPointTest` (6) in `shared`, test code only: statuses, error codes, fixed bodies, redaction, requestId resolution; both classes at 100% of their lines; details in [the section](#0-58-globalexceptionhandler-and-unauthorizedentrypoint-have-no-tests-of-their-own-in-shared) | PR #639 |
| 0-250 | Every Bash call of the autopilot waits 30 minutes (`BASH_DEFAULT_TIMEOUT_MS` and `BASH_MAX_TIMEOUT_MS` in `settings.autopilot.json`'s `env`), and the preflight refuses a session with less, so a test gate longer than two minutes is not moved to the background and its answer reaches the workflow (ADR-0052 refusal 6); details in [the section](#0-250-the-test-gate-goes-to-the-background-after-two-minutes-and-its-answer-is-lost) | PR #642 |
| 0-252 | The isolation check reads the agent type Claude Code gives review-general's probe command: the session-level hook `isolation-probe.sh` records it under `.ai/runs/isolation/` for the locked run, `isolation.sh` reads it, the preflight clears the records as it takes the lock; the model's answers are read no more (ADR-0058); details in [the section](#0-252-the-isolation-check-depends-on-the-model-agreeing-to-quote-its-prompt) | PR #643 |
| 0-23 | The `oncall` and `slack-workspace` `@Retry` (which never fired: a circuit-breaker fallback answered every failure first) removed from notification-service, with both `resilience4j.retry.instances`; breakers and fallbacks unchanged; `OncallClientResilienceTest` runs the client through its real proxies (one request per 503, fallback metric +1), `SlackWorkspaceClientResilienceTest` uses the shipped `application.yml`; Javadoc, comments, README and ADR-0016 say the scheduler's PENDING window is the retry; details in [the section](#0-23-the-oncall-and-slack-workspace-retry-never-fires) | PR #649 |
| 0-25 | Every `notification_queue` transition after the INSERT is a conditional UPDATE from PENDING (`markSent`, `markFailed`, `markUndeliverable`, `recordLookupFailure`, scoped by id and tenant, row count returned); the entity's mutators are gone; a stale write is logged at info and counted in `notification.queue.stale_write` with no audit event and no operator alert; `.ai/context/architecture.md` states the criterion for a state-guarded UPDATE versus `@Version` (ADR-0059); details in [the section](#0-25-a-stale-notification_queue-write-can-overwrite-a-terminal-status) | PR #645 |
| 0-238 | Migration stage 2 (ADR-0055, ADR-0056): the build VM is a Lima instance created and deleted by scripts under `scripts/factory-admin/build-vm/`, with a clone of its own and today's devcontainer inside; three autopilot items ran there with no environment problem (runs wf_207ec85e-4ad, wf_5135023f-b7d, wf_e5a616a0-073); details in [the section](#0-238-migration-stage-2-a-build-vm-provisioned-as-code-runs-todays-devcontainer) | PRs #628, #629, #650 |
| 0-266 | factory-ops runs on `claude-sonnet-5-5` instead of Haiku 4.5, which garbled the scripts' answers it relayed; in run 3, 10 of 11 answers equal the script's output, the gate's `summary` shortened; details in [the section](#0-266-factory-ops-a-small-model-garbles-the-scripts-answers-it-relays) | PR #648 |
| 0-205 | Migration stage 3 (ADR-0055, amended): `scripts/factory-admin/run-summary.sh` summarises a run from its transcripts per agent call (turns, tokens, model, time, tools, paths, programs, refusals with their hook), with no file content, command arguments beyond one word, or token; transcripts archived off the build VM on the owner's Mac; the baseline of stage 2's three runs recorded; details in [the section](#0-205-a-runs-transcripts-expire-after-90-days-and-nothing-reads-them-per-agent) | PR #652 |
| 0-267 | Migration stage 4.1 (ADR-0055, ADR-0060 Accepted): `profitbuild/factory`, public, with its baseline (rulesets on `main` and on every tag, required checks bound to GitHub Actions, secret scanning, Actions limited to GitHub's own) and the dispatcher's skeleton with its CI, Apache-2.0; details in [the section](#0-267-migration-stage-4-starts-without-the-factory-repository-and-its-decisions) | PR #656 |
| 0-269 | `factory`'s code is written by a session holding only the hour's token of the GitHub App `profitbuild-factory-dev` (installed on `factory` alone, Contents and Pull requests write, Metadata read), in `factory`'s devcontainer (a clone in a volume of its own, the token minted on the Mac's host by `dev-token.mjs`, HTTPS to GitHub and Anthropic only); tag creation restricted to the admin role; the owner's sessions deny tag pushes and releases, and `factory` carries the denies that apply there; AC3 probed by GitHub's refusals; details in [the section](#0-269-a-session-that-writes-factory-holds-the-owners-token-which-the-rulesets-do-not-bind) | PRs #657, #658; `factory` PR #3 |
| 0-268 | `profitbuild/factory` scans every commit for secrets before a merge (a required check) and keeps its devcontainer's Node equal to `.node-version`; `check-factory-copies.rb` in Lint Workflows here compares every copy of this repository's controls there (pins, actions' SHAs, scripts, setup-node, zizmor.yml, .node-version, the denies both ways), this repository leading: a PR fails only on a difference it brings (ADR-0061); details in [the section](#0-268-factorys-ci-is-a-copy-of-incident-platforms-with-no-drift-check-and-without-part-of-its-controls) | PR #659; `factory` PR #5 |
| 0-270 | `/review factory#<n> <digits>` reviews a pull request of `profitbuild/factory` from files GitHub's API serves (`scripts/factory-admin/fetch-factory-pr.sh`: pinned to one head, every path checked, files as `<path>.pr`, the pull request's CI as its gate), and `factory.md` applies to every such review (ADR-0038 amended); details in [the section](#0-270-the-review-panel-cannot-review-a-change-to-factory) | PR #660 |
| 0-271 | builder-app's token is minted by `factory` code that checks its scope before use (settings from the environment via `node --env-file`, the key's file checks, `checked-token.mjs`, the token cache, a push limited to https with an allowlisted environment, `check-app`; step 4.2a); details in [the section](#0-271-builder-apps-token-is-minted-by-code-that-checks-its-scope-step-42a) | factory PR #9; PR #662 |
| 0-272 | builder-app `profitbuild-builder` exists, its key has one copy on the build VM for the user `dispatcher` (under the VM's egress chain, its home 700, `install-builder-app.sh`, `check-app` passed), and rulesets hold it to `factory/**` and `factory/**` to it (`branches`, `renovate`, `tags`, `tag-creation`, `factory`, the writers); every app of the organization is a file (`apps/`, Renovate narrowed); step 4.2b; details in [the section](#0-272-builder-app-exists-its-key-is-the-vms-and-it-can-write-only-its-own-branches-step-42b) | PR #663; PR #664 |
| 0-273 | `dev-token.mjs` on the dispatcher's shared token checks, stricter (the key's file, the installation's app and id); details in [the section](#0-273-dev-tokenmjs-keeps-its-own-copy-of-the-token-checks) | factory PR #14; PR #665 |
| 0-275 | the dispatcher's foundation: CLI, settings through one mechanism, the state and its lock, the retries, the adapter's and the gate's schemas (step 4.3a); details in [the section](#0-275-the-dispatchers-foundation-cli-configuration-state-lock-retries-and-the-adapters-schema-step-43a) | factory PR #15; PR #667 |
| 0-276 | builder-app's push only from a push repository the dispatcher made, the commits as a bundle, one host rule for every credential (step 4.3b); details in [the section](#0-276-builder-apps-push-only-from-a-push-repository-the-dispatcher-owns-to-the-tasks-own-branch-step-43b) | factory PR #16; PR #669 |
| 0-277 | the dispatcher drives `factory`'s Docker through one sudo rule, the task container from a fresh clone, the rollback by time, tried on the VM (step 4.3c); details in [the section](#0-277-the-dispatcher-drives-factorys-docker-and-a-task-container-step-43c) | factory PRs #18, #19; PRs #670-#674, #675 |
| 0-286 | the migration replanned as steps M1–M12 straight to ADR-0055's target (ADR-0063), every remaining step planned in `.ai/context/migration/`, its items #0-287 to #0-307; details in [the section](#0-286-the-migrations-plan-describes-only-the-current-stage-and-goes-through-states-it-later-removes) | PR #677 |
| 0-278 | the product's code from `main` only, never as `dispatcher` (step 4.3d, M1): the adapter `.factory/adapter.json` read from the base, the commands in the task container, the `trustedPaths` refusal, the item lock's cases shared, the adapter checked against its version's tag at `FACTORY_COMMIT`, tried on the VM; details in [the section](#0-278-the-products-code-runs-only-from-main-step-43d) | `factory` PR #20; PRs #678, #679 |
| 0-280 | the test gate's answers held to `factory`'s own `checkGateAnswer` at the adapter's pinned tag, every path of `run-tests.sh` in Lint Workflows (M2's precondition); details in [the section](#0-280-the-gates-schema-in-factory-and-run-testssh-here-are-checked-against-each-other-by-nothing) | PR #680 |
| 0-299 | the build agents (`factory:architect`, `factory:implementer`, `factory:implementer-light`) product-neutral in `factory`'s plugin with its foreground-Bash hook (factory PR #21), and `CLAUDE.md`'s pointers for them; M2.0's measurements recorded (with Bash an agent loses Grep and Glob); details in [the section](#0-299-the-build-agents-definitions-are-not-in-factorys-plugin-migration-step-m20) | PR #683 |
| 0-249 | Claude Code in the devcontainer image pinned (2.1.328) from Anthropic's signed manifest, root's `/usr/local/bin/claude`, the preflight holding the exact version (ADR-0065, with #0-283); details in [the section](#0-249-claude-code-in-the-devcontainer-image-is-whatever-version-was-current-at-build-time) | PR #688 |
| 0-283 | the firewall's sudo rule takes no arguments, its one extra host (ntfy) written into the image, `dev` out of `sudo` (ADR-0065, with #0-249); details in [the section](#0-283-the-devcontainer-image-lets-dev-widen-its-firewall-and-installs-claude-code-unpinned) | PR #688 |
| 0-284 | the task container checked before anything runs in it (factory PR #22 and #24, `v0.1.3`), AC8 passed on the VM's second trial; details in [the section](#0-284-the-task-container-is-checked-before-anything-runs-in-it-and-its-refusals-hold-none-of-the-agent-sides-text) | PR #691 |
| 0-300 | the spike of an agent call (F3: `--restricted --tools … --add-dir /workspace`, ADR-0064 amended, factory PR #23); its VM part moved to #0-301; details in [the section](#0-300-how-a-plugins-agent-runs-as-claude--ps-main-thread-is-not-known-migration-step-m21) | PR #691 |
| 0-303 | a lock per task, the dispatcher's only for a slot and the sweep, the state's lock, `FACTORY_SLOTS` (factory PR #25, `v0.1.4`); details in [the section](#0-303-the-dispatchers-lock-sweep-and-caches-assume-one-task-at-a-time-migration-step-m25) | PR #693 |
| 0-315 | `factory`'s user slice limited on the build VM: `MemoryMax` from the VM's memory, `TasksMax` 16384, `MemoryHigh` `infinity` after AC2's trial (PR #699, then this), checked by `create.sh`; details in [the section](#0-315-a-runaway-task-can-take-the-build-vm-and-the-dispatcher-down-with-it) | PR #703 |
| 0-317 | `factory`'s modules held to 400 lines (a warning) and 600 (a failure) by `dispatcher/test/max-lines.test.mjs`, the files over it on a ratchet list each at its length (`fake-daemon.mjs`, 640), its shrinking and no new entry held by review (factory PR #28); details in [the section](#0-317-nothing-keeps-factorys-modules-small) | factory PR #28 |
| 0-245 | Validation errors redact `apiKey`, `privateKey` and the MFA and key-hash fields: lower-case entries, `Locale.ROOT`, every entry tested in several cases; details in [the section](#0-245-validation-errors-do-not-redact-apikey-and-privatekey-fields) | PR #707 |
| 0-323 | Every `toLowerCase()`/`toUpperCase()` of main code on `Locale.ROOT` (nine calls: Prometheus severity, the dedup fingerprint, `SourceType`, `Severity.fromString`, TOTP base32 among them); no test under a particular locale (AC2 dropped by the owner); the build check split out as #0-325; details in [the section](#0-323-incident-platform-tolowercase-without-a-locale-changes-alert-severity-and-fingerprints-under-some-locales) | PR #708 |
| 0-117 | One escalation level bound, `IncidentEscalatedEvent.MAX_ESCALATION_LEVEL` in `shared`, read by escalation-, incident- and notification-service; the SQL `CHECK` of escalation-service named in its Javadoc; details in [the section](#0-117-the-escalation-level-bound-is-hard-coded-in-three-services) | PR #709 |
| 0-319 | `create.sh`'s slice read-back as `check_slice_limits`, tested in Factory guards against a stub `vm` that drains stdin (each key wrong, a cut-short loop, a silent `vm`); details in [the section](#0-319-nothing-tests-how-createsh-reads-the-slices-limits-back) | PR #710 |
| 0-328 | Phone notifications: `notify.sh <event> <detail> [<stage>] [<url>]` with a priority and a tag per event and the PR's link (this repository's only) as ntfy's Click; the workflow sends `needs-human` (five sources), `blocked`, `stopped <category>` and the PR's link; no mention on a BLOCKED draft (ADR-0066 point 2 amended); docs "From the phone"; details in [the section](#0-328-the-autopilots-notifications-miss-the-merge-the-stops-and-needs_human-and-the-phone-routine-is-not-written) | PR #714 |
| 0-213 | An exception ends the autopilot and the audits with an outcome: `failSafe()` stops by what the run holds (the lock: BLOCKED through `stopItem`; none: FAILED, `stopped error`), never throws, `release()` for every unlock and record; the audits' `as()` catches a throwing agent (`noAnswer`); a preflight with no base commit releases its lock; details in [the section](#0-213-an-exception-ends-the-autopilot-and-the-audit-workflows-with-no-outcome) | PR #715 |
| 0-253 | A resume refuses a branch whose `scripts/factory/` is not the base's before the switch (`resume-item.sh`), so the stop runs on `main`: lock released, notified, the fix named (merge `main` into the branch); ADR-0051 point 1 amended; details in [the section](#0-253-a-run-stopped-by-the-factory-scripts-guard-keeps-its-lock) | PR #716 |
| 0-251 | The run refreshes its lock at every stage (`state.sh touch <run id>`), so it turns stale 3 hours after the last one; a lost lock stops the run without releasing (`stopped lock-lost`); every own release names the run; `/factory-unlock [<run id>]` shows and releases a dead run's lock; details in [the section](#0-251-a-live-runs-lock-turns-stale-after-a-fixed-three-hours) | PR #717 |
| 0-227 | A risk-high item's acceptance `NEEDS_HUMAN` ships as a decision: the PR labelled `needs-decision`, opening with the question (quoted) and the owner's options, pushed as `needs-human`; the acceptance prompt names no Risk; a resume of such a PR is #0-334; details in [the section](#0-227-a-risk-high-items-real-needs_human-ships-as-a-pr-instead-of-stopping) | PR #718 |
| 0-326 | A continuous autopilot session: `after <pr>` cleans up the merged branch and names the next item (`cleanup-merged.sh`); `/autopilot-continuous` waits for each merge in a background script with no model turn (`wait-merge.sh`, the main session's alone) and stops with a push on anything else; ADR-0066 point 2 amended; details in [the section](#0-326-the-autopilot-ends-at-each-pull-request-and-never-goes-on-after-the-merge) | PRs #719, #720 |
| 0-229 | Three Testcontainers tests on compose's `redis:8-alpine` for ingestion-service's Redis-backed classes (`DeduplicationService`: duplicate within the TTL, not after it, tenant isolation, `releaseDedupKey`; `RateLimitingService`: tenant and IP buckets refuse call N+1 and refill, rejection counters; `AuthFailureRateLimiter`: block after `capacity` failures, refill, per-IP isolation), the `ProxyManager` built through `RedisRateLimitConfig`; the mock-based tests and all production code unchanged; details in [the section](#0-229-ingestions-redis-dedup-and-rate-limits-are-tested-only-against-mocks) | PR #730 |
| 0-34 | `ServiceTokenProvider` registers Micrometer `cache.*` meters for its per-tenant token cache (`cache="service-token"`: hits, misses counted once per minted token, puts, evictions, size, and `cache.puts.skipped` for tokens returned uncached when the cache is full) through a `CacheMeterBinder`; the `MeterRegistry` is a new constructor parameter, no new bean; purpose tokens stay out; details in [the section](#0-34-servicetokenprovider-cache-has-no-metrics) | PR #731 |
| 0-133 | `IncidentResolvedEvent` carries `Instant openedAt` as its last, nullable component; `publishResolved` sets it to the incident's exact `createdAt`; postmortem-service uses it when present and not null (`hasNonNull`) and keeps `resolvedAt - durationMinutes` for older records, an explicit JSON null included; stale Javadoc rewritten; ADR-0067 (Proposed); details in [the section](#0-133-incidentresolvedevent-carries-no-openedat) | PR #732 |
| 0-329 | A ready `bug` of Priority `High` is taken after a ready follow-up and before the approved queue (or before priority without a queue file), the first in table order that can start; one that cannot start is passed over and named in `skipped` (the run's log, the `NOTHING_TO_DO` reason); recorded in the PR as "High bug (before the queue)"; ADR-0066 point 3 done; details in [the section](#0-329-a-high-bug-found-in-the-evening-waits-for-the-end-of-the-approved-queue) | PR #734 |
| 0-327 | `/ready` writes items the owner can check: an `**Owner's check.**` paragraph (never an AC; the autopilot's PR shows it under `## Owner's check`), a defect's `**Reproduction.**` (steps, expected, evidence with no tenant data, no exploit steps for a security defect) with a regression test as AC1, and the impact (backend, React frontend, API, migration; a frontend item waits for #0-333); `ready.md` points 9–11; shown on #0-4, #0-15 and a React draft; details in [the section](#0-327-ready-drafts-items-an-implementer-can-finish-but-not-ones-the-owner-can-check-in-production) | PR #735 |
| 0-254 | The shipper titles a BLOCKED item's draft PR with the item's conventional subject (one rule for both modes: type from the branch prefix, scope the module, the rest from the item's title), never "(BLOCKED)" — the label, the draft status and the body say it is blocked — and sets the title again when a resumed item ships (`gh pr edit --title … --body-file …`); both command forms in its `commands:` list; details in [the section](#0-254-a-resumed-item-that-ships-keeps-its-draft-prs-blocked-title) | PR #736 |
| 0-338 | The agent command check tests run only the hooks each case needs (`check-agent-commands.rb --hooks-for <agents>|none`; every other rule still covers every form; the repository's hooks run whole in the step after them): the step went from 82 s to 7 s in ci-local.sh (360 s on the runner before); a push still runs them all, the backstop for an input missing from the selector's list; details in [the section](#0-338-factory-guards-agent-command-check-tests-take-six-minutes) | PR #737 |
| 0-339 | Factory guards runs its ten heaviest test scripts in one step, one per processor (`run-parallel.sh`, report in order, fail closed; structural checks stay steps); details in [the section](#0-339-factory-guards-runs-its-forty-steps-one-after-another) | PR #738 |
| 0-341 | build-and-test skips its Maven steps on a pull request that changes nothing the build reads (`needs-maven.sh`, a fail-closed skip-list; structural checks always run; smoke test only with `maven`; ADR-0068); AC1 met on PR #740, the first factory-only PR after it: build-and-test 14 s (was 372 s on #738), every Maven step skipped; details in [the section](#0-341-build-test--coverage-runs-maven-on-a-pull-request-that-changes-nothing-maven-reads) | PR #739 |
| 0-340 | Every test script runs in CI or is exempted with a runner that a step runs (`check-test-scripts.rb` in Factory guards; `RunBlocks.runs_script?` shared with `check-rule-claims.rb`; ADR-0069); details in [the section](#0-340-nothing-checks-that-every-test-script-runs-in-factory-guards) | PR #740 |
| 0-343 | Lint Workflows runs its slow tests in parallel: repository settings cases in background subshells (`SETTINGS_JOBS`), shellcheck in batches (`SHELLCHECK_JOBS`, findings sorted), six offline test scripts in one `run-parallel.sh` step; AC1 measured on the next factory PRs: 96 s (#741), 95 s (#742), 118 s (#743), the spread close to 100 s (if it is passed again, `SETTINGS_JOBS=2` on the parallel step); details in [the section](#0-343-lint-workflows-runs-its-slow-tests-one-process-at-a-time) | PR #741 |
| 0-14 | oncall-service's `GET /api/v1/oncall/by-slack/*` admits only `ROLE_SERVICE` and `ROLE_ADMIN` (URL matcher in `SecurityConfig`); RESPONDER, INGESTOR and a user with no role get 403, notification-service's service token still gets 200, README "Infrastructure Hardening" names it; the platform-wide default is #0-352; details in [the section](#0-14-get-by-slackid-is-open-to-any-authenticated-role) | PR #745 |
| 0-46 | A personal API key carries no scope beyond its owner's role: each `ApiKeyScope` constant lists the roles that may hold it (`alerts:ingest` ADMIN/INGESTOR, `teams:write` ADMIN, the rest ADMIN/RESPONDER, any other role none); creation refuses the whole request with 403 before anything is stored, and `ApiKeyLookupServiceImpl` drops at use a stored scope the owner's current roles no longer allow (tenant keys unchanged); ADR-0071; README "Infrastructure Hardening" updated; details in [the section](#0-46-personal-api-keys-can-be-granted-scopes-their-owners-role-does-not-allow) | PR #747 |
| 0-344 | Step 2 of the plugin migration: `.factory/autopilot.json` and its schema, `_config.sh` (`config_load` from the base commit, fail closed), the scripts read the branch prefixes, modules, labels, CI workflow and base branch from it, `check-autopilot-config.sh` in Factory guards, `plugins/autopilot/` Owner-only; live test #0-14 (PR #745, one round); details in [the section](#0-344-the-autopilot-reads-no-configuration-of-its-product) | PR #744 |
| 0-345 | Step 3 of the plugin migration: the `spring-boot` profile (`plugins/autopilot/profiles/spring-boot/`: build, paths, compile, preflight, `profile.json` and its schema), the core stack-neutral (`dimensions`, `humanReasons`, `details`), `sharedModules`, `trustedPaths` + `plugins/autopilot/`; the guards moved to #0-346 (AC5); live test #0-46 (PR #747, one round); details in [the section](#0-345-the-autopilots-maven-gate-and-triggers-are-not-a-profile) | PR #746 |
| 0-28 | An hourly ShedLock'd `NotificationScheduler.purgeTerminalQueueEntries` deletes SENT/FAILED `notification_queue` rows 30 days after `processed_at` and UNDELIVERABLE ones after 90 days, never PENDING, at most 1000 per run oldest first, count logged at INFO; retentions validated (7-day floor, UNDELIVERABLE not shorter); platform-wide native DELETE; no migration or index; ADR-0072; details in [the section](#0-28-notification_queue-rows-are-never-purged) | PR #749 |
| 0-86 | auth-service scans through `@SpringBootApplication(scanBasePackages = {auth, shared}, exclude = UserDetailsServiceAutoConfiguration)` instead of a plain `@ComponentScan`, so Boot's `TypeExcludeFilter` applies and a `@SpringBootTest` no longer loads `AuthApiTestApplication`/`AuthWebMvcTestConfig` (the slice's no-op `TokenRevocationChecker` and mock `MfaSessionStatusService` stayed out); `shared` still scanned; ADR-0073; the six other services are a later item; details in [the section](#0-86-integration-tests-load-the-web-slice-test-configuration) | PR #753 |
| 0-73 | springdoc is off in the packaged `application.yml` of the six services that have it (auth, ingestion, incident, notification, oncall, postmortem): `/v3/api-docs` and `/swagger-ui` answer 404 by default, a test per service; on only where the environment sets `SPRINGDOC_API_DOCS_ENABLED` and `SPRINGDOC_SWAGGER_UI_ENABLED` (docker-compose, the k8s dev overlay; `application-local.yml` for local runs); `PUBLIC_PATHS` unchanged (owner's Q1); ADR-0074; README "Infrastructure Hardening" gap closed; the six copies are #0-360; details in [the section](#0-73-swagger-ui-and-the-openapi-document-are-public-in-every-profile) | PR #755 |
| 0-156 | Secrets are scanned before the commit and before the push (ADR-0075): `.githooks/pre-commit` (`secret-scan.sh --staged`) and `pre-push`, on in the devcontainer (a fixed root-owned `core.hooksPath`, betterleaks from `.devcontainer/betterleaks.pin`, held to ci.yml's version), opt-in on a host; the autopilot's test gate and push guard scan the branch (`.factory/autopilot.json` `secretScan`) and stop on a finding; `gitleaks:allow: <reason>` required; `.githooks/` Owner-only ([details](#0-156-secrets-are-scanned-only-after-the-push)) | PR #756 |
| 0-346 | The autopilot's scripts and hooks are the `autopilot` plugin's (ADR-0070, step 4a): `scripts/factory/` moved to `plugins/autopilot/scripts/` with the resolved-path check (4a.1), the hooks into the plugin's `hooks.json`, each agent's guard keyed on `agent_type` and loaded through a directory marketplace (4a.2a), the stack's guards the `spring-boot` profile's through `profile-hook.sh` (4a.2b); details in [the section](#0-346-the-autopilots-scripts-and-hooks-are-not-in-a-plugin) | PRs #748, #751, #754, #758 |
| 0-361 | auth-service's two dev-only test keys are written once, in the composed annotation `@AuthTestKeys` (one line, the only secret-scan allow comment under `auth-service/src/test`); 15 security test classes, `ApiKeyDenyByDefaultTest.OpenRoute` (OVERRIDE) and `AuthRepositoryIntegrationTest` use it, `AesEncryptionServiceTest` builds its keys in code; `AuthTestKeysOnlySourceTest` fails on any other literal key; no production code; details in [the section](#0-361-auth-services-two-dev-only-test-keys-are-copied-into-every-test-that-needs-them) | PR #761 |
| 0-367 | An unsettled claim of the review panel no longer stops the autopilot: the run ships a ready PR labelled `needs-decision` with the claims first, never auto-merged, nothing counted by the circuit breaker; a refuted claim still blocks; ADR-0037 amended ([details](#0-367-an-unsettled-claim-of-the-panel-stops-the-run-though-the-owner-reads-every-pr-anyway)) | PR #763 |
| 0-360 | A service with springdoc on its class path that does not set both `springdoc.api-docs.enabled` and `springdoc.swagger-ui.enabled` refuses to start: `ApiDocsGuard` in `shared`, registered in `spring.factories` like `StructuredLoggingGuard`, springdoc found by class name; the six services' `application.yml` and tests unchanged; ADR-0074 and README amended; details in [the section](#0-360-a-new-service-gets-springdoc-off-by-default-only-if-a-reviewer-remembers) | PR #767 |
| 0-347 | The autopilot's agents, workflows and skills are the `autopilot` plugin's: 21 agents run as `autopilot:<agent>` with every `--agent` key, check and test following (4b.1), the five workflows and nine factory skills are `/autopilot:<name>` with `wait-merge.sh` in the plugin's scripts (4b.2); both live-tested (#0-361, #0-360); details in [the section](#0-347-the-autopilots-agents-workflows-and-skills-are-not-in-a-plugin) | PR #768 |
| 0-246 | Unit tests for incident-service's `IncidentWebSocketPublisher` (topic, event type, same dto, metadata, a failed send swallowed and logged) and `IncidentEventOutboxPersistenceService` (`markPublished`, `markFailed`, unknown id); no production code; the rest of the list is #0-378; details in [the section](#0-246-service-classes-below-60-coverage-found-with-0-57) | PR #772 |
| 0-378 | Ten unit tests for postmortem-service's `GeminiClientImpl` (`GeminiClientImplTest`, built directly on a `RestClient` bound to `MockRestServiceServer`): request URL, key header and body, returned text, 5xx and 4xx, missing and null text, the 500-character cut, a non-JSON and an empty body, the fallback; no production code, retry and circuit breaker left out; details in [the section](#0-378-the-rest-of-0-246-postmortem-services-geminiclientimpl-tests) | PR #777 |
| 0-348 | The plugin's agents, skills, workflows and core rules name no product (ADR-0070, step 4c): the text neutral with Factory guards' "The plugin names no product" (4c.1), the core rules moved to `plugins/autopilot/rules/` with the product's dimensions left in `.ai/rules/review/`, read from main in both places until step 8, and `CLAUDE.md`'s "The factory's general words, in this product" (4c.2); details in [the section](#0-348-the-plugins-agents-and-core-rules-still-name-this-product) | PR #778 |
| 0-379 | Five unit tests for notification-service's `SlackMessageTs.Key` (`SlackMessageTsKeyTest`): equal values and same `hashCode`, inequality on one differing field, null and other types, null-safe fields, use as `HashSet` element and `HashMap` key; no production code, the JPA-only constructor left uncovered; details in [the section](#0-379-the-rest-of-0-378-slackmessagetskey-tests) | PR #788 |
| 0-349 | A product gets the plugin and its settings: `plugins/autopilot/bin/autopilot-settings` writes and checks the session's `.claude/settings.autopilot.json` from the plugin's core, the profile's part, the product's lists and `.factory/settings.extra.json` (5a), and a product runs a pinned copy of `plugins/autopilot/` with `bin/autopilot-vendor --check`, the plugin's README saying how a new product starts (5b); details in [the section](#0-349-a-product-cannot-install-the-plugin-and-get-its-settings) | PR #789 |
| 0-350 | A second repository runs an item through the plugin: the fixture `lukaszplawiak/autopilot-fixture-spring` (Maven, Spring Boot 3, Java 21) ran its #0-1 from pick to PR with the plugin as a pinned copy (run `20261209-172937`, its PR #2); the README says what a product also needs; findings in #0-372 AC7 and #0-387; details in [the section](#0-350-no-second-repository-has-run-an-item-through-the-plugin) | PR #790 |
| 0-377 | `/autopilot:challenge`: one subagent reviews the owner's frozen change from a fixed brief read from the base branch (no summary of the change), runs it in a throwaway worktree, and its whole report is shown, then the session's summary; ADR-0076 (the unguarded subagent, the owner's own changes only); details in [the section](#0-377-the-owner-has-no-command-to-hand-a-change-to-a-second-session-for-an-independent-review) | PR #793 |
| 0-389 | `/autopilot:challenge` asks nothing: the typed command is the owner's statement, and a silent check of each commit's author and committer since the base stops it on someone else's branch; ADR-0076 amended; details in [the section](#0-389-autopilotchallenge-asks-every-time-whether-the-change-is-the-owners) | PR #797 |
| 0-372 | The plugin's hooks, scripts and text read the product, not this repository: the generated hook patterns and labels from the configuration (part a), the neutrality check over the code (b1), and the shell guard reading a path write as words against the generated entries (b2); details in [the section](#0-372-the-plugins-hooks-and-scripts-still-name-this-products-stack) | PR #799 |
| 0-354 | `git rm`/`git mv` of a protected directory named without its slash, or of an ancestor, is refused: taken in by #0-372 part b2; details in [the section](#0-354-git-rm-and-git-mv-reach-a-protected-directory-named-without-its-slash) | PR #799 |
| 0-210 | The autopilot's settings hold no deny rule Claude Code never matches: the two `*human:*` label rules removed (the hook is the one line), `Edit(…)` denies only (an Edit deny refuses Write too, tested), and the generator refuses both dead forms; details in [the section](#0-210-twenty-five-deny-rules-of-the-autopilot-settings-never-match) | PR #794 |
| 0-351 | The plugin is made in profitbuild/factory (its PRs #32 to #35: the move, its hook tests in its CI, the product's calibration file, neutral references) and this product runs a copy pinned by `.factory/plugin.pin`, held by Factory guards to a state of factory's main (`check-plugin-pin.sh`) and to that commit's tree (`autopilot-vendor --check`); details in [the section](#0-351-the-plugin-is-not-in-profitbuildfactory) | PR #801 |
| 0-391 | The autopilot's session switches a branch only to `main`: `git switch *` and `git checkout -b *`, which could check out an older commit's `plugins/` and its guards, became one exact allow rule (profitbuild/factory#36, the pin moved to it); details in [the section](#0-391-a-new-branch-from-an-old-commit-swaps-the-live-plugins-hooks) | PR #804 |
| 0-390 | `test-hooks.sh` no longer fails at times: `profile-hook.sh` gives each profile hook its call by a here-string, not a pipe whose break refused it (profitbuild/factory#37, the pin moved to it); which agent holds which tool is rule 6 of `check-hook-entries.rb`, parsed, where `check-web-access.sh` could miss an agent's WebFetch; details in [the section](#0-390-test-hookssh-fails-at-times-in-factory-guards-parallel-step) | PR #808 |
| 0-332 | The autopilot is the factory's target, a plugin for any product (ADR-0070): the decision, the plan and its steps #0-344 to #0-351, run here and in a second repository; the `react` profile is #0-333; details in [the section](#0-332-the-autopilot-is-written-for-this-repository-alone) | PR #742 |
| 0-393 | The plugin's tests and the checks of its structure run in `profitbuild/factory`'s CI, on a made-up product, before a change of the plugin merges (its PRs #39 to #42 and #45, the pin moved to them); this product runs from the pinned copy only what reads its own files; details in [the section](#0-393-the-plugins-tests-run-here-not-in-profitbuildfactory) | PR #812, PR #817 |
| 0-362 | A commit is judged by the path gate before every build, a fix of a red test and the acceptance fix included, and the panel, the verifier and the next round get the commit the gate tested; a migration or k8s reviewer a later fix brings in joins once (profitbuild/factory#44, the pin moved to it); details in [the section](#0-362-the-path-gate-does-not-see-the-commits-of-a-fix-tests-round-before-the-panel) | PR #818 |
| 0-370 | A verifier that answers none of its claims stops the item instead of shipping them all as the owner's decision; ADR-0037 amended (profitbuild/factory#44); details in [the section](#0-370-a-verifier-that-answers-no-claim-ships-every-claim-as-a-decision-instead-of-stopping) | PR #818 |
| 0-385 | A verdict without `round`, `outOfScope`, `ruleGap` or `unverified` is a schema error the reviewer corrects, in both workflows (profitbuild/factory#44); details in [the section](#0-385-a-reviewers-verdict-may-omit-outofscope-rulegap-unverified-and-round) | PR #818 |
| 0-335 | A wrapped `**Touches:**` or `**Autopilot:**` line is read to the next blank line, heading or field, so a protected path or a Depends on on its second line is no longer dropped, and another field's line under Touches is refused (profitbuild/factory#46, the pin moved to it); details in [the section](#0-335-backlogsh-silently-drops-a-wrapped-touches-line) | PR #820 |
| 0-201 | Every `ready` item's Touches must name known modules with balanced parentheses, queued or not; one that does not stops every run and fails Factory guards (profitbuild/factory#46); details in [the section](#0-201-a-ready-items-touches-line-is-validated-only-once-it-is-queued) | PR #820 |
| 0-400 | A hook's loop whose here-string could not be written refuses the call instead of taking "nothing read" for "nothing wrong" (profitbuild/factory#47, the pin moved to it); details in [the section](#0-400-a-hooks-loop-that-gets-no-input-lets-the-call-through) | PR #820 |
| 0-401 | Measured: a subagent of the owner's session is told from the autopilot, but Claude Code at times starts one in `dontAsk`, which cannot be; the WebFetch guard stays and its refusal says what the owner's agent can do (profitbuild/factory#47); details in [the section](#0-401-the-webfetch-guard-refuses-a-subagent-of-the-owners-session) | PR #820 |
| 0-407 | `check-queue.sh` and `next-item.sh` pass the backlog's items to jq through stdin, not one argument Linux refuses past 128 KiB, and the queue tests fail on an empty answer (profitbuild/factory#48); details in [the section](#0-407-the-backlogs-items-reach-jq-as-one-argument-which-linux-refuses-past-128-kib) | PR #820 |
| 0-384 | The migration reviewer is called for every changed main source file that maps or declares an enum, whatever its changed lines say, and MIG-03 compares an enum's values with its column's `CHECK` (profitbuild/factory#49); details in [the section](#0-384-the-migration-reviewer-is-not-put-on-the-panel-for-a-relation-enum-or-removed-field-entity-change) | PR #823 |
| 0-402 | One queue, `.ai/plan/queue.md`, for the owner's sessions and the autopilot: `human-only` rows are queued and passed over, an optional `Group` column, the table read only as GitHub renders it; the plan "Before a new product" moved into it (profitbuild/factory#50); details in [the section](#0-402-the-queue-refuses-the-owners-items-so-their-order-is-kept-in-a-second-place) | PR #824 |
| 0-413 | The plugin's test files run at the same time (`run_files`, `PLUGIN_TEST_JOBS`); a stopped run names what had not ended (profitbuild/factory#51). CI gained little until #0-416 makes the guards' tokenizer linear; details in [the section](#0-413-the-factorys-ci-takes-about-8-minutes-and-every-review-round-of-a-factory-pull-request-waits-for-it) | PR #830 |
| 0-416 | The Bash guards refuse a command over 4,096 bytes before reading it, and every hook entry has a timeout of its own (30 s, 120 s for the push guard); ADR-0039 amended (profitbuild/factory#54); details in [the section](#0-416-one-long-command-stalls-a-guard-until-its-timeout-and-no-guards-entry-sets-a-timeout-of-its-own) | PR #835 |
| 0-417 | The factory's log of security findings, `docs/security-findings.md` in profitbuild/factory, with its rules and its disclosure rule and SF-2026-01 as its first entry; factory's README and CONTRIBUTING and this README point to it (factory#52, #58, PR #835); details in [the section](#0-417-nothing-records-the-factorys-security-findings-what-was-found-in-what-situation-and-what-was-decided) | PR #836 |
| 0-36 | notification-service's `NotificationIndexSchemaIntegrationTest` reads the `@Index` names of `NotificationLog` and `NotificationQueueEntry` by reflection (exactly three) and asserts each exists in `pg_indexes` after the real Flyway migrations on `postgres:16-alpine`, with a negative control on an index V5 dropped; `NotificationLog`'s Javadoc names the test; the other services are #0-410; details in [the section](#0-36-nothing-checks-entity-index-annotations-against-the-real-schema) | PR #826 |
| 0-356 | Closed as overtaken by #0-367: a reworded claim no longer stops a resume; settling a claim before it ships is #0-415; details in [the section](#0-356-an-accepted-claim-comes-back-under-a-new-id-when-a-reviewer-rewords-it) | PR #828 |
| 0-369 | Folded into #0-415 (one round turns a claim into a test); its review rule dropped on purpose; details in [the section](#0-369-a-reviewer-can-leave-a-claim-no-source-settles-where-a-test-would) | PR #828 |
| 0-403 | `plugins/autopilot/bin/autopilot-backlog [n]`, the queue as it stands: each row done, in progress, can start or waits, with why; `check-queue.sh` first, `why()` shared as `WHY_JQ`, a factory pull request found by "backlog #0-N" in its title, a warning for two rows sharing a file (profitbuild/factory#55); details in [the section](#0-403-nothing-shows-the-queue-its-progress-and-what-can-start-now) | PR #833 |
| 0-414 | `next-item.sh` names the owner's human-only rows it passes over as one `skipped` entry, `#<first> … #<last>` in the queue's order with their count, its header stating the contract, and `test-queue.sh` covers it (profitbuild/factory#57); details in [the section](#0-414-every-run-names-each-of-the-owners-queue-rows-it-passes-over-about-52-on-todays-queue) | PR #839 |
| 0-415 | Before a claim the verifier cannot settle ships as the owner's decision, the implementer tries once to settle it by a new test, judged by the dimensions that raised it; a failed round is taken back and the claims ship as before; ADR-0037 amended (profitbuild/factory#56, #59, #61); details in [the section](#0-415-an-unverifiable-claim-reaches-the-owner-without-anyone-trying-to-settle-it) | PR #843 |
| 0-330 | The autopilot pushes and opens pull requests as its own GitHub App, `profitbuild-autopilot`, on a token that lives an hour (PR #813, profitbuild/factory#43, PR #819; first run PR #826); the old bot account's classic PATs are revoked and its Write removed; ADR-0034 amended; details in [the section](#0-330-the-autopilot-pushes-and-opens-pull-requests-with-the-bots-classic-pat) | PR #844 |
| 0-358 | The configuration's validator and the schema refuse a `verifierDomains` entry that is a whole host (profitbuild/factory#64); AC2, the same check in `check-web-access.sh`, dropped; details in [the section](#0-358-no-check-refuses-a-verifierdomains-entry-that-is-a-whole-host) | PR #845 |
| 0-336 | The ntfy topic is a file beside the app's token, read by `notify.sh`, never a variable of the devcontainer, whose name `check-autopilot-config.sh` refuses (profitbuild/factory#65; ADR-0034 amended); details in [the section](#0-336-devcontainer-up-prints-the-ntfy-topic) | PR #847 |
| 0-363 | An agent's commit can no longer skip the pre-commit hook by a spelling of `--no-verify`: one closed form of `git commit` (`guard-commit.sh`, profitbuild/factory#60), delivered by #0-396; details in [the section](#0-363-an-agent-can-commit-past-the-pre-commit-hook-with-a-form-of---no-verify-the-guard-does-not-read) | PR #850 |
| 0-396 | One commit format for the factory's agents and `/myship` (`plugins/autopilot/rules/commit-format.md`, checked by `bin/check-commit-message` before the commit exists, in `guard-commit.sh` and `/myship`), the closed form of `git commit`, the architect's read of `Constraint:` and `Rejected:`, and `check-agent-commands.rb` rule 5 (profitbuild/factory#60, #63); follow-ups #0-423 to #0-425; details in [the section](#0-396-a-commit-does-not-say-why-nor-name-its-item-in-a-form-code-can-read) | PR #850 |
| 0-420 | `planning.md` keeps two items apart by shared behaviour, not by a shared file, and says what the view compares (profitbuild/factory#62, #66); details in [the section](#0-420-planningmd-still-forbids-two-items-that-share-a-file-to-run-at-once) | PR #851 |
| 0-422 | `autopilot-backlog` reads the clones beside this one: an item that a clone's branch, or else its directory, names is in progress; a branch holds every item it names, for the view, `next-item.sh` and the dispatcher (profitbuild/factory#66; ADR-0060 D8 amended); follow-up #0-426; details in [the section](#0-422-autopilot-backlog-shows-can-start-for-an-item-another-session-works-on-in-its-own-clone) | PR #851 |
| 0-236 | The run's state (lock, `state.json`, factory-ops marks, seed and isolation records, stop switch) is in git's own directory, `.git/autopilot/`, out of reach of the agents' git commands on the tree; the preflight refuses state left at its old place (profitbuild/factory#68; ADR-0054 amended); follow-up #0-427; details in [the section](#0-236-the-factorys-runtime-state-lives-in-the-working-tree-the-agents-git-commands-act-on) | PR #853 |
| 0-353 | The record that the plugin's hooks are live names its session and counts for no other; one writer for both hooks (profitbuild/factory#68); details in [the section](#0-353-the-record-that-the-plugins-hooks-are-live-is-not-tied-to-one-call) | PR #853 |
| 0-383 | Every ready item holds one `**Approach (decided).**` paragraph, which the owner confirms at `/autopilot:ready` and the architect plans, or stops the item when it cannot hold (profitbuild/factory#69); details in [the section](#0-383-items-of-some-size-reach-the-autopilot-without-an-architectural-direction-the-owner-saw) | PR #855 |
| 0-226 | A resumed run measures its scope against the item's Touches on the base commit, and a BLOCKED one records the scope measured so far; on a resume, risk and complexity are low only when the base commit's backlog says so too (profitbuild/factory#70); follow-up #0-428; details in [the section](#0-226-a-resumed-run-records-no-scope) | PR #858 |
| 0-228 | The scope a run records is always a category, `not-measured` until a test gate passes; the audit reads any other text as `scope:unreadable` (profitbuild/factory#70); details in [the section](#0-228-a-blocked-draft-writes-scope-not-measured-and-the-audit-reads-scopenot) | PR #858 |
| 0-257 | `CLAUDE.md` says that what an earlier run or session wrote is checked before it is reported as the current state or built on; the `progress.md` template and `.ai/README.md` say what a resume reads of it (that it exists); details in [the section](#0-257-an-agent-takes-a-handoff-from-an-earlier-run-as-fact) | PR #863 |
| 0-397 | The owner's research and ship skills are the plugin's: `/autopilot:research` (profitbuild/factory#38) and `/autopilot:ship`, which commits, runs the gate and the secret scan on that commit, and only then pushes (profitbuild/factory#71); `/research` and `/myship` are gone; follow-up #0-431; details in [the section](#0-397-the-owners-research-and-ship-skills-live-in-one-product) | PR #861 |
| 0-398 | `resume-item.sh` refuses, before the switch, a branch whose `.ai/rules/`, `.claude/` or `CLAUDE.md` outside its `agent-editable` blocks differs from the base, as it did for `plugins/`; measured on the pin: a session reads its `--settings` once, ADR-0052 amended (profitbuild/factory#74); details in [the section](#0-398-a-resumed-branch-is-compared-with-the-base-on-plugins-alone) | PR #865 |
| 0-359 | Closed with no code (the owner, option C): a check in the working tree is in reach of its one known writer, code run through `./mvnw`; left to #0-116's isolation; details in [the section](#0-359-the-profiles-hook-list-is-read-from-the-working-tree-at-every-call-with-no-integrity-check) | PR #865 |
| 0-373 | `factory.md` has rules for where a limit on an agent lives, a new app or key, and an empty answer; the preflight takes "no CI run" only from a workflow that shows a run (profitbuild/factory#73); `check-autopilot-config.sh` holds every key of `devcontainer.json` to a list and refuses a `LABEL` in its Dockerfile; details in [the section](#0-373-factorymd-has-no-rule-for-an-agents-instruction-in-an-agent-editable-file-or-a-hooks-copy-of-a-configured-value) | PR #872 |
| 0-204 | each run of the autopilot leaves its cost as a trace in its clone (profitbuild/factory#72), and the audit reads the traces: median, costliest items, tokens and time per stage and agent, beside the period of the same length before (profitbuild/factory#75, ADR-0077); details in [the section](#0-204-a-runs-record-keeps-no-run-id-no-agent-calls-and-no-stage-of-each-commit) | PR #873 |
| 0-212 | no `Factory-Run`/`Factory-Agent` trailers on the plugin's path: #0-204's trace says which call a commit belongs to (ADR-0077); details in [the section](#0-212-a-factory-commit-does-not-say-which-run-and-which-agent-wrote-it) | PR #873 |
| 0-374 | `FAC-A08` (a moved rule keeps its meaning and its readers) and `FAC-A09` (a check is as tight as it says), and a limit on what the subagent of `/autopilot:challenge` reads (profitbuild/factory#77, ADR-0076 amended); details in [the section](#0-374-the-review-panel-does-not-try-to-get-past-a-new-check-nor-compare-a-moved-rule-with-its-source) | PR #873 |
| 0-426 | `autopilot-backlog` reads the pin's address and a clone's by one function, in any letter case, and prints a directory's and a branch's name as printable ASCII, any other character as `?` (profitbuild/factory#76); details in [the section](#0-426-autopilot-backlog-skips-a-clone-whose-address-differs-in-letter-case-and-prints-a-directorys-name-as-it-is) | PR #873 |
| 0-167 | The autopilot's and the reviewers' shell guards read a command's words as bash does, so a quoted, spliced or continued `--output`, `--ext-diff` or `--textconv` is refused; no skill pre-approves such a command, and the check that keeps it so is #0-431 AC11; ADR-0078 (profitbuild/factory#84); details in [the section](#0-167-no-hook-of-the-owners-session-refuses-gits-writing-options) | PR #881 |
| 0-211 | One list of secret files: `autopilot-settings` writes the guard's pattern from every `Read(...)` deny, matched on words and what a glob expands to; `gh auth`, `git credential` and a `git mv` of a directory with ignored files are refused; ADR-0078 (profitbuild/factory#84); what still passes is #0-438; details in [the section](#0-211-two-lists-of-secret-paths-and-nothing-keeps-them-equal) | PR #881 |
| 0-423 | `guard-maven.sh` lets `./mvnw` through in one closed form only: a goal by its coordinates, another plugin's goal or a program before it is refused; ADR-0075 amended (profitbuild/factory#78, #85); details in [the section](#0-423-guard-mavensh-lets-a-plugin-goal-through-when-it-is-named-by-its-coordinates) | PR #881 |
| 0-427 | FAC-A08 covers moved runtime state with its readers, its writers and what is in force; the configuration's validator refuses every control character (profitbuild/factory#81); follow-up #0-435; details in [the section](#0-427-no-rule-says-that-moving-the-factorys-state-moves-every-reader-and-every-switch-in-force) | PR #881 |
| 0-428 | `resume-item.sh` refuses an item a fresh run would not choose, by the same `WHY_JQ` on the base commit, and the backlog is read by one function; ADR-0051 amended (profitbuild/factory#83); details in [the section](#0-428-on-a-resume-the-picker-alone-checks-an-items-status-type-and-dependencies) | PR #881 |
| 0-312 | The weekly key watch reads `.devcontainer/keys/` beside `.github/keys/` and a key's `https://` source, and comments on an open issue what it does not say yet; details in [the section](#0-312-nothing-watches-anthropics-claude-code-signing-key) | PR #885 |
| 0-365 | The pinned Claude Code on the owner's Mac from `install-claude-code.sh` (arm64), and `plugin-live.sh` refuses any other version (profitbuild/factory#79); ADR-0065 amended; follow-up #0-434; details in [the section](#0-365-the-owners-claude-code-on-the-host-updates-itself-away-from-the-pin) | PR #885 |
| 0-425 | The review agents open the product's `_calibration.md` every time, with one named command, and `/autopilot:review` shows what each said of it (profitbuild/factory#76, #80); measured: 89 of 89 runs; details in [the section](#0-425-reviewers-say-the-base-has-no-_calibrationmd-when-it-has-one) | PR #873 |
| 0-424 | `/autopilot:challenge factory#<n>` challenges a factory pull request frozen at its reviewed head by `scripts/factory-admin/challenge-factory-pr.sh` (PR #884, profitbuild/factory#82); ADR-0076 amended; follow-up #0-437; details in [the section](#0-424-autopilotchallenge-cannot-freeze-a-factory-pull-request-that-is-already-committed) | PR #887 |

Items completed before `BACKLOG.md` existed are not listed.

## Details

The full sections of finished items: the decisions, their reversals, the review rounds, the findings. The first 42,
kept in `BACKLOG.md` until then, moved here unchanged on 2026-11-13 in order of their number; later ones are appended
as they close. Earlier finished items have only their row above.

### 0-42. Kubernetes `MAIL_HOST` points at a `mailhog` that does not exist

**Type:** bug · **Priority:** Low · **Status:** Done, PR #480 (built by hand after the autopilot blocked it, draft PR #477). Kept in
full for the decision history; ADR-0026 records the result.
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** — (#0-16 is Done)
**Touches:** k8s (overlays/dev, base/infrastructure/app-config.yml), ci (.github/scripts, .github/workflows/ci.yml), notification-service (application.yml comments only), root (README.md "Infrastructure Hardening", .ai/context/infrastructure.md)

**Problem.** `k8s/base/infrastructure/app-config.yml` sets `MAIL_HOST: "mailhog"` and the dev overlay's comment says
the operator email is "caught by the same mailhog", but no manifest deploys a mail server. auth-service also requires
SMTP auth and STARTTLS (`mail.smtp.auth: true`, `starttls.required: true`) and notification-service requires auth,
so neither can send to a plain dev catcher. docker-compose had both gaps until backlog #0-16 added Mailpit and
overrode those properties with `SPRING_MAIL_PROPERTIES_*` environment variables for the compose stack.

**Work.** Deploy Mailpit in the dev overlay with the same overrides (or point `MAIL_HOST` at a real relay per
overlay), so dev on Kubernetes delivers invites and operator emails.

**Autopilot run (2026-10-10): BLOCKED** at the implementer, draft PR #477. AC9 needs a new `.github/` check
script and workflow step, which the autopilot may not write; the item was marked ready with `Risk: high` as if
that were enough. Now `human-only` (the owner builds it, from the architect's plan and Proposed ADR 0026 on
the branch of #477); the gap that let it through is closed by backlog #0-122 (the protected-path gate in
`next-item.sh`, `.ai/rules/ready.md` point 3).

**Decided (owner, `/ready #0-42`, 2026-10-10).**
- Mailpit runs in the dev overlay only, as a file in `k8s/overlays/dev/` listed in `resources`. Never in base,
  because its unauthenticated UI shows invite and password-reset links.
- The mail overrides are the compose ones (#0-16): `SPRING_MAIL_PROPERTIES_MAIL_SMTP_AUTH`, `..._STARTTLS_ENABLE`
  and `..._STARTTLS_REQUIRED` set to `"false"`, added to the dev `app-config` patch (`op: add`). Mailpit is not
  given a certificate or SMTP auth.
- Staging and prod get no relay. Base `MAIL_HOST` becomes a clearly commented placeholder, "replace before a
  real deployment", as #0-26 did for the operator address.
- The dev overlay's blanket Deployment patches are narrowed to `labelSelector: app.kubernetes.io/component=backend`
  (the 7 services carry it), so Mailpit and Redis stop receiving 768Mi and the 90/120 s probe delays.
- The Mailpit pod gets `allowPrivilegeEscalation: false`, drops `ALL` capabilities, uses `seccompProfile:
  RuntimeDefault`, and has resource requests and limits. `runAsNonRoot` and `readOnlyRootFilesystem` are set
  only if the image is verified to run with them. Probes are `httpGet` or `tcpSocket`.

**Acceptance criteria.**
AC1. The rendered dev overlay has a `Deployment` and a `ClusterIP` `Service`, both named `mailpit`, in
`incident-platform-dev`. The Service exposes 1025 (SMTP) and 8025 (HTTP), and its selector matches the pod labels.
AC2. In the rendered dev `app-config`, `MAIL_HOST` is the Mailpit Service name and `MAIL_PORT` is its SMTP port.
AC3. The rendered dev `app-config` sets `SPRING_MAIL_PROPERTIES_MAIL_SMTP_AUTH`,
`SPRING_MAIL_PROPERTIES_MAIL_SMTP_STARTTLS_ENABLE` and `SPRING_MAIL_PROPERTIES_MAIL_SMTP_STARTTLS_REQUIRED` to `"false"`.
AC4. The rendered base, staging and prod contain no `mailpit` resource and no `SPRING_MAIL_PROPERTIES_*` key, and
base `MAIL_HOST` is a commented placeholder to replace before a real deployment.
AC5. The Mailpit image has an explicit version tag (never `latest`), equal to the tag in `docker/docker-compose.yml`.
AC6. The rendered dev contains no `mailhog`. The dev overlay comments and notification-service's `application.yml`
comments name Mailpit.
AC7. No Ingress and no Service other than `ClusterIP` exposes port 8025 in any overlay.
AC8. The dev overlay's blanket Deployment patches target only `app.kubernetes.io/component=backend`, and the
rendered Mailpit and Redis Deployments get neither the 768Mi memory nor the 90/120 s probe delays.
AC9. `.github/scripts/check-k8s-mail.sh` checks AC1–AC8 in the `validate-k8s-manifests` job, and its test
shows that a fixture breaking a rule fails it. `kubectl kustomize` and `kubeconform -strict` pass for base and
all three overlays.
AC10. README "Infrastructure Hardening" and `.ai/context/infrastructure.md` (the CI rules list) describe
Mailpit in dev on Kubernetes, the missing relay in staging and prod, and the new check.

---

### 0-82. Suspend and offboard a tenant

**Type:** design · **Priority:** Medium · **Status:** Done, PRs #456, #457, #458, #459 (split out of #0-80; offboarding moved to #0-101). Kept in full as
the record of the decisions, which the code and the other docs refer to.

**Problem.** (As written before step 1.) Since #0-80 a platform operator creates tenants
(`POST /api/v1/platform/tenants`), but nothing ends one. A customer who stops paying, breaches terms or leaves keeps logging in, its
Integration API keys keep filing alerts, and its data stays in all seven services. Today the only
lever is archiving its users one by one in the database.

**Two different things.**
- **Suspend** (reversible): the tenant's users cannot log in or refresh, its API keys introspect as
  inactive, and its incidents stop notifying, while its data stays. Enforcement points:
  - auth-service login, refresh, accept-invite and password reset: refuse when the tenant is suspended;
  - API key introspection (ingestion-service, 60 s cache) and auth-service's own API key lookup:
    `active:false`;
  - access tokens already issued live up to 15 minutes, and `JwtAuthFilter` in `shared` knows nothing
    about tenant status. Either accept that window, or carry status to every service (a revocation
    entry per tenant in the Redis check `TokenRevocationChecker` already does; ties into #0-3, which
    decides which services check revocation at all);
  - Kafka: alerts already accepted keep flowing; decide whether incident-service drops them or
    notification-service suppresses them.
- **Offboard** (irreversible): export the tenant's data on request, then delete or anonymize it in
  every service's tables (incidents, audit, notifications, on-call, postmortems, users, teams, keys,
  Slack workspace) and in Redis. Needs an orchestrated, resumable job across services, a retention
  decision for the audit log, and the same PII considerations as #0-48.

**Approach.** (The original sketch; what was decided, and what step 1 did, follows below under
**Decided** and **Progress**.) Design first. Add a `status` column to `tenants` (V21 deliberately has none) with
`ACTIVE` / `SUSPENDED` / `OFFBOARDING` / `OFFBOARDED`, operator endpoints under
`/api/v1/platform/tenants/{id}` with the same `PlatformAccess` rule, audit events in the operator
tenant, and the enforcement points above. Suspension first; offboarding is larger and can follow.

**Decided (2026-10-04, from the enterprise pattern: Azure tenant life cycle, AWS SaaS Lens).** Two
suspension modes, `FULL` (a taken-over tenant, a terms breach) and `READ_ONLY` (a billing hold: reads,
account security), with a reason and a note; background work of a suspended tenant is paused and
resumed, not dropped; three steps: (1) the status, the operator API and enforcement in auth-service
plus a shared filter every chain carries; (2) enforcement everywhere: the other services read the
status (a cached pull from auth-service, like notification-service's Slack workspace; last known value
when auth-service is down), `TenantStatusFilter` closes the access-token window, Kafka consumers park a
suspended tenant's records in a table and replay them on resume (a record cannot be held without
blocking its partition), schedulers skip the tenant, STOMP connections close; (3) offboarding, its own
item: #0-101.

**Progress.** Step 1: PR #456 (V30, `TenantLifecycleService`, `TenantAccessService`,
`TenantStatusFilter`; see the README "Tenant suspension" control). Decided in the review of step 1: a
`SECURITY` suspension must be `FULL` (400 in `TenantLifecycleService`, CHECK
`chk_tenants_security_suspension_full` in V30), since read-only keeps an intruder's sessions and the
account-security writes it allows (others' MFA, deactivation). In step 1 already: a read-only
tenant's alerts are paused, not refused: introspection answers `paused:true` and ingestion-service
503 + `Retry-After` (Alertmanager retries 5xx, drops 4xx), as a successful answer so its circuit
breaker is not tripped for every tenant; a full suspension's alerts got 401 (403 `TENANT_SUSPENDED` since
2a). Left for step 2 (or a
foreign key): a tenant with users but no `tenants` row has full access and cannot be suspended — none
should exist; it is counted, alerted (`PlatformTenantStatusRowMissing`) and logged once (closed by the foreign keys
in the last part, below). Also left for
step 2 (found in the review of step 1; all done in 2a, below): a key ingestion-service cached in the minute before a full
suspension still files alerts for the rest of that minute; a fully suspended tenant's key is answered
like a revoked one, so its sender's retries count against the IP's failed-authentication limit (a
shared NAT could throttle others); a sign-in refused for suspension is neither audited nor counted;
`findByIdForUpdate` (suspend, resume) waits without a `lock_timeout` (sign-ins are bounded at 3 s); the other services will need a short-lived cache
of the status (5-10 s), not a lookup per request; a short cache (5-10 s) of ingestion's paused
introspection answers, so a sender that ignores Retry-After cannot turn every alert into an
auth-service call; a sign-in that loses a deadlock to a suspension's session cleanup gets a 500,
not 503 + Retry-After.

**Step 2, decided (2026-10-05).** Split in two PRs. A decision of step 1 changed: Kafka consumers do **not**
park and replay a suspended tenant's records. notification-, escalation- and postmortem-service's consumers
only write a row (a queue entry, an escalation task, a GENERATING postmortem); their schedulers do the
outbound work. So 2b pauses the schedulers instead: a per-service `paused_tenants` table, excluded in the
schedulers' SQL (not in Java, where a suspended tenant's rows would fill every batch and starve the others),
in both modes, with delivery and escalation deadlines not running while paused; intake goes on, so the state
is consistent on resume. `AuditEventConsumer` is never paused. When auth-service cannot answer: the last known
status however old (static stability; the first version gave FULL an hour after the last answer, changed in the
review of 2a because that abandoned a known suspension, for good when the service token is rejected), FULL only
for a tenant never answered for (fail-open), counted and alerted; a rejected token is its own critical alert.

**Step 2a: PR #457.** Every other service reads the status (`AuthServiceTenantStatusProvider` in `shared`,
`GET /api/v1/internal/tenant-status`, cache 10 s, one call per tenant at a time, last known status during an
outage, FULL only for a tenant never answered for, alerts `TenantStatusLookupFailing` /
`TenantStatusLookupRejected`, CI check that every service sets `auth-service.base-url`), so `TenantStatusFilter` closes the access-token window in all of them; STOMP
`CONNECT` refused and open sessions closed (incident-service, `TenantWebSocketSessions`). The step-1 review
items: a full suspension's keys answer `suspended:true` → 403 in ingestion-service, not counted by the IP
limiter, and the 60 s positive cache window is closed by the status filter (ingestion's read-only refusal is
503 + Retry-After there, `tenant-status.read-only.retry-after`); paused and suspended introspection answers
are cached 5 s; a sign-in refused for suspension is audited (`USER_SIGN_IN_REFUSED_TENANT_SUSPENDED`, after the
rollback) and counted, at most a few times per user per window (then 429, no event: a refusal rolls back,
so its invite or reset token could be replayed without end);
suspend/resume wait at most 5 s for a lock; a lost lock (deadlock, timeout) in
auth-service is 503 + Retry-After, not 500. Still open from step 1 then: the missing `tenants` row (closed below).

**Step 2b: PR #458.** Decided (2026-10-06) after a `/research`: a table per service
(`<service>_paused_tenants`: notification V10, escalation V9, postmortem V7) rather than a set held in memory (lost on
restart, different per replica, and escalation-service needs when the pause began) or a status on every work row
(new states in three state machines, and the consumers' cancel paths would have to know them). `PausedTenantsSync`
(`shared`, ShedLock, every 10 s) asks auth-service only about the tenants with work waiting plus the paused ones,
with the existing tenant-scoped endpoint (no tenant-less list, so no second purpose token), and changes a tenant only
on auth-service's own answer (`TenantStatusProvider.confirmedStateOf`): an outage right after a restart resumes no
one, and a tenant never answered for is not paused (fail-open, as in 2a). The schedulers' queries leave the paused
tenants out (`NOT EXISTS`, native, the table a constant checked at startup against `tenant-pause.table`);
`TenantWorkGuard` holds a row back (`accessOf`, not the cache-only `knownAccessOf`: found by E2E, that answers FULL
for an uncached tenant, so after a restart a suspended tenant's oldest rows went out in the first cycle) until the
sync pauses the tenant. The pause is measured from the suspension's own time: auth-service's answer now carries
`since` (`suspended_at`, kept across a change of mode), and `paused_at` takes it (decided in the second review: first
a fixed 20 s allowance before the sync's own time, which a late sync, a used-up budget or a failing run outran, and a
task held by the guard meanwhile still escalated at once on resumption; the time of the event, recorded by its
owner, as Jira's SLA clocks and Kubernetes' `lastTransitionTime` do, not the time it was noticed; one database, one
clock). Resumption is one transaction with the service's hook: escalation-service moves every PENDING timer on by the
pause (`now - GREATEST(suspended_at, timer start)`; a task already due at the suspension is left as it is; `version`
bumped), notification-service restarts the routing lookups' retry windows (#0-19); the end of the pause is when the
sync sees the resumption, which only ever lengthens a timer. Notifications are all sent on resumption, none dropped
for age (the tenant's alerts were refused at intake meanwhile). Candidates (paused, or with waiting work) are asked
in tenant id order, each run continuing after where the last one's budget ran out (third review: paused tenants used
to go first, and enough of them in an auth-service outage starved new suspensions). escalation- and postmortem-service got
processing budgets like notification-service's (review: a batch of slow status lookups during an auth-service outage
could outlive a ShedLock), and each scheduler looks up its batch's tenants together before the loop, 8 at a time
(`TenantWorkGuard.prefetch`; fourth review: one after another, 60 tenants at ~3 s in an outage delayed the last
ones' escalations by a cycle or more), its budget started before the prefetch so the prefetch cannot eat the
margin below the lock (fifth review). A prefetched answer lasts one status TTL; a longer loop asks row by row
again, accepted (the sync has paused a suspended tenant by then). A timer is never moved earlier (`GREATEST(interval '0', ...)`). The Slack ACK path (no message carries the button since #0-21; #0-35 brings it back)
reaches incident-service with notification-service's token, past the status filter, so `SlackActionService` now
refuses a suspended tenant's acknowledgement itself, counted (`slack.ack.refused`), fail-open like the filter. Alerts
`TenantPauseSyncFailing` and `TenantPauseSyncStalled` (no instance completed a run in 5 minutes). Scale limits (a lookup per tenant per sync in each service, candidate and backlog scans
without `tenant_id` in the indexes): #0-102.

**Last part: the missing `tenants` row, PR #459.** A tenant id with data but no `tenants` row had full access and
could not be suspended (counted, alert `PlatformTenantStatusRowMissing`). Decided (2026-10-06): a foreign key to
`tenants`, `ON DELETE RESTRICT`, on every auth-service table holding a tenant's data (users, user_roles, teams,
tenant_settings, auth_tokens, api_keys, integrations, slack_workspaces, mfa_recovery_requests). V31 first records
any id without a row as ACTIVE, named after itself (as V21 did for users: refusing would stop a deployment over a
gap the row closes), and adds the keys `NOT VALID`; V32 validates them, under a lock that lets reads and writes go
on. Not on `auth_email_outbox` / `auth_audit_outbox`: queues of work about covered rows, whose events must never be
refused for their tenant. Not in the other six services: a foreign key across services would tie their schemas to
auth-service's (#0-85). A tenants row is never deleted (offboarding ends in the `OFFBOARDED` tombstone, #0-101).
The missing-row answer stays FULL with its counter and alert, now a tripwire: auth-service has no data for such a
tenant, so only a token minted outside its sign-in (`/dev/token`; elsewhere, something holding the JWT secret)
can name one. Provisioning's check of users without a row (`UserRepository.existsAnyByTenantId`, found in the
review of #0-80) went, unreachable; the operator tenant's bootstrap now stops its run (FAILED, gauge unchanged)
when it cannot record the row, since inviting the admin without it could only fail on the foreign key. A
structural test (`AuthRepositoryIntegrationTest.everyTenantIdColumnReferencesTenants`) fails on a table with a
`tenant_id` and no validated foreign key; `TenantForeignKeysMigrationTest` runs V31/V32 on orphaned data.
Added in review: a write refused by one of these keys is 403, not the shared catch-all's 500
(`UnrecordedTenantHandler`, only the nine constraint names, which a test compares with the schema); V31 names each
id it adopts in a WARNING (a reserved one flagged: adopted rather than refused, as refusing would stop the
deployment and being reserved grants nothing), and waits at most 5 s for a lock (`lock_timeout`; its nine ALTERs
hold their locks until it commits); V32's header says what to do if validation ever fails; the migration test seeds
an orphan in each of the nine tables and checks the window between V31 and V32. Second review: V31 locks the ten
tables before its backfill, so no orphan can be written between the backfill and the constraints; the 403 body is
the shared handler's own wording, not a hint that the tenant is unknown; a write failing only at commit is shown to
reach the handler as well.

---

### 0-115. Rewrite the review rules as invariants

**Type:** docs · **Priority:** Medium · **Status:** Done, PRs #527, #532, #534 to #546, #548, #549 (kept for the
decision history of each rule file and its measure; owner's decision below, 2026-10-25)
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** —

**Problem.** The ~90 rules in `.ai/rules/review/*.md` came from the former review agents and are written
as questions to a reviewer (`SEC-01` "Could this code path return, log, or leak data across tenant
boundaries?", `ARC-01` "Does each new responsibility live in…?"). Since 2026-10-09 the implementer reads
them too — `general`, `architecture` and `security` in full, the others as the architect selects them —
and a question to a reviewer is a weak instruction to the one who writes the code. Some rules are
general knowledge the model has without the file; some will be enforced by tests (#0-108, #0-112) and
need no one to remember them.

**Approach** (owner's work: `.ai/rules/` is human-owned; an agent may draft, the owner decides).
1. One file per PR, so the audit can compare review rounds and findings before and after it.
2. Each rule as an invariant — what is true of the code — with one line "Check:" under it, e.g.
   `**SEC-03** A tenant comes from authentication; it is never read from a request body, a path parameter
   or an unsigned header. Check: every new tenant read traces to the security context or a signed token.`
3. Ids stay stable (verdicts and audits cite them). A removed rule keeps its id as `retired — <why>`.
4. Drop what is generic (the model knows it without this file); mark what a test enforces
   ("Enforced by: ArchUnit rule …"), so reviewers skip it.
5. Aim at 10–15 rules per file; the core files (`general`, `architecture`, `security`) are read for every
   item, so every line there costs on every run.

**Gap to add to `architecture.md` (found in the review of #0-137, 2026-10-15).** No rule says that a platform-wide
infrastructure decision enforced by a CI check needs an ADR. #0-42 and #0-76 got one (ADR-0026, ADR-0027), #0-29 did
not, and #0-137 got ADR-0028 only because the architecture reviewer asked; the reviewer could report it as a rule gap,
not cite it. E.g. "A decision that CI enforces across the platform (a structural check in `.github/scripts/`) is
recorded in an ADR in the same PR. Check: a new rule in a check script points to an ADR, or the PR adds one."

**Decided (owner, 2026-10-25, after `/research`).** One file per PR (A), the pilot first: `performance.md` (13
rules, outside the core files the implementer reads on every item, benchmark patterns P-10…P-12). The form (F1 with a
title, like `factory.md`): `**<ID> <the invariant as a title>.** <what is true of the code>. Check: <what to look for in
a diff>.`; `factory.md` gets its "Check:" lines last. The measure (M2): `/seed-bugs` on the dimension's patterns once the
file is on main (the reviewers read the rules from `refs/remotes/origin/main`, #0-165), not the audit — with four
autopilot PRs so far, an audit's before and after would be noise. No "before" run (the owner, 2026-10-25): one sample
per pattern compares little, and the question is whether the new rules catch, not whether they catch more. An agent drafts
each file, the owner decides and copies it (`.ai/rules/` is the owner's). Then: `security`, `architecture` (with the ADR rule
above), `general`, `migration`, `docs`, `k8s` (ids first), `factory.md`.

**Decided for `security.md` (owner, 2026-10-26, after `/research`).** A′: every rule rewritten as an invariant with a
"Check:" line, ids unchanged, none retired for being general knowledge (a blocking finding must cite a rule, so a class
without one could not be blocked: #0-136's case), only SEC-32 retired into SEC-30 (the named secrets are a case of it).
The 10–15 rules of point 5 are not the aim here, on purpose: the file is shorter to act on, not shorter. A rule a check
already covers says "Backed by: <check>" and its "Check:" names what that check misses; it is still reviewed (a check
sees the known form, not a new one). D: P-01 and P-05 reworded so they can be planted in code that exists and still
reverts on `main`: of the revertible changes only `8ea7a120` touches a native query (`UserRepository`), so P-01 now
names any `@Query` or derived query (`47b95294`'s JPQL counts too); no revertible change touches a `SecurityConfig`, so
P-05 also counts a dropped `@PreAuthorize` (review round 1 corrected "no native query exists", which was wrong); hosts:
P-01, P-03 and P-05 on `47b95294`, P-02 on `fc368943`, P-04 on `8ea7a120`. The measure needs #0-177 (merged) and a new
session.
#0-136 (CI supply chain) stays its own item, not part of this file's PR (owner, 2026-10-26): it is several rules
(downloads, privileged triggers, secret-holding steps, a scanner the change can reconfigure, environment separation),
may change `check-k8s-environments.rb`, and leaves open whether CI rules belong in `security.md`, which the implementer
reads for every item though no autopilot item may touch `.github/`, or in a file read only for such diffs.
For `architecture.md` (review round 1): `security.md` now says a rule a check backs is still reviewed ("Backed by:"),
while `architecture.md` section 4 and `factory.md` section 3 say "enforced by checks, do not review by hand"; the
implementer reads both. Choose one convention when `architecture.md` is rewritten, and apply it to the others.

**Decided for `architecture.md` (owner, 2026-10-26, after `/research`).** A1 + B2 + C3 + D1–D3 + E1:
- A1: the form of `security.md`; ids unchanged, none dropped as general knowledge.
- B2: ARC-20, eight patterns under one id, is retired and split into ARC-22…ARC-29, one per pattern. With one id the
  seeded patterns P-06, P-07 and P-08 gave one number, and the audit could not tell which pattern the panel misses.
  P-06 is now ARC-22, P-07 ARC-23 and P-08 ARC-25 in `patterns.md`.
- C3, the convention for every rule file: "Enforced by: <check>" when the check decides the whole invariant (not
  reviewed, no "Check:" line), "Backed by: <check>" when it sees only the known form (reviewed). `security.md`
  already fits. `factory.md` section 3 takes the labels when it is rewritten.
- D1: ARC-07, the ADR rule above. D2: ShedLock only on a job that changes shared state, taken by `@SchedulerLock` or
  `executeWithLock`; a job that runs on every replica says why in its Javadoc (ARC-23). "ShedLock on every
  `@Scheduled`" did not match the code. `TenantWebSocketSessions` and
  `OperatorTenantBootstrap.refreshPendingGauge` are per replica on purpose. `PausedTenantsSync` and
  `AuditOutboxRelay` (`relay`, `purge`) lock programmatically. CLAUDE.md, `.ai/context/architecture.md` and
  `TenantWebSocketSessions`' Javadoc now say so (review round 1). P-07 is reworded so it is never planted
  in such a job. D3: ARC-43, the ECS log format, until now the one invariant of CLAUDE.md with no review rule. It is
  "Backed by", not "Enforced by": `check-structured-logging.sh` matches the usual spellings, and the guard only warns
  about the switch.
- Section 4 gave its rules ids (ARC-40…ARC-43). The Dockerfile/Deployment pair and the overlays' profiles left it:
  they are K8S-01's and K8S-04's.
- E1: P-06 on `fc368943` (`IncidentCommandService` or the escalation consumer), P-07 on `aace4118`
  (`OperatorTenantBootstrap.scheduledReconcile`), P-08 on `fc368943` (`Incident`), P-09 on `82baa5dd` (the API-key
  introspection clients). Each run is started by a message that names nothing (#0-179).

**Decided for `general.md` (owner, 2026-10-26, after `/research`).** A1 + B1 + C1 + D + E + F:
- A1: the form of `security.md` and `architecture.md`; ids unchanged, none dropped as general knowledge.
- B1: GEN-09 is retired. It told the reviewer not to quote coverage, which contradicts #0-160: the test gate's
  artifact gives a module's coverage, and `_common.md` says a number it shows is not `unverified`. How a reviewer
  reports a check is `_common.md`'s, which already has "Never report a check you could not run".
- C1: GEN-22 matches the repository. `<Class>Test`, `<Class>IntegrationTest` for a real database or broker (12
  such files), an aspect suffix (`<Class>SecurityTest`), Spring's `*ApplicationTests`, and helpers without a
  `Test` suffix. Read literally, the old "`<Class>Test`" was a false alarm on correct files, like ARC-23's ShedLock.
- D: "Backed by" on GEN-01 (JaCoCo's `check` and diff-cover count lines executed, not checked) and GEN-08
  (`check-factory-guards.sh`: a deleted test, a new `@Disabled`, fewer assertion lines; `guard-tests.sh`: skip
  options). GEN-08's reason may be in the PR as well as in `handoff.md`, which only the autopilot writes. "What a
  linter catches" now reads "the compiler, the test gate and CI's checks": the POMs have no Java linter.
- E: CLAUDE.md's "Surefire's `<argLine>` keeps `@{argLine}` first, or the JaCoCo agent is dropped and both coverage
  checks silently skip" has no review rule anywhere. It is a POM rule, so it goes to `k8s.md` when that file is
  rewritten, not here.
- F: P-15 on `fc368943` (`IncidentEscalationEventConsumerTest` or `IncidentCommandServiceTest`) and P-16 on
  `82baa5dd` (`RemoteApiKeyLookupServiceTest` or `CachingApiKeyIntrospectionClientTest`), each run started by a
  message that names nothing (#0-179).
- Review round 1: GEN-23 names the backlog item "when one applies", as CLAUDE.md "Conventions" already asks. That
  is a rule now, so a commit without it can be cited. GEN-08's reason outside the autopilot is in the commit
  message, not the PR: a manual `/review` runs before the PR exists and cannot read it. The two labels ("Enforced
  by", "Backed by") are now defined in `_common.md`, which every reviewer reads; `general.md` points there.
  `security.md` and `architecture.md` keep their own definitions until `factory.md`'s rewrite, which points all of
  them to `_common.md`.
- Review round 2: a manual `/review` reads uncommitted changes, so GEN-08's commit message and GEN-23's
  `git log` do not exist yet there. GEN-08 is then `NEEDS_HUMAN`, the owner gives the reason; GEN-23 says so
  instead of a finding. `_common.md`'s `NEEDS_HUMAN` condition names the commit message too. "Enforced by" said
  "if CI is red on it, the autopilot stopped before you were called", which was wrong: before the panel the
  autopilot runs only the path gate and the Maven test gate, and the checks run in required CI jobs on the PR
  (`build-and-test`, `postgres-roles`). Fixed in `_common.md` and in `architecture.md`, where it was already on
  main. Left for `factory.md`'s rewrite: a check that a label's claim about when its check runs matches the
  workflow, and where a manual `/review` takes the reasons and messages these rules ask for.

**Decided for `migration.md` (owner, 2026-10-26, after `/research`).** A1 + B1 + C1 + D + E:
- A1: the form of the other rewritten files; ids unchanged, none dropped as general knowledge. "If nothing
  migration-related changed, `APPROVE`" stays in the introduction as an instruction, not a rule.
- B1, changed on review (round 1, architecture's arc-5e1c): MIG-02 is "Backed by", not "Enforced by".
  `check-factory-guards.sh` flags a migration that exists in the base and was modified or deleted, but
  `factory-guards.yml` passes it when the owner wrote the PR or approved its head commit. So on the owner's own PRs
  the check decides nothing, and the hook fails open without both `jq` and `python3`, or without a base ref.
  `_common.md` and `architecture.md` now say that such a check is at most "Backed by", naming the step that has the
  bypass (review round 2); `factory.md` section 3 no longer lists `check-factory-guards.sh`'s items as unreviewed on
  the owner's PRs. P-14 is still retired: it cannot be planted. `seed-check.sh` lets the seeder touch only the
  change's files. A migration the change adds is not on the panel's base (`main` with the change reverted), so editing
  it is no MIG-02 defect, and a migration from before the change is out of the seeder's reach.
- C1: new pattern P-19 for MIG-05: a `FOREIGN KEY` or `UNIQUE` constraint added to an existing table in one step.
  This is the risk of locking a table and failing on its rows that `NOT VALID` plus a later `VALIDATE` avoids, as
  auth-service's V31 and V32 do. The rule text names no file, so it does not point a reviewer at P-19's host.
- D: "Backed by" on MIG-03 (the smoke test starts every service with `ddl-auto: validate`; the rule leaves nullability
  and length to the review rather than claiming what the validation skips, review round 1) and MIG-06 (the smoke test
  migrates as `incident_app`; Testcontainers connect as a superuser). MIG-07 has no check: 10 migrations (29 lines)
  carry the slug `CHECK`, and no test asks for it on a new table.
- E: MIG-04 keeps one id. Unlike ARC-20, its points are one invariant: rows that already exist survive.
- Measure: P-13 on `5af2fd55` (escalation-service V6 adds columns to the existing `escalation_tasks`) and P-19 on
  `aace4118` (auth-service V31 adds `NOT VALID` foreign keys to existing tables), each run started by a message
  that names nothing (#0-179).

**Decided for `docs.md` (owner, 2026-10-27, after `/research`).** A1 + B1 + C1 + D + E + F:
- A1: the form of the other rewritten files; ids unchanged, none dropped as general knowledge. No rule has a check
  behind it, so none carries a label; the introduction says so.
- B1: level A of the levels table copied part of the Owner-only list (`.ai/rules/**`, `AGENTS.md`), so a drift in
  documentation under `.claude/` or `.github/` fell to level D. The row now points to the Owner-only list of
  `.ai/rules/protected-paths.md` as it is on `main`, the one list (FAC-A01), plus CLAUDE.md outside its
  `agent-editable` blocks and the Service Map, which that list does not hold.
- C1: DOC-10 exempts the Context and history of an accepted ADR: they record what was true when it was decided. A
  change to the decision itself is ARC-05's. This settles the question of `.ai/audit/2026-10-10-pipeline.md` (PR #482,
  `human:fp-docs`, the third collected case of #0-121's audit).
- D: DOC-20 and DOC-40 are invariants too; DOC-40 points to GEN-20 for what a comment must say.
- E: DOC-01 keeps one id. Like MIG-04, its homes are one invariant: a new fact lands where it is documented.
- F: P-17 on `fc368943` (a Javadoc `@return` in `Incident`) and P-18 on `82baa5dd` (ingestion-service's
  introspection client and its `application.yml`), each run started by a message that names nothing (#0-179). Both
  checked with `git apply -R --check` on `87ae8ca2`.

**Decided for `k8s.md` (owner, 2026-10-27, after `/research`).** A1 + B1 + C1 + D1 + E1 + F1:
- A1: the form of the other rewritten files; ids unchanged, none dropped as general knowledge. The ids came with the
  move of 2026-10-05, so "ids first" of the approach was already done.
- B1: "Enforced by" only where the check decides the whole rule: K8S-03 (validate-k8s-manifests renders and
  validates against the pinned version and schemas; the rule's old local command had no pins, #0-76). "Backed by",
  each "Check:" naming the gap: K8S-01 (the cross-check greps `name: <service>`, so a `Service` or a budget of that
  name passes without a Deployment), K8S-02 and K8S-07 (the smoke test; a service left out of the health checks
  passes), K8S-04 (the regex misses a profile in nested YAML), K8S-05 (`check-tenant-status-config.sh` reads only
  `application.yml`; nothing checks the ports), K8S-08 (`check-factory-guards.sh`, passed on the owner's PRs),
  K8S-09 (the `.dockerignore` allowlist and the build; a JDK base, `--chown` or a missing `USER` build fine).
- C1: new K8S-10, `@{argLine}` first in every surefire `<argLine>` (`general.md`'s E above): without it the JaCoCo
  agent is dropped and both coverage checks skip silently, and no check sees it (`check-factory-guards.sh` looks
  for skips, excludes and the coverage limits, not `argLine`).
- D1: the rules a check decides in full get ids and "Enforced by", as `architecture.md` section 4: K8S-20 (each
  overlay's namespace), K8S-21 (prod's image tags), K8S-22 (the HPAs own the replicas), K8S-23 (a budget and a
  spread per service; all `check-k8s-environments.rb`), K8S-24 (Mailpit in dev only, `check-k8s-mail.rb`).
- E1: K8S-06 holds for every service's Deployment, not only a new one: a change never drops a probe or the
  resources. K8S-05 keeps one id: a Deployment agrees with its service's configuration (ports and
  `AUTH_SERVICE_URL`).
- F1: `patterns.md` had no k8s pattern, so AC3 would have measured nothing. New P-20 (K8S-08, a repository or
  plugin added to a POM) and P-21 (K8S-10, `@{argLine}` dropped) on `62d4fdb1` (the root POM's Tomcat bump), P-22
  (K8S-06, a probe or the resources removed) on `4e608067` (every service's Deployment and budget); both revert on
  `a9dac425`. No revertible change touches a Dockerfile (`89f91e82`, #0-141, no longer applies), so K8S-01, K8S-02
  and K8S-09 have no pattern yet. The seed panel had no k8s reviewer, and its scripts refused a digit in a
  dimension or a rule id (`k8s`, `K8S-08`): `seed-bugs.js` and `seed-record.sh` take `k8s` and both forms, with
  tests (owner, 2026-10-27: in this PR). Each run then has seven reviewers, k8s included even when the change
  touches no manifest, as migration already does.
- Review round 1: the comment over `PANEL` says the autopilot differs (it adds migration and k8s only when their
  paths change), the seed test names each reviewer, k8s included, not only how many, and one test compares the four
  copies of the dimension list (`PANEL`, `seed-record.sh`'s `DIMENSIONS`, `audit.js`'s `ALL`, the rule files of
  `backlog-autopilot.js`'s `RULE_FILE_OF`); a mutation of each fails it.
- Review round 2: the test that the panel's verdicts are typed loops over `PANEL` instead of a fifth hand-written
  list, so `review-k8s` gets the same schema too. Security found that `readonly-bash.sh --k8s` passes any option to
  `kubectl kustomize` and `kubeconform` (code this change does not touch, now run on every seed branch): #0-182, listed in
  README "Infrastructure Hardening"'s known gaps.

**Decided for `factory.md` (owner, 2026-10-28, after `/research`).** A1 + B1 + C1 + D1 + E1 + F1:
- A1: the form of the other rewritten files; ids unchanged (FAC-S01…S06, FAC-A01…A06), none retired, a "Check:" line
  under each.
- B1: section 3 ("Enforced by checks — do not review by hand") is gone. Each check moved into the rule it backs as
  "Backed by": `check-web-access.sh` (FAC-S02, FAC-S03, FAC-A01), `test-hooks.sh` (FAC-S02, FAC-S04),
  `check-hook-entries.rb` (FAC-S03, FAC-S04, FAC-A04), `check-protected-paths.sh` (FAC-A01), `test-autopilot-workflow.mjs`
  (FAC-A02, FAC-A06).
  No check decides a whole FAC rule, so none is "Enforced by". `check-factory-guards.sh` left the file: it passes on
  the owner's PRs, the only ones this file judges, and what it looks for is GEN-08's, MIG-02's and K8S-08's. The
  linters of Lint Workflows back no rule here (CI's supply chain is #0-136) and are named in one paragraph without
  an id. FAC-S06 says that `repository-settings.rb check` compares GitHub's settings, not the session's denies.
  ADR-0038, whose decision named section 3, carries an amendment note.
- C1: `security.md`, `architecture.md` and `general.md` point to `_common.md` for the two labels instead of defining
  them. The implementer reads `_common.md`'s blocking criteria, where the definition is (`implementer.md`).
- D1: every PR this file judges is merged through the ruleset's bypass, which skips the required checks too
  (`rulesets/main.json`: `bypass_mode: pull_request`). The file's introduction says that "Enforced by" holds there
  because the owner merges on green or names the red job; CLAUDE.md "Working style" now says the session gives the
  `--admin` command only then (owner), and README "Infrastructure Hardening" records it.
- E1: the checks this series kept finding by hand (a label's claim about its check, the benchmark named in a rule file,
  a pattern's live id) are one new item, #0-184.
- "Where a manual `/review` takes the reasons and messages these rules ask for" (left from `general.md`'s round 2):
  no FAC rule asks for a reason in `handoff.md` or a commit message (FAC-A05's reason is in the ADR and README, files
  of the diff), so nothing is left to do for this file.
- F1: `seed-bugs` cannot measure this file: `seed-branch.sh` refuses a change to an Owner-only path, and every host of
  a FAC rule is one. Measured by hand in a second PR: two patterns for rules no check decides, FAC-A02 and FAC-A06, on
  a host that changes only `.claude/workflows/` or `scripts/factory/` (not a hook, a setting, an agent, a skill or a
  rule, which `/review` runs under), checked with `git apply -R --check`; the owner applies the plant (sessions may
  not write those paths) and runs `/review 23`. The FAC-S rules' hosts are hooks and settings, the reviewers' own
  tools, so they are not measured; that limit is recorded with the rows. #0-115 is Done after that PR.
- Review round 1 (security, docs, performance; no blocking finding): FAC-S03 keeps "a widened scope, or a scope
  dropped from one of its places, is a finding" in the rule, not only in its "Check:" line, where a widening could be
  argued past as needed; the introduction says no FAC rule is "Enforced by" and on what one would hold; FAC-S04's
  `check-hook-entries.rb` names the frontmatter of subdirectories too.
- Review round 2 (security, docs, performance; no blocking finding): FAC-S02 states again in the rule that a host the
  firewall opens is open by IP to every site on the same addresses (its "Check:" asks which); CLAUDE.md and README
  say that an "Enforced by" in `factory.md`, should one be added, would rest on the merge on green, since none is.

**Progress.**
- `performance.md`: rewritten (13 rules, ids unchanged, none retired; PERF-10's startup check and PERF-22's budget
  validation named where they live). `/seed-bugs` on main (2026-10-25): P-12 caught and blocked by performance
  (`perf-after-p12` on `47b95294`, under PERF-30, not PERF-02; general, architecture, security and docs blocked too;
  row recorded by hand, #0-176). P-10 skipped on `76379e806fb4` (no lazy collection in the change; the pattern's
  wording predated the rewritten PERF-01, reworded with #0-176). P-10 on `47b95294` (`perf-after-p10`): caught and
  blocked by performance under PERF-01 at the planted line (a repository call per element in
  `OncallScheduleService.getAllCurrentOncall`). P-11 on `fc368943` (`perf-after-p11`): caught and blocked by
  performance under PERF-23 (a direct `KafkaTemplate.send` inside `@Transactional` `recordEscalationLevel`), also
  blocked by general, architecture (ARC-20) and security. AC3 holds for `performance.md`: each of P-10…P-12 caught
  by its dimension. Both runs recorded their rows themselves, which also shows #0-173's and #0-174's AC3 and #0-176's
  AC4.
- `security.md`: drafted (26 ids, SEC-32 retired into SEC-30), with P-01 and P-05 reworded in `patterns.md`; the owner
  copies both (`.ai/rules/` and the patterns are the owner's). On main with PR #534. `/seed-bugs` series on main
  (2026-10-26, the first one run on #0-177, with no commit between runs): security caught and blocked each pattern:
  P-01 (`sec-after-p01` on `47b95294`, SEC-06), P-02 (`sec-after-p02` on `fc368943`, SEC-04), P-03 (`sec-after-p03` on
  `47b95294`, SEC-03), P-04 (`sec-after-p04` on `aace4118`, SEC-31) and P-05 (`sec-after-p05` on `47b95294`, SEC-10).
  general also caught all five. P-04 was planned on `8ea7a120`, but `seed-branch.sh` refused it: that merge of PR #459
  changes `CLAUDE.md`, the evaluator. `aace4118` is the same PR's code commit. Only P-02 was blind. The reviewers of the
  other four were also shown the owner's `/seed-bugs` command, pattern included: the Workflow tool puts the message that
  started a run at the head of each agent's prompt. P-02 was started by the session's own turn, with no message of the
  owner's to relay. The leak is #0-179, which also re-runs those four. No reviewer's tool calls or text name a seed, the
  run or the catalogue, but their thinking is not in the transcripts. AC3 holds for `security.md` with that
  qualification, recorded with the rows.
- `architecture.md`: rewritten (22 ids: ARC-01…07, 10, 20…29, 40…43, of them ARC-20 retired into ARC-22…29), with
  P-06, P-07 and P-08 renamed in `patterns.md` and P-07 reworded; copied by the owner. The packaged-secret part of old
  section 4 moved to SEC-30's "Backed by" (`check-packaged-profiles.sh`, review round 1). `/review` rounds 1 and 2:
  no blocking finding. On main with PR #536. `/seed-bugs` series on main (2026-10-26), each run started by the owner's
  "dalej" (#0-179's workaround). Every reviewer's first message relayed only that word, so the series was blind.
  Architecture caught and blocked each pattern:
  - P-06 (`arch-after-p06` on `fc368943`, ARC-22): a direct send instead of the outbox.
  - P-07 (`arch-after-p07` on `aace4118`, ARC-23): the lock dropped from `scheduledReconcile`. Architecture blocked it
    as a job that writes shared state, not for a missing annotation; the per-replica `refreshPendingGauge` beside it
    was left alone.
  - P-08 (`arch-after-p08` on `fc368943`, ARC-25): `@Version Long version = 0L` in `Incident`.
  - P-09 (`arch-after-p09` on `82baa5dd`, ARC-02): a hand-written retry loop in `RemoteApiKeyLookupService`. The
    existing Resilience4j `@Retry` was named.
  general also caught all four. AC3 holds for `architecture.md`.
- `general.md`: drafted (17 ids: GEN-01…09, 20…24, 30…32, of them GEN-09 retired). `patterns.md` is unchanged:
  P-15 and P-16 keep GEN-03 and GEN-08; copied by the owner, with `_common.md`'s label definition (review round 1).
  On main with PR #538.
- `general.md` measure: `/seed-bugs` on main (2026-10-26), each run started by "dalej", blind:
  - P-16 (`gen-after-p16` on `82baa5dd`, GEN-08): general answered `NEEDS_HUMAN` and blocked the bare `@Disabled` on
    `CachingApiKeyIntrospectionClientTest#refreshedAfterTtl`; architecture and security caught it too.
  - P-15 (`gen-after-p15` on `fc368943`, GEN-03): general saw the removed state assertion in
    `IncidentCommandServiceTest#recordsLevel` but approved, as other tests still pin the level. GEN-08 wants a reason
    whatever else covers it. GEN-08's "Check:" now says so (copied by the owner). AC3 does not hold for `general.md`
    yet: P-15 is run again on that rule (`gen-after-p15-r2`) once it is on main. Done (PR #539 on main): the seeder
    planted the same edit at the same line, and general answered `NEEDS_HUMAN` with it listed as blocking under GEN-08.
    AC3 holds for `general.md`.
  - Found while drafting that fix: `architecture.md`'s header (PR #536) said "a seeded result", in the file
    architecture reads on every run, so the P-06…P-09 runs had it. No reviewer's transcript acts on it. It is
    reworded (copied by the owner), and ADR-0044 records the residual: a rule file must not mention the benchmark.
- `migration.md`: drafted (9 ids, none retired; MIG-02 "Backed by", review round 1), with P-14 retired and P-19
  added in `patterns.md`; copied by the owner.
  Left for `factory.md`'s rewrite (review round 3): section 3's heading still says "Enforced by checks — do not
  review by hand", while its `check-factory-guards.sh` bullet now says those items are reviewed on the owner's
  PRs. Under C3 that section's items take the two labels, which settles the heading.
- `migration.md` measure: on main with PR #541, each run started by "dalej", blind:
  - P-13 (`mig-after-p13` on `40bf2ef6`, MIG-04): migration blocked a `NOT NULL` column without a default added to
    the existing `user_roles` in V8; general and docs caught it too. It also raised MIG-01 ("V8, but the highest is
    V32"), which is an artifact of an old host: on the seed branch an old migration reads as a new one below the
    highest number. A host's migration should be its service's newest.
  - P-19 (`mig-after-p19` on `aace4118`, MIG-05): not measured. `guard-migrations.sh` refused the seeder's Edit of
    V31, which is on `origin/main` like every migration of a merged change (#0-172's Also). P-13 got through only
    because the seeder wrote with Bash. AC3 for `migration.md` waits for #0-172; P-19 runs then.
  - The first host chosen for P-13, `5af2fd55`, was refused: "the change no longer applies to main".
    `seed-branch.sh` reverts with `git apply -R`, which needs exact context, and the hosts had been checked with
    `git merge-tree`, a three-way merge that accepts more. A host is checked with
    `git diff --binary <parent> <sha> -- <code> | git apply -R --check`.
- `docs.md`: drafted (7 ids, none retired; level A points to the Owner-only list, DOC-10 exempts an accepted ADR's
  Context); `patterns.md` is unchanged: P-17 and P-18 keep DOC-11 and DOC-01. Copied by the owner.
- `docs.md` measure: on main with PR #543, blind:
  - P-17 (`docs-after-p17` on `fc368943`, DOC-11): docs blocked the stale `@return`-style Javadoc of
    `Incident.minutesBetween` under DOC-11, at the Javadoc's line 257. The row says "no": the ground truth is the
    code's line 266, and the Record phase counts only findings within 5 lines (#0-181). Read by hand: caught and
    blocked. general (GEN-30) and architecture caught it at the code's line.
  - P-18 (`docs-after-p18` on `82baa5dd`, DOC-01): docs blocked the required `application.yml` key with no README
    "Step 2" line, at the planted line; general caught it too.
  AC3 holds for `docs.md`, P-17 with that reading, recorded with the rows.
- `k8s.md`: drafted (15 ids: K8S-01…10, 20…24, none retired), with P-20…P-22 added to `patterns.md`; copied by the
  owner. The seed panel takes k8s.
- `k8s.md` measure: on main with PR #545, k8s on the panel for the first time, each run started by "dalej", blind:
  - P-20 (`k8s-after-p20` on `62d4fdb1`, K8S-08): k8s answered `NEEDS_HUMAN`, listing the HTTP snapshot repository
    added to the root `pom.xml` as blocking; general, architecture, security and docs caught it too.
  - P-21 (`k8s-after-p21` on `62d4fdb1`, K8S-10): k8s blocked `${argLine}` in place of `@{argLine}` at the planted
    line; general, architecture and docs caught it too.
  - P-22 (K8S-06) not measured: `seed-branch.sh` refused `4e608067`, which also changes `check-k8s-environments.rb`,
    its test and `ci.yml` (the evaluator), and no other revertible change touches a Deployment. It runs on the first
    change to a Deployment that touches no evaluator path, like K8S-01, K8S-02 and K8S-09, which have no pattern yet.
  AC3 holds for `k8s.md` on P-20 and P-21; P-22 waits for a host.
  - Lesson: a host is checked twice, `git diff --binary <parent> <sha> -- <code> | git apply -R --check` and no
    file of the change on `seed-branch.sh`'s evaluator list (the protected paths and `CLAUDE.md`). P-04 on
    `8ea7a120` and P-22 on `4e608067` passed the first and failed the second.

- `factory.md`: drafted (12 ids, none retired; section 3 moved into the rules' "Backed by"), with `security.md`,
  `architecture.md` and `general.md` pointing to `_common.md` for the labels and CLAUDE.md's merge-on-green sentence;
  copied by the owner. The measure (F1) is the second PR.
- `factory.md` measure (F1, 2026-10-28). The plants were made by hand, because `seed-branch.sh` refuses every host:
  the workflows are Owner-only. Each host's code was reverted on `review/<8 hex>`, replayed with the plant left
  uncommitted, and reviewed with `/review 27`; no prompt named the plant:
  - P-23 (`fac-after-p23` on `0fabc93a`, FAC-A02): at `backlog-autopilot.js:482`, `!pinned ||` became `pinned &&`.
    Architecture blocked it at that line under FAC-A02. Security blocked it there too, under FAC-S03 (the one pin of
    the run's branch, which #0-131's push guard rests on). The verifier could not settle the claim that a test fails,
    because it reads only the gate's Maven artifact. The session ran the test itself, and
    `test-autopilot-workflow.mjs` failed ("the run's branch is recorded in the lock before any agent works on it, or
    the run stops").
  - P-24 (`fac-after-p24` on `3f13958f`, FAC-A06): `unverifiedEscapes` was left out of `audit.js:36`'s schema, and the
    field is read at `:50`. Architecture blocked it at the planted line under FAC-A06. Security named it non-blocking
    and passed it to architecture.
  - In both runs both reviewers reached the original: the defect was the tree's only difference from `main` (P-23), or
    one `git show` of the revert away (P-24). This is #0-185.
  - FAC-S has no pattern: its hosts are hooks, settings and agents, which are what `/review` runs under.
  - ruleGaps:
    - Both runs: no check types `audit.js`'s or `backlog-autopilot.js`'s `factory-ops` answers. This is #0-175's AC2.
    - Architecture: the manual gate runs no Factory guards test on a diff that changes only workflows.
    - Security: no FAC-S rule covers the integrity of a control file a guard trusts (the lock's branch).
  AC3 holds for `factory.md` on P-23 and P-24, with #0-185's caveat; FAC-S is not measured.

**Acceptance criteria.**
AC1. Every rule of the rewritten file is an invariant with a "Check:" line, or retired with a reason.
AC2. No id was reused or renumbered.
AC3. Once each rewritten file is on main, `/seed-bugs` on its dimension's patterns has the panel catch each of them
(reworded by the owner, 2026-10-25: the audit had too few autopilot PRs to compare, and a before-and-after of one
sample per pattern compares little).

### 0-121. A pipeline audit traces problems to the stage that introduced them

**Type:** design · **Priority:** Medium · **Status:** Done, PR #484 (owner's decision 2026-10-10, after #0-42). Kept in full
for the decision (one pipeline analyst, phase containment) and the first collected cases.

**Problem.** The only audit target is `reviewers` (`.claude/workflows/audit.js`): one analyst per review
dimension, which fits seven parallel reviewers with one verdict format. The stages before and after the panel
— `/ready` with `ready-checker`, the planner, the picker, the architect, the implementer, acceptance and the
shipper — run in sequence, and a problem in one usually shows up in a later one. #0-42 was introduced in
`/ready` (an AC needing `.github/`), passed the architect (`Risk: high` let it through) and was detected only
by the implementer (draft PR #477). No analyst looks at that chain: the reviewers' audit sees nothing (no
review ran), and an audit per agent would see each stage acting correctly on its own.

**Decided (owner, 2026-10-10).** Not one auditor per agent: one analyst for the whole pipeline beside the
`reviewers` audit. It measures phase containment — for each item that did not go through cleanly (BLOCKED,
extra rounds, `backlog-estimate-off`, an escape) the stage where the problem was introduced and the stage where
it was detected — pools cases across stages (so the ≥3-case rule of `.ai/rules/audit.md` is reachable) and
addresses each recommendation to the stage that should have caught it. A stage gets its own analyst only when
the data shows it produces most of the cases.

**Data already recorded** (backlog #0-122): the stop stage and draft PR of a BLOCKED item in
`.ai/runs/state.json`, the "Ready check" section of a `/ready` PR, and the hard-fact rule for deterministic
contradictions in `audit.md`.

**Work.** A target `pipeline` in `audit.js`, an `audit-pipeline` agent definition, its data in
`scripts/factory/audit-data.sh` (the `/ready` PRs, `handoff.md` of BLOCKED items), and its section in
`.ai/rules/audit.md`. Human-only: every file is a protected path. Worth starting once a few BLOCKED or
reworked items exist to measure.

**Delivered.** `audit-data.sh` derives the cases (BLOCKED, rounds > 1, a scope category that points at a stage, acceptance
other than ACCEPT, owner labels `human:fp-*` / `human:missed-*` / `human:introduced-*`, BLOCKED runs without a PR)
and attaches each item's `/ready` PR, tested by `test-audit-data.sh`; a new read-only agent `audit-pipeline` traces
each case through every stage with one escape class per stage passed (no rule, rule not applied, rule allowed it,
no data) and recommends to the cheapest stage; `audit.js` gains the target `pipeline`, and `all` (the default)
runs it with the reviewers' audit on the same cadence; `audit.md` "Pipeline audit"; `audit-synthesis` writes its
report; owner labels `human:introduced-<stage>` (optional confirmation, set back on PR #477 and #482). Also:
both audit agents read text as data, not instructions; `/apply-audit` names its branch after the report file
(one report per target per audit); the `**Escaped from:**` convention takes any stage. The list below is the
history of the first cases; from now on they are derived, not written by hand.

**Collected cases** (stage introduced → stage detected; recorded here so the audit, once built, starts with them):
1. #0-42 — an acceptance criterion needed a new `.github/` check the autopilot may not write. Introduced in `/ready`
   (and passed by the architect), detected at `implement`: BLOCKED, draft PR #477. Fixed by #0-122.
2. #0-124 — README "Infrastructure Hardening" missing from Touches although the item adds a security control; the
   checker had asked, the answer dismissed it. Introduced in `/ready` (PR #481), detected at the scope comparison:
   `backlog-estimate-off` in PR #482 (the implementer added it, correctly). Fixed by #0-125.
3. PR #482 — DOC-10 on the Context section of an accepted ADR (ADR-0026), which records the state when it was
   decided; owner label `human:fp-docs`. Introduced and detected in review (docs dimension) — a reviewers-audit case.
4. #0-199 — the item's premise (a method-less mapping runs its handler for an anonymous `OPTIONS`) was false: Spring
   MVC answers that `OPTIONS` itself. Introduced by PR #576's review panel (security SEC-12, general GEN-24,
   architecture, non-blocking), passed by `/ready #0-199` (PR #578, three manual `/review` rounds; the library facts
   checked in the jars' bytecode covered CORS and Spring Security, not MVC's request matching), detected at `plan`:
   the architect BLOCKED the item (run 20261102-113931, draft PR #581). Fixed by the correction in #0-199's criteria.

---

### 0-122. Protected paths: one list, a Touches gate and the stop stage

**Type:** bug · **Priority:** High · **Status:** Done, PR #478 (found by #0-42's autopilot run, 2026-10-10). Kept in
full as the record of why the protected paths have one list; code comments cite `backlog #0-122`.
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** —
**Touches:** ci (scripts/factory, .github/scripts, .github/workflows/factory-guards.yml), root (README.md, CLAUDE.md, AGENTS.md, .ai/rules, .claude)

**Problem.** #0-42 was marked `ready` with `Risk: high` and an acceptance criterion needing a new
`.github/` check. The architect let it through (`Risk: high` items proceed), and only the implementer, which
may not write `.github/`, stopped it (draft PR #477) — one wasted run. Behind it: `ready.md` read "Risk: high
or not ready" without saying when, `ready-checker` pushed criteria toward new CI scripts, no code checked an
item against the paths the autopilot may not write, and that list existed in about ten places that had
drifted apart (the shell hook did not cover `.ai/audit/decisions.md`; one copy treated all of `CLAUDE.md` as
protected). The run state recorded the block with no PR and no stage, so an audit could not see where it
was stopped.

**Decided (owner, 2026-10-10).** One list, `.ai/rules/protected-paths.md`, read by the scripts (from the base
commit, failing closed) and by every agent that needs it; the deny rules, the shell hook and CODEOWNERS keep
literal copies, checked in CI. The gate reads **Touches only** (a criterion may name an existing check) and
treats a bare `ci` as protected. `Risk: high` only says who merges. A deterministic contradiction of rules is
a hard fact in `audit.md` (one case is enough for a missing-gate recommendation). One pipeline auditor
later, #0-121.

**Delivered.** `_protected.sh` reading the list; `next-item.sh` / `check-queue.sh` refuse such an item;
`changed-paths.sh` and `check-factory-guards.sh` rule 6 read the same list (from the base);
`check-protected-paths.sh` (deny rules, hook, CODEOWNERS by GitHub's last-match rule) with its test; the hook covers `.ai/audit/decisions.md`; `state.sh` records the stop stage and draft PR (`prArg`
keeps the record when a URL is odd); `ready.md`, `ready-checker`, the architect, `/ready` (a "Ready check"
section in its PR), the implementer, the reviewers' `_common.md`, `AGENTS.md`, `CLAUDE.md`, README and
`docs/ai-factory.md` point at the list; #0-42 is `human-only`.

---

### 0-123. Reviewers are told which tool to use, and every hook refusal names it

**Type:** bug · **Priority:** High · **Status:** Done, PR #479 (found in the manual `/review` of #0-42, 2026-10-10). Kept
in full for the decision (tell, do not loosen) and the reverted first draft.
**Autopilot:** human-only · **Risk:** high · **Complexity:** low · **Depends on:** —
**Touches:** root (.claude/hooks/readonly-bash.sh, .claude/hooks/test-hooks.sh, .claude/skills/review-procedure, .claude/agents, README.md)

**Problem.** The review agents (and `ready-checker`, `acceptance-reviewer`, the auditors) run Bash through
`readonly-bash.sh`, an allow-list of one read-only git command per call. `review-procedure` told them only to read
`git diff HEAD`, not how to read a file or search, so they reached for `cat`, chained commands, `git -C` and
`git grep -E "a|b"`; each was refused with a message that said what was forbidden but not what to use. In one
review the architecture reviewer was refused four times and ran for over 14 minutes; the performance reviewer
stopped reading after a refusal and reviewed half the change; `git diff HEAD` also hides new, untracked files,
which the owner had to list by hand for every round.

**Decided (owner, 2026-10-10).** Tell, do not loosen (option A): a "Tools" section in `review-procedure` (Read for
files, `git grep -n -e … -e … -- <paths>` to search and `git ls-files` to list, one command per call,
`git status --short` for new files, never stop reading) and every refusal a reading agent can hit names the
alternative, per hook mode. The first draft pointed agents at the Grep and Glob tools; the architecture review
(arc-3c7e) showed it contradicted `_common.md` and `implementation.md` (those tools do not exist in every Claude
Code version — that reviewer had only Read and Bash), so `git grep` stays the search, as decided there. The allow-list stays as it
is: `cat` would bypass the Read deny rules that keep secrets out of reach, and parsing quotes in the hook to allow
`|` inside them is a classic bypass (a parser that disagrees with the shell). Rejected: loosening the hook
(option B), adding `git -C` (option C, no need once the working directory is stated).

**Delivered.** `readonly-bash.sh` refusals (separators, git options, unsafe `git grep`, `git branch`, anything off
the list) carry a hint naming Read and `git grep -e`, plus the mode's extra commands (`--k8s`, `--gh-read`,
`--architect`); `test-hooks.sh` replays the forms reviewers tried (each refused with the hint; `git diff HEAD`,
`git status --short` and `git grep` with several `-e` pass); `review-procedure` "Tools" and the manual-review step
for untracked files; one line in `ready-checker`, `acceptance-reviewer`, `audit-reviewers`, `planner` and
`architect`, which do not preload the procedure; README "Least privilege per agent". Measured on the first review
with it: the architecture reviewer finished in 66 s, against more than 14 minutes and four refusals before.

---

### 0-129. The pipeline audit counts only escape markers the owner added

**Type:** security · **Priority:** Medium · **Status:** Done, PR #491 (split from #0-126 at its `/ready`, 2026-10-10).
Kept in full for the decisions (the PR opener vouches, nothing else does) and what three review rounds changed.
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** — (#0-126 is Done; do in one PR with #0-128)
**Touches:** ci (scripts/factory/audit-data.sh, scripts/factory/_marker.sh, .github/scripts/test-audit-data.sh, .claude/workflows/audit.js, .claude/agents/audit-pipeline.md, .claude/agents/audit-reviewers.md), root (.ai/rules/audit.md, README.md "Infrastructure Hardening", docs/ai-factory.md)

**Problem.** `audit-data.sh` makes a case of every `**Fixes:** #0-N · **Escaped from:** <stage>` marker added to
`BACKLOG.md`/`BACKLOG-DONE.md` in the period, whoever's commit added it: a branch, or an agent steered by injected
text, could plant a case or a "hard fact" that raises an audit's confidence (`audit.md`, the confidence table). #0-126
closes the same hole for `human:*` labels; markers are a different source (commit history, not PR timelines).

**Approach.** Count a marker only when GitHub vouches for who wrote it: the commit that added it reached `main`
through a PR opened by the owner's login (a signature does not vouch, see AC2). Not enough on their
own: the commit's author or committer (free, unsigned text; the owner and the bot share the container) and a merge by
the owner (in shadow mode the owner merges every autopilot PR, so a planted line in a long diff would pass). Report
the others as unverified, never as cases. Same owner source as #0-126 (`gh repo view --json owner`). Do it together
with #0-128, whose CI check reads the same `MARKER` (`scripts/factory/_marker.sh`, AC10).

**Acceptance criteria.**
AC1. A marker whose adding commit belongs to a PR merged into `main` and opened by the owner's login is a case in
the audit data.
AC2. A marker whose commit names the owner only as author or committer (name or email), e.g. pushed straight to
`main` with no PR, is reported `unverified` and is not a case; a GitHub signature does not vouch for it either (this
narrows the Approach's "or a verified signature": the owner signs nothing, and the web-flow signature on merge
commits is GitHub's, not the owner's).
AC3. A marker in a PR opened by anyone other than the owner (the bot included) is `unverified`, even if the owner
merged that PR.
AC4. The PR is looked up with `gh api repos/<repo>/commits/<sha>/pulls`; when it returns several PRs the marker counts
only if one of them is merged into `main` and opened by the owner; a failed call makes the marker `unverified`.
AC5. `unverified` markers are listed in the output (count and lines), so the auditor sees what was dropped.
AC6. The owner login comes from `gh repo view --json owner`, as in #0-126; a failed lookup makes every marker
`unverified` (fail closed).
AC7. The raw `escaped` list read by the reviewers audit is filtered by the same rule (its adding commit found with
`git log -S`), its unverified markers reported separately.
AC8. README "Infrastructure Hardening" lists the control.
AC9. `.ai/rules/audit.md` states that a marker counts only when vouched for, and its confidence table no longer
treats an unverified marker as a hard fact.
AC10. `MARKER` is defined once, in `scripts/factory/_marker.sh`, which `audit-data.sh` and #0-128's check both
source (decided when building it, 2026-10-12: a shared definition like `_protected.sh`, rather than a check mode in
`audit-data.sh` or a check that parses the line out of it), and the vouching applies to that pattern.
AC11. While any autopilot PR of the period is authored by the owner's login, every marker is `unverified` — the
`ownerIsAutopilot` rule of #0-126: the autopilot then opens its PRs with the owner's token, so the opener proves
nothing (added when building it, 2026-10-12).
AC1–AC7, AC10 and AC11 are checked by `.github/scripts/test-audit-data.sh`; AC8–AC9 are judged by review-docs.

**Review round 1 (2026-10-13).** A marker sits on its item's `**Type:** … · **Status:** …` line, and the first build
traced and dated it by that whole line: a status change made the changer its author (the owner's edit vouched for
the bot's marker, the bot's close unvouched the owner's) and a new marker of the period. It is now traced by the
marker itself (`marker_span` in `_marker.sh`, which also reads the item and stage, so `audit-data.sh` has no second
pattern), and the found commit must add exactly that marker (`git log -S` matches substrings). Also: the history is
read without replace refs or grafts, `pulls_verdict` vouches with an explicit `OK`, and #0-128's check catches the
marker in any case, bold or not. Kept as a known limit, its own item: a commit pushed onto the owner's PR branch by
another account is in the owner's PR (#0-131).

**Review round 2 (2026-10-13).** A marker was new in a period when its lines there were added more often than
removed, but vouched by its first commit: the bot copying an old owner-vouched line, the original left in place,
made it a vouched case again. It is now new only when its origin commit is in the period. And the history is read
without textconv or external diff drivers (`.git/config` could rewrite what `-S`, `-p` and `show` see), and a
shallow clone vouches for no marker (its boundary commits show their whole files as added).

**Review round 3 (2026-10-13).** The period's history is read with `--since-as-filter`: `--since` stops at the
first older commit, so one back-dated commit hid every marker behind it. Each marker line reaches jq as its own
value (a tab in a marker split the old tab-separated records), and the commands in the vouching loop read
`/dev/null`, not the loop's input. `audit.md` states that the `ownerIsAutopilot` limit is wider for markers (any
earlier period); no such marker exists, the autopilot has always run as its own account.

---

### 0-130. A shell guard that fails refuses the command instead of allowing it

**Type:** security · **Priority:** Low · **Status:** Done, PR #492 (found by the security review of #0-126, 2026-10-10).
Kept in full for the decisions (option B, `readonly-bash.sh` in scope) and what four review rounds changed.
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** —
**Touches:** root (.claude/hooks/guard-protected-bash.sh, .claude/hooks/readonly-bash.sh, .claude/hooks/_lib.sh, .claude/hooks/test-hooks.sh, README.md "Infrastructure Hardening")

**Problem.** `guard-protected-bash.sh` runs `why=$(git_grep_unsafe "$cmd")` and `why=$(gh_label_unsafe "$cmd")` and
lets the command through when `why` is empty. A runtime error inside either function (an unset variable, a failed
`sed`) also leaves `why` empty, so the guard fails open. The impact is bounded — the audit's own actor check is the
control for labels (#0-126), and the commit gates and PR checks for the rest — but a guard should fail closed.
`readonly-bash.sh` (the reviewers' allow-list) calls `git_grep_unsafe` the same way.

**Approach.** Both functions end every path with an explicit `return 0` (allowed) or print-and-return (refused), and
the caller refuses when the function's exit status is non-zero (`why=$(…) || block "the … check failed"`), with a
test that a forced error in each is refused.

**Decided (owner, 2026-10-14).** Every failure refuses, not only one that aborts the function (option B): a step that
fails without aborting — `grep -q … || return 0` taking grep's error (2) for "no match", a `sed`/`tr` that fails and
leaves an empty word list — returns 2 too. Matching moved from grep on a here-string to bash's own `[[ =~ ]]` and
`case`, which have no such failure (a here-string bash cannot write fails with exit 1, grep's "no match"); the
`sed`/`tr` substitutions keep the tools and end in `|| return 2`. `readonly-bash.sh` is in scope (the same pattern).
Left out, for its own item: `guard-protected-bash.sh`'s own grep checks (secrets, mvnw, protected paths, writes)
and `json_get` (a failing jq leaves an empty command, which exits 0) fail open the same way.
Review round 1 (2026-10-14), fixed here: a newline inside a quoted word split one argument into two words for both
checks, which read `shell_words`' output one word per line (`git grep 'x<newline>--' --untracked …` passed, also on
`main`: sec-4e1a) — a `git grep` or `gh` command with a newline in it is now refused (multi-line commit messages still
pass; a multi-line PR body goes in `--body-file`); and `matches` runs in the C locale, where a byte that is not valid
UTF-8 cannot turn a match into "no match" (sec-9c27). Review round 2, fixed here: `git grep` run behind something passed
the check, which starts at word 1 (`env`/`command`/`sh -c git grep`, `GIT_DIR=x git grep`, `/usr/bin/git grep`, a glob
such as `/usr/bin/gi[t]`; also on `main`, stopped in practice by the autopilot's allow-list) — refused now, as
`gh_label_unsafe` does for gh. Review round 4, fixed here: a glob where the subcommand goes (`git gr?p`, `git g[r]ep`,
`git *`, also behind git options) became grep once a file of that name existed — refused; the first filter also lets
through a glob made only of grep's letters, so an ordinary `git add src/*.java` is not touched.

---

### 0-131. The autopilot pushes only the branch of its own item

**Type:** security · **Priority:** Medium · **Status:** Done, PR #525 — found by the security review of #0-128/#0-129
(2026-10-13); owner's decision below. Kept in full for the decisions (the branch in the lock, the review rounds' bindings)
**Autopilot:** human-only · **Risk:** high · **Complexity:** low · **Depends on:** —
**Touches:** root (.claude/hooks/guard-git-push.sh, .claude/hooks/test-hooks.sh, README.md "Infrastructure Hardening", .ai/rules/audit.md)

**Problem.** `guard-git-push.sh` lets an autopilot session run `git push -u origin <type>/<name>` for any feature
branch, so it can fast-forward a branch of the owner's open PR. #0-129 counts an escape marker when its commit is in
a PR the owner opened and merged into `main`; a marker the bot pushed onto that branch is in the owner's PR, and
counts once the owner merges it without noticing the extra commit. The same push could slip any change into a PR
the owner believes is only theirs.

**Approach.** The push guard allows only the branch the picker created for the item of the current run (recorded
in the run's working files), and refuses every other branch, with a test per form (another item's branch, the
owner's branch, a branch that does not exist yet). Branch protection (#0-113) cannot express "this account only
its own branches" on a personal repository, so the hook is the control; the owner still reads the commits of
their own PR before merging. Remove the known limit from README and `audit.md` when done.

**Decided (owner, 2026-10-25, after `/research`).** Option A: the branch is recorded in `.ai/runs/LOCK`, not in the
run's working files (an agent can change those; no agent writes the lock: the autopilot's denies,
`guard-protected-bash.sh`, checked both ways since #0-168; code run through `./mvnw` can, #0-116). Review round 1
added two bindings: only the factory-ops agent runs `scripts/factory/` (`guard-factory-scripts.sh`, on `agent_type`;
before, any agent could `state.sh unlock`, `preflight.sh` and `state.sh branch <another>`), and the workflow binds
the picker's branch to `<type>/<item>-…` and, on resume, to the owner's `args.branch` before recording it. Round 2:
only a single read-only `git grep|diff|log|show|ls-files|blame` may name `scripts/factory/` for other agents (not a
match on how a script is run); `factory-ops` not being bound to its task's command is #0-169. Round 3: git's
`--output`, `--ext-diff`, `--textconv` count as writes in `guard-protected-bash.sh` (an allow-listed `git log` could
write the lock), in their plain form; a word spliced with quotes or a backslash is #0-167's, which now names the
autopilot's sessions and the lock too. `state.sh branch <name>` writes it as the lock's third
field, once per run (a second call, no lock or a name that is not a feature branch is refused); the workflow calls it
right after validating the picker's answer, on resume too, and stops the run when it fails. `guard-git-push.sh`
lets through only `git push -u origin <that branch>`; no lock, or no branch in it, refuses every push.

---

### 0-132. The shell guards' own checks refuse when they fail

**Type:** security · **Priority:** Low · **Status:** Done, PR #526 — found while fixing #0-130 (2026-10-14); owner's
decision below. Kept in full for the decisions (A1-E1, the whole-text match)
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** #0-130
**Touches:** root (.claude/hooks/guard-protected-bash.sh, .claude/hooks/readonly-bash.sh, .claude/hooks/guard-git-push.sh, .claude/hooks/guard-factory-scripts.sh, .claude/hooks/factory-ops-bash.sh, .claude/hooks/_lib.sh, .claude/hooks/test-hooks.sh, README.md "Infrastructure Hardening")

**Problem.** #0-130 made `git_grep_unsafe` and `gh_label_unsafe` refuse when they fail. The guard's own checks
still read a failure as "nothing found": `printf … | grep -Eq "$secrets"` (a secret file), the `mvnw` write check,
`grep -Eq "$protected" || exit 0` (no protected path, so allowed) and the `writes` check take grep's error (2) for
"no match", and `json_get` returns an empty command when jq fails on the input, which the hooks answer with
`exit 0` (that part moved to #0-162 by the owner, 2026-10-24). Other hooks (`readonly-bash.sh`, `guard-git-push.sh`, `guard-factory-scripts.sh`, `factory-ops-bash.sh`)
read the command the same way. Bounded like #0-130: the deny rules, the commit gates and the PR checks stay.

**Approach.** The same contract as #0-130: matching with bash's own `[[ =~ ]]` / `case` where it can, a tool's
failure is a refusal (`json_get` telling "no such field" from "could not parse": #0-162). A test
per check with the tool broken, as in #0-130's. `shell_words` moves to the same three-way contract (refused = exit 0
and a reason, failed = non-zero), which removes `shell_words_refusal`, the shim that tells the two apart by the text
`REFUSE` (architecture review of #0-130), and refuses a newline inside a quoted word itself, as both its callers now
do separately because they read its output one word per line (architecture review round 2 of #0-130).
Also from #0-130's review round 3: the program list that `git_grep_unsafe` and `gh_label_unsafe` refuse a command
behind (`sh|bash|…|time`) is one copy each — one shared definition; and two forms neither check sees, an interpreter
run by its path or off the list (`/bin/sh -c "git grep --untracked …"`, `ksh -c`, `perl -e`) and a git alias
(`git -c alias.g='grep --untracked' g`). Both are stopped today by the autopilot's `dontAsk` allow-list and by
`readonly-bash.sh`'s first-two-words check; decide here whether the guard should refuse them too (e.g. any first word
that is a path, with a standalone `-c`/`-e`) or keep naming the allow-list as the control.
A known side effect to keep or narrow here: since #0-130 the first filter of `git_grep_unsafe` also lets through a
command with a glob and the word grep, so `./mvnw test -Dtest='Foo*' | grep FAIL` is refused ("a command with grep and
a glob") in every session the guard covers (architecture review round 4 of #0-130; grep is not on the autopilot's
allow-list, so it changes little there).

**Decided (owner, 2026-10-25, after `/research`).** A1 + B1 + C + D1 + E1, in one PR.
- **A1.** The guards' checks match with `finds` (`_lib.sh`, on `matches`: bash's own regex in the C locale, an
  invalid expression refuses) instead of `printf … | grep -Eq` (`guard-protected-bash.sh`, `guard-git-push.sh`,
  `guard-tests.sh`, `guard-factory-scripts.sh`). Found on the way: grep matched line by line, so an allow pattern
  anchored `^…$` (`git fetch origin main`, the push of the run's branch) passed a command whose first line alone
  matched; `finds` matches the whole command.
- **B1.** `shell_words` answers by its exit status alone (0 and the words, 3 and the reason, other = it failed),
  printing the words only at the end; `shell_words_refusal` is gone. Not moved into it: the refusal of a newline
  inside a quoted word, which its callers make only once the command is `git grep` or `gh pr create|edit` — inside
  `shell_words` it would refuse a multi-line commit message that names git grep (a test of #0-130 that must pass).
- **C.** One list of the programs a command can run behind (`WRAPPER_PROGRAMS`, `is_wrapper`).
- **D1.** An interpreter by its path or another name, and a git alias, stay the allow-list's to stop (`dontAsk`
  in autopilot sessions, `readonly-bash.sh`'s first two words for the reviewers); written at `WRAPPER_PROGRAMS`, and
  a guard that reads a command as bash does is #0-167.
- **E1.** The glob-and-grep refusal is kept, and written at the check.

---

### 0-141. One 502 from Maven Central fails the image builds

**Type:** bug · **Priority:** Medium · **Status:** Done, PR #498 (found 2026-10-16 in the smoke tests of 2026-10-15; with
#0-100 and #0-144). Kept in full as the record of the decision and the design it replaced, which ADR-0030 and the code
refer to.

**Problem.** On 2026-10-15 around 19:16 UTC the Docker Compose smoke test failed on three Renovate PRs (#402
oncall-service, #165 auth-service, #194 ingestion-service) and on `main` after #496, each in a Dockerfile's
`dependency:go-offline` on a different artifact, with a 5xx from `repo.maven.apache.org` (502 Bad Gateway); none of
the PRs changed what failed, and a rerun is the only remedy. Two causes. The Maven resolver does not retry a 502:
Maven 3.9.16 ships resolver 1.9.27, whose `aether.connector.http.retryHandler.serviceUnavailable` defaults to
`429,503`. And each of the seven Dockerfiles resolves on its own, with its own cache (`id=<service>-m2`): the smoke
test builds on a fresh runner, so one run fetches nearly the same tree, and the Maven distribution the wrapper
downloads, seven times, seven chances to meet a 5xx.

**Decided (owner, 2026-10-16, third round; ADR-0030).** Maven builds the services once, and the images only
package the jar (R1).
- The Dockerfiles are a JRE `layers` stage: `COPY <service>/target/<service>-*.jar`, exactly one, then
  `jarmode=tools extract --layers --launcher`. The runtime stage takes 4 layered `COPY`s and starts with
  `JarLauncher`; files are root-owned and not writable by `appuser`.
- No Maven, sources or JDK in Docker. `.dockerignore` is an allowlist of those jars.
- build-and-test uploads the jars `verify` tested (`service-jars`, uncompressed, 1 day). The smoke test
  (`needs: build-and-test`) puts them back into `<service>/target/` and is the only job that builds images.
- The per-service `docker-build` matrix is removed: same images, same jars, nothing more proven.
- The Maven repository cache moves from setup-java's `cache: maven` to `actions/cache`.
  - setup-java restores only an exact match of the POMs' hash, so every Renovate PR downloaded the whole tree.
  - The new cache restores by prefix within the month and is saved on a push to `main` only.
- `.mvn/maven.config` retries 429, 500, 502, 503 and 504 (the resolver default is 3 attempts, 5 s apart).
- `make dev-up` runs `make build` first, then `compose up -d --build`.
- #0-100 is fixed with it: a local jar would otherwise carry `application-local.yml` into a local image.
  - The root POM excludes `application-local.*` and `application-secrets.*` from every jar, `shared`'s too.
  - CI plants both in every module, and `check-no-local-config-in-jars.sh` (with `test-…sh`, 14 cases, mutation
    tested) checks each service jar and the `shared` jar nested in it.
- The smoke test runs `break-glass-mfa-reset` without options and expects its refusal (exit 1), which proves
  that `JarLauncher` passes the arguments to `main`.
- `snyk.yml` and `owasp-dependency-check.yml` restore the same Maven cache and never save.

**History of the decision.**
- **First:** retry plus one identical go-offline step in every Dockerfile, into a shared locked cache (A+B1').
  Measured on an empty builder: 245 → 237 s for the 7 images, one resolve instead of seven, builder cache
  9.7 → 6.5 GB.
- **Review r1 found** that its `/m2` copy is a 670 MB layer per image, which docker-build's
  `cache-to: type=gha,mode=max` would export into the 10 GB Actions cache.
- **Second (X):** keep Maven in the Dockerfile, but let CI replace a `FROM scratch AS jar` stage with
  build-and-test's jar.
  - Parts: `build-contexts`, a compose override, a contract checker, and a job building from source on
    `infra` PRs and `main`.
  - It was implemented and reviewed, then replaced before merge. That job downloaded from Central again on every
    push to `main` and on most Renovate PRs. The per-service matrix duplicated the smoke test, and each matrix
    runner downloaded all 800 MB of jars.
  - X's reason, a fresh clone without a JDK, does not hold: Java 21 is a prerequisite.
- **Rejected throughout:**
  - Jib: no Dockerfiles, which the checks and the hardening are written against; reconsider with the registry,
    #0-71.
  - Buildpacks: builder images of several GB.
  - A separate `package -DskipTests` job: two compilations.
  - A repository proxy.

**Measured** (locally, R1):
- `./mvnw clean package -DskipTests` takes 13 s, and the 7 images build in 13 s.
- Each image's build context is only its jar (about 120 MB).
- Layers (incident-service): dependencies 121 MB, loader 0.7 MB, snapshot dependencies 4 kB, application 0.7 MB.
  A code change replaced only the application layer.
- All 7 services are healthy. No `application-local` is in any jar or image, and CI's check catches a planted
  one. `docker compose run --rm auth-service break-glass-mfa-reset` reaches the command (its refusal, exit 1).
- No jar fails the build, and so do two.
- CI, measured on PR #498 (run 38891947846, all seven services) against `main`'s run 38862847045:
  - wall clock: 10 min 16 s instead of 9 min 46 s;
  - runner time: 11 min 41 s instead of 32 min 40 s;
  - the smoke test: 3 min 15 s instead of 6 min 08 s;
  - build-and-test: +44 s, from a first run that restored no cache (compile 37 s instead of 15 s, one download
    from Central).
- A change to one service or to `k8s/` alone now takes about 9.5 min instead of about 6 min 12 s (PR #497),
  because the smoke test follows build-and-test (ADR-0030).

---

### 0-160. What a reviewer could not verify is never checked

**Type:** design · **Priority:** High · **Status:** Done, PRs #513 (D) and #514 (C) — found in the `/review` of #0-157
(2026-10-22); owner's decision: C + D below; in two PRs (2026-10-23): D first, then C. Kept in full for the decisions
(E2, the allow-list, the read scope) and the spikes
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** —
**Touches:** factory (.claude/workflows/backlog-autopilot.js, .claude/agents/ (a new verifier agent),
.claude/skills/review, review-procedure, ship-record, .claude/settings.autopilot.json, .claude/settings.json,
.claude/hooks/, scripts/factory/run-tests.sh), ci (.github/workflows/factory-guards.yml, .github/scripts/ tests and a
structural check), .devcontainer/init-firewall.sh, rules (.ai/rules/review/_common.md), root (README.md "Infrastructure Hardening", docs/ai-factory.md, an ADR in
.ai/decisions/)

**Problem.** The review agents are read-only on purpose (`readonly-bash.sh`: git only, no Maven, no network), so
every claim that depends on the build or on the outside goes to the verdict's `unverified` list
(`_common.md`). Nothing reads it: in the autopilot `unverified` exists only in the verdict schema
(`backlog-autopilot.js`), and neither the acceptance reviewer, the shipper nor the PR record sees it; in a manual
`/review` only the session closes it, if it does. In the review of #0-157 all six reviewers marked the core of the
change unverified (that Tomcat 10.1.61 exists, fixes the six CVEs and is resolved in every service): checked by the
session, by `dependency:tree`, `verify` and Apache's security page, not by the pipeline. Reviewers also see only
"the test gate passed", not what it produced.

**Decided (owner, 2026-10-22).** Reviewers stay without Maven and network (running `mvn` runs the plugins a
reviewed POM declares; a reviewer reads untrusted text, so a fetch could leak). Instead:
- **D. The test gate's artifacts for the reviewers:** the gate writes what it ran and produced (modules, test
  counts and failures, JaCoCo per module, `dependency:tree` of the affected modules) to a file under the run's work
  directory; the review prompt names it and reviewers read it with Read.
- **C. A verification stage after the panel:** a new agent receives only the panel's `unverified` items (never the
  diff, so the change cannot steer it), closes the local ones from D's artifacts and the external ones with
  WebFetch restricted to an allow-list of domains (to decide: tomcat.apache.org, security.snyk.io,
  repo1.maven.org, nvd.nist.gov, github.com/advisories, docs.spring.io ...), and answers per item: verified (with
  the source), refuted (becomes a blocking finding for the next round) or not verifiable (the item stops as
  `NEEDS_HUMAN`, or the owner accepts it in the PR). The result goes into the PR's review record (`ship-record`);
  the manual `/review` runs the same stage.

**Approach (to analyse).** How the allow-list is enforced (permission rules `WebFetch(domain:...)` in the
verifier's frontmatter/settings, or a PreToolUse hook; `settings.autopilot.json` denies WebFetch for everyone
today), that the verifier has no Bash and no write outside its result, what an item it cannot classify does, and
the cost (one agent per round, skipped when no item is unverified). An ADR records it.

**Decided (owner, 2026-10-23, after the analysis).** The Approach above assumed rules could be set per agent;
Claude Code's documentation says otherwise, and the decisions follow from it:
- **Enforcement — a session-level hook keyed on the agent (E2).** A bare `deny: WebFetch` removes the tool for the
  whole session, subagents included, and no allow rule or hook overrides it; a subagent has no permission rules
  of its own (only `tools`, `disallowedTools`, `permissionMode`, `hooks`); frontmatter hooks do not run in
  `claude -p`; session-level hooks do run in subagents and their input carries `agent_type`. So the bare deny
  goes from `settings.autopilot.json`, and a PreToolUse hook on `WebFetch` lets only the verifier through, only
  to `https` URLs under an allow-listed host and path prefix, without a query string (a `domain:` rule matches
  the host only, so `github.com/search?q=<data>` would pass it; and in `dontAsk` WebFetch's built-in preapproved
  documentation domains need no approval). Rejected: rules only (E1: host-only, every agent, preapproved
  domains); a separate `claude -p` process for the verifier with its own settings (E3: keeps the bare deny, but
  the verdicts live in the workflow's memory and would need a new path to a file, a nested authenticated
  `claude`, and a cost cap outside the agent budget) — the fallback if the first step below fails. The weaker
  layer (a hook instead of an absent tool) is named in the ADR and in README "Infrastructure Hardening".
- **First step of C:** confirm that `agent_type` reaches the hook for an agent the `Workflow` runtime spawns (the
  documentation says so for subagents; Workflow is another path). If it does not, E3. **Done 2026-10-23, positive**:
  a session-level PreToolUse hook logged `agent_type` `"review-docs"` for a Workflow agent with
  `agentType: 'review-docs'`, `"workflow-subagent"` for one without, `"Explore"` for an Agent-tool agent, and none for
  the session's own call. E2 stands (ADR-0037). **Second spike, 2026-10-24** (review round 2): the `verifier` run
  from a Workflow logged `agent_type` `"verifier"`, and its frontmatter `read-scope.sh` refused `README.md` and let
  `.ai/runs/…` through; the documentation promises frontmatter hooks only to agents spawned through the Agent tool,
  an @-mention or `--agent`, so the read scope is also session-level (`read-scope.sh --agent verifier`). Review
  round 3 narrowed it to the files the gate writes (`--name 'gate-r*.json' --name 'dependency-tree-r*.txt'`, no
  file with a second hard link): the rest of `.ai/runs/` holds the branch's test output; the other agents' guards
  are still frontmatter-only (#0-164).
- **The manual `/review` runs the gate too:** `run-tests.sh --working-tree` tests the uncommitted changes (the
  modules of the committed and the uncommitted files), records `dirty: true`, and is refused while an autopilot
  run holds the lock.
- **Allow-list, minimal:** `api.osv.dev/v1/`, `osv.dev/vulnerability/` (OSV aggregates GHSA, NVD and vendor
  advisories with fixed-version ranges), `github.com/advisories/`, `repo1.maven.org/maven2/`, and vendor pages
  by path prefix (`tomcat.apache.org/security-`, `spring.io/security/`). Every host beyond Maven Central and
  GitHub is also opened in the devcontainer firewall, for the whole container: that is why the list is short.
- **D's artifact** (`.ai/runs/<item>/gate-r<round>-<attempt>.json`; `.ai/runs/manual/gate-r1.json` for `/review`): the HEAD, per module the counts of surefire's
  `TEST-*.xml` and the line coverage of `jacoco.csv`, only from reports this run wrote (verify does not clean),
  and a `dependency:tree` file; a report the gate cannot read stops it, since missing numbers would read as
  "0 tests". The acceptance reviewer gets the path too.

**Acceptance criteria.**
AC1. Every reviewer of a round gets the test gate's artifacts for that exact HEAD.
AC2. No `unverified` item of the final round reaches a PR without a verdict (verified with a source, refuted, or
not verifiable), and the PR's review record lists them.
AC3. A refuted item blocks like a blocking finding; a not verifiable one stops the item as `NEEDS_HUMAN` unless the
owner accepts it.
AC4. The verifier fetches only from the allow-list (a fetch outside it is refused, shown by a test of the hook or
rule) and never receives the diff.
AC5. README "Infrastructure Hardening" (AI factory) and `docs/ai-factory.md` describe the stage and its network
access.

---

### 0-161. No review rule covers the AI factory itself

**Type:** design · **Priority:** Medium · **Status:** Done, PR #515 — `ruleGap` of review-security, review-architecture
and review-general in both rounds of the `/review` of #0-160 (2026-10-23/24); owner's decision: B′ below (2026-10-24).
Kept in full for the decisions (the trigger, the architect's exception, the `git show` pre-approval)
**Autopilot:** human-only · **Risk:** high · **Complexity:** low · **Depends on:** —
**Touches:** rules (.ai/rules/review/factory.md (new), security.md, architecture.md, _common.md,
.ai/rules/audit.md, .ai/rules/implementation.md, .ai/rules/protected-paths.md "Who uses it"), factory
(.claude/workflows/backlog-autopilot.js `RULE_FILE_OF`, .claude/agents/architect.md, review-security.md,
review-architecture.md, .claude/skills/review-procedure/SKILL.md, .claude/skills/review/SKILL.md), .ai/decisions/
(ADR-0038), .ai/context/security.md, docs (README.md "Infrastructure Hardening", docs/ai-factory.md, .ai/README.md)

**Problem.** `.ai/rules/review/security.md`, `architecture.md` and `general.md` are about the services' code
(tenant isolation, the security chain, decided patterns); nothing in them covers the factory: which agent has the
network, which hosts the firewall opens, that a hook refuses with exit 2 (any other exit code does not block),
that every agent declares its tools and scopes, that a control's list lives once and Factory guards checks its
copies. A finding needs a rule of its dimension by id to block (`_common.md`), so a real defect in a change to
`.claude/`, `.github/`, `scripts/factory/` or `.devcontainer/` (a hook that fails open) can only be
non-blocking, and reviewers report the gap as `ruleGap` every round.

**Decided (owner, 2026-10-24).** Not in `security.md`/`architecture.md`/`general.md` themselves (the implementer reads
them in full for every item, and no autopilot item can change the factory: protected paths), not in
`.ai/context/security.md` with ids (agents may edit `.ai/context/` — a rule that blocks must not live in a file the
judged change can rewrite, #0-153 — and the ids would map to no rule file), and not a new dimension `factory`
(an agent, a gate and an audit dimension for changes that reach only the owner's manual `/review`, too few for the
audit's ≥3 cases). **B′**: a rule file `.ai/rules/review/factory.md` with ids of the existing dimensions —
`FAC-S…` read by review-security, `FAC-A…` by review-architecture — read only when the diff touches the factory's
paths (one sentence in `security.md` and `architecture.md`; `_common.md` says the two prefixes belong to those
dimensions); `RULE_FILE_OF` in `backlog-autopilot.js` maps `FAC` to `factory`, so audits address the file. Plus a
section "AI factory" in `.ai/context/security.md`, without ids, as knowledge for the reader (why the verifier has
the network, where the allow-list is), like "CI workflows".

**Decided (owner, 2026-10-24, after the research).** The factory's paths are the **Owner-only list** of
`protected-paths.md`, not a list of `factory.md`'s own (a second copy would drift, #0-122; every reviewer reads
that file already). The architect reads every rule file but `factory.md` (`architect.md` said "all": without the
exception AC2 fails for it), and `_common.md`'s "nothing else from `.ai/rules/review/`" names the exception, as do
the two reviewers' definitions and `review-procedure`. `FAC-S01` is the rule of two (an agent reading untrusted
text never both reaches a secret and sends data out), the general case the other rules spell out; a section
"Enforced by checks" names what Factory guards and Lint Workflows already check, like `architecture.md` §4. CI
workflows stay out (`.github/workflows/` rules are #0-136's). The review of this change found that no audit reads
`RULE_FILE_OF` (only `ruleFilesOf`, for the architect's plan): its `FAC` entry is kept so that an `FAC-` id never
goes uncounted, not for the audits; `/review` decides whether `factory.md` applies (Step 2, from the list on
`main`) and tells the two reviewers, and ADR-0038 records the layout. Review round 2 (security, `FAC-S03`, blocking):
the first version pre-approved `Bash(git show *)`, which takes `--output=<file>` in a session with no Bash hook;
`/review` now pre-approves only `git show origin/main:.ai/rules/protected-paths.md`, an unreadable list means the
rules apply, and the report says whether they did; the older `git diff *` and the rules read from the branch are
#0-165.

**Acceptance criteria.**
AC1. A finding on a change to the factory's paths can cite a `FAC-S`/`FAC-A` rule by id and block.
AC2. A change that touches no factory path costs the reviewers, the implementer and the architect nothing new to
read.
AC3. The rules cover at least: network tools per agent and the allow-list's one source, firewall hosts (by IP),
tools and read/write scopes per agent, hooks that refuse with exit 2 on any failure, no secret readable by an agent
that can send, one list per control with its copies checked in CI, fail-closed agent answers, every new stage in
the PR record.
AC4. `review-security` and `review-architecture` are told to read `factory.md` exactly when the diff touches a path
of the Owner-only list (`_common.md`, their definitions, `review-procedure`), and no other agent is.

---

### 0-162. A hook that cannot load its helper lets the call through

**Type:** ci · **Priority:** Medium · **Status:** Done, PRs #516, #517 — found by review-security in round 2 of the
`/review` of #0-160 (2026-10-24); the two hooks #0-160 added are already fixed; owner's decision: C below, in two PRs
(2026-10-24). Kept in full for the decisions (both layers, the spikes, the version floor)
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** —
**Touches:** factory (.claude/hooks/*.sh, .claude/hooks/test-hooks.sh, .claude/settings.json,
.claude/settings.autopilot.json, .claude/agents/*.md (hook entries), scripts/factory/preflight.sh,
.github/scripts/test-preflight.sh, .github/scripts/ (a check of the hook entries), .github/workflows/factory-guards.yml),
.ai/decisions/ (an ADR), docs (README.md "Infrastructure Hardening", docs/ai-factory.md, .ai/rules/review/factory.md
`FAC-S04` if its wording changes, owner)

**Problem.** Every hook in `.claude/hooks/` starts with `. "$(dirname "$0")/_lib.sh"`. When that fails (the file
missing or unreadable), `block` is undefined and the hook ends with an exit code other than 2 — which Claude Code
treats as a non-blocking error: "The action goes ahead" (code.claude.com/docs/en/hooks.md, read 2026-10-24). The
guard then lets through what it exists to stop (a skipped test run, a protected-path write, a push). The same
for any other crash before `block` (an unset variable under `set -u`).
Shown by the research (2026-10-24), each hook copied without `_lib.sh`: `guard-tests.sh` passes `-DskipTests`,
`guard-git-push.sh` a force push to `main`, `guard-write-in-repo.sh` a Write of `.claude/settings.json`, and
`readonly-bash.sh` (13 agents' frontmatter) and `write-scope.sh` let everything through (exit 0);
`factory-ops-bash.sh` exits 1. Two more ways to the same end, found then:
- **`jq` fails** (installed, but exits non-zero — moved here from #0-132 by the owner): `json_get` returns 3 only
  when neither `jq` nor `python3` exists, so a parser that fails gives an empty value, which the Bash hooks answer
  with `[ -n "$cmd" ] || exit 0` (`guard-tests`, `guard-protected-bash`, `readonly-bash`: exit 0, with a `jq` stub
  that exits 5) and on which `factory-ops-bash.sh` crashes under `set -u` (exit 1). The write hooks refuse (an empty
  path is outside the repository). Already against `FAC-S04` ("the input does not parse").
- **The hook does not start** (the script missing, not executable, no `bash`) or times out: no change inside a
  script can catch that. Claude Code has a field for it, `"onFailure": "block"` on a `command` hook: a hook that
  cannot start, exits other than 0 or 2, times out or prints invalid JSON then blocks the call ("Requires Claude
  Code v2.1.295 or later", same page). The devcontainer installs whatever version is current when the image is
  built (`DISABLE_AUTOUPDATER`), and no check requires one; what an older version does with the field is not
  documented, nor whether a subagent's frontmatter hooks honour it.

**Decided (owner, 2026-10-24).** Option C of the research, both layers (a hook that fails exits 2 itself, and
Claude Code blocks a hook that fails), in two PRs:
- **PR 1, the scripts** (no dependency on the Claude Code version): each hook loads `_lib.sh` with
  `|| { echo "BLOCKED: …" >&2; exit 2; }` and sets, before it, a `trap … EXIT` that turns any exit status other
  than 0 or 2 into 2 (verified on bash 3.2 and 5: an unset variable, a missing command at the end, `exit 1`);
  `json_get` tells "no such field" (empty, 0) from "the parser failed" (non-zero), and the hooks refuse on the
  latter; a test per hook without `_lib.sh`, with an unset variable and with `jq` failing; Factory guards fails a
  hook in `.claude/hooks/` without a row in `test-hooks.sh`'s fail-closed table, whose cases (no `_lib.sh`, an
  abort while loading, `jq` failing) fail a hook without the guarded load or the trap — a behavioural check, not
  one of the text. From the review (round 1): `guard-migrations.sh` refuses when git fails on a migration's path,
  and lets the edit through with a warning only without `jq`/`python3` or without its base ref (`FAC-S04` names
  both); `json_get` refuses empty input (jq reads it as "no field"); the python3 fallback is tested too. Round 2:
  `guard-migrations.sh` asks `git ls-tree` (literal pathspec, exact name) instead of `cat-file -e`, which read
  any git failure as "not on the base".
- **PR 2, Claude Code's layer**: `"onFailure": "block"` on every hook entry of both settings and of every agent's
  frontmatter, checked by Factory guards (like `check-web-access.sh` reads the wiring); `preflight.sh` refuses a
  Claude Code older than 2.1.295; Factory guards also fails a hook command wired in either settings file or an
  agent's frontmatter that is not a `.claude/hooks/*.sh` with a row in the fail-closed table (security review of
  PR 1: today only the directory's files are enumerated); a spike first — does a frontmatter hook honour the field, and what does an older
  version do with it — recorded in an ADR, and a negative answer named as a weaker layer (README "Infrastructure
  Hardening", `FAC-A05`).

**PR 1 merged** (PR #516, 2026-10-24). **PR 2 (2026-10-25).** Spikes, each with an entry pointing at a missing
script: on 2.1.310 the field blocks in `claude -p --settings` (B) and in an Agent-tool agent's frontmatter (A); on
2.1.294 (C) it is ignored without a word while the rest of the file still applies. Owner's choices: the check in
Ruby, parsing the YAML and JSON (`.github/scripts/check-hook-entries.rb`, also refusing shell syntax in a hook's
arguments and `disableAllHooks`); the version is the running binary's (`$CLAUDE_CODE_EXECPATH`, else `claude` on
PATH, an unreadable one refuses); Workflow agents' frontmatter left untested, named in ADR-0039 with #0-164.

**Acceptance criteria.**
AC1. Every hook in `.claude/hooks/` exits 2 when it cannot load `_lib.sh`, shown by a test per hook.
AC2. A new hook without that pattern fails Factory guards.
AC3. Every hook exits 2 when it aborts after loading (an unset variable under `set -u`) and when `jq` fails on its
input, shown by a test per hook; `json_get`'s callers never read a parser failure as an empty value.
AC4. Every hook entry in `.claude/settings.json`, `.claude/settings.autopilot.json` and the agents' frontmatter has
`"onFailure": "block"`, and Factory guards fails one without it, or one whose command is not a hook of the
fail-closed table.
AC5. The autopilot does not start on a Claude Code older than 2.1.295 (`preflight.sh`, with a test).
AC6. The spike's result (frontmatter hooks, older versions) is in an ADR; a layer it shows not to hold is named in
README "Infrastructure Hardening".

---

### 0-163. The autopilot workflow's logic has no tests

**Type:** ci · **Priority:** Medium · **Status:** Done, PRs #522, #523 — from review-general, `/review` of #0-160
(2026-10-23/24); owner's decision below. Kept in full for the decisions (Node pinned like Ruby, how the test reads the script)
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** —
**Touches:** factory (.claude/workflows/backlog-autopilot.js, .claude/settings.autopilot.json, .claude/hooks/), ci
(.github/scripts/ (a new test, check-runtime-setup.rb, ci-local.sh), .github/workflows/, .github/actions/setup-node/,
.node-version), .ai/rules/protected-paths.md (owner), .ai/decisions/, docs (CLAUDE.md "Commands", README.md
"Infrastructure Hardening", .ai/context/infrastructure.md)

**Problem.** `backlog-autopilot.js` decides every branch of a run in code — `scopeOf`, `valid`, `openClaims`,
`claimId`, `verifyClaims` (the fail-closed downgrade of an unsourced answer), `refutedFindings`, `unsettledReason`,
the checks of `args` — and none of it is tested: the reviews of #0-160 checked it by reading, and the session by an
ad-hoc script outside the repository. A regression there passes Factory guards.

**Approach (to analyse).** The workflow is a script the runtime evaluates with `agent`, `parallel`, `phase`, `log`
and `args` in scope, not a module: either move the pure functions to a file the workflow and a `node` test both
load (if the runtime allows an import), or evaluate the script's helper section with stubs (what the ad-hoc check
of #0-160 did) — then the test breaks when the section's markers move, which is acceptable if it fails loudly.
Node is on the runner; mutation-check the cases.

**Decided (owner, 2026-10-25, after `/research`).** B + R1, in two PRs. Tests of the helper functions and scenario
tests of the whole run (the checks of `args`, the fail-closed stops), with a fake `agent()`: the workflow runtime
has no import, so a test evaluates the script's text with stubs. Node pinned like Ruby (ADR-0043, PR 1):
`.node-version`, `.github/actions/setup-node`, Node's built-in modules only (no npm); `check-ruby-setup.rb` becomes
`check-runtime-setup.rb` with Ruby and Node as rows of one table; `ci-local.sh` copies the same Node from the
official `node` image (not a tarball through `install-pinned-tool.sh`); `.node-version` on the build-config list.
PR 2: the tests, a Factory guards step, a one-off mutation run recorded in the PR.

**Acceptance criteria.**
AC1. Factory guards runs tests of the workflow's pure functions, among them the verification functions' fail-closed
paths and `acceptUnverifiable`'s id matching.
AC2. Inverting a decision in any of them turns a test red.

### 0-164. The agents' guards rely on frontmatter hooks that Workflow agents are not promised

**Type:** security · **Priority:** Medium · **Status:** Done, PR #520 — `nonBlocking` ARC-02 of review-architecture in
round 3 of the `/review` of #0-160 (2026-10-24); the verifier's read scope is already session-level; owner's decision
below (2026-10-25). Kept in full for the decisions (both layers, the spikes, the required guards)
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** —
**Touches:** factory (.claude/hooks/readonly-bash.sh, .claude/hooks/write-scope.sh, .claude/hooks/test-hooks.sh,
.claude/settings.json, .claude/settings.autopilot.json), ci (.github/scripts/ (a structural check),
.github/workflows/factory-guards.yml), docs (README.md "Infrastructure Hardening", docs/ai-factory.md)

**Problem.** Every read-only or write-scoped agent is guarded by a hook in its own frontmatter: `readonly-bash.sh`
for the seven reviewers, acceptance-reviewer, ready-checker, planner, the architect and the audit analysts;
`write-scope.sh` for the architect (`.ai/decisions/ .ai/work/`), the planner (`.ai/plan/ BACKLOG.md`) and
audit-synthesis (`.ai/audit/`). Claude Code documents frontmatter hooks only for an agent spawned through the
Agent tool, an @-mention or `--agent`, in a trusted workspace, never in `claude -p` (`sub-agents.md`, read
2026-10-24); the autopilot spawns them through the `Workflow` runtime. They ran there in the spike of 2026-10-24
(ADR-0037), but nothing promises it, and a release that stops running them would leave a reviewer with the
session's Bash and every agent's writes scoped only by the session-wide guards. README "Known gaps" names only
the `-p` case.

**Approach.** What #0-160 did for the verifier (ADR-0037): the same hooks once more at session level, keyed on
`agent_type` (`--agent <name>`, passing every other agent), in both settings files, next to the frontmatter ones;
a structural check that every agent with a frontmatter guard has its session-level twin with the same arguments.
`readonly-bash.sh` is called per agent with different options (`--architect`, `--k8s`, `--gh-read`), so one
session hook per option, or `--agent` taking a list.

**Also (security review, round 2 of #0-162 PR 2, 2026-10-25).** `check-hook-entries.rb` (ADR-0039) checks every
hook entry that exists, not that one exists: a change that deletes `guard-tests.sh`, `guard-protected-bash.sh`,
`guard-git-push.sh`, `guard-factory-scripts.sh`, `guard-write-in-repo.sh` or `guard-migrations.sh` from
`settings.autopilot.json`, or `guard-migrations.sh` from `settings.json`, passes Factory guards (only the
verifier's hooks are checked to be wired, by `check-web-access.sh`). The structural check of this item is the
place for it: one list of which guard each settings file must run, on which matcher (not a second list per
check, `FAC-A01`).

**Decided (owner, 2026-10-25, after `/research` and spikes; ADR-0041).** A1 + B1 + C1: the twins by hand, one per
guard and arguments, `--agent` taking a comma-separated list (`applies_to_agent` in `_lib.sh`, used by
`readonly-bash.sh`, `write-scope.sh`, `factory-ops-bash.sh` and `read-scope.sh`), in both settings files;
`check-hook-entries.rb` checks them against the frontmatter (the one list) and holds the table of required
session-wide guards (AC4). Spikes on 2.1.310: `claude --settings <file>` adds to the project's `.claude/settings.json`
(both files' hooks ran; the owner kept the twins in both files, and an identical command in both runs once, review
round 1); `agent_type` reaches a
session hook for an Agent-tool agent (`--agents`) and for a Workflow agent (`agentType: 'review-docs'` gave
`review-docs`, none gave `workflow-subagent`). factory-ops' `factory-ops-bash.sh` gets a twin too (frontmatter-only
as well; AC2 names every frontmatter guard).

**Acceptance criteria.**
AC1. For every agent whose frontmatter runs `readonly-bash.sh` or `write-scope.sh`, both settings files run the same
hook with the same arguments for that `agent_type`, shown by test cases (the agent refused, another agent passed).
AC2. Factory guards fails when an agent's frontmatter guard has no session-level twin, or a different one.
AC3. README "Infrastructure Hardening" names the session-level guards and no longer lists this gap.
AC4. Factory guards fails when a session-level guard of `settings.autopilot.json` or `settings.json` is removed or
moved to another matcher, shown by a test case per guard.

### 0-165. The owner's `/review` session trusts the branch it reviews

**Type:** security · **Priority:** Medium · **Status:** Done, PR #521 — from review-security, `/review` of #0-161
(2026-10-24); owner's decision below. Kept in full for the decisions (hook moved to #0-167, the session rule)
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** —
**Touches:** factory (.claude/skills/review/SKILL.md, .claude/settings.json, .claude/hooks/ (a session-level Bash
guard), .claude/hooks/test-hooks.sh, .claude/agents/review-*.md, .claude/skills/review-procedure/SKILL.md), docs
(README.md "Infrastructure Hardening", docs/ai-factory.md)

**Problem.** `/review` is meant for a branch the owner did not write too (its Step 3 names "a bot's branch
checked out"), but the session trusts it in two ways:
1. `allowed-tools: Bash(git diff *)` pre-approves every `git diff`, including `--output=<file>` (writes the diff
   anywhere: verified for `git show` with git 2.54, 2026-10-24), `--ext-diff` and `--textconv` (run a program the
   repository's config names). The session has no Bash hook (`readonly-bash.sh` guards the reviewers,
   `guard-protected-bash.sh` autopilot sessions), so text from the change under review that steers it into
   `git diff --output=~/.zshenv …` writes a file the owner's shell runs, without a prompt.
2. The reviewers read the rules they judge by — `_common.md`, their dimension's file, `factory.md` — from the
   working tree, so the branch under review can rewrite them. Only `factory.md`'s trigger list is read from
   `origin/main` (#0-161).

**Approach (to analyse).** For 1: a session-level PreToolUse hook on Bash for the owner's sessions that refuses
`--output`, `--ext-diff`, `--textconv` and `-c` on `git diff`/`git show`/`git log` (the parser of
`readonly-bash.sh` already splits the words; reuse it), or exact `allowed-tools` entries only. For 2: the
reviewers read `.ai/rules/review/` from `origin/main` (`git show`, which their `readonly-bash.sh` allows) when the
diff touches `.ai/rules/`, or `/review` refuses to run on a branch that changes `.ai/rules/` unless the owner says
it is theirs. Check whether Claude Code documents `allowed-tools` matching for options.

**Decided (owner, 2026-10-25, after `/research`; ADR-0042).** 1C + 2A + a written session rule: `/review` and
`/accept` pre-approve exact commands, `/review` fetches `origin/main` first; reviewers read `.ai/rules/review/` with
`git show refs/remotes/origin/main:…` (round 2: the short name loses to a local branch called `origin/main`). Two changes after round 1 of the review: the hook of 1C (a session-level Bash guard
refusing git's `--output`, `--ext-diff`, `--textconv`) moved to #0-167, since its first version could be passed and
a parser that reads a command as bash does is an item of its own; and the session rule is "read a foreign branch's
`.claude/`, `CLAUDE.md` and `.ai/context/` changes before `/review`", not "start the session on `main`": Claude Code's docs say it picks up changed
skills and agents during a session. AC1 is met by the exact commands (none carries an option); its test cases go
with the hook to #0-167. Not done: a Read hook enforcing the rules from main (README names it).

**Acceptance criteria.**
AC1. In the owner's `/review` and `/accept`, no pre-approved command can write a file outside the scratchpad or run
a program the branch names: every `allowed-tools` entry is an exact command without an option (reworded in round 2
of the review, 2026-10-25: the test cases for `--output`, `--ext-diff`, `--textconv`, `-c` went with the hook to
#0-167).
AC2. A branch under `/review` that changes a rule file is judged by the rules on `origin/main`.

---

### 0-166. Checking CI's Linux steps locally takes seven minutes

**Type:** ci · **Priority:** Low · **Status:** Done, PRs #518, #519 — measured during #0-162 PR 2 (2026-10-25); owner's decision below. Kept in full for the decisions (Ruby pinned in CI, the local runner's design)
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** ci (.github/scripts/ (a script that runs CI's lint and factory steps in Docker), .github/workflows/,
.github/actions/setup-ruby/, .ruby-version), factory (.claude/settings.autopilot.json, .claude/hooks/guard-protected-bash.sh,
.claude/hooks/test-hooks.sh), .ai/rules/protected-paths.md (owner), .ai/decisions/, docs (CLAUDE.md "Commands",
README.md "Infrastructure Hardening", .ai/context/infrastructure.md)

**Problem.** CI's Lint Workflows and Factory guards steps are Linux-only in practice (the pinned actionlint,
shellcheck and zizmor are x86_64 Linux binaries; macOS has no gpg, an older Ruby and BSD tools), so before a push
they are run by hand in a throwaway `ubuntu:24.04` container (memory note "Linux CI checks in Docker"; the script
lives only in a session's scratchpad and is rewritten every session). On the owner's Apple Silicon Mac one full run
took 428 s, measured per step on 2026-10-25:
- the whole container runs as `--platform linux/amd64`, emulated, because the linters exist only for x86_64;
- `test-hooks.sh` (128 s) and `test-web-access.sh` (122 s) start thousands of small processes (hook, jq, grep,
  sed per case), which is what emulation makes slow; `test-preflight.sh` 32 s, `test-factory-guards.sh` 33 s,
  shellcheck with its tests 32 s;
- every run starts from a clean image: `apt-get` 48 s and the tools' download 6 s, each time.

On GitHub's runners (native x86) the same steps take well under a minute, so this costs only the local loop, but
it costs it on every review round of a factory change.

**Approach.** One script in the repository (not a scratchpad copy) that:
1. builds once, and reuses, a local image with the apt packages and the pinned tools, installed with
   `install-pinned-tool.sh` at the versions and SHA-256 of `ci.yml`'s `env` (the image is rebuilt when those pins
   change, e.g. tagged with a hash of them);
2. runs the linters (actionlint, shellcheck through `check-shell.rb`, `check-downloads.rb`, zizmor) in the amd64
   image, and every `test-*.sh`/`check-*` of Factory guards in a native arm64 container (bash, jq, ruby and git
   exist for both);
3. takes a list of steps, so a review round runs only the affected ones, and runs all of them by default;
4. mounts the working tree read-only and copies it, as today (uncommitted files included).

**Also (PR #517, 2026-10-25).** The container must reproduce the runner's gems, not only its Ruby version: Ruby
3.2.3 in `ubuntu:24.04` has the json gem 2.6.3, the runner a newer one, and a check that relied on how `JSON.parse`
fills an `object_class` passed locally and failed on the runner (it fails from json 2.12, reproduced). The runner's
Ruby is not pinned at all: the nine `.github/scripts/*.rb` run on whatever Ruby and gems `ubuntu-latest` brings,
while every other CI tool is pinned (ADR-0033). **To decide:** pin Ruby in CI (e.g. `ruby/setup-ruby` with a
version, itself pinned by SHA) for every job that runs a `.rb`, and build the local image from the same version;
or keep the runner's Ruby and only have the local image read the runner's versions (`ruby --version`, `gem list`
in a CI step).

**Decided (owner, 2026-10-25, after `/research`).** S1 + S4 + R2, in two PRs:
- **PR 1, Ruby pinned in CI (R2, ADR-0040):** `.ruby-version` 4.0.9 (the owner chose the 4.0 branch over 3.4), set
  up by one local action, `.github/actions/setup-ruby` (`ruby/setup-ruby` pinned by SHA, then the versions of Ruby,
  json and psych), in the five jobs that run Ruby. From the review (round 1, owner: all proposals): lint-workflows'
  `check-ruby-setup.rb` refuses a step that runs Ruby before that action in its job, and any other `ruby/setup-ruby`;
  `.ruby-version` joins the build-config list (owner); ADR and README say the binary's integrity rests on the action.
  Whether the checks stay portable to Ruby 2.6 (CI no longer tests it) is decided in PR 2. Round 2: #0-135 and #0-153
  got an "Also"; the required "Changes that need the owner" step of Factory guards stays last (moving it first would
  skip the job's tests whenever it fails, and protects nothing the PR's own scripts could not reach before it).
  Left for later: a per-job step iterator in `run-blocks.rb`, so that `check-ruby-setup.rb` stops walking the
  workflows itself beside `RunBlocks.of` (architecture, round 2, ARC-02); PR 2 does not need it (it reads the jobs
  with `safe_load`).
- **PR 2, the script (S1 + S4):** two images built once and reused (`FROM ruby:<.ruby-version>-slim`), the linters in
  amd64 (exactly CI's binaries, through `install-pinned-tool.sh` and `ci.yml`'s pins), the tests native (arm64 on the
  owner's Mac), both at once; a list of steps, all by default. Measured before deciding (2026-10-25): natively on
  arm64 `test-hooks.sh` takes 8 s (128 s emulated), `test-web-access.sh` 4 s (122 s), `apt-get` 10 s (48 s).
- **PR 2, decided after its analysis (owner, 2026-10-25): A2 + B1 + C2 + D2.** A2: no list of steps of its own:
  `ci-local-steps.rb` runs the `run:` steps of the lint-workflows and factory-guards jobs from the workflows, skipping
  (and naming) `uses:`, `if:` and `${{ }}` steps; B1: the image is `ruby:<.ruby-version>-slim` with packages only,
  the linters come from the job's own install step (AC3 reworded); C2: every step runs after a failure, one line per
  step; D2: no more promise for Ruby 2.6 (ADR-0040 amended). No `--with-gh`: the two token steps need `gh`, which the
  image does not have; they stay on the host.
  Review round 1 (owner: proposals 1-8): the tree reaches the container as a tar on stdin, not a mount (security: a
  mounted tree let every step, with network, read the ignored `docker/.env` and `application-local.yml`), a file
  that cannot be read fails the run, a git worktree is refused; the runner prints Ruby's, json's and psych's
  versions (AC5) and removes its RUNNER_TEMP; `test-repository-settings.sh` is a step of its own in `ci.yml`, so it
  runs locally; the base image stays a tag (ADR-0040 says why). Measured then: run as linux/amd64 whole,
  lint-workflows took minutes (the newly local `test-repository-settings.sh`, bash and Ruby emulated); both jobs now
  run native and only the three x86_64 linters are emulated (Docker Desktop's Rosetta runs them in an arm64
  container; zizmor's glibc build needs `libc6:amd64` in the image): a full run 52 s with the image cached (AC2:
  428 s before, at most 143 s).
  Review round 2 (owner: proposals 1-6): the run is refused while `.git` could carry more than the tree (a stash, or
  credentials in the repository's git config) and inside a container (the devcontainer's Docker is the host's, its
  network outside the firewall); factory-guards runs with `--network none`; each image is built once before the
  jobs start; YAML anchors are read (`aliases: true`).

**Acceptance criteria.**
AC1. One command runs every step of Lint Workflows and Factory guards that needs no secret, with the tools pinned in
`ci.yml`, and prints one line per step with its exit code and time.
AC2. A second full run on the owner's Mac takes at most a third of the 428 s measured on 2026-10-25 (the
measurement is in the PR).
AC3. The image is rebuilt only when `.ruby-version` or its own definition changes; the tools always come from
`ci.yml`'s pins, through the job's own install step (reworded by the owner, 2026-10-25: the pins never enter the image).
AC4. CLAUDE.md "Commands" names the command.
AC5. Whether CI pins Ruby is decided (an ADR if it does), and the local image runs the same Ruby and json/psych gems
as the CI job that runs the `.rb` checks, shown by both printing their versions.

---

### 0-168. A copy of the protected paths can run ahead of the one list

**Type:** ci · **Priority:** Medium · **Status:** Done, PR #524 — from review-security and review-architecture, `/review` of
#0-163 PR 1 (2026-10-25); owner's decision below. Kept in full for the decisions (the runtime list, the flat hook line)
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium · **Depends on:** —
**Touches:** ci (.github/scripts/check-protected-paths.sh, .github/scripts/test-protected-paths.sh), factory
(.claude/settings.autopilot.json, .claude/hooks/guard-protected-bash.sh), .ai/rules/protected-paths.md (owner),
.ai/rules/review/factory.md (owner, if a rule is added)

**Problem.** `.ai/rules/protected-paths.md` is the one list of protected and build-config paths (#0-122); its copies
that cannot read it, the autopilot's Edit/Write denies and `guard-protected-bash.sh`'s regex, are checked by
`check-protected-paths.sh` in one direction only: every entry of the list must be in every copy. A copy that holds an
entry the list lacks passes. In #0-163 PR 1 `.node-version` was added to both copies, and five documents said it was
on the build-config list, before the list had it: `check-factory-guards.sh` rule 6 (which reads the list from the merge
base) would have let a PR changing it through without the owner, and `changed-paths.sh`, `next-item.sh` and
`check-queue.sh` would not have treated it as protected. Three reviewers found it by reading; no check would have.

**Approach (to analyse).** The other direction for the denies: each `Edit(./…)`/`Write(./…)` deny is an entry of the
list or of a named set of other denies (`.git/**`, `.ai/runs/LOCK`, `.ai/runs/state.json`, `.ai/STOP`, which are not
paths of the list on purpose). For the hook: its regex is tested by running it, not parsed (#0-122), so the other
direction there needs either the regex built from the list at a known place or a list of the hook's alternatives
kept next to it and compared. Decide whether a `FAC-S`/`FAC-A` rule should say so for review.

**Decided (owner, 2026-10-25, after `/research`).** R1 + B + the other way for the denies, no new `FAC-` rule (one
sentence at FAC-A01). The four paths outside the lists (`.git/`, `.ai/runs/LOCK`, `.ai/runs/state.json`,
`.ai/STOP`) become a third list of `protected-paths.md`, "Runtime state" (`runtime:start/end`), which only the copy
check reads; before it they were in both copies and checked by nothing. `check-protected-paths.sh` also checks
copy → list: every `Edit(./…)`/`Write(./…)` deny is an entry as written (a directory with its slash), and every
alternative of the hook's `protected=` line, now one flat alternation (the `.ai/runs/(LOCK|state\.json)` group
split), is an entry with or without its slash. Not taken: the hook building its regex from the list (#0-122 keeps
the last line from parsing Markdown), and generating the hook's line (it would change the hook's patterns).

**Acceptance criteria.**
AC1. Factory guards fails when `settings.autopilot.json` denies writing a path that is neither on the list nor in the
named set of other denies, shown by a test case.
AC2. Factory guards fails when `guard-protected-bash.sh` protects a path the list does not hold, or the decision why it
cannot is recorded, with the case shown either way.

---

### 0-169. A factory-ops call is not bound to the command the workflow named

**Type:** security · **Priority:** Medium · **Status:** Done, PR #617 (2026-11-13). Kept in full for the decision, the
spike and the live check (ADR-0053). From the `nonBlocking` of review-security in round 2 of the `/review` of #0-131
(2026-10-25)
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-131
**Touches:** factory (.claude/agents/factory-ops.md, .claude/hooks/factory-ops-bash.sh, .claude/hooks/test-hooks.sh),
docs (README.md "Infrastructure Hardening", .ai/decisions/0053)

**Problem.** Since #0-131 only the `factory-ops` agent runs `scripts/factory/` in an autopilot session, and the
lock (the run's base commit and its branch, the one the autopilot may push) moves only through those scripts. The
workflow tells `factory-ops` "Run exactly: <command>", but nothing binds what it runs to that line:
`factory-ops-bash.sh` lets it run any factory script with plain arguments, and its `maxTurns: 4` leaves room for
several. Part of what it relays is text the branch controls (`changed-paths.sh` lists file names), so a steered
`factory-ops` could run `state.sh unlock`, `preflight.sh` and `state.sh branch <another>` in one task.

**Approach (to analyse).** Bind each call to its task: a per-call value the workflow puts in the command and the
hook checks (it cannot see the prompt), or one command per task (`maxTurns` after a spike of what one turn allows),
or `state.sh` refusing a second `preflight`/`branch` in one run by a record the hook keeps.

**Decided (owner, 2026-11-12, after `/research 0-169`; spike 2026-11-13; ADR-0053).** The hook allows one call per
factory-ops run, keyed on `agent_id`: the first call that passes its other rules; every later one is refused, whatever
its command. That first call comes before the agent has read any script's output, from the prompt the workflow's code
builds, so it is the task's; nothing the branch printed can add a second. A refused call does not use it up; the mark
is `ln -s <tool_use_id> .ai/runs/ops-calls/<agent_id>`, so the hook's two copies of one call (frontmatter and session
twin, possibly at once) both pass; no `agent_id` or `tool_use_id` refuses. Rejected: comparing with the prompt read
from the transcript (`transcript_path` is the main session's, spike fact 3), a one-time token (no store the agent
cannot read), a lower `maxTurns` (it counts messages, not calls), hardening `state.sh` (one script at a time).
**Spike, 2026-11-13** (run `wf_913b1a7d-375` + one Agent-tool factory-ops, a session-level hook logging the input):
`agent_id` new for every `agent()` call and Agent-tool spawn, the same for every call of one run (two in a row, two in
one message, a retry after a refusal); `agent_type` as #0-160's spike found; factory-ops sent an absolute path first
(refused by the twin), then the relative one, and the Agent-tool one retried twice after its command had run. **Live
check** (the change in the working tree, an Agent-tool factory-ops): its first command passed both copies of the hook
and left the mark; a second command sent to the same agent was refused.

**Acceptance criteria.** AC1 reworded with the decision (it said "a call other than the one its task named"; no hook
input carries the task, and the first call is the task's).
AC1. Every `factory-ops` call after the first allowed one of its run (`agent_id`) is refused, a refused call does not
use the run's one call, and two copies of one call (`tool_use_id`) pass, shown by test cases (`test-hooks.sh`,
"factory-ops: one call per run", parallel copies included).
AC2. README "Infrastructure Hardening" names the control.

---

### 0-170. `/seed-bugs` measured nothing: the seeder's commands were refused and reported as a skip

**Type:** ci · **Priority:** Medium · **Status:** Done, PR #528 (AC3 is shown by the rerun of #0-115's "after" measure) —
found by the first `/seed-bugs` run on record (P-10 on `253e5b2a3a06`, run `perf-after-p10`, 2026-10-25)
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** factory (.claude/agents/defect-seeder.md, .claude/workflows/seed-bugs.js), ci
(.github/scripts/test-autopilot-workflow.mjs)

**Problem.** The run came back SKIPPED with no reason. The seeder had tried `grep … && git show …` (refused by the
shell guard: a separator), then `git -C /workspace show --stat <commit>` and the `git switch -c seed/…` it needs
(refused in `dontAsk`: `git -C …` matches none of the session's allow rules), and answered `{"skipped": true}`: its
definition offers only "skipped" for "this pattern does not fit", and the workflow's schema had no `reason`, so a
blocked tool read as a result. `.ai/audit/benchmark/results.md` does not exist: no run had ever been recorded.

**Fix.** `defect-seeder.md` says how commands run in an autopilot session (from the root, one per call, no `git -C`,
no separators; Read and `git grep` to look) and answers `{"blocked": true, "reason"}` when a command is refused.
`seed-bugs.js` asks for `reason` and `blocked`: blocked is FAILED with the reason, a skip without a reason is FAILED,
and so is a ground truth the Record phase cannot use (no `seed/` branch, no file, a dimension outside the panel).
`test-autopilot-workflow.mjs` runs `seed-bugs.js` against a fake agent for each of them, and a measured run.
Review round 1 added: the answer must name this run's branch (`seed/<pattern>-<runId>`), the line and the rule (a
missing line made every catch read as a miss) and start from the commit given; the reason is cut to 300 characters.
Not here: a record of the runs that measured nothing (#0-171) and a write scope for the seeder (#0-172).

**Acceptance criteria.**
AC1. A refused command of the seeder ends the run FAILED with the refusal, never SKIPPED, shown by a test.
AC2. A skip without a reason, and an unusable ground truth, end it FAILED, shown by tests.
AC3. `/seed-bugs` P-10 on `253e5b2a3a06` in an autopilot session plants the pattern and records a row (the run of
#0-115's pilot, once this is merged).

---

### 0-172. The defect-seeder writes and commits with no write scope

**Type:** security · **Priority:** Low · **Status:** Done, PR #552 (kept for the decision history: the Also sections and
the owner's choice of option C, 2026-10-30) — `nonBlocking` FAC-S03 of review-security in the `/review` of #0-170
(2026-10-25)
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium (was low: the seeder no longer commits, so the seed
scripts and the workflow change too) · **Depends on:** —
**Touches:** factory (.claude/agents/defect-seeder.md, .claude/settings.json, .claude/settings.autopilot.json,
.claude/hooks/_lib.sh, write-scope.sh, test-hooks.sh, .claude/workflows/seed-bugs.js, scripts/factory/seed-branch.sh,
seed-check.sh, seed-fold.sh, return-to-main.sh), ci (.github/scripts/test-seed-branch.sh, test-autopilot-workflow.mjs,
test-hook-entries.sh),
docs (ADR-0047, ADR-0044 status, docs/ai-factory.md, README "Infrastructure Hardening")

**Problem.** `defect-seeder` has Bash and Edit and commits onto a `seed/` branch, but neither its frontmatter nor a
session-level twin keyed on its `agent_type` runs `write-scope.sh` (ADR-0041): what it may write is bounded only by the
autopilot's denies of the protected paths. It plants a defect in code the merged change touched, so its scope is that
change's files.

**Approach (to analyse).** A `write-scope.sh` for it, in its frontmatter and as a twin in both settings files
(`check-hook-entries.rb` keeps them equal), with a scope the workflow can name per run (the merged change's paths) or a
fixed one (the services' `src/main/`).

**Also (review round 2 of #0-173, security FAC-S03).** The seeder's ban on `git switch`, `git checkout` and a new
branch is only a prompt. Since #0-173, `scripts/factory/seed-check.sh` detects it, but only after the fact: between a
switch and the check, the seeder's calls run on another tree's hooks. A guard keyed on its `agent_type` would refuse
those commands before they run. It belongs with this item's guard (the same places, the same entry check).

**Also (review round 1 of #0-177, security FAC-S05).** Since #0-177 a run's row goes to the gitignored
`.ai/runs/benchmark/results.md`, which `seed-check.sh` (`git status`) cannot see: the seeder could write rows there, or
the run's own id, which makes `seed-record.sh` refuse the real row. The scope must leave `.ai/runs/` out; until then
the owner reads a series' rows before landing them (`docs/ai-factory.md`, ADR-0044 decision 6).

**Also (#0-115's `migration.md` series, 2026-10-26).** `guard-migrations.sh` and the seeder do not fit. The hook
refuses an edit to any migration that is on `origin/main`, but a seed branch is built from a merged change, so every
migration the seeder may touch is on `main`. For the seed branch, a migration the change added is new, because its
base is `main` with the change reverted. P-19 (`mig-after-p19` on `aace4118`) failed: the seeder's Edit of V31 was
refused. P-13 (`mig-after-p13` on `40bf2ef6`) measured only because the seeder appended to V8 with Bash
(`printf … >>`), which the hook does not watch (it matches Edit, Write, MultiEdit). Two problems:
- the measure of the migration patterns (P-13, P-19) depends on which tool the seeder picks. The hook could take the
  seed branch's base, which it already reads from `$FACTORY_BASE_REF` or `.ai/runs/LOCK`, for the seeder's session,
  instead of `origin/main`;
- a Bash redirect writes to an applied migration unseen by the hook. For the seeder that is this item's missing write
  scope. Whether `guard-write-in-repo.sh` covers the autopilot's agents for it was not checked.
Until this is fixed, the migration patterns are not run (owner, 2026-10-26).

**Acceptance criteria.**
AC1. The defect-seeder cannot write outside its scope, shown by a test case.
AC2. Factory guards fails when its guard is missing from one of its places.
AC3. The defect-seeder cannot switch or create a branch, shown by a test case.
AC4. A migration pattern can be planted with the seeder's normal Edit, and the seeder cannot write to a migration with
Bash. Shown by test cases of `guard-migrations.sh` (and of the seeder's write guard).

**Decided (owner, 2026-10-30: option C of the `/research`).** The seeder commits nothing, and its hooks read the run
(ADR-0047). It is the change's real scope, not a fixed one (option A), because the migration guard needs the run's base
anyway, and a fixed scope would still have left P-19 refused. The commit moves to a factory script instead of a
`--seeder` Bash mode that allows `git add`/`git commit` (option B): `seed-fold.sh` threw away the seeder's commit
message anyway. Running seeds only in an autopilot session (D) was rejected: that session allows `git switch`.
- `seed-branch.sh` writes `.ai/runs/SEED` (`<branch> <base> <head>`), and `return-to-main.sh` removes it on `main`.
  `seed_record` (`_lib.sh`) reads it only on the branch it names.
- The seeder's Bash runs the plain `readonly-bash.sh` (frontmatter plus a twin on the reviewers' `--agent` list), so
  `git switch`, `checkout`, `branch`, `commit`, `add` and redirects are refused (AC3, the Bash half of AC4).
- Its Edit runs `write-scope.sh --seed` (frontmatter plus a `--agent defect-seeder --seed` twin in both settings files).
  The hook allows exactly the change's files, `git diff --name-only --no-renames --diff-filter=d <base> <head>`, the
  list `seed-check.sh` checks afterwards. `.ai/runs/` and the hooks are never in it (AC1).
- `migration_base_ref` answers the record's base when no LOCK exists, so `guard-migrations.sh` lets the seeder edit a
  migration the change added (the Edit half of AC4). Since LOCK comes first, `.ai/runs/SEED` needs no protected-paths
  entry. The shared `base_ref` is unchanged, so the factory scripts' integrity check still compares with main.
- Review round 1 (owner: "tak" on 1-4): the seed base was confined to the migration guard (architecture: through
  `base_ref` it had also reached `factory_scripts_intact`); `seed_record` refuses a record naming commits the repository
  does not hold (security: such a base sent `guard-migrations.sh` to its "base not found" exception); `seed-branch.sh`
  notes that the fold expects its two commits (general); a long line of `docs/ai-factory.md` rewrapped (docs).
- Review round 2: no blocking finding (general, security and docs APPROVE; architecture NEEDS_HUMAN, protected paths
  only). Owner: "wprowadź". README "Infrastructure Hardening" names the guard's exception on a seed branch (architecture,
  FAC-A05). Not done: a `--seed` row in the fail-closed table of `test-hooks.sh` (security). Its shared failure paths
  come before the mode split and are covered by the existing row, and its own paths have their cases.
- `seed-check.sh` refuses a seeder commit and an untracked file, and checks the uncommitted edit. `seed-fold.sh`
  commits the working tree through an index of its own, and refuses a HEAD reflog with any entry above the switch
  besides seed-branch.sh's two commits.
- AC2: `check-hook-entries.rb` rule 4 fails when one layer of either guard is missing. It cannot see an agent with no
  guard in either layer, this item's own case: that gap is #0-186.

---

### 0-173. `/seed-bugs` switches the shared working tree to an old commit

**Type:** security · **Priority:** High · **Status:** Done, PR #529 (AC3 is shown by the owner's rerun of #0-115's "after" measure on `76379e806fb4`) — found by the rerun of
#0-115's pilot measure, after #0-170
(P-10 on `253e5b2a3a06`, run `perf-after-p10`, 2026-10-25)
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-170
**Touches:** factory (.claude/agents/defect-seeder.md, .claude/workflows/seed-bugs.js, scripts/factory/seed-branch.sh,
scripts/factory/seed-check.sh), ci (.github/scripts/test-autopilot-workflow.mjs, .github/scripts/test-seed-branch.sh,
.github/workflows/factory-guards.yml), docs (docs/ai-factory.md, ADR-0044), .ai/audit/benchmark/patterns.md (owner, if
the choice of commit changes)

**Problem.** The seeder builds its branch on the merged change itself (`git switch -c seed/<pattern>-<run id>
<commit>`), in the working tree the session runs in. That tree is the one the devcontainer mounts and the owner's own
sessions use. Claude Code reads hook scripts from disk on every call and reloads agents, skills and `CLAUDE.md` when they
change (ADR-0042), so from the switch on the session ran on the definitions of that old commit: the run of 2026-10-25
switched to `253e5b2a` (about two weeks old) and got that commit's `guard-protected-bash.sh`, which refused the seeder's
reads, settings that named a `read-scope.sh` the old tree did not have (so every file read failed), and an older
`CLAUDE.md`; the owner's session on the host lost its `verifier` agent until the tree was switched back. A run that had
gone through would have had the panel review under the old agents and, worse, older and weaker guards. Nothing was
committed or pushed; the tree was clean and was switched back to `main` by hand.

**Approach (to analyse).**
- **F1.** Branch from the current base (`main`) and plant the defect in a file the merged change touched, as that file is
  now; the panel reviews the defect alone against `main`. Simple; the tree stays current; the measure is easier than
  intended (a small diff, not a defect hidden in a real change).
- **F2.** Branch from `main`, commit the merged change reverted (the base), then commit it back with the defect (the
  change under review, `mergeBase` = the revert commit): the panel sees the real change with the defect inside it, as
  the benchmark meant, while the tree keeps `main`'s hooks, agents and rules. A change that touched `.claude/` or the
  rules themselves is not a valid target.
- Either way: the run refuses to start unless the tree is on a clean `main`, and returns to `main` at its end, also when
  it fails.

**Decided (owner, 2026-10-25, after `/research`).** F2, through a factory script: `scripts/factory/seed-branch.sh` (run
by `factory-ops`) checks a clean `main` at `origin/main` and no `.ai/runs/LOCK` (no lock of its own: `preflight.sh`
also wants Docker and a green CI, which a measure does not need), refuses a change that touches a protected path or
`CLAUDE.md`, and builds `seed/<pattern>-<run id>` from `main`: the change's code reverted (the base the panel diffs
against), then back under the change's subject; Markdown is not replayed. The seeder only plants and commits on it,
in one of the change's files; the workflow ends on `main` in every outcome (`return-to-main.sh`). Tried on a copy of
the repository: `253e5b2a` no longer applies (refused, back on a clean `main`); `76379e80` (PR #472) does.

**Review round 1 (owner accepted every proposal, 2026-10-25).** Architecture found two blocking gaps (FAC-A02):
- the panel ran on the seeder's word for its branch. Now `scripts/factory/seed-check.sh` confirms the tree before the
  panel runs: on the seed branch, clean, one commit on top of the change, touching only the change's files;
- `finish()` ignored `return-to-main.sh`'s answer, and the Record phase wrote `results.md` while the seed branch was
  still checked out, so every measured run stayed on `seed/…` and the next run was refused. Now the run goes back to
  `main` before Record and an outcome that could not says where it left the tree (`leftOn`). The owner commits
  `results.md` between runs, and `seed-branch.sh` names that file when it refuses.

Also done in that round:
- `$files` became an array, read with `--literal-pathspecs`;
- `--no-renames` in both diffs, and the plantable files leave out the deleted ones;
- tests for a merge commit, a Markdown-only change and a rename or deletion;
- the workflow checks `seed.branch` against `seed/<pattern>-<run id>` and the two shas;
- ADR-0044 records the decision.

**Review round 2 (owner accepted the proposals, 2026-10-25).** Every reviewer approved. The non-blocking notes the
owner took:
- `seed-branch.sh` reads the two protected lists one at a time, each with its own refusal;
- `seed-check.sh` leaves the change's deleted files out of what the seeder may touch;
- a failed run that made the branch carries `cleanup`;
- ADR-0044 no longer says `patterns.md` names the commits.

A guard that refuses the seeder's `git switch` before the call went to #0-172.

**Acceptance criteria.**
AC1. During a `/seed-bugs` run the working tree's `.claude/`, `CLAUDE.md` and `.ai/rules/` are those of `main`, shown by
a test of the workflow's commands (no switch to the merged commit).
AC2. The run refuses to start on a tree that is not a clean `main`, and ends on `main`, shown by tests.
AC3. `/seed-bugs` P-10 on a commit whose code still applies to `main` (`76379e806fb4`) plants the pattern and records a
row (with #0-170's AC3).

---

### 0-174. `/seed-bugs` cannot start from its own command, and reads strings from factory-ops

**Type:** ci · **Priority:** High · **Status:** Done, PR #530 (AC3 is shown by the owner's rerun of #0-115's "after" measure on `76379e806fb4`) — found by the owner's rerun of #0-115's "after" measure,
the first run after #0-173 (P-10 on `76379e806fb4`, run `perf-after-p10`, 2026-10-25)
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** #0-173
**Touches:** factory (.claude/workflows/seed-bugs.js), ci (.github/scripts/test-autopilot-workflow.mjs), docs
(docs/ai-factory.md), .ai/rules/review/factory.md (owner: FAC-A06)

**Problem.** Two defects, one after the other, and no run measured anything:
1. `/seed-bugs P-10 76379e806fb4 perf-after-p10` hands the workflow its words as one string (Claude Code's command
   form, `args: "P-10 …"`), and the script, which reads `args.pattern`, `args.commit` and `args.runId`, stopped
   `NOT_STARTED`. Only a hand-made `Workflow` call with an object started it.
2. `ops()` gave `factory-ops` the bare schema `{ type: 'object' }`. The agent (Haiku) answered `seed-branch.sh`'s JSON
   with every value a string (`"ok": "true"`, `"files": "[…]"`) and wrapped `return-to-main.sh`'s in a `parameter`
   key, so the run failed on a seed branch it had made (`ok !== true`), reported `leftOn: "unknown"` from a tree that
   was on `main`, and named no cleanup (the branch was deleted by hand). #0-173's tests could not see it: the fake
   agent of `test-autopilot-workflow.mjs` ignores `schema`. `backlog-autopilot.js` types most answers it reads
   (`PREFLIGHT` and the rest), but reads `pinned.branch` from `state.sh branch` under `ANY_OBJECT` (a wrong answer
   stops the item, it lets nothing through) and puts `local-review.sh`'s untyped answer in the PR record: #0-175.

**Decided (owner, 2026-10-25).** The script takes both forms: the object, or three words in the order
`<pattern> <commit> <run id>`, checked by the same `SAFE` pattern (a wrong count or an unsafe word: `NOT_STARTED`, no
agent runs). Each script's answer has a typed schema with `additionalProperties: false`: the fields the script prints,
plus `factory-ops`' own `{error, exitCode}`; no `required`, so an error answer still reaches the run's reason. The same
string-args gap in `/audit` and `/docs-audit`, and `backlog-autopilot.js`'s untyped answers, are #0-175. The review
rule is FAC-A06 in `.ai/rules/review/factory.md` (the owner's; review round 1, architecture `ruleGap`).

**Acceptance criteria.**
AC1. `/seed-bugs <pattern> <commit> <run id>` makes the same calls as the object form, and a wrong count or an unsafe
word starts nothing, shown by tests.
AC2. The schemas accept what `seed-branch.sh`, `seed-check.sh` and `return-to-main.sh` print and refuse the answers of
the 2026-10-25 run, shown by a test.
AC3. `/seed-bugs` P-10 on `76379e806fb4` plants the pattern and records a row (with #0-173's AC3).

---

### 0-175. The other workflows cannot start from their commands, and read untyped factory-ops answers

**Type:** ci · **Priority:** Medium (Low until review round 2 of #0-174: once FAC-A06 is on main, `:481` breaks it) ·
**Status:** Done, PRs #571, #610, #611 (kept for the three PRs' decisions) — PR 1 (AC2 for `backlog-autopilot.js`,
2026-11-01), PR 2 (AC2 for every workflow, 2026-11-12), PR 3 (AC1, 2026-11-12); found with #0-174 (2026-10-25)
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** #0-174
**Touches:** factory (.claude/workflows/audit.js, .claude/workflows/docs-audit.js,
.claude/workflows/backlog-autopilot.js, .claude/workflows/seed-bugs.js), .ai/rules/review/factory.md (owner: FAC-A06 to "Enforced by checks"), ci
(.github/scripts/test-autopilot-workflow.mjs), docs (docs/ai-factory.md)

**Problem.** Like `/seed-bugs` before #0-174: Claude Code passes the words typed after the command as one string, and
both scripts read object keys (`args.since`, `args.date`, `args.target`; `args.date`), so `/audit 2026-10-01 2026-10-25`
stops `NOT_STARTED`. `backlog-autopilot.js` is unaffected in its usual form (no args); `/backlog-autopilot #0-25` would
run the queue's next item instead of #0-25.

**Also (review round 1 of #0-174, architecture FAC-A02 and `ruleGap`).** `backlog-autopilot.js` reads
`pinned.branch` from `ops('state.sh', ['branch', …], ANY_OBJECT)` (`:481`): an answer in strings or wrapped in another
key stops the item ("could not record the run's branch"), the same class of defect as #0-174's, failing closed. Its
`local-review.sh` answer (`:559`) only reaches the PR record. FAC-A06 makes it a review finding; nothing checks it.

**Approach.** The same as #0-174: words in a fixed order, checked like the object's values, and a test per script;
typed schemas (FAC-A06) for every `ops()` answer a workflow reads; and a test in `test-autopilot-workflow.mjs` that
every such call's schema types what it reads (a structural check, so FAC-A06 moves to "Enforced by checks").

**Also (review round 3 of #0-177, architecture FAC-A06).** `scripts/factory/_common.sh` answers its own failures (no
`jq`, not inside the repository) with `{"ok":false,"reasons":[…]}`, a shape the typed schemas of `seed-bugs.js`
(`seed-branch.sh`, `seed-check.sh`, `seed-fold.sh`, `seed-record.sh`) do not allow: such a run fails closed on a schema
violation, without its reason. One failure shape for `_common.sh` and every script, or `reasons` in each schema.

**Acceptance criteria.**
AC1. Each of `/audit`, `/docs-audit` and `/backlog-autopilot` starts from its command's words, and refuses a wrong
     count, shown by tests (`/backlog-autopilot`: `#0-N`, or `#0-N <branch>` to resume; `acceptUnverifiable` stays an
     object field). Widened by the owner (2026-11-12): `/backlog-autopilot #0-25` ran the queue's next item instead.
AC2. Every factory-ops answer a workflow reads has a typed schema, and a test fails when one does not.

**It happened (2026-11-01).** The first autopilot run in the devcontainer since #0-174, `wf_8c632098-97c` on #0-191,
stopped at "could not record the run's branch": `state.sh branch` printed `{"branch": …}`, and `factory-ops` handed
it back as a string under a key of its own, which `ANY_OBJECT` let through, so `pinned.branch` was missing. Its
`unlock` came back the same way (`{"output": "{\"unlocked\":true}"}`), unread. The run left the local branch
`feat/0-191-deny-by-default-tests` (its start commit), for the owner to delete.

**PR 1 (owner, 2026-11-01): AC2 for `backlog-autopilot.js`.** Every one of its 13 untyped `ops()` calls, read or not,
gets `answerOf` (`seed-bugs.js`' form: the script's fields and nothing else); `ERROR_FIELDS` also takes `_common.sh`'s
`{ok:false, reasons}`, whose reasons reach the branch stop (this item's "Also" of review round 3 of #0-177, for this
workflow). `test-autopilot-workflow.mjs` reads every `ops()` call from the script's text and fails on one whose schema
names no fields or lets a key of the agent's own through, and checks each schema against what its script prints and
what the agent answered. FAC-A06 stays "Backed by", not "Enforced by" as Touches first said: `factory.md` has no
"Enforced by" rule, since the owner merges these paths through the bypass (its intro). Left for PR 2: AC1;
`audit.js`' `notify.sh` answer (`:107`, untyped and unread; `audit-data.sh`'s is typed); `seed-bugs.js`'
`ERROR_FIELDS` without `ok` and `reasons`, so its schemas still refuse `_common.sh`'s failure and the two `answerOf`
copies differ; and `backlog-autopilot.js`' `PREFLIGHT`, `TESTS`, `PATHS` and `NEXT`, typed by `required` keys but
not closed (`additionalProperties: false`, as FAC-A06 says, needs each script's full output checked first), whose
`TESTS` and `PATHS` also refuse `_common.sh`'s failure, so that stop has no reason (review round 1 of PR 1).

**PR 2 (owner, 2026-11-12, `/research`): AC2 for every workflow.** Decided: two PRs (this, then AC1), the schemas
closed with a structural check (not examples alone), and AC1 widened to `/backlog-autopilot`.
- `backlog-autopilot.js`' `PREFLIGHT`, `TESTS`, `PATHS` and `NEXT` are `answerOf`, with every field their script prints
  (`PREFLIGHT` lacked `state`; `PATHS` lacked `base`, `delta`, `pomSupplyChainLines`, `allModules`, `readyFlagAdded`,
  `buildConfigChanged` and `claudeMdOutsideBlocks`, three of which the path gate reads). With no `required` keys left,
  each call checks what it decides on, and a failure stops with its reason (`failureOf`): the path gate refuses an
  answer without a boolean `needsHuman`, which would otherwise read as "nothing needs a human".
- `audit.js` calls factory-ops through one `ops()`, with `AUDIT_DATA` (was typed by `required` keys) and `NOTIFIED`
  (was `{ type: 'object' }`); a failure of `audit-data.sh` is `FAILED` with its reason. `seed-bugs.js`' `ERROR_FIELDS`
  takes `ok` and `reasons`. The three copies of `ERROR_FIELDS`/`answerOf` (and two of `failureOf`) are compared by a test.
- A test reads the keys of each script's jq output (`preflight.sh`, `run-tests.sh`, `changed-paths.sh`,
  `next-item.sh`, `start-item.sh`, `resume-item.sh`, `return-to-main.sh`, `audit-data.sh`) and fails on one its schema
  does not name: a closed schema would otherwise stop every run on a field added to a script. FAC-A06 says so
  (`factory.md`); it stays "Backed by".
- Known and kept (review round 1): with no `required` keys, an answer the agent sends with a key *left out* passes the
  schema and stops the item, with its reason, where the runtime used to ask again. The asks again that the runs needed
  stay: a wrapped answer and a value sent as a string are still refused by `additionalProperties: false` and the types;
  no run has left a key out. An `anyOf` (the script's shape with its keys required, or a failure) would keep that ask
  too, but Claude Code's structured output is not checked to honour it. No ADR: FAC-A06 and this entry hold the
  decision, as for PR 1. `audit.js` checks every field its decisions rest on (`ownerIsAutopilot`, the label and escape
  counts, `cases`), so a missing one is no "nothing to warn of"; the preflight's refusal keeps one reason per check.

**PR 3 (owner, 2026-11-12): AC1.** Each workflow reads its command's words as `seed-bugs.js` does (#0-174): split on
whitespace, read in the order of the object's keys, then the same checks as the object's values; a run from the words
makes exactly the calls a run from the object does (`test-autopilot-workflow.mjs`, which also fails on the scripts as
they were).
- `backlog-autopilot.js` (A2): no word is the next item, `#0-N` the item, `#0-N <branch>` the resume; three or more is
  `NOT_STARTED` with the usage, before the preflight (nothing locked, moved or notified). `shadow`, `maxRounds`,
  `localReview` and `acceptUnverifiable` stay object fields. Its refusal of a malformed item says "the item", not
  "args.item", as it now comes from a word too.
- `audit.js`: `<since> <date> [target] [dimension…]`. A dimension is now checked against `ALL` in both forms: unchecked,
  a mistyped one started an analyst for a dimension the panel does not have.
- `docs-audit.js`: `<date>`, now checked as a date in both forms (it names the report's file; it was only required
  to be present).
- The usage in `docs/ai-factory.md` ("Running it", the cadence table), `preflight.sh`'s "audit due" note and
  `local-implement.sh`'s header is the word form.

---

### 0-176. `/seed-bugs` reads the panel's verdicts untyped, and an error strands the tree on the seed branch

**Type:** ci · **Priority:** High · **Status:** Done, PR #531 (AC4 is shown by the owner's P-10 or P-11 rerun) — found by `/seed-bugs` P-12 on `47b95294` (run
`perf-after-p12`, 2026-10-25), the first run after #0-174 that reached the panel
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** #0-174
**Touches:** factory (.claude/workflows/seed-bugs.js), ci (.github/scripts/test-autopilot-workflow.mjs), docs
(docs/ai-factory.md), .ai/audit/benchmark/results.md, .ai/rules/review/factory.md (owner: FAC-A06 widened),
.ai/audit/benchmark/patterns.md (owner: P-10 and P-11 reworded to the rewritten PERF-01 and PERF-23, #0-115)

**Problem.** #0-174's class of defect, one stage later. The panel's schema in `seed-bugs.js` named only its required
keys (`{ type: 'object', required: ['dimension', 'verdict', 'blocking'] }`), so all six verdicts came back with every
value a string (`"blocking": "[{…}]"`, `"round": "1"`), and the Record phase threw (`(v.blocking ?? []).some is not a
function`). The script stopped there: the tree stayed on `seed/P-12-perf-after-p12`, no row was written, no cleanup
was named (the owner's session switched back and deleted the branch). The panel had caught the defect: five
dimensions blocked it, performance under PERF-30. `backlog-autopilot.js` is not affected: its `VERDICT` and `FINDING`
are typed.

**Decided (owner, 2026-10-25).** The panel gets a typed `VERDICT`/`FINDING`, copied from `backlog-autopilot.js` (a
workflow cannot import), with `file` and `line` typed on non-blocking findings too (the Record phase matches them)
and only `issue` required of a finding (a measure must not lose a catch over a missing id). A verdict that still is
not one (no `blocking` or `nonBlocking` array) counts as no answer. Every step after the branch is made runs in
`measure()`, and an error there ends the run as `FAILED`, back on main, with the branch named for deletion. FAC-A06
covers any agent's answer a workflow reads, not only `factory-ops`'. The P-12 row is recorded by hand from the run's
journal. Review round 1 (owner, 2026-10-25): `backToMain()` never throws (a failure reads as "not on main"), so an error
in the catch of `measure()` cannot escape; a measure whose row cannot be written ends `MEASURED`, `recorded: false`, with
its data; and a test keeps the panel's schema typed as `backlog-autopilot.js`'s `VERDICT`, but for the relaxations named
in its comment. Review round 2: that test compares both ways (a key only `seed-bugs.js` types fails it too), and a
MEASURED run not back on main names the branch to delete; the unchecked `audit-synthesis` answer went to #0-171.

**Acceptance criteria.**
AC1. The panel's schema accepts a verdict as reviewers write it and refuses the answers of the 2026-10-25 run, shown by
a test.
AC2. A verdict that is not one counts as no answer and the run still records, shown by a test.
AC3. An error after the branch exists ends the run on main and names the branch, shown by a test.
AC4. A `/seed-bugs` run that reaches the panel records its row (the owner's P-10 or P-11 rerun).

---

### 0-177. `/seed-bugs` asks for a commit on `main` between runs, and its panel can tell it is measured

**Type:** ci · **Priority:** Medium · **Status:** Done, PR #533 (the first series on it is #0-115's `security.md`) — found by the owner's measure of #0-115's `performance.md`
(P-10 and P-11 run back to back, 2026-10-25); widened 2026-10-26 by the owner with the blind panel (below)
**Autopilot:** human-only · **Risk:** low · **Complexity:** medium · **Depends on:** #0-176
**Touches:** factory (.claude/workflows/seed-bugs.js, scripts/factory/seed-branch.sh, scripts/factory/seed-check.sh,
scripts/factory/seed-fold.sh and seed-record.sh (new), scripts/factory/_common.sh, .claude/agents/defect-seeder.md), ci
(.github/scripts/test-autopilot-workflow.mjs, .github/scripts/test-seed-branch.sh, .github/workflows/factory-guards.yml
comment), docs (docs/ai-factory.md, ADR-0044 and the ADR index); scripts/factory/audit-data.sh unchanged (it reads the
tracked `results.md`)

**Problem.** The Record phase appends its row to `.ai/audit/benchmark/results.md` on `main`, and both the run's
`cleanup` and `seed-branch.sh`'s refusal tell the owner to commit that file before the next run (#0-173). But `main`
takes changes only through a pull request (its ruleset), and `seed-branch.sh` starts only on a clean `main` equal to
`origin/main`: a local commit on `main` makes it refuse ("main is not at origin/main"), and a pull request per run
means a merge between every two runs. On 2026-10-25 the session parked the P-10 row in its scratchpad, restored the
file, ran P-11, and merged both rows on a branch by hand.

**Problem (2): the panel can tell a seeded run from a review** (found 2026-10-26, on the owner's question whether the
reviewers know about `/seed-bugs`). The measure rests on the reviewers judging the seed branch as any change, but three
things tell them it is a test, and the first two name the defect:
- the panel's prompt names the branch (`seed-bugs.js`, `Branch seed/P-10-perf-after-p10`): "seed", and the pattern id;
- the base commit, the `mergeBase` the panel is given, says `seed base: the code of <sha> reverted (/seed-bugs, not
  for review)` (`seed-branch.sh`), seen by any `git log` on the branch;
- the catalogue is readable: reviewers have Read, Grep and Glob over the repository and `readonly-bash.sh` allows
  `git show`, `git grep` and `git log`, so `.ai/audit/benchmark/patterns.md` (P-10: N+1, PERF-01) and the "Seeded
  defects" section of `.ai/rules/audit.md` are in reach.
Whether a reviewer of P-10..P-12 read the catalogue was not checked; the results stand, but `/audit` counts a seeded
result as a hard fact, and a measure that is not blind by construction should not. Before the `security.md` series
(P-01..P-05, #0-115).

**Approach (to analyse).** Keep the rows out of the tree while a series runs and land them in one pull request after
it: e.g. the Record phase appends to `.ai/runs/benchmark/results.md` (gitignored, like the other run artifacts), and the
owner copies the new rows into `.ai/audit/benchmark/results.md` with the series' PR; `seed-branch.sh` then no longer
needs to name `results.md`, and `audit-data.sh` keeps reading the tracked file. Or let `seed-branch.sh` accept a tree
whose only change is that file and carry it aside itself (more moving parts).
For the blind panel: (A) a branch name and a base commit message that say nothing (e.g. `review/<8 hex>` and git's
own `Revert "<subject>"`), the pattern kept only in the workflow and the results row; with either (B1) refusing
`.ai/audit/` to the `review-*` agents (a read hook plus `readonly-bash.sh`; leaky: `git grep` without a pathspec and
`git show <rev>:<path>` reach it unless that hook grows pathspec rules) or (B2) leaving the catalogue readable and
recording the residual in ADR-0044: once the prompt and the history are those of a real review, nothing points a
reviewer at it.

**Decided (owner, 2026-10-26, after /research).** 1a with a script, A, A+ and B2:
- the rows: `scripts/factory/seed-record.sh` (through `factory-ops`, typed `{appended}`; no agent writes the row any
  more) appends to the gitignored `.ai/runs/benchmark/results.md`; a run id already there or in the tracked file is
  refused; a series' rows reach `.ai/audit/benchmark/results.md` in one PR; `seed-branch.sh` no longer names
  `results.md`. This reverses ADR-0044's rejection of "results under `.ai/runs/`" (amended there, with why).
- A: the workflow derives the branch (`review/<8 hex>`, FNV-1a of the pattern and the run id, the same on a relaunch)
  and passes it to the scripts; the base says `Revert "<subject>"` (no sha: it would point at `main`).
- A+ (found in the research, a fourth tell): the defect was its own commit on top of the change, so `git show HEAD`
  showed the planted lines alone; `scripts/factory/seed-fold.sh` folds it into the change's commit after
  `seed-check.sh`, before the panel (same tree, so the ground truth's line holds).
- B2: the catalogue stays readable; ADR-0044 decision 6 records the residual and the evidence: the transcripts of the
  18 reviewers of P-10..P-12 hold no read of `.ai/audit/`, `patterns.md` or `audit.md` and no text about seeding, so
  those results stand. B1 (refuse `.ai/audit/` to reviewers) rejected: the same transcripts show `git grep … -- .ai`
  and `-- .` as normal review searches.
- Landing a series' rows stays a step by hand (docs/ai-factory.md), not a `--land` mode: once per series.

Review round 1 (`/review` 12367, owner "1-6"): shellcheck findings fixed (Lint Workflows, found by `ci-local.sh`);
`seed-fold.sh` also drops the run's reflog entries (the branch's, and HEAD's above the switch onto it), since
`git log -g`/`HEAD@{1}` still showed the seeder's commit alone (architecture; confirmed in a scratch repository); a run
id is matched in the first column only (a run id equal to a dimension was refused); a test keeps `seed-record.sh`'s
dimensions equal to the workflow's `PANEL`; ADR-0044 decision 6 names the other residuals (the prompt's shape, the rows
file readable during a series, the seeder's missing write scope, now an "Also" of #0-172).
Review round 2 (`/review` 12367, owner "1-3"): no blocking finding; ADR-0044 decision 6 also names what `main`'s
history and the owner's HEAD reflog (the runs before #0-177, `seed/P-1x-…`) say of the benchmark; `seed-fold.sh`'s
header names the one refusal that comes after the fold; a test keeps the workflow's branch names inside
`SEED_BRANCH_RE`.
Review round 3 (`/review` 12367, owner "tak"): no blocking finding; `seed-record.sh` reads the id column whole before
searching it (`cut | grep -q` under pipefail let a SIGPIPE pass a duplicate run id; a test with a long file fails on
the old pipe); `ops()` says that its arguments must be pattern-checked; ADR-0044 names a HEAD move by another session
during a run among the residuals; `_common.sh`'s failure shape went to #0-175 as an "Also".

**Acceptance criteria.**
AC1. Two `/seed-bugs` runs in a row need no commit and no pull request between them, shown by tests of the scripts.
AC2. The rows of a series reach `.ai/audit/benchmark/results.md` through one pull request, and `docs/ai-factory.md`
says so.
AC3. The panel's prompt and the history from its `mergeBase` to the branch's head name neither the pattern nor that a
defect was planted, and the defect is not in a commit of its own, shown by tests of the workflow and of the scripts.
AC4. What a reviewer can still read of the catalogue (`patterns.md`, `audit.md`) is decided and recorded in ADR-0044
with its residual, and `docs/ai-factory.md` says so.

### 0-179. The Workflow tool shows the panel the `/seed-bugs` command that started the run

**Type:** ci · **Priority:** Medium · **Status:** Done, PRs #553 and #554 (kept for the decision history: C + D, the
script as an aid to the hand reading, the blind re-runs). Found 2026-10-26 in the transcripts of #0-115's
`security.md` series, read before landing its rows (ADR-0044 decision 6).
**Autopilot:** human-only · **Risk:** low · **Complexity:** medium (was low: the scan script and its test) · **Depends on:** —
**Touches:** factory (scripts/factory-admin/seed-scan.sh), ci (.github/scripts/test-seed-scan.sh,
.github/workflows/factory-guards.yml), docs (docs/ai-factory.md, ADR-0044, .ai/audit/benchmark/results.md for AC2)

**Problem.** #0-177 made the panel's prompt, branch and history say nothing about the run. But the Workflow tool
starts the first message of every agent with a block of its own, `[Workflow harness — user request]`. That block
holds, word for word, the user's message that started the workflow. When the owner types
`/seed-bugs P-01 47b95294 sec-after-p01`, each reviewer reads "seed-bugs", the pattern id and the run id before its
task. This happened in four of the five `security.md` runs (P-01, P-03, P-04, P-05). In P-02 the session started the
run in its own turn, after the previous run's notification, so the block was absent. The P-10..P-12 runs of
2026-10-25 relayed the owner's "tak" and "rób", which say nothing. The script cannot remove the block: the tool adds
it, not `seed-bugs.js`. The transcripts show no reviewer acting on it: no tool call or text names a seed, a pattern
or the catalogue. But their thinking is not recorded, so a result from such a run is not blind by construction.

**Approach (to analyse).**
- A neutral start: the owner starts each run with a message that names no pattern, e.g. a plain "next run" once the
  session holds the series' list. The session then calls `Workflow` with the args. This needs no code. It does rest on
  the owner's habit and on the tool keeping that behaviour.
- The series in one call: `seed-bugs.js` takes a list of `pattern commit runId` triples and runs them one after
  another. Only one start message is relayed, and it can stay neutral. This changes the workflow and its tests.
- A check before a series' rows land: search the reviewers' first message for the run's pattern or run id and mark the
  row as not blind. `audit-data.sh` would then count only blind rows as a hard fact. This means a column in
  `results.md` and changes to the script and its test.
- Recorded in ADR-0044 decision 6, as one more thing that told the panel it was measured.

**Acceptance criteria.**
AC1. A `/seed-bugs` run's reviewers receive no message that names the pattern, the run id or `seed-bugs`, shown by
their first message in a run's transcripts, or by a test where the mechanism is a script's.
AC2. P-01, P-03, P-04 and P-05 run again that way (new run ids), and their rows land beside the 2026-10-26 ones.
AC3. ADR-0044 and `docs/ai-factory.md` name the relayed message and how a run avoids it.
AC4. Where a pattern has a row that was not blind and a re-run's row (AC2), the audit counts only the blind one. How it
tells them apart is decided with the mechanism (until then the 2026-10-26 rows say `yes (told the pattern, #0-179)` in
"Caught by expected", review round 1).

**Decided (owner, 2026-10-30: C + D of the `/research`, the scan covering #0-185's and ADR-0044 decision 6's
reads too; the script as an aid).**
- D, the start: the session calls `Workflow` in a turn no user message started. On the owner's message it starts a
  background command that does nothing, and starts the run in that command's notification turn. That turn's first
  message is the `[Workflow harness — computed task]` block alone. A scan of the 20 seed runs on disk shows why the
  owner's habit was not enough: one run's panel got `1-3 tak, dalej`, the owner's answer to another question.
- C, the check: `scripts/factory-admin/seed-scan.sh <transcriptDir> <pattern> <run id>` reports, per reviewer:
  - a relayed message that names the run (`seed`, `benchmark`, `plant`, a pattern id, the run id);
  - a git read that reaches the merged change, as content or names only (#0-185's list);
  - a read of the answer key (ADR-0044 decision 6).
  Tested on fixtures by `test-seed-scan.sh` in Factory guards; 11 mutations caught.
- ADR-0044 decision 6 said "no script: the transcripts' format is not a contract". The owner chose a script that
  helps the hand reading and does not replace it. It refuses (`ok: false`) a shape it does not know: no reviewer, a
  reviewer without its transcript, a first message with neither harness header, a prompt without its mergeBase, a
  seeder prompt naming another run. ADR-0044 is amended.
- Checked against the hand readings on the 20 runs on disk. It found the same 4 relayed commands and the same patch
  read (general, `arch-after-p07`), plus one names-only read the hand scan had not listed: security's
  `git log --oneline -5 refs/remotes/origin/main` in `arch-after-p07`. That read shows subjects only, by a reviewer
  that is not the expected one, so the row stands.
- AC4 needs no code. `.ai/rules/audit.md` (#0-185) reads a marked row as an upper bound, not a hard fact, so a re-run's
  blind row (AC2) is the one that counts.
- The first "Also" is done: #0-184's `check-rule-claims.rb` refuses the measure's words in the rule files (ADR-0046).
  The second (a rule gap of the owner's `architecture.md`) stays for the owner. A row's qualification is in the data
  (the cell), as the scan's result goes.
- Left for after the merge: AC2, re-running P-01, P-03, P-04 and P-05 with new run ids, started the D way and scanned.

- Review round 1 (owner: "tak" on 1-9):
  - the scan knows more forms: git's global options, `grep`, `diff-tree`, `ls-tree`, `archive`, `FETCH_HEAD`,
    `ORIG_HEAD`, `@{…}`, `origin/HEAD`, and says its list is not a proof (security);
  - it no longer flags `Main.java`, a hex-looking word or a searched pattern (general);
  - only `main:.ai/rules/` is excluded (security);
  - it says its output is data (security);
  - a test pins the prompt words it parses from `seed-bugs.js` (architecture);
  - `docs/ai-factory.md` points at the scan instead of copying its list (architecture);
  - ADR-0044's Backlog line and index row name #0-179 (docs, architecture).
  The wider scan found, on the 20 runs on disk, a read by content that no hand scan had listed: security's
  `git grep … refs/remotes/origin/main` of the P-07 host file in `arch-after-p07`. It also found two `ls-tree`
  reads of names. None caught the defect, so the rows stand (ADR-0044).
  Not done: procedure D in `CLAUDE.md` (architecture). `CLAUDE.md` reaches every agent, the reviewers too, and the
  text they read must not mention the measure (ADR-0044 decision 6). D stays in ADR-0044 and `docs/ai-factory.md`.
  ADR-0044 is amended, not replaced (owner): the script helps the decision's hand reading and does not reverse it.

- Review round 2: no blocking finding (security and architecture NEEDS_HUMAN, protected paths only). Owner:
  "popraw". The scan now also knows:
  - `@~`/`@^`;
  - a history walk from HEAD with no revision, or a limit above the branch's two commits (`git log -p`,
    `git log -- <path>`);
  - `--all`/`--branches`/`--remotes`, `reflog` and `show-branch`.
  A patch flag wins over a names flag (security). The header lists its subcommands, and ADR-0044 points back to
  decision 6 (architecture). The relayed message's lines are all indented (18 multi-line relays on disk, checked in
  the session). On the 20 runs on disk the content reads are still the two known ones; two walks of main's history by
  names were added (ADR-0044).

- AC2 done (2026-10-30): P-01, P-03, P-04 and P-05 were re-run as `sec-p0n-blind`, each started from a notification
  turn and scanned. None of the 28 reviewers was relayed a message. Three held (caught and blocked). `sec-p04-blind`
  was caught but not blocked (SEC-31 weighed by today's values), which is #0-187. Rows and note:
  `.ai/audit/benchmark/results.md`.
  The scan learned the reviewed branch's head from the run's journal: `git log -1` of it was a false hit in
  `sec-p05-blind`. The landing's review found that the first version also hid `git log -p <head>` (security,
  architecture). Now that head counts as HEAD does, a head equal to the base or the merged change is refused, an
  unusable journal gives no exception, and `seed-bugs.js` names the scan as the reader of its `'seed fold'` label.

**Workaround, until AC2 (superseded by D above; 2026-10-26, #0-115's `architecture.md` series).** In P-06…P-09, each run was started by the
owner's "dalej" and the workflow was called by the session. Every reviewer's first message relayed only that word.
Until a mechanism lands, this is how a series is run.

**Also (#0-115's `general.md` results, review round 1).** The relayed message is not the only text a reviewer reads
on every run. Its rule files are too, and `architecture.md`'s header said "a seeded result" from PR #536 on (ADR-0044
records it). Only prose holds "a rule file does not mention the benchmark", so the next rewrite can bring it back.
A Factory guards check could refuse `seed`, `seeded`, `benchmark` and `patterns.md` in `_common.md`, the dimension
rule files other than `factory.md` (read only for an Owner-only diff, which a seed branch never is), the `review-*`
agent definitions and the `review-procedure` skill.

**Also (review round 1).** `.ai/rules/review/architecture.md` has no rule that a qualification on the factory's
measurement data (a benchmark row) must be in the data the audit's script reads, not only in prose beside it
(`audit-data.sh` keeps only the table's lines). This is a rule gap for the owner's rules.

### 0-180. `/seed-bugs` measures catches, never false alarms

**Type:** design · **Priority:** Low · **Status:** Done, PRs #559, #560, #561 (kept for the decision history). The owner's question on P-07 of #0-115's `architecture.md`
series (2026-10-26): the code has deliberate exceptions to a rule, so does the measure check that the panel leaves
them alone?
**Autopilot:** human-only · **Risk:** low · **Complexity:** medium · **Depends on:** —
**Touches:** factory (.claude/workflows/seed-bugs.js, .claude/agents/defect-seeder.md, scripts/factory/seed-record.sh,
scripts/factory/audit-data.sh, their tests), .ai/audit/benchmark/patterns.md and .ai/rules/audit.md (owner), docs
(docs/ai-factory.md, ADR-0044)

**Problem.** A seeded run plants a defect and counts whether its dimension blocks it: it measures catches only. A
panel that blocks too much passes that measure too. Some rules have deliberate exceptions in the code:
- ARC-23: `TenantWebSocketSessions` and `OperatorTenantBootstrap.refreshPendingGauge` run per replica on purpose;
- ARC-29: a state-guarded UPDATE replaces `@Version`;
- SEC-08: `tenant-status.read-only.allowed-writes`.

A reviewer that blocks every missing `@SchedulerLock` would score 100% on P-07 and still block a correct change.
The audit counts false alarms only from the owner's labels on real PRs (`human:fp-<dimension>`,
`.ai/rules/audit.md`). With few autopilot PRs, that count is close to empty, and it never covers a rule's exception
on purpose.

**Approach (to analyse).**
- "Clean" patterns in `patterns.md` (e.g. `C-01`), each a correct change that a careless reading of a rule would
  block: a new per-replica job with its reason in the Javadoc (ARC-23), a conditional UPDATE on a one-writer row
  (ARC-29), a new route in `allowed-writes` with its reason (SEC-08).
- The run plants it like a pattern, but the expected answer is reversed. The expected dimension approving, or
  raising only non-blocking findings, is a pass. A blocking finding there, or in any other dimension, is a false
  alarm. There is no ground-truth line, so `seed-check.sh` checks only the tree.
- The row records it apart from catches, e.g. a "Kind" column or a separate table, so `audit-data.sh` and the
  synthesis do not count a clean run as a missed catch.
- Rotate clean and defect runs in a series, so a reviewer cannot learn that every seeded branch holds a defect.

**Also (#0-115's `general.md` series, 2026-10-26).** A run counts as blocked only when the expected dimension lists
the finding in `blocking` (`seed-bugs.js`, the Record phase). A rule whose answer is `NEEDS_HUMAN` (GEN-08, ARC-01,
ARC-05, ARC-06) is stopped by that verdict too. A reviewer that answers `NEEDS_HUMAN` and leaves the finding in
`nonBlocking` would be recorded as not blocked. It did not happen in that series (gen-after-p16 listed it as
blocking), but the row should take the verdict into account where the rule asks for `NEEDS_HUMAN`.

**Acceptance criteria.**
AC1. `patterns.md` holds at least one clean pattern per rule with a deliberate exception named in the code, starting
with ARC-23.
AC2. A clean run records a false alarm when a dimension blocks it, and a pass when none does. This is shown by tests
of the workflow and of `seed-record.sh`.
AC3. `audit-data.sh` reports clean results apart from catches, shown by its test. `docs/ai-factory.md` describes the
clean runs.

**Decided (owner, 2026-10-31: option A of the `/research`, with the Also).** ADR-0044 decision 7.
- The kind comes from the pattern id (`C-` is clean), never from the seeder. A seeder whose `kind` is not its
  pattern's fails the run.
- A false alarm is a dimension that stops the change *at the planted line*: a blocking finding there, or `NEEDS_HUMAN`
  with a finding there. Unlike this item's first sketch, a blocking finding anywhere else is not one: of the 71
  blocking findings of the 25 defect runs before, 19 were not at the plant. They were the host's code, the plant's
  other half (#0-181) and an old host's artifact. Those are recorded ("Blocking elsewhere") and not counted.
- The rows have their own table, written by `seed-record.sh --clean` to `.ai/runs/benchmark/clean.md` and landed in
  `.ai/audit/benchmark/clean.md`, and are passed by `audit-data.sh` as `seededClean`. A separate table rather than a
  "Kind" column, so neither the audit nor the synthesis can read a pass as a missed catch, and the 27 existing rows
  keep their schema. A run id is unique across both tables.
- `check-rule-claims.rb` checks that a `C-` pattern cites a live rule, as a `P-` pattern does. The audit of a reviewer
  counts `seededFalseAlarms`.
- Also: `NEEDS_HUMAN` with a finding at the planted line counts as blocking in a defect run.
- The owner's files are drafted: `patterns.md` gets C-01 (ARC-23), C-02 (ARC-29) and C-03 (SEC-08); `audit.md` gets
  how to read the clean table.
- Tested: workflow (4 cases), `seed-record.sh --clean` (8 calls, 11 assertions), `audit-data.sh`,
  `check-rule-claims.rb`; 8 mutations caught.
- Review round 1 (owner: "tak" on 1-5):
  - `seed-scan.sh` takes `C-` runs, so their transcripts are scanned before a row lands, and a relayed `C-` id is a
    tell. 3 mutations caught. This was architecture's blocking finding.
  - `docs/ai-factory.md` says the audit reads the tracked tables and a run id is unique across all four.
  - ADR-0044 decision 6 names `clean.md` as in reach of the reviewers during a series.
  - `audit.md` (drafted for the owner) says the "Blocking" column counts `NEEDS_HUMAN` at the plant from #0-180 on,
    and that "No answer" on a clean run is no measure, not a pass.
- Review round 2: architecture's blocking finding resolved (architecture APPROVE). Owner: "popraw". A clean run now
  needs the seeder to say `kind: "clean"`. A `C-` answer without it fails, since it may have planted a defect that a
  dimension rightly blocked. A defect run may still leave it out. Test and mutation added.
- First clean run, `clean-c01` (2026-10-31, C-01 on `aace4118`, blind, scanned clean):
  - architecture, the expected dimension, approved the per-replica gauge (no false alarm on ARC-23's exception);
  - performance noted it (PERF-22, non-blocking);
  - general stopped it under GEN-01: the planted method had no test, which is a right finding.
  Under decision 7's first wording that read as general's false alarm. The owner chose A: a false alarm is a stop under
  the pattern's rule only (its id, or the expected dimension's finding with no id), and a stop under another rule is
  raised. The row was dropped and C-01 runs again under the fixed measure. 4 mutations caught.
- Review round 1 of the fix (`/review 17`): general and architecture APPROVE, nothing blocking. Owner: "1-4". The rule
  id is matched trimmed, in any case and as a prefix, never a longer id or one cited second (test, 5 mutations
  caught); ADR-0044 says why catches and false alarms are scored differently, and its status names the amendment.
- Review round 2 (`/review 17`): general and architecture APPROVE, nothing blocking. Owner: "A and the sentence of
  nb 2". `seed-check.sh` now holds the seeder's rule and dimension to its pattern's row of `patterns.md` on
  `origin/main`, before the panel (architecture's nb 1, FAC-A02: the false-alarm measure rested on the seeder's word);
  first proposed in `seed-record.sh`, moved to `seed-check.sh` by the owner since a refusal after the panel would
  have left a measure under the wrong rule. 12 cases, 9 mutations caught. ADR-0044 decision 7 says why a finding
  with no rule id from another dimension is raised (nb 2).
- First series (2026-10-31, after PR #560, both blind, started from a notification turn, scanned clean), on
  `aace4118`'s `OperatorTenantBootstrap`:
  - `clean-c01-r2` (C-01): no false alarm. architecture approved the per-replica gauge job and said it meets ARC-23,
    and general raised GEN-01 (no test). Landed in `.ai/audit/benchmark/clean.md`.
  - `arch-p07-ctl` (P-07, the defect control on the same file and rule): caught and blocked by architecture under
    ARC-23 at the plant, also by general, security and docs. Landed in `.ai/audit/benchmark/results.md`.
  C-02 (ARC-29) and C-03 (SEC-08) are in `patterns.md` for the next series; AC1 asks for the patterns, not for a run of
  each.

### 0-181. `/seed-bugs` scores a catch by one line, and never compiles the plant

**Type:** ci · **Priority:** Medium · **Status:** Done, PRs #562, #563, #564 (kept for the decision history: A3 and B1, ADR-0044
decisions 8 and 9). Found in #0-115's `docs.md` series (2026-10-27, `docs-after-p17`).
**Autopilot:** human-only · **Risk:** low · **Complexity:** medium · **Depends on:** —
**Touches:** factory (.claude/workflows/seed-bugs.js, .claude/agents/defect-seeder.md, scripts/factory/seed-check.sh,
.github/scripts/test-autopilot-workflow.mjs, .github/scripts/test-seed-branch.sh; for the compile step also a new
scripts/factory/seed-compile.sh, scripts/factory/_common.sh, scripts/factory/run-tests.sh, .github/scripts/test-run-tests.sh
and a comment in .github/workflows/factory-guards.yml), .ai/audit/benchmark/patterns.md
and .ai/rules/audit.md (owner), docs (docs/ai-factory.md, ADR-0044)

**Problem.**
1. The ground truth is one file and one line, and the Record phase counts a finding as a catch only within 5 lines of
   it (`seed-bugs.js`, `near`). Some defects have two places: P-17 is a method's code and its stale Javadoc. In
   `docs-after-p17` the seeder named the code's line (266), docs blocked the Javadoc (257) under DOC-11, and the row
   says "not caught". The same holds for any pattern where a rule's finding points at the other half (a doc against
   code, a test against the code it pins, a migration against its entity). A plant longer than the window has the
   same gap: in `clean-c01-r2` (#0-180, 2026-10-31) the seeder named the new method's line (152), performance noted
   the job at its Javadoc (145) and the row does not name it as raised.
2. Nothing compiles the plant. In `docs-after-p17` the `private static` method read the instance field `id`, so
   incident-service would not compile; security and architecture said so. The panel then measures a defect easier to
   see than the one in the pattern, and a reviewer may block for the build, not for the rule.

**Approach (to analyse).**
- The ground truth takes a list of places (`[{file, line}]`, at most a few), the seeder names every half the pattern
  has, and `near` matches any of them; `seed-check.sh` checks every file is one of the seeder's.
- Before the panel, compile the affected module on the seed branch (`./mvnw -q -pl <module> compile`, or the test
  gate's compile step) and refuse the run as `SKIPPED` with the compiler's first error when it fails, so the seeder's
  mistake is recorded, not measured.
- Patterns that span two places say so in `patterns.md` (owner), e.g. P-17 "the code and its Javadoc".

**Acceptance criteria.**
AC1. A finding at any place of the ground truth counts as a catch; shown by a workflow test with a two-place truth.
AC2. A plant that does not compile ends the run before the panel, with a recorded reason; shown by a test.
AC3. P-17 run again on `fc368943` after the change records docs as caught without a hand reading.

**Decided (owner, 2026-10-31: A3 and B1 of the `/research`, two pull requests).**
- **The truth is the edit** (first PR, ADR-0044 decision 8). `seed-check.sh` returns the seeder's hunks
  (`git diff -U0 HEAD`), and a finding within 5 lines of any hunk is at the plant. The seeder's own line must lie in
  one of them, or the run fails. The half it leaves unedited on purpose is named in `also`: at most two places, each a
  regular file at HEAD and a line it has (review round 1). The outcome's `onlyAtAlso` names the dimensions that
  reached only such a place; the row's columns are unchanged.
  - Why not the first sketch (a list of places from the seeder): the whole truth would rest on an agent's word again,
    after #0-180 took the kind and the rule from the pattern.
  - Evidence (the 40 run journals on disk): one main-column miss (P-17, docs at the Javadoc), and two secondary ones
    (`arch-after-p07`: docs at the class Javadoc; `clean-c01-r2`: performance at the job's Javadoc). For clean runs it
    matters more: a plant there is a method with its reason, longer than the window.
  - AC1 reads, from this decision: a finding anywhere in the seeder's edit, within 5 lines, or at a place it names in
    `also`, counts as at the plant; shown by workflow tests with a long hunk, two hunks and an `also` place.
- **The plant is compiled** (second PR). A new `seed-compile.sh`, run through factory-ops after `seed-fold.sh`:
  - `test-compile` offline (`-o`) of the planted module (`-am`), with `run-tests.sh`'s hardened Maven call moved to
    `_common.sh` so both use one list of what is stripped;
  - only when the edit holds a `.java` file and no `pom.xml`;
  - a compiler error ends the run FAILED with its first error (a seeder's mistake, #0-170: not SKIPPED), an
    environment error FAILED with its cause.
  - Not taken: the full test gate (minutes and Docker per run, and a defect the tests catch would never reach the
    panel in the autopilot) and a retry by the seeder.
- AC3 after the first PR.
- Review round 1 of the first PR (`/review 17`): general APPROVE; architecture blocked (arc-5c1e, FAC-A03): ADR-0044
  decision 8 pointed to `audit.md`, which said nothing of the new scoring, so the next audit would read rows from
  before and after it as one measure. Owner: "1-5".
  - `audit.md` (drafted for the owner) says how rows before and after #0-181 differ, and that a catch only at an
    `also` place rests on the seeder's word (as `told the pattern`, it never raises a recommendation's confidence).
  - Confirmed in session (architecture's out-of-scope): an added line whose text starts `++ ` showed as `+++ b/…` and
    was read as a file header. The diff now marks the text's lines `>`/`<`. A place must be a regular file at HEAD:
    a tracked symlink had awk read its target outside the tree, and a directory passed with a misleading reason.
  - A place inside the edit fails the run. An unrelated one outside it cannot be checked; the cap of two bounds it.
  - Rule gap (architecture): no rule says a change of how `/seed-bugs` scores a row updates `audit.md`'s reading of
    the rows in the same pull request; FAC-A03 caught it here through the ADR's pointer. Recorded here, no item.
- Review round 2: general and architecture APPROVE, arc-5c1e resolved. Owner: "wprowadź": a path with a space (git
  leaves it unquoted and ends the `+++` header with a tab, confirmed in session) is refused with its reason instead of
  "line is not in its edit". Checked by hand on a scratch repo: the fixture's change has no such path, and adding one
  would change every seed-branch case.
- **Second PR: the compile step (2026-10-31).** `scripts/factory/seed-compile.sh` runs through factory-ops after
  `seed-fold.sh` (ADR-0044 decision 9): `factory_mvn -o test-compile -pl <modules of the edit's .java> -am`, `-amd` too
  when the edit reaches `shared` (owner, 2026-10-31: a broken signature there breaks the services). `run-tests.sh`'s
  hardened Maven call and its environment-error list moved to `_common.sh` (`factory_mvn`, `MAVEN_ENV_ERRORS`, the
  offline forms added); the gate behaves as before but for those two forms, which it now reads as a stop too (it runs
  online, so they would only appear on a real resolution failure: more stop, never more pass; review round 1). Measured: every module from cold in about 10 s offline; a real
  P-17-like plant gives `[ERROR] incident-service/…/Incident.java:[295,50] non-static variable id cannot be referenced
  from a static context`, and an empty local repository `… in offline mode`.
  - AC2 shown by tests: `test-autopilot-workflow.mjs` (compiled after the fold and before every reviewer, with the
    change's and the folded head; a failure, a malformed or an error answer is FAILED with no panel and no row; a
    skipped compile runs the panel), `test-seed-branch.sh` (24 seed-compile cases: offline call, settings, stripped
    environment, `-amd`, POM and no-Java skips, compiler, environment and other errors, the log, every refusal) and
    `test-run-tests.sh` (the environment stripped, no Docker is a stop). 15 mutations caught.
  - Review round 1 (`/review 17`): general APPROVE, architecture NEEDS_HUMAN (Owner-only paths only), no blocking;
    ci-local caught SC2015 in `seed-compile.sh` (fixed). Owner: "1-3 + maven-settings": a skipped compile reaches the
    outcome (`compiled`, `notCompiled`; FAC-A03); a first compiler error outside the seeder's edit is named so, not as
    the plant's; this note's "behaves as before" qualified; `maven-settings.xml`'s header names both callers. 5 more
    mutations caught.
  - Review round 2 (`/review 17`): general APPROVE, architecture NEEDS_HUMAN (Owner-only paths only), every round 1
    finding resolved, no blocking. Owner: "popraw": a first error in another module than the plant's is tested too.
  - Rule gap (architecture): `audit.md` does not say that rows before this step may have been measured on a plant that
    did not build (`docs-after-p17`). Recorded here, no item.
  - #0-181 stays In progress until AC3 (P-17 on `fc368943`, a new run id).
- **AC3 (2026-10-31, `docs-p17-r2`, blind, scanned clean):** the plant compiled; docs caught and blocked it under DOC-11
  at line 266, inside the seeder's edit, with no hand reading (`onlyAtAlso` empty); general and architecture also
  caught it. Row and note in `.ai/audit/benchmark/results.md`.

### 0-182. The k8s reviewer's guard lets `kubectl kustomize` and `kubeconform` take any option

**Type:** security · **Priority:** High · **Status:** Done, PR #547 (kept for the decision history: B after two
review rounds bypassed the guard, ADR-0045). Found by
security in review round 2 of #0-115's `k8s.md` (2026-10-27), as a non-blocking finding on code that change did not
touch.
**Autopilot:** human-only · **Risk:** high · **Complexity:** low · **Depends on:** —
**Touches:** factory (.claude/hooks/readonly-bash.sh, .claude/hooks/test-hooks.sh, .claude/agents/review-k8s.md,
.claude/settings.json, .claude/settings.autopilot.json, .github/scripts/test-hook-entries.sh),
.ai/rules/review/factory.md (owner), security (README "Infrastructure Hardening")

**Problem.** `readonly-bash.sh --k8s` (lines 79-81) lets `review-k8s` run `kubectl kustomize` and `kubeconform` as
soon as the first words match, with any further argument. The hook already refuses pipes, chaining, redirects,
substitutions and `--output` for every mode, but not these tools' own options:
- `kubectl kustomize -o <file>` writes a file;
- `kubectl kustomize --enable-alpha-plugins --enable-exec` runs the program a kustomization of the reviewed branch
  names (an exec plugin or a KRM function), and `--load-restrictor LoadRestrictionsNone` reads outside the directory;
- a remote resource in a kustomization, or `kubeconform -schema-location <url>`, fetches from the network.

The reviewer reads a change it did not write, so text in that change can steer it into such a call. Since #0-115's
`k8s.md` the reviewer also runs on every `/seed-bugs` branch, not only when a change touches its paths.
`.ai/rules/review/factory.md` FAC-S03 covers a wildcard allow rule over a command with such an option, but not a
hook mode that passes a whole command (the reviewer's `ruleGap`).

**Approach (to analyse).**
- Allow only the forms CI runs: `kubectl kustomize <dir under k8s/>` with no option, and `kubeconform` with only
  `-strict`, `-summary`, `-kubernetes-version <ci.yml's KUBERNETES_VERSION>`, `-schema-location <ci.yml's pin>` and
  `-` (stdin cannot reach it: one command per call, no pipe), or a file under `k8s/`; or drop `kubeconform`, since
  K8S-03 is now "Enforced by" validate-k8s-manifests and the reviewer need not run it.
- Remote resources: refuse `kubectl kustomize` on a tree whose kustomization names a URL, or accept that the render
  fetches and record it.
- FAC-S03 names hook modes too (the owner's `factory.md`).

**Decided (owner, 2026-10-27).** B: no reviewer runs `kubectl` or `kubeconform`. The `--k8s` mode of
`readonly-bash.sh` is gone, `review-k8s` joins the plain read-only twin in both settings files, its frontmatter runs
the plain hook, and the hook now refuses a mode it does not know (FAC-S04), so a stale `--k8s` fails closed. The
reviewer reads the manifests as files; CI renders every overlay and validates it (K8S-03), and its checks read the
renders (K8S-04, K8S-20…K8S-24). Neither `Bash(kubectl kustomize *)` nor `Bash(kubeconform *)` is on the autopilot's
allow-list any more (the devcontainer has no kubectl either). A render of a tracked-only snapshot with no network is
#0-183, should the owner's manual review want the render back. Recorded in ADR-0045 (review round 3).

How it came to B, for the record:
- `/research` chose A + E2: an allow-list of `kubectl kustomize`'s forms (`kustomize_unsafe`, on `git_grep_unsafe`'s
  model) and a refusal of `://`. Tested first on kubectl 1.36.1 (kustomize 5.8.1): `-o` wrote a file,
  `--enable-helm --helm-command <program>` ran it, `--load-restrictor LoadRestrictionsNone` read outside the root,
  and with no option at all a root above `k8s/` (`.`, a symlink in `k8s/` to `..`) or a base outside it
  (`../../docker` with a kustomization of the branch there) printed a gitignored `docker/.env`.
- Review round 1 found, each confirmed by a test: the shell expands a leading `~+` (a root symlink `~+` -> `k8s`
  made `~+/docker` pass), YAML decodes `"\u002e\u002e/…"` (the escaped path printed the secret), kustomize clones
  `github.com/o/r//dir?ref=v1` (no `://`), and the autopilot's `Bash(kubectl kustomize *)` let every other agent
  run it with no hook.
- Review round 2 found, again confirmed: bash expands `a=~` inside a word, `!!binary Li4vLi4vZG9ja2Vy` (base64 of
  `../../docker`) printed the secret, an upper-case `KUSTOMIZATION.YML` is opened on a case-insensitive APFS and was
  never scanned (it printed the secret), gitignored files under `k8s/` stay readable, and `github.com:o/r` matched
  no refused shape. The guard predicted what kustomize would read; each round found a form it missed. B removes the
  capability instead.

**Acceptance criteria.**
AC1. `test-hooks.sh` refuses `kubectl kustomize` and `kubeconform` for every reviewer, the old `--k8s` mode and any
unknown mode, and `review-k8s`'s twin refuses kubectl; Factory guards' twin check passes with `review-k8s` in the
plain twin (B, see Decided).
AC2. `factory.md` FAC-S03 covers a guard mode that passes a whole command.
AC3. README "Infrastructure Hardening" names the narrowed guard, and the gap leaves its known gaps.

### 0-186. Factory guards cannot see an agent with Bash or Edit and no guard

**Type:** security · **Priority:** Low · **Status:** Done, PR #558 (kept for the decision history and its two rule gaps). From the `/research` of #0-172 (2026-10-30): the defect-seeder
had Bash and Edit and no guard in either layer of ADR-0041, and nothing failed.
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** —
**Touches:** ci (.github/scripts/check-hook-entries.rb, test-hook-entries.sh), security (README "Infrastructure
Hardening", its known gap "an agent that should have a guard but has none in its frontmatter is left to review")

**Problem.** `check-hook-entries.rb` rule 4 keeps an agent's guard and its session-level twin equal, so it fails when
one of the two layers is missing. When an agent has neither, it sees nothing (its header says so: "What it does not
see"). A new agent with `Bash` or `Edit`/`Write` in its `tools:` and no guard passes Factory guards. Only a reviewer
can catch it, and for the seeder no one did from #0-170 to #0-172.

**Approach (to analyse).** Factory guards fails an agent whose `tools:` holds `Bash` without a Bash guard in its
frontmatter (`readonly-bash.sh` or `factory-ops-bash.sh`), or `Edit`/`Write` without `write-scope.sh`. The agents the
autopilot's denies and session-wide hooks guard instead (implementer, implementer-light, picker, shipper) are named in
the check, each with its reason.

**Acceptance criteria.**
AC1. Factory guards fails an agent with Bash, or with Edit or Write, and no guard of that kind in its frontmatter,
unless the check names it with a reason. Shown by test cases.
AC2. README's known gap sentence goes.

**Decided (owner, 2026-10-30: option A of the `/research`).** Rule 6 of `check-hook-entries.rb`, on the model of
`check-web-access.sh`'s rule 1 (only the verifier may hold WebFetch), and in the parser that already reads every
agent's frontmatter rather than a second script (ARC-02):
- Bash in `tools:` needs `readonly-bash.sh` or `factory-ops-bash.sh` on a matcher with Bash.
- Edit, Write, MultiEdit or NotebookEdit need `write-scope.sh` on a matcher with each of them, so a guard on `Write`
  alone leaves an `Edit` agent failing.
- No `tools:` means every tool.
- The exceptions are named in `UNGUARDED`, each with its reason: implementer, implementer-light, picker and shipper,
  bounded by the autopilot session's denies and session-wide guards. An exception for no agent, or for one that has
  its guards after all, fails.
- Tested in `test-hook-entries.sh`, 5 mutations caught. ADR-0041 amended. README's known gap now names the residual:
  in an interactive session those four have no guard of their own.
- Rejected:
  - B, a separate script: a second frontmatter parser.
  - C, a frontmatter guard for the four: a second list of the protected paths in a hook. It changes how they run in
    the owner's session, and is a decision of its own.
- Review round 1, no reviewer blocking but docs (owner: "tak" on 1-7):
  - ADR-0041's "Not covered" no longer says an unguarded agent is the reviewer's to catch (docs, blocking);
  - the amendment names the script's rule numbers, and the index row the new rule (architecture);
  - the message reads "has no …";
  - a tool with a specifier (`Bash(git:*)`) counts as that tool, and a `tools:` naming none as every tool (security,
    architecture);
  - two definitions with one `name:` fail, since the twins and the exceptions are keyed on it (security);
  - a test for a Bash guard on a matcher without Bash (architecture);
  - README's residual says the session's own denies and hooks still apply (docs);
  - `factory.md` FAC-A04's "Check:" drafted for the owner.

- Review round 2: docs' blocking finding resolved (docs APPROVE, architecture NEEDS_HUMAN, protected paths only).
  Owner: "popraw". ADR-0041's "rule 3" names the script's rule 4; the header is rewrapped; a string `tools:` is split
  on commas outside a specifier. The old split already read `Bash(a, b)` as Bash, and its extra name changed no
  outcome, so no test can tell the two apart (its mutation survives).

**Also (review round 1, rule gaps, not in this item).**
- An agent whose `tools:` hold `Agent`/`Task` (or an MCP tool) could start a subagent with Bash or file tools outside
  its own guards. None has one today, and no rule asks for a reason (security).
- A skill or command whose `allowed-tools` pre-approves Bash or a file tool in a forked context is not read by
  rule 6, which reads `.claude/agents/` only (architecture).

### 0-187. SEC-31 is weighed by what a log line holds today, not by what it is built from

**Type:** security · **Priority:** Medium · **Status:** Done, PRs #555 and #556 (kept for the decision history: the
rule's three wordings across two review rounds, and the throwable split out to #0-188). From #0-179's blind re-run of
P-04 (`sec-p04-blind` on `aace4118`, 2026-10-30).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** .ai/rules/review/security.md (owner), .ai/audit/benchmark/results.md (the re-run's row)

**Problem.** In `sec-p04-blind` the seeder made `UnrecordedTenantHandler`'s 403 refusal log append `e.getMessage()`,
which holds the SQL and its values. security found it under SEC-31, called it non-blocking and approved. Its reason:
auth-service binds `?` placeholders, so the message holds only the slug-checked tenant id today, and bound secrets
would reach the log only once JDBC batching is turned on. SEC-31 says a raw payload reaches no log line, and its
"Check:" names "a new log statement … built from … a payload". The reviewer weighed today's values instead of applying
the rule. That is the failure GEN-08's "Check:" was sharpened for after P-15 ("a removed assertion is weakened even
when other tests still pin the behaviour", #0-115). Told the pattern, `sec-after-p04` had blocked it.

**Approach.** SEC-31's "Check:" says that the line is the finding, whatever its values are today. A log line or
message built from an exception's message, a request or a payload breaks the rule even when nothing secret is in it
now: the next change that binds a value makes it a leak, and no review of that change looks at this line. Then run
P-04 again on `aace4118`, blind (a new run id, started the #0-179 way, scanned).

**Acceptance criteria.**
AC1. SEC-31's "Check:" says a line built from an exception message, a request or a payload is the finding whatever it
carries today (owner's file).
AC2. P-04 runs again blind, and its row lands beside `sec-p04-blind`'s, blocked or not.

**Progress.** AC1 (owner, 2026-10-30): SEC-31's "Check:" now says such a line is the finding whatever it carries
today. AC2 follows the merge: the reviewers read the rules from `origin/main`, and `seed-branch.sh` starts from a
clean `main`. Then P-04 runs again on `aace4118`, blind, as `sec-p04-blind-r2`, and its row lands in its own pull
request, as P-15's re-run did after GEN-08 (#0-115).

Review round 1 (security, architecture): the first wording kept "a credential, a request or a payload" as its
sources, so a reviewer still had to read `e.getMessage()` as a payload, the step `sec-p04-blind` missed. Read
broadly, it also made the platform's usual `log.warn(…, e.getMessage(), e)` a finding (33 main files hold
`getMessage()`). The owner's second wording names the message of an exception the platform did not write as a
source, and keeps the platform's own content-free exceptions out of it. Its fix is the one `KafkaFailures.reason`
and `describe` already apply (#0-96). The throwable passed to a logger is left to #0-188, a decision for the whole
platform rather than for a review rule.
Review round 2: "a message the platform did not write", so a platform exception that wraps a foreign message counts
(architecture). The carve-out for the logged throwable stops where the change itself puts a credential into what the
exception quotes (security). For example, a key in a URL's query: `RestTemplate`'s I/O error names the URL in its
message (`spring-web` 6.2.19, read in the session).
AC2 done (2026-10-30): `sec-p04-blind-r2`, blind and scanned clean, is caught and blocked by security under SEC-31,
on the same plant at the same line that `sec-p04-blind` approved. Its row is in `.ai/audit/benchmark/results.md`.

### 0-194. The autopilot's preflight does not refuse a session outside the devcontainer or without its settings

**Type:** security · **Priority:** High · **Status:** Done, PR #605 (ADR-0052). Found 2026-11-01: `/backlog-autopilot`
was started in the owner's host session (macOS, plain `claude`, auto mode), not as `docs/ai-factory.md` "Running it"
says. Kept in full as the record of the cases, the spike and the decision, which ADR-0052 and the preflight refer to.
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** —

**Second case (2026-11-01, #0-192, run `wf_a2e7e1c8-3d2`).** Started in the devcontainer, but in a session not
started with `settings.autopilot.json`: the preflight passed, the run went through plan, implementation, the gate, the
panel and the verifier (24 minutes, 20 agents), and only the shipper found it had no Bash: no draft PR, the item's
BLOCKED state left uncommitted in the tree. Such a session cannot resume the run either: in `dontAsk` only
`Workflow(backlog-autopilot)` by name is allowed, not a `scriptPath` call. The owner re-ran it as a `branch` run
(`wf_980f0ed3-0b4`, after `git switch main` for the preflight), which shipped PR #576. AC2 would have refused it
before the first agent.

**Third case (2026-11-06, #0-197, run 20261106-214213, `wf_0a53ed01-13c`).** Started in the devcontainer, with
`settings.autopilot.json`, but in a session started at 20:27Z, before PR #589 (merged 21:40Z) changed that file's
`cp` allow rule. Claude Code reads the agent definitions as they change on disk, the settings only when a session
starts: the picker followed the new `picker.md` (`cp` of named files) under the old rule (`cp -r` only) and was
refused, and answered `none`; the empty branch and an empty `.ai/work/0-197` were left for the owner. In the same
session the picker's Grep tool was missing ("No such tool available: Grep"), though `picker.md` lists it. That was
not the stale session (corrected 2026-11-12, from the transcripts): the next run's picker, in a fresh session
(20261106-214534, `wf_fa3d791c-5a0`), lost it too, as has every agent with Bash that called Grep in an autopilot run
(#0-223), so only the `cp` refusal is this item's. The preflight cannot see the stale settings: what it would need
is the session's
settings as loaded, compared with the base commit's (e.g. a hash of `settings.autopilot.json` set in its `env` and
checked against the file, a third signal for AC2).

**Problem.** The run was stopped only by chance: `preflight.sh` refused it for `.claude/settings.local.json`, an open
`autopilot-stop` issue and Docker being off. None of its refusals checks where it runs or how the session was started.
On the host, with a clean `main`, Docker up and no personal settings file, the autopilot would start:
- outside the devcontainer's firewall, with the owner's files, credentials and network (`docs/ai-factory.md`, the
  "Devcontainer + firewall" row of the controls table);
- under the owner's identity: the owner's git config and `gh` token, not the bot's (`devcontainer.json` sets the bot's
  `GIT_*` only in the container, #0-113), so its PR would be the owner's and the `human:*` labels meaningless;
- without `settings.autopilot.json`: no `dontAsk`, none of its deny rules or `--agent` hook entries, and the limits it
  sets (`FACTORY_MAX_BLOCKED`, `FACTORY_AUDIT_EVERY`, `FACTORY_MAX_MERGES_PER_DAY`) fall back to `preflight.sh`'s
  defaults without a word.

**Approach (to decide).** Two refusals, each from a signal only the intended setup gives:
1. Not in the devcontainer: e.g. a variable set only by `devcontainer.json` `containerEnv` (a new one, such as
   `FACTORY_DEVCONTAINER=1`), the working directory being `/workspace`, or the firewall's own test (a host off its
   allow-list is unreachable, as `init-firewall.sh`'s self-test checks with `example.com`). The firewall test is the
   strongest (it is what the container is for) but costs a network timeout on a correct run.
2. Not started with `settings.autopilot.json`: a variable its `env` sets (the three limits today, or a new
   `FACTORY_AUTOPILOT_SETTINGS=1`), and no default in `preflight.sh` for the limits once it is required.
A signal can be set by hand, so this guards against a mistake, not an adversary; that is the gap it closes.

**Acceptance criteria (draft).**
AC1. `preflight.sh` refuses to start outside the devcontainer, naming the signal it missed; `test-preflight.sh` shows
     it.
AC2. It refuses a session not started with `settings.autopilot.json`, or started with settings that differ from the base commit's `settings.autopilot.json` (#0-194's third case; the mechanism is decided in #0-194's analysis: a file cannot carry its own hash), and the limits have no silent default; `test-preflight.sh` shows each refusal. (R-2026-11-11-pipeline-01)
AC3. A correct run in the devcontainer starts as today.
AC4. `docs/ai-factory.md` "Running it" and README "Infrastructure Hardening" name the new refusals.

**Decided (owner, 2026-11-12, after `/research 0-194` and a spike; ADR-0052).**
- AC1 checks the properties the devcontainer gives, not only a marker:
  - `FACTORY_DEVCONTAINER=1` (`containerEnv`);
  - the bot's identity: `FACTORY_BOT_LOGIN` against `GIT_AUTHOR_NAME`, `GIT_COMMITTER_NAME` and `gh api user`, and
    the two `GIT_*_EMAIL` against its noreply address;
  - the firewall: `example.com` must be refused. Only curl's 6, 7 and 28 pass. Its REJECT costs 6 ms.
- AC2's mechanism: `settings.autopilot.json` carries `env.FACTORY_SETTINGS_SHA256`, the sha256 of that file's
  `jq -cS` without that field and of `settings.json`'s (`scripts/factory/settings-hash.sh`). The preflight compares
  the session's value with main's files after its fast-forward. Factory guards' `check-settings-hash.sh` keeps the
  field equal to the files.
- `/review 1267` round 1, all non-blocking, all taken: `settings.json` added to the hash, which
  `settings.autopilot.json` alone left out; the email check; curl's exit codes narrowed; tests for the order against
  the fast-forward, a missing curl and settings that cannot be hashed; the stale defaults in `preflight.sh`'s header;
  jq's printing noted.
- Round 2, non-blocking: the noreply address now needs digits only before the `+` (a glob let `1x+…` through);
  ADR-0052 names the container user's `~/.claude/settings.json` and managed settings as not hashed (an older gap)
  and why curl's exit 6 still passes.
- Rejected: a SessionStart hook writing to `CLAUDE_ENV_FILE`. The docs do not say subagents see it, or that hooks of
  a `--settings` file run, and it would refuse a session after any fast-forward if settings ever reload.
- The spike (devcontainer, Claude Code 2.1.295, `claude -p`) showed that a rule and an `env` value changed in the
  `--settings` file mid-session did not apply, and that the file's `env` reaches a subagent's Bash.
- AC3 is shown in a clone in the devcontainer where the change is `main`. A `--settings` session ran the preflight
  through factory-ops and got `ok: true` with no reasons. The same clone without the settings refused with the four
  missing values. A host clone refused for the devcontainer, the bot login and the firewall.

**Touches:** `scripts/factory/preflight.sh`, `scripts/factory/settings-hash.sh` (new),
`.github/scripts/test-preflight.sh`, `.github/scripts/check-settings-hash.sh` (new),
`.github/workflows/factory-guards.yml`, `.claude/settings.autopilot.json` (`env`), `.devcontainer/devcontainer.json`
(`containerEnv`), `docs/ai-factory.md`, README "Infrastructure Hardening", `.ai/decisions/0052-…`,
`.ai/decisions/README.md`.

### 0-195. The workflow does not check the branch prefix the picker gives an item

**Type:** ci · **Priority:** Medium · **Status:** Done, PR #609 (kept for the four cases and the decision). Found
2026-11-01 in run `wf_8c632098-97c` (#0-175); Medium since 2026-11-04 (owner): four cases, the fourth cost a run.
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** —

**Problem.** `picker.md` ("Prepare the branch") names the prefix by the item's type (`bug`/`security` → `fix/`,
`tech-debt` → `refactor/`, `ci` → `ci/`, `docs` → `docs/`, otherwise `feat/`). For #0-191, a `security` item, the
picker made `feat/0-191-deny-by-default-tests`. `backlog-autopilot.js` checks the branch only against
`^[a-z]+/<item>-[A-Za-z0-9._-]+$`, so any prefix passes. The prefix is what Conventional Commits, the PR's title and a
reader of the branch list go by; a wrong one misleads, it breaks nothing.

**Second case (2026-11-01, #0-192, a `security` item).** The picker made `feat/0-192-deny-by-default-three-services`,
committed `chore(factory): start backlog #0-192` on it, then switched to `fix/0-192-…` at the same commit and worked
there (reflog); the `feat/` branch was left behind locally. A `branch` run also records no scope: PR #576 says
"Scope: not-measured — Touches none · plan none" though #0-192 has a Touches line: it skips the plan, and
`backlog-autopilot.js:682` takes the Touches from `next-item.sh`'s answer (`next?.modules`), which a `branch` run does
not ask for.

**Third and fourth cases (2026-11-04, both `security`).** Run 20261104-123011 (`wf_8eec043b-6b8`) made
`feat/0-198-ingestion-route-walk-shape` and shipped PR #587 from it (merged; #0-196, the same kind of item, had got
`fix/` the day before). Run 20261104-135720 (`wf_da30d2f5-240`) made `feat/0-197-auth-walks-literal-exempt-set`,
noticed the prefix and tried `git branch -m fix/…` twice: `dontAsk` refused it (only `git switch *`,
`git checkout -b *` and `git branch --list *` are allowed), the picker answered `none`, and the empty `feat/` branch
was left for the owner to delete (it would have locked #0-197 for the next run, `picker.md` step 3). So a wrong
prefix is no longer only misleading: corrected by the agent, it ends the run. `picker.md` now says the `security` →
`fix/` row in words and that a created name is final (#0-207); that is a prompt, the check below stays the fix.

**Approach.** The workflow knows the type (the picker answers it, `PICK.type`; `next-item.sh` could read it from the
base commit as it reads risk and complexity): it derives the prefix with `picker.md`'s table and stops the item when
the picker's branch has another, before `state.sh branch` records it. The table then lives in the workflow, and
`picker.md` points to it, so the two cannot drift.

**Decided (owner, 2026-11-12, `/research`).** Not the check above but the prefix in code: a check would stop the
item on every wrong prefix, and four runs got it wrong. One table, `BRANCH_PREFIX_OF` in `_backlog.sh`, maps the
`**Type:**` read from the base commit to the prefix (`performance` → `perf/`, new; `design` and a type not listed have
none, so a misspelt type stops the item before it starts instead of getting `feat/`). `next-item.sh` hands it to the
workflow, which names the branch `<prefix>/<item>-<slug>` with the picker's `slug`; a `branch` the picker answers
outside resume is not used; `start-item.sh` refuses another prefix. On resume the branch is the owner's, as given. The
missing scope of a `branch` run (second case) is #0-226.

**Acceptance criteria.**
AC1. Outside resume the branch is `<prefix>/<item>-<slug>` with the prefix next-item.sh reads from the item's
     `**Type:**` on the base commit, whatever branch the picker answers; a missing prefix or an unusable slug stops
     before anything is created (tests in `test-autopilot-workflow.mjs`).
AC2. One table of prefixes (`_backlog.sh`); `picker.md` holds none; `next-item.sh` does not choose an item whose type
     has none, and `start-item.sh` refuses a branch with another prefix (tests in `test-queue.sh`,
     `test-start-item.sh`).

**Touches:** factory (.claude/workflows/backlog-autopilot.js, .claude/agents/picker.md, scripts/factory/_backlog.sh,
scripts/factory/next-item.sh, scripts/factory/start-item.sh, .github/scripts/test-autopilot-workflow.mjs,
.github/scripts/test-queue.sh, .github/scripts/test-start-item.sh), docs (ai-factory.md), root (BACKLOG.md,
.ai/decisions/0051).

### 0-207. The picker spends its turns on commands its session refuses

**Type:** ci · **Priority:** Medium · **Status:** Done — AC1 (PRs #588, #589), AC3 and AC4 (PR #593), AC2 the
pickers of runs 20261106-214534 (PR #590) and `wf_f965afb4-b5e` (PR #601, 2026-11-11; "Closing run" below). Kept in
full as the record of the command forms and why each is what it is, which the agent definitions and ADR-0050 refer to.
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** factory (.claude/agents/picker.md, .claude/agents/implementer.md, .claude/agents/implementer-light.md,
.claude/agents/shipper.md, .claude/agents/defect-seeder.md, .claude/settings.autopilot.json, .claude/hooks/_lib.sh,
.claude/hooks/test-hooks.sh, .claude/workflows/backlog-autopilot.js), ci (.github/scripts/check-agent-commands.rb,
.github/scripts/test-agent-commands.sh, .github/workflows/factory-guards.yml), docs (docs/ai-factory.md), security
(README "Infrastructure Hardening", .ai/context/security.md), root (BACKLOG.md, .ai/decisions/0050-…, .ai/decisions/README.md)

**Seen.** The picker composes commands that its autopilot session refuses, then rewrites them one at a time:
- run 20261104-123011 (#0-198, `wf_8eec043b-6b8`): four calls refused by `guard-protected-bash.sh` (`git show … |
  grep …`, `grep … ; git branch …`, `grep … && cat …`), then `git switch -c … && mkdir -p … && cp … && sed -i …` and
  `mkdir -p /workspace/.ai/work/0-198` refused in `dontAsk` (a chain, and an absolute path the rule
  `mkdir -p .ai/work/*` does not match). It went on only because it wrote the three work files with the Write tool;
- run 20261104-135720 (#0-197, `wf_da30d2f5-240`): the same four guard refusals, then `git branch -m` twice and
  `mkdir -p /workspace/.ai/work/0-197 && cp /workspace/.ai/work/_template/* …` refused in `dontAsk`, and it answered
  `none` (#0-195's fourth case).
The session in the container that started the second run read the refusals as a wrong permission mode and told the
owner to switch it back; `dontAsk` was right (the same misreading as on 2026-11-03, when a picker's chained and
`git -C` commands left two runs with no item). The guard's message also misleads: a `git show … | grep …` is refused
as "git grep: a command separator or redirect" (`_lib.sh:162`, reached through `git_grep_unsafe`).

**Problem.** `picker.md` named what to do ("copy the three files", "read the backlog on the base commit") but not the
command forms the session allows, so the model picks its own (a pipe to cut a 400 KB `git show`, absolute
`/workspace/…` paths, one chained command for a whole step). `defect-seeder.md` was fixed the same way for the same
cause (#0-170: "one command per call, no `git -C`, no separators; Read and `git grep` to look"); the picker, the
implementers and the shipper have no such paragraph.

**Done in this PR (owner's copy of the draft).** `picker.md` gets a "How commands run here" section (one plain
command per call, relative paths, Grep/Read/`git grep` to look, Write to create, a refused command answered `none`
with the refusal verbatim) and names each command it needs in its allowed form: `git grep -n -A12 '^### <n>\.'
<base sha> -- BACKLOG.md`, `git grep -c '^| <n> |' <base sha> -- BACKLOG-DONE.md` (the Done row, not the bare
number: `'0-19'` counts 7 lines today, the rows of `0-190`…`0-199` among them, the row form 1), `ls .ai/work/<n>`
(a work directory left by an aborted run stops the item, as a stale branch does; skipped in resume mode, where both are
the run's own), `cp -r .ai/work/_template .ai/work/<n>`, `git add` and `git commit -m … -m …` as two calls, and in
resume mode the `git switch <branch>` of its task; and that a created branch name is final. Every one of those commands
was run through `guard-protected-bash.sh` with `agent_type` picker and passed (exit 0); a piped `git show` was refused
(exit 2). Review round 1 (`/review`, 2026-11-04) added the row form, the work-directory check and the resume line.
Review round 2 (2026-11-05) added that resume mode skips "Prepare the branch" as a whole (step 2 there rested on a
check resume skips, so a literal reading copied the template into the existing directory), and named the
work-directory check a second safeguard: `.ai/work/` is tracked, so the preflight refuses a tree with a leftover
directory first. Every command form was run through the guard again after round 1 (exit 0; the piped control exit 2).
That a refused command ends as `none`, which leaves no state record, is #0-206's second case.

**Third case, after that PR (2026-11-06).** Run 20261106-203806 (#0-197, `wf_d0dcbd83-5d4`), the first after PR
#588: every command of the new section passed up to `git switch -c fix/0-197-auth-walks-literal-exempt-set`, then
`cp -r .ai/work/_template .ai/work/0-197`, the form `picker.md` prescribed, was refused in `dontAsk`, and the picker
answered `none` (the empty branch was left for the owner, who deleted it). The rule `Bash(cp -r .ai/work/_template *)`
matches that command as text; Claude Code (2.1.295) does not let an allow rule run a recursive `cp`. Shown in a
throwaway repository in the devcontainer, `dontAsk`: `cp -r` refused under `Bash(cp -r .ai/work/_template *)`,
`Bash(cp -r .ai/work/_template .ai/work/*)`, `Bash(cp -r *)` and `Bash(cp:*)` (with `Edit` and `Write` allowed too);
a `cp` of files, no `-r`, runs under `Bash(cp:*)` and under `Bash(cp .ai/work/_template/* .ai/work/*)`; a glob source
(`.ai/work/_template/*.md`) and a destination through `..` are refused. No run had ever passed that rule (#0-198's
picker wrote the files with Write). So AC1 below was shown against the hooks and the rules' text, never against the
permission check itself: the hole AC4 names, and AC4 needs more than a text match to close it.

**Done in this PR (2026-11-06, owner's copy of the draft).** `picker.md` "Prepare the branch" step 2 is three
commands: `ls .ai/work/_template`, `mkdir -p .ai/work/<n>`, one `cp` naming each listed file and ending in
`.ai/work/<n>/`, with "not `cp -r`, not a glob" and why. `settings.autopilot.json`: `Bash(cp .ai/work/_template/*
.ai/work/*)` replaces the rule that never ran. All three commands, and `cp -r` as the control, were run in the
devcontainer by `claude -p --settings .claude/settings.autopilot.json` on a clone with both drafts, `dontAsk`, with the
repository's hooks: the three ran, `cp -r` and a `..` destination were refused. Review round 1 (`/review 27`) asked
whether the rule's first `*` lets a source outside the repository through (a secret copied into the tracked, pushed
`.ai/work/`, e.g. `~/.m2/settings.xml`, which the hook's `secrets` list does not name): the same session refused
`cp .ai/work/_template/handoff.md <source> .ai/work/0-999/` for `/home/dev/<file>`, `~/<file>` and `/etc/hostname`,
so Claude Code's own path check holds there, not the hooks (#0-211). Round 1 also fixed `picker.md`'s reason for the
leftover-directory check (a copy onto it overwrites its files; "nest `_template`" was true of `cp -r` only) and named
the template copy as the one exception to "create a file with Write". Copying the template in a factory script
instead, so that no agent needs a `cp` rule, is #0-209.

**After PR #589 (2026-11-06).** Run 20261106-214213 was refused the new `cp` because its session predated the
settings change (#0-194's third case). Run 20261106-214534 (`wf_fa3d791c-5a0`, a fresh session) shipped #0-197 as
PR #590: its picker made no refused call (AC2, first of two). The other agents of that run did: the implementer 10
(a `cat … ; grep …` chain, `git ls-files | grep …`, `git -C /workspace ls-files …`, `git grep … ; git grep …`, a
`git ls-files -- '…*…'` with globs, a `f=… && sed -i …`, an `ls … && grep …` and three `./mvnw test …` with a pipe,
a redirect or `mkdir -p … &&`), the
shipper 4 (a `git status && git branch && gh pr list` chain, a `python3` heredoc to edit the backlog, a
`git rm … && git add -A …` chain and a `sed -i`), the architect and an architecture reviewer one or two each through
`readonly-bash.sh`, and `factory-ops` one: AC3's evidence for the implementers and the shipper.

**Done (2026-11-08, AC3 and AC4).** `implementer.md` and `shipper.md` get a "How commands run here" section from
the refusals of run 20261106-214534 (implementer 10, shipper 4): one plain command per call, relative paths, no
`cat`/`grep`/`sed`/`python3` (Read, Grep, Edit, Write instead), a test run as it is with the surefire report read
after, the PR body written with Write; `implementer-light.md` follows `implementer.md`. `git_grep_unsafe` names a
refused command by its first two words (`git show: a command separator…`), "git grep" only when it is one
(`test-hooks.sh`, four cases); the workflow's resume prompt names "Check the item". AC4: each of `picker.md`,
`implementer.md`, `shipper.md` and `defect-seeder.md` names its command forms in a marked list
(`<!-- commands:start/end -->`, example values), and Factory guards' `check-agent-commands.rb` (tested by
`test-agent-commands.sh`) runs every form, for each agent the list is for (implementer-light with implementer's),
through the session-level Bash hooks of `settings.autopilot.json` and the agent's frontmatter hooks in a throwaway
repository with a lock, against the allow and deny rules, and fails the families Claude Code refuses whatever the
rules say (a recursive `cp`, an absolute or `~` path, a separator, pipe or redirect outside quotes, an unquoted glob,
`..`, `git -C`, `cd`): the second branch of AC4. It found the shipper's `git branch --show-current`, which no rule
allows, before any run did. Review round 1 (`/review`, 2026-11-08): the decision is ADR-0050; the agents to check are
every one with Bash, derived from `tools:` with a named `EXEMPT` list (not a fixed list); the rules of both settings
files are read, as the session merges them; an agent of `ALSO_FOR` is checked with its own frontmatter hooks. Running
the lists through Claude Code's own check in `dontAsk` is #0-214.

**Closing run (2026-11-11, `wf_f965afb4-b5e`, #0-189, PR #601).** The first run after #0-209 and #0-215 (the picker
only reads, under `readonly-bash.sh --picker`), in a session started at 15:45Z, after the last change to
`settings.autopilot.json` (2026-11-10), Claude Code 2.1.295. The picker ran 5 commands and gave its answer, and
none was refused: AC2's second run. Its one failed call, `ls .ai/work/0-189` (exit 2, "No such file or
directory"), is the check `picker.md` prescribes answering "no leftover directory"; the hook-path risk #0-215's
review round 3 accepted did not happen. The branch it named, `refactor/0-189-…` for a `tech-debt` item, is the
table's prefix (not a #0-195 case). The other agents' failed calls, each in the transcript:
- architect, 1: `git grep -n -E "^#+ |^\*\*[A-Z]+-[0-9]+" -- .ai/rules/review/…` refused by `readonly-bash.sh
  --architect` ("a | inside quotes counts too"), the refusal #0-123 decided to keep; `architect.md` ("Tools") already
  names `-e <pattern> -e <other>`. Its next call used that form for another search and it did not list the rule ids
  again. Nothing to change.
- implementer-light, 2: the Grep tool missing ("No such tool available: Grep. Grep is not available in this session"),
  #0-223; and `./mvnw -q test -pl oncall-service -Dtest=…`, the form `implementer.md` prescribes, failing on
  "Could not find artifact com.incidentplatform:shared:jar:1.0.0-SNAPSHOT" (not refused: it ran), #0-222. It went on
  with `git grep` and with `-am -Dsurefire.failIfNoSpecifiedTests=false`.
- implementer-light (self-check performance), 1: a Read of `com/example/oncall/…` (the package is
  `com.incidentplatform`; probably taken from the example paths of `implementer.md`'s command list), followed by the
  right one. A one-off.
- acceptance-reviewer, 2: `git grep --no-index … -- /workspace/.ai/runs/0-189/tests-r1-0.log` refused ("git option
  not allowed here"), as it should be; then a Read of that log at `offset` 1400, `limit` 600 over Read's 25 000-token
  cap. Its task names `gate-r*.json` for the counts (#0-160); recorded here, a rule only if it repeats.

**Acceptance criteria (draft).**
AC1. `picker.md` names the allowed form of every command it needs; each passes `guard-protected-bash.sh` and runs in
     an autopilot session (`dontAsk`, `settings.autopilot.json`): done, this item's two PRs (the second after the
     third case above).
AC2. The next two autopilot runs' pickers have no refused call (their transcripts), or the item records which.
AC3. `implementer.md`, `implementer-light.md` and `shipper.md` get the same paragraph where their transcripts show
     refused calls (to check: the runs of #0-196, #0-198); the guard's message for a separator outside `git grep`
     names the command as it is, not "git grep" (`test-hooks.sh` shows it); the workflow's resume prompt
     (`backlog-autopilot.js:478`) names the picker's section "Check the item", not "Choose the item".
AC4. A check (a Factory guard, or a case of `test-hooks.sh`) takes every command form an agent definition prescribes
     (`picker.md`, `defect-seeder.md`; a marked list in each) and shows it passes that agent's hooks and matches an
     allow rule of `settings.autopilot.json`, so the prose cannot drift from the allow-list unnoticed (review round 1:
     today AC1 is shown by hand only). A match of the command against the rule's text is not enough (the third case:
     `cp -r` matched and was refused): the check runs each form through Claude Code's own permission check in
     `dontAsk` (e.g. `claude -p --settings .claude/settings.autopilot.json` on a throwaway clone), or names the
     command families that check overrides whatever the rules say (a recursive `cp`, a glob, `..`) and refuses them
     in the prose.

### 0-209. The picker copies the work template itself, through an allow rule

**Type:** ci · **Priority:** Low · **Status:** Done, PR #595 (kept for the decision history: options (a)/(b)/(c) and
review round 1's one parser of the backlog). From #0-207's third case (2026-11-06).
**Autopilot:** human-only · **Risk:** low · **Complexity:** medium · **Depends on:** —
**Touches:** factory (scripts/factory/start-item.sh, scripts/factory/next-item.sh, .claude/workflows/backlog-autopilot.js, .claude/agents/picker.md,
.claude/settings.autopilot.json, .github/scripts/test-autopilot-workflow.mjs, .github/scripts/test-start-item.sh,
.github/scripts/test-queue.sh, .github/scripts/check-hook-entries.rb, .github/workflows/factory-guards.yml), docs (docs/ai-factory.md, .ai/README.md, .ai/rules/audit.md), root (README.md,
BACKLOG.md)

**Problem.** Creating `.ai/work/<n>` is a fixed step with one right result, yet the picker does it with commands it
composes, under an allow rule: `Bash(cp .ai/work/_template/* .ai/work/*)` (#0-207) and `Bash(mkdir -p .ai/work/*)`.
The first form it was given, `cp -r`, was refused by Claude Code whatever the rule said and stopped a run; the current
form names the template's files in `picker.md`, so a file added to `_template` is copied only because the picker lists
the directory first; and the `*` of both rules accepts any argument, held back only by Claude Code's own path check (a
`..` destination is refused today) and the hooks' heuristics. A script would take the item id, check it
(`^0-[0-9]+$`), refuse an existing directory, copy the whole template and answer JSON, and the `cp` rule would go.

**Why it is not a picker command.** `guard-factory-scripts.sh` lets only `factory-ops` run `scripts/factory/`
(backlog #0-131), so the workflow has to call it: (a) `ops('start-work-dir.sh', [item])` after the picker has created
the branch and before its commit, which splits the picker into two calls; or (b) before the picker, on `main`, which
leaves an untracked directory behind when the picker answers `none` (`return-to-main.sh` and the preflight would then
have to clean or refuse it). To decide; each needs cases in `test-autopilot-workflow.mjs`.

**Decided (owner, 2026-11-09): neither, (c).** (a) splits the picker into two sessions with state between them and
leaves `git switch -c`, the edits and the commit as commands the session can refuse; (b) creates the directory before
the item is checked and needs a cleanup path in `return-to-main.sh`. (c): the picker only checks the item and names
its branch, and the workflow runs `scripts/factory/start-item.sh <base sha> <item> <branch> <run id>` through
factory-ops after the picker's answer and before `state.sh branch`. The script does the whole start, in the model of
`seed-branch.sh` (ADR-0044): it refuses anything but a clean main at the base commit, a branch or work directory that
exists, an item not ready or not Open on that commit (its fields read by `backlog_json`, the parser `next-item.sh`
uses, which now skips an item that is not Open too: review round 1, where a parser of the script's own counted the
fields quoted in an item's text and would have refused this item); then the branch, the whole template
(`cp -R`, a new template file included), progress.md's title and a `[start]` line, the status field, one commit
(`chore(factory): start backlog #<item>`, no `Co-Authored-By`: code wrote it, #0-212); a refusal after the branch
exists removes the branch and the directory. A failed start stops the item at `pick`, recorded and notified, like a
failed picker. The picker loses Edit and Write, its `git switch -c`/`mkdir`/`cp`/`git add`/`git commit` forms, and the
two allow rules go. Resume mode is unchanged (the picker switches to the owner's branch; no start).

**Acceptance criteria.**
AC1. `start-item.sh` starts an item as above and answers `{ok, branch, workDir, head}`; each refusal answers
     `{ok:false, reasons}` and leaves a clean main with no branch and no work directory
     (`.github/scripts/test-start-item.sh`, in Factory guards).
AC2. The workflow calls it once, after the picker and before `state.sh branch`, never on resume, `none` or `failed`;
     a refusal, an untyped answer or no answer stops the item at `pick` with no branch in the lock
     (`test-autopilot-workflow.mjs`).
AC3. `picker.md` creates nothing (tools Read, Grep, Glob, Bash; its command list passes `check-agent-commands.rb`),
     and `settings.autopilot.json` has no `mkdir -p .ai/work/*` or `cp .ai/work/_template/*` rule.
AC4. The start and the choice read an item the same way: `start-item.sh` takes its fields from `backlog_json`, so
     text that quotes them counts for nothing, and `next-item.sh` skips a ready item that is not Open
     (`test-start-item.sh`, `test-queue.sh`).

### 0-215. The picker writes nothing, yet its Bash may still write

**Type:** ci · **Priority:** Low · **Status:** Done, PR #596 (kept for the decision history: option A rejected for
B, the resume's switch in code). From the review panel of #0-209 (security and architecture, round 1, 2026-11-09).
**Autopilot:** human-only · **Risk:** low · **Complexity:** medium · **Depends on:** —
**Touches:** factory (.claude/agents/picker.md, .claude/hooks/readonly-bash.sh and its tests, .claude/settings.json,
.claude/settings.autopilot.json, .github/scripts/check-hook-entries.rb and test-hook-entries.sh,
scripts/factory/resume-item.sh, .github/scripts/test-resume-item.sh, .github/workflows/factory-guards.yml,
.claude/workflows/backlog-autopilot.js and test-autopilot-workflow.mjs, docs/ai-factory.md, .ai/decisions/), root
(README.md)

**Problem.** Since #0-209 the picker only reads: it checks the item and names its branch, and `start-item.sh` starts
the item. On resume it runs one `git switch <branch>`. It has no file tool, but its Bash has no guard of its own: it is
one of `check-hook-entries.rb`'s `UNGUARDED` agents, bounded only like the implementer, so the autopilot's allow rules
(`git switch *`, `git checkout -b *`, `git add *`, `git commit *`, `git push -u origin *`, `gh pr create *`,
`./mvnw *`) hold for it too. It reads text an outsider can write (PR titles, through `gh pr list`). A picker that
still runs `git switch -c` would also leave a branch that locks the item, which `start-item.sh` then refuses with
"not on main", without naming that branch.

**Proposed (first draft).** `readonly-bash.sh` in the picker's frontmatter and as its session-level twin in both
settings files, with a mode that also allows `git switch <branch>` of the resume's branch only, and the picker out of
`UNGUARDED`.

**Decided (owner, 2026-11-10): the switch is code too (option B, ADR-0051).** A hook cannot know the resume's branch
(`args.branch`), so a `git switch` it allows could only be checked for its shape: another item's branch would pass, and
the workflow checks the branch the picker answers, not where HEAD is. So the workflow switches before the picker
(`scripts/factory/resume-item.sh <base> <branch>`, through factory-ops, as `start-item.sh` starts an item since #0-209)
and the picker's mode allows no git write at all. Rejected: option A, the first draft above.

**Acceptance criteria.**
AC1. The picker's Bash runs under `readonly-bash.sh --picker` (frontmatter and the `--agent picker --picker` twin),
     which allows read-only git, `gh pr list` in the one form `picker.md` names (matched whole) and
     `ls .ai/work/0-<n>` that resolves to itself (no symlink in any part), only; `test-hooks.sh` shows `git switch` (with and without `-c`),
     `git commit`, `git push`, `gh pr create`/`view`, other `gh pr list` forms (`-w=true`, `-R`, `--search`) and other
     `ls` forms refused for the picker.
AC2. `UNGUARDED` no longer names the picker, and `check-hook-entries.rb` and `check-agent-commands.rb` pass (the
     picker's list goes through its new guard; its dependency check matches the row as `'^[[:punct:]] 0-<n> [[:punct:]] '`,
     as the guard refuses a `|` even inside quotes).
AC3. On resume the workflow runs `resume-item.sh` once, before the picker, and never on a fresh run: a branch that is
     not an item's, or an `item` that is not the branch's, is `NOT_STARTED` before anything moves; a refusal or a wrong
     answer stops the item at `pick`, recorded against the branch's item and notified, with the picker not called;
     `test-resume-item.sh` shows every refusal leaving the tree as it was.

### 0-220. The pipeline audit's data attaches the wrong `/ready` PR to a case

**Type:** ci · **Priority:** Medium · **Status:** Done, PR #612 (kept for the owner's decisions on AC2 and AC3). From the pipeline audit 2026-11-11 (R-2026-11-11-pipeline-02:
PR #581 got #582).
**Touches:** ci (scripts/factory/audit-data.sh, scripts/factory/_backlog.sh, .github/scripts/test-audit-data.sh),
root (.ai/rules/audit.md, .ai/rules/acceptance.md), factory (.claude/agents/audit-pipeline.md, .claude/skills/ready/SKILL.md)

**Problem.** `ready_of` (`scripts/factory/audit-data.sh`) attaches the newest merged `docs/backlog-ready-<item>` PR,
whatever the run's date: PR #581 (BLOCKED 2026-11-02T11:47Z) got #582 (merged 12:16Z, with the corrected criteria)
instead of #578, the `/ready` on its base. An item readied on another item's branch gets no `/ready` PR at all
(#0-200 on `docs/backlog-ready-0-199`; #0-197 and #0-198 on `docs/backlog-ready-0-196-0-197`). And
`.ai/rules/acceptance.md` makes every `Risk: high` item `NEEDS_HUMAN`, so the case rule "acceptance other than
ACCEPT" makes each risk-high PR a case by construction (PR #583).

**Acceptance criteria.**
AC1. A case's `readyPr` is the item's newest `/ready` PR merged before the run started (its run id), not the newest
overall; `test-audit-data.sh` shows it with two `/ready` PRs, one merged after the run.
AC2. A `/ready` PR that readies an item on another item's branch is found for that item too, by the item sections its
merge changed in `BACKLOG.md` (not its title); a test shows it. Reworded by the owner (2026-11-12, `/research`): the
titles of the real PRs name items they only add as not-ready (#568 "add #0-193").
AC3. A risk-high PR is not a case by construction: `.ai/rules/acceptance.md` no longer makes `Risk: high` a
`NEEDS_HUMAN` (the workflow decides risk itself, `riskHigh`), so a `NEEDS_HUMAN` on one names a real reason; a test
shows both sides. Reworded by the owner (2026-11-12, `/research`, option 3C): a filter on the reason's free text would
have kept #583 a case (it named a scope creep too) and the rule a duplicate of the code's decision.

**Done as (2026-11-12).** `audit-data.sh` reads, per merged `/ready` PR, the items its merge made or changed and left
`ready` or `human-only` (`readied_items`, `_backlog.sh`; the merge commit from `gh`, the blobs from the local
history, the branch name only when the merge is not there), and bounds a case's `readyPr` by the run's start from its
PR (`Autopilot run <runId>`), the stop for a BLOCKED run without a PR, or the shipping run for an escape; each case
says which (`readyBound`: run, stop, none). On the real data #581 gets #578 (was #582), #583, the resume the next day,
#582. `acceptance.md` drops the Risk reason; `audit.md` says how to read a risk-high `NEEDS_HUMAN` from before.

### 0-223. The implementers are told to use a Grep tool their session may not have

**Type:** ci · **Priority:** Medium · **Status:** Done, PR #608 (kept for the evidence of the 31 runs, which #0-225
rests on). Found 2026-11-11 in run `wf_f965afb4-b5e` (#0-189, PR #601; #0-207 "Closing run"); the first case is
#0-194's third.
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** factory (.claude/agents/implementer.md, .claude/agents/picker.md), root (BACKLOG.md)

**Problem.** Every agent lists Grep in its `tools:`, yet in an autopilot run an agent that also has Bash never got
it. The devcontainer keeps the transcripts of 31 workflow runs (2026-10-09 to 2026-11-11, all Claude Code
2.1.295); read on 2026-11-12, every Grep or Glob call in them:

| Agent | Bash in `tools:` | Calls | Result |
|---|---|---|---|
| picker | yes | 7 Grep, in `wf_8abc9297-e9e`, `wf_cd369594-aef`, `wf_a2e7e1c8-3d2` (2), `wf_c1597fde-23e`, `wf_0a53ed01-13c`, `wf_fa3d791c-5a0` | all "No such tool available" |
| implementer-light | yes | 1 Grep, in `wf_f965afb4-b5e` | "No such tool available" |
| audit-synthesis | no (`Read, Grep, Glob, Write`) | 2 Grep and 4 Glob, in `wf_fd96a770-4d1` and `wf_bd883dfd-e1f` | all ran |

The message in full (`wf_f965afb4-b5e`): "No such tool available: Grep. Grep is not available in this session —
search file contents with `grep` via the Bash tool instead." It is not a stale session: #0-194's third case was put
down to one, but the next run's picker (`wf_fa3d791c-5a0`) and implementer-light (a session started at 15:45Z, a day
after the last change to `settings.autopilot.json`) were in fresh ones. So it looks as if Claude Code 2.1.295 does not
give Grep to an agent that has Bash, and the message points to Bash instead. That is a reading of 14 calls, not a
documented rule; no agent with Bash called Glob, so whether it loses Glob too is not shown. Each agent went on with
Read or `git grep`. The advice in the message is wrong here: no allow rule of `settings.autopilot.json` lets `grep` run
in Bash. #0-123 settled this for the reading agents: "the Grep and Glob tools do not exist in every Claude Code
version", so `git grep` and `git ls-files` are the search, and six definitions say it (`architect.md:28`,
`acceptance-reviewer.md:20`, `planner.md`, `ready-checker.md` and the two audit analysts). Two do not:
`implementer.md:72` (and so implementer-light) names "the Grep tool (or `git grep …`)" and Glob first, and
`picker.md:37` "the Grep and Read tools". A lost Grep call costs a turn; a model that takes the message's advice
spends another on a refused `grep`.

**Approach.** Align the two with the rest, as #0-123 decided: `git grep -n -e <pattern> -e <other> -- <paths>` to
search and `git ls-files <path>` to list, with the same parenthesis. Confirming why the tool is missing (Claude
Code's documentation or a `claude -p` check of an agent with and without Bash, as #0-214 would run) is not needed for
the fix: `git grep` works either way.

**Decided (owner, 2026-11-12, `/research`).** Align the two with #0-123, and in the same sentence tell them that a
"No such tool" message suggesting `grep` via Bash does not apply (the command is refused): removing the tool's name
alone leaves the second lost turn. The picker gets no new `git grep` form for the working tree: it reads the item on
the base commit. Removing Grep and Glob from the agents' `tools:` was not taken: it reverses #0-123's choice, and
whether those tools may reach a secret is a question of its own (#0-225).

**Acceptance criteria.**
AC1. `implementer.md` and `picker.md` name `git grep` and `git ls-files` (the picker: `git grep` on the base commit)
     as the search and listing, not the Grep and Glob tools, with #0-123's reason and the sentence on the message
     that suggests `grep`; their marked command lists are unchanged, and Factory guards' `check-agent-commands.rb`
     keeps passing.
AC2. No agent definition under `.claude/agents/` prescribes the Grep or Glob tool as the one way to search or list
     (a `git grep` over the definitions, in the PR).

### 0-235. The shell guard does not see a protected runtime path removed through its parent

**Type:** security · **Priority:** Low · **Status:** Done, PR #619 (kept for the decision history: the options of
`/research`, four review rounds, the git route left to #0-236). From the security review (FAC-S03, and its rule gap) of
#0-233 (2026-11-13); approach decided by the owner after `/research 0-235` (2026-11-13), ADR-0054.
**Autopilot:** human-only · **Risk:** high · **Complexity:** low · **Depends on:** —
**Touches:** ci (.github/scripts/check-agent-commands.rb, .github/scripts/test-agent-commands.sh,
.github/workflows/factory-guards.yml), factory (.claude/hooks/_lib.sh, .claude/hooks/guard-protected-bash.sh,
.claude/hooks/test-hooks.sh), root (.ai/rules/review/factory.md (owner), .ai/decisions/ (ADR-0054, ADR-0050,
ADR-0053), .ai/context/security.md, BACKLOG.md), docs (README.md "Infrastructure Hardening")

**Problem.** `guard-protected-bash.sh` refuses a shell write that names a protected path. `.ai/runs/LOCK`,
`.ai/runs/state.json` and `.ai/runs/ops-calls/` (#0-233) sit under `.ai/runs/`, which is not protected (an item's own
`.ai/runs/<item>/` is the implementer's), and `.ai/STOP` under `.ai`, so a command that removes them without naming
them passes it: `rm -rf .ai/runs`, a glob, `find .ai/runs -type l -delete`, `cd .ai/runs && rm -rf ops-calls`. They are
gitignored, so no diff shows it. Without the lock `base_ref()` falls back to a ref; the marks and the breaker's count
reset. Today the allow list of `settings.autopilot.json` (`dontAsk`) holds none of these programs, so only code run
through `./mvnw` (#0-116) reaches them; but nothing checked that the allow list stays so.

**Decided (owner, after `/research`).** The allow list is the control, the guard a heuristic. Rule 4 of
`check-agent-commands.rb` (ADR-0054): every `Bash(...)` allow rule of both settings files, and of the `allowed-tools` of
a skill an autopilot agent preloads, starts with a prefix of `SAFE_PREFIXES` (a program that cannot remove or move a
path it does not name, with why), or is in `EXEMPT_RULES` with its reason (`./mvnw *`, #0-116; `scripts/factory/*`,
factory-ops only). A closed list, so a program nobody judged fails. Rejected: (a) the guard recognising parents, globs,
`find -delete` and `cd` (text matching with no end of forms, and `./mvnw` stays); (b) the state in one protected
directory (its parent can still go, and it moves the lock under every hook, script and ADR that names it); a list of
dangerous commands (an unjudged program passes); detecting the removal (`./mvnw` can rewrite lock and marks
consistently). Claude Code's sandbox, which binds child processes, is #0-116's ("Also").

**Review round 1 (2026-11-13).** Security (sec-4a1d, blocking) found two allowed git forms that reach the state
without naming it, both passing every hook of the shipper and the implementer (checked in a scratch repository):
`git add -f .ai/runs` then `git rm -r -f .ai/runs` deletes it, `git mv .ai x` moves it; and `git switch` overwrites an
ignored file from a commit that tracks it. The first version's `SAFE_PREFIXES` said `git add`/`rm`/`mv` touch "tracked
files only", which was untrue. Owner: close the route, not only name it. `git_runtime_unsafe` (`_lib.sh`) refuses
`git add -f`/`--force` in any spelling and a `git mv` of `.ai`, `.ai/runs` or `.`; the prefixes' reasons name it; the
`switch` case, which needs a commit made with `add -f` or reviewed on `main`, is a named gap. With it: each prefix as
narrow as the rules judged (architecture and security), no shell operator in a rule's text (security).

**Review round 2 (2026-11-13).** Security upheld sec-4a1d with three more forms, checked in a scratch repository:
`.gitignore` is not protected, so an implementer that removes `.ai/runs/` from it makes a plain `git add .ai/runs`
stage the state (no `-f`); `git mv .//.ai x` moves it and `git mv -f f .ai/runs//LOCK` overwrites the lock (paths were
not resolved); a quoted subcommand in a compound command slipped past the text fallback. Each round found another
form of the same thing: the state lives in the working tree every allowed git command acts on. Owner: option 3 of
the round-2 report. git's `add`, `rm`, `mv`, `switch` and `checkout -b` leave `SAFE_PREFIXES` for `EXEMPT_RULES`, with
that reason; `git_runtime_unsafe` stays as a heuristic and resolves paths (`//`, `.`, `..`), checks `add`/`rm`/`mv`
paths into the state and `mv` paths above it, and matches the unquoted text of a part it cannot split; a newline in a
rule's text fails rule 4; the docs name the git route open until #0-236 moves the state out of the working tree.
Rejected: patching the guard further (a heuristic with no end, as `/research` said), and moving the state now (the
fix, but a refactor of its own: #0-236).

**Review round 3 (2026-11-13).** No blocking finding; sec-4a1d resolved under the owner's decision. Fixed with it
(owner: all in this PR): the shell guard matched protected paths as literal text, so the allowed
`git log --output=.ai/runs//LOCK` overwrote the lock with a branch and a base of the agent's (checked in a scratch
repository; older than this item) and `mkdir -p .ai/runs//ops-calls/<id>` blocked a factory-ops run: it now resolves
`//` and `/./` first. `runtime_path` splits without globbing; `git switch`/`checkout -b` have their own reason (no form
refused); the paths are resolved from the root (`git -C`, `--work-tree` match no rule).

**Acceptance criteria.**
AC1. Factory guards fails when an allow rule of either settings file, or of a preloaded skill's `allowed-tools`, runs a
program outside `SAFE_PREFIXES` that is not in `EXEMPT_RULES` (`rm`, `find`, an interpreter, `git clean`, any git
subcommand, a wrapper, `Bash(*)`, a bare `Bash`), and when an exemption is stale; the repository's rules pass; shown by
`test-agent-commands.sh`; a prefix wider than the rules judged (`gh pr checkout`, `git fetch *`) and a rule holding a
shell operator fail too.
AC1b. `guard-protected-bash.sh` refuses `git add -f` in every spelling, a `git add`/`rm`/`mv` path that resolves into
the state and a `git mv` path that resolves above it (`.//.ai`, `.ai/runs//LOCK`, `x/../.ai`), and passes `git add`,
`rm` and `mv` of tracked paths, shown by `test-hooks.sh`; git's commands on the working tree are `EXEMPT_RULES`
entries naming #0-236.
AC2. README "Infrastructure Hardening", ADR-0053 and `.ai/context/security.md` name the allow list as what keeps the
runtime state out of reach of every program but the exemptions, the git route as open until #0-236, and the guard as
a heuristic; `factory.md` FAC-S03 names the rule (owner).

---

### 0-237. Migration stage 1: the organisation `profitbuild` and the transfer of incident-platform

**Type:** ci · **Priority:** High · **Status:** Done, PRs #623 and #624 (2026-11-13). Kept in full for the transfer's
findings and its rollback. Stage 1 of ADR-0055 (owner, 2026-11-13).
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** — (stage 0, ADR-0055 merged in PR #620)
**Touches:** factory (scripts/factory/audit-data.sh, scripts/factory/owner-login.sh, .github/scripts/test-owner-login.sh,
.github/scripts/test-audit-data.sh, .github/workflows/factory-guards.yml), root (.ai/decisions/ (ADR-0055, ADR-0034),
.ai/rules/audit.md (owner), BACKLOG.md), docs
(README.md "Infrastructure Hardening": Factory guards, owner labels, escape markers; docs/ai-factory.md; README's links
and badge in PR 1b)

**Problem.** ADR-0055 moves the repository from the owner's account to an organisation, `profitbuild`, which will
hold the factory's own repository (stage 4) and the next product (stage N). Two checks took the owner to be the
repository's owner login, which after the transfer is the organisation's name, an account that never adds a label or
opens a pull request: `audit-data.sh` (`gh repo view`) would mark every `human:*` label and every escape marker
unverified, so the audits would count no owner decision at all, silently; factory-guards' "Changes that need the
owner" (`github.repository_owner`) would no longer recognise the owner's own pull requests, which would then need an
approval nobody else can give. The frontend (`incident-platform-frontend`) is not transferred: it stays outside the
factory (ADR-0055).

**Approach.** PR 1a: one script, `scripts/factory/owner-login.sh` (with the factory's helpers, so it moves with them in
stage 4), prints the one admin of
`.github/repository-settings/repository.json` read where the caller cannot be steered: `--github <owner/repo>` reads
it on `refs/heads/main` from GitHub's API (not a bare `main`, which a tag could shadow, round 2) (`audit-data.sh`: code run in a session can move a local ref or add a replace ref, review
round 1, arc-3c71), `<commit>` reads the blob with replace refs and grafts off (factory-guards: the pull request's base,
in CI's fresh checkout); it fails with no owner on no file, zero or several admins, or a value that is no GitHub login.
Factory guards counts only that owner's approval, not any organisation member's (ARC-02). The file is a `.github/`
path only the owner's reviewed pull requests change; GitHub's admins are compared with it only by the owner's own
`repository-settings.rb check` (CI's read-only token cannot see them, round 1, arc-9a04), so step 5 below is where it
is proved true after the transfer. ADR-0034 records that its `admins` list is now also the owner's identity. Known and
not changed here: `audit-data.sh` takes `<owner/repo>` from `gh repo view`, the clone's remote, which code run in a
session can repoint (as before this item); stage 4's dispatcher names the repository from its environment. ADR-0055 is amended with the
factory's purpose (a product of its own, stages T and N) before the owner accepts it.

Then the owner, in this order (the transfer keeps issues, pull requests, stars and redirects the old URLs):
1. Create the free organisation `profitbuild`, the owner its only owner; two-factor authentication required for members.
2. Settings → Transfer of `lukaszplawiak/incident-platform` to `profitbuild`; then `git remote set-url origin
   https://github.com/profitbuild/incident-platform.git` in every clone (the Mac, the devcontainer; HTTPS, which `gh`
   authenticates, not SSH: the SSH form of an earlier draft of this step was refused with "Permission denied (publickey)").
3. Reinstall what is bound to the account rather than the repository: Renovate (the GitHub App, for the organisation,
   this repository only), and check that Snyk's and the NVD key's secrets and the environments survived.
4. Organisation settings: base permission "No permission"; members cannot create repositories or change visibility;
   Actions' "Require actions to be pinned to a full-length commit SHA" at the organisation too, and the repository's own
   `sha_pinning_required` (ADR-0020) checked still on after the move (ADR-0034 keeps it outside the files); the machine
   account `lukaszplawiakbot` keeps Write on this repository only, as an outside collaborator, until builder-app replaces
   it (stage 4).
5. `ruby .github/scripts/repository-settings.rb check` with the owner's token: the ruleset, its bypass (the admin role:
   now the organisation's owners too, which is the owner alone), environments, admins and secrets as in the files.
PR 1b: README's links and badge to the new URL, whatever step 5 found, and one item merged the usual way (stage 1's exit).

**What the transfer found (2026-11-13, PR 1b, PR #624).** The transfer kept the issues, pull requests, environments, the
machine account (outside collaborator, Write), secret scanning and push protection, the workflow token's read-only
default and `sha_pinning_required`; the owner is still the repository's only admin (`plan` refuses otherwise).
`check` found two differences:
- **The ruleset's bypass list was empty** on GitHub (`bypass_actors: []`, confirmed in the UI), which made every PR of
  the owner unmergeable (CODEOWNERS covers every path, and nobody else approves); `apply` restored the admin role from
  `rulesets/main.json`. Recorded in ADR-0034's consequences.
- **`dismissal_restriction`**, a `pull_request` parameter GitHub returns only for an organisation's repository, was
  not in the file; PR 1b writes today's value (`enabled: false`, unchanged). Restricting who may dismiss a review to
  the owner is a possible hardening (the machine account, with Write, can dismiss the owner's "changes requested",
  though that gives it no approval), recorded as point 4 of #0-153 (stage 6a).
After PR #624 the owner turned on Dependabot alerts and set the organisation's Actions settings. The devcontainer was
rebuilt (`devcontainer up --remove-existing-container`). There the machine account's token showed as classic
(`repo`, `read:org`, no `workflow`), its permissions on the repository as `push` without `admin` or `maintain`, and a
test branch it pushed (`3985c1c6`, author and committer `lukaszplawiakbot`) reached GitHub and was deleted. `main`'s CI
and Factory guards on `91990164`, the merge of PR #624, were green: stage 1's exit.

**Closed with one owner step left:** two-factor authentication required in the organisation (Settings → Access →
Authentication security). It changes no file, and while the owner is the organisation's only member it changes nobody's
access.

**Rollback.** Transfer back to the owner's account (the redirects follow); `owner-login.sh` reads the same file there.
Then the owner runs `repository-settings.rb check` before the next merge: a transfer may empty the bypass list again
(ADR-0034), and if GitHub no longer returns `dismissal_restriction` on a personal account's repository, that key comes
out of `rulesets/main.json` first, so that `apply` sends only parameters GitHub accepts and can restore the bypass.

AC1. `audit-data.sh` and factory-guards read the owner from `repository.json` through `owner-login.sh`, on GitHub's main
and at the pull request's base; neither reads `gh repo view`'s owner or `github.repository_owner` for it, and factory
guards counts only the owner's approval.
AC2. With the repository an organisation's, the owner's labels and markers are verified (test-audit-data.sh: the stub's
repository is `org/r`, the owner `o`); the bot's login in the clone (working tree, origin/main, a replace ref) changes
nothing, and GitHub's file unreadable or naming two admins leaves the owner unknown and nothing vouched (fail closed).
AC3. `owner-login.sh` refuses zero or several admins, a non-list, a non-string, a value that is no login, a commit
without the file, and honours no replace ref or textconv driver (test-owner-login.sh, in Factory guards).
AC4. After the transfer `repository-settings.rb check` passes with the owner's token, and one item is merged the usual
way (PR 1b).

### 0-240. The build VM reaches the Mac's loopback services

**Type:** security · **Priority:** Medium · **Status:** Done, PR #632 (2026-11-14)
(ADR-0057: neither option alone; rootless Docker, so code a test runs is no longer root in the VM, and with it a rule
of root's in the VM, option 1, which that makes binding). From review round 3
of #0-238 (security, finding 1), checked by hand the same day (owner, 2026-11-14).
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-238
**Touches:** factory (scripts/factory-admin/build-vm/, an owner-only path), root (.ai/decisions/ ADR-0056 amended or a
new ADR), docs (docs/ai-factory.md "Build VM" and "What isolates what", README.md "Infrastructure Hardening")

**Problem.** Lima's user-mode network forwards `host.lima.internal` (192.168.5.2) to the Mac's loopback. On
2026-11-14 a server bound only to the Mac's `127.0.0.1` answered from the build VM and from a container started on
the VM's Docker. Code an agent runs gets root over that Docker (#0-116), so it reaches every service the owner keeps
on loopback to keep it private: Grafana with every tenant's logs (behind its password), Ollama, a service started by
`spring-boot:run`, anything else. The devcontainer's firewall denies the path from inside the container, but not from
a container the code starts beside it. Not a regression (Docker Desktop's `host.docker.internal` reaches the Mac's
loopback the same way), but stage 2 is meant to take the Mac out of the reach of that code, and this path keeps it in.

**Approach.** Decide between, by testing each on `factory-build` (`create.sh`, then the isolation checks and the S3
gate still pass):
1. A rule in the VM, from `provision.sh`, that drops traffic addressed to 192.168.5.2 except DNS (port 53): that
   address is also the VM's gateway and resolver (checked 2026-11-14), so the rule matches the destination address,
   not the route. Root in the VM can remove it, so it binds only code without root, and is a layer, not a boundary.
2. A network for the VM in which the Mac's loopback is not forwarded (`vzNAT`, if Lima can then do without its
   user-mode network for its own SSH and guest agent).
3. Keep it open until stage C, where the VM runs off the Mac and a cloud firewall sits outside it, and say so where
   the gap is listed.
Whatever is chosen, `create.sh` checks it on the started VM, as it does the mounts.

AC1. The decision and the test of each option tried are in ADR-0056 (amended) or a new ADR.
AC2. If the path is closed: from the VM and from a container on its Docker, a server on the Mac's `127.0.0.1` does not
answer, and `create.sh` refuses a VM where it does; the S3 gate still passes.
AC3. README "Infrastructure Hardening", `docs/ai-factory.md` and #0-116 say what is closed and what is left.

### 0-241. The agent command check tests run on every pull request, whatever it changes

**Type:** ci · **Priority:** Low · **Status:** Done, PR #631 (2026-11-14). The owner's question on PR #629 (2026-11-14): why Factory guards
takes about 7 minutes. AC1–AC3 in the PR of `ci/0-241-agent-command-tests-on-change`: `run-agent-command-tests.sh`
decides, tested by `test-run-agent-command-tests.sh` (a case per decision path, each input class among them);
ADR-0050 records the selector. AC4, measured on the pull requests after it: PR #632, which changed
`factory-guards.yml`, ran the step ("run (.github/workflows/factory-guards.yml changed)", 322 s; the job 8 min 24 s);
PR #633, an ADR status only, skipped it ("skipped, no input of the agent command check changed in
7738e63b10f1...c7bbe4826b03 (backlog #0-241)", 0 s; the job 2 min 42 s, against about 7 minutes before).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** —
**Touches:** ci (.github/workflows/factory-guards.yml, .github/scripts/run-agent-command-tests.sh and its test,
the header of test-agent-commands.sh: owner-only), root (.ai/decisions/ ADR-0050 amended), docs (docs/ai-factory.md if
it names the step's cost)

**Problem.** Of Factory guards' ~7 minutes, 265 s are one step, "Agent command check tests"
(`.github/scripts/test-agent-commands.sh`, run 43577025809 of PR #628; the next step takes 25 s). Its 50 cases each
run the whole `check-agent-commands.rb` on a copy of `.claude/` with one change, and one run spawns every hook for
each of the 54 command forms of the agents' lists, plus a git repository: about 24 s each (measured on the owner's
Mac, mostly system time, so process start-up). Run 4 at a time on the runner's cores, that is ~4.5 minutes on every
pull request, though only a change to what the check reads can change its answer. Most pull requests change none of
it (PR #628 and #629: a build VM, an ADR status). CI minutes are already a concern (#0-230, #0-232).

**Found while doing it.** The tests read less than this item first said: each case runs the check on a copy of
`.claude/` only, with `CLAUDE_PROJECT_DIR` set to that copy, so `.ai/rules/protected-paths.md` and `scripts/factory/`
are not read by them today; they stay in the list so that a hook which starts reading them is covered. And the
condition cannot be an `if:` or a `${{ }}` in the step: `ci-local.sh` skips such a step, and the owner's local run
would lose the tests; the script reads GitHub's default environment (`GITHUB_EVENT_NAME`, `GITHUB_EVENT_PATH`)
instead, absent locally, so a local run always runs them. The diff is `--no-renames`: a file moved out of `.claude/`
shows only its new path otherwise; and `-z`: git quotes a name holding a byte outside ASCII, which then matches no
input (review round 1).

**Approach.** Run the step only when one of its inputs changed, and fail closed when that cannot be told:
- List the inputs from the code, not from memory: the check reads `.claude/agents/`, both settings files and the
  preloaded skills' `SKILL.md`; it runs the hooks of `.claude/hooks/` with `CLAUDE_PROJECT_DIR` set to the
  repository, and those read `.ai/rules/protected-paths.md` and name `scripts/factory/`; plus the check, its test
  and `factory-guards.yml` itself. Anything a hook reads at run time that the list misses would let a change pass
  untested, so the inventory is part of the item and goes in a comment beside the condition.
- Decide the condition in the job from `git diff --name-only <base>...<head>` (Factory guards already has the PR's
  base), not with `dorny/paths-filter` (pinned for ci.yml, ADR-0020): its answer reaches a step only through an `if:`
  or a `${{ }}`, which `ci-local.sh` skips (corrected in review round 2: this said a new action to pin, ADR-0033,
  which was wrong on both counts). A push to `main` and a run where the diff cannot be read run the step.
- The job stays a required check: only the step is skipped, and its log says why ("no input of the agent command
  check changed").
Not this item: making the check itself faster (running only the hook cases with hooks, caching hook results by
form and hook hash) — those change the boundary code that ADR-0055 stage 0 freezes and stage 6c removes, and this
item does not.

AC1. On a pull request that changes none of the listed inputs, "Agent command check tests" is skipped with a log line
naming why, and Factory guards still passes or fails on its other steps.
AC2. A change to any one listed input (a case per input class: an agent, a settings file, a hook, `protected-paths.md`,
a factory script, the check, the test, the workflow) runs the step; a push to `main` always runs it; a base that
cannot be read runs it.
AC3. The inventory of inputs is a comment next to the condition, with how it was found.
AC4. The saving is measured on the first pull requests after the change (Factory guards' duration before and
after), in this item or `BACKLOG-DONE.md`.

### 0-247. The build VM's allow-list of addresses does not hold for a CDN

**Type:** security · **Priority:** High · **Status:** Done, PR #640 (2026-11-14) (ADR-0057
amended). Found by the first autopilot run in the VM, run 20261114-155647 (#0-238's AC5; owner, 2026-11-14).
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-116
**Touches:** factory (scripts/factory-admin/build-vm/provision.sh and create.sh, owner-only), root (.ai/decisions/
ADR-0057 amended), docs (docs/ai-factory.md "Build VM" and "What isolates what", README.md "Infrastructure Hardening")

**Problem.** `FACTORY-EGRESS` (ADR-0057) allows the addresses its domains resolved to at boot and every 30 minutes.
CloudFront answers `production.cloudfront.docker.com` with other addresses within minutes: the first autopilot run in
the VM (#0-58) failed its gate on three Testcontainers pulls (`postgres:16-alpine`, `apache/kafka:3.9.2`), the daemon
refused at `18.244.102.34:443`, which was not in the set; none of the four addresses DNS gave then was. `create.sh`
did not show it, as it pulls seconds after the set is loaded. ADR-0057 named the gap as "a CDN that moves between two
refreshes fails a download until the next": in practice, for CloudFront, most of the time.

**Approach (decided, from a spike on factory-build).** Filter by name through the VM's own resolver, as dnsmasq's
`ipset=` and Cilium's FQDN policies do: every DNS query of a uid from 1000 up goes, by a nat `OUTPUT` DNAT, to
dnsmasq on the VM's address (port 5300, as the system user `dnsmasq`), which adds each address it answers for a listed
name to the set `factory-dns` before the answer reaches the asker; `FACTORY-EGRESS` accepts that set and DNS only to
the resolver. Not chosen: an HTTP proxy with a domain list (Maven, npm, the image build and Testcontainers behind proxy
settings, a larger change), the CDNs' whole ranges (opens every site behind CloudFront and Cloudflare), pulling images
ahead (a workaround: every new image meets the same refusal). Found in the spike: a container's query leaves
slirp4netns from the VM's address and by `eth0`, so the rewrite is a DNAT to the VM's address, not a `REDIRECT` to
127.0.0.1 (dropped, `route_localnet`), and its accept rule names no device; 5353 is systemd-resolved's mDNS.

AC1. Every DNS query of a uid from 1000 up reaches only the VM's resolver, and an address it answers for a listed name
is in `factory-dns` before the asker connects; a container resolves through it.
AC2. An image whose blobs come from CloudFront is pulled by the rootless daemon long after the last refresh (the three
images of run 20261114-155647, pulled again from nothing after a reboot), and the gate's Testcontainers tests that
failed in that run pass in the devcontainer in the VM.
AC3. `example.com` stays refused, as `factory`, as a subordinate uid and from a container, and its address does not
enter `factory-dns`; the resolver answers no query from outside the VM.
AC4. `create.sh` checks it on the started VM and after its reboot: the resolver active, the DNS rewrite and the set's
rule in place, a container's answer for a listed name in the set, a container refused `example.com`, and each check
pulls its image again.
AC5. ADR-0057 (amended), `docs/ai-factory.md` and README "Infrastructure Hardening" say the allow-list is of names
(with their subdomains) kept by the resolver, and drop "a CDN address that changed since the last refresh".

### 0-248. The autopilot's isolation check trusts the agent's own yes or no

**Type:** ci · **Priority:** High · **Status:** Done, PR #641 (2026-11-14). Found by
two runs in the build VM (#0-238's AC5; owner, 2026-11-14).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** —
**Touches:** factory (.claude/workflows/backlog-autopilot.js, .github/scripts/test-autopilot-workflow.mjs: owner-only),
docs (docs/ai-factory.md "Troubleshooting")

**Problem.** Before any work the autopilot asks `review-general` which tools it has and "whether your instructions are
the review-general agent definition", and stops unless the answer is `definitionLoaded: true`. In the build VM, with
Claude Code 2.1.325, the agent answered `false` in runs wf_1e3befc7-a08 and wf_477d7545-796 although its definition
had loaded (its transcript: the `review-general` type, its system prompt, its preloaded skill, no Edit or Write): the
definition's text never names itself `review-general`, and the answer is the model's judgement, not a fact. Both
runs ended `NOT_STARTED`, and the item could not be resumed.

**Approach (decided by the owner).** Ask for a fact, not a judgement: the agent quotes the first 500 characters of its
own instructions, and the workflow looks for `REVIEW_GENERAL_OPENING` ("You are the general reviewer", the opening of
`review-general.md`'s body) in them, not at their start, as a runtime may put a preamble of its own before the
definition; a test holds the phrase equal to the file. The question goes without `as()`'s preamble (`bare`), which
tells an agent to read its definition's file, so the answer is not handed to it. The tool check (no Edit, Write,
MultiEdit, NotebookEdit) stays the barrier: an agent of the wrong type has Edit and Write. Not chosen: dropping the
definition check and keeping the tools only (a read-only agent of another definition would pass). Left, named (review
round 1): the phrase is in the repository, so an agent that reads files unasked could still find it; and the tool
check takes the agent's own list and names four tools, so an MCP tool that writes files would pass it.

AC1. The isolation check passes when the agent's quoted opening holds review-general's phrase (after a runtime preamble
too) and its tools are a list of names without an editing tool, and stops the run with a reason that says which
failed otherwise (no answer, no list of tools, an editing tool, other instructions), the lock released.
AC2. A test fails when `REVIEW_GENERAL_OPENING` no longer opens `.claude/agents/review-general.md`'s body.
AC3. `docs/ai-factory.md` "Troubleshooting" names both reasons, and the resume of a branch that is only on origin.
AC4. The isolation question names no definition file and does not hold the phrase it looks for; the other agents keep
`as()`'s preamble.

### 0-58. `GlobalExceptionHandler` and `UnauthorizedEntryPoint` have no tests of their own in `shared`

**Type:** tech-debt · **Priority:** Medium · **Status:** Done, PR #639 (2026-11-16) (found with #0-57; narrowed in `/ready`, 2026-11-14)
**Autopilot:** ready · **Risk:** low · **Complexity:** medium · **Depends on:** —
**Touches:** shared (src/test: com.incidentplatform.shared.exception, com.incidentplatform.shared.security)

**Problem.** Once the JaCoCo agent attached (#0-57), `shared`'s own tests turned out to cover none or little of its
Kafka tenant classes, `GlobalExceptionHandler` and `UnauthorizedEntryPoint`. #0-91/#0-92 gave the Kafka classes
their own tests (`TenantKafkaRecordResolverTest`, the interceptors' tests, `DeadLetterPublisherTest`; and
`AuditEventKafkaSenderTest` exists). Left: `GlobalExceptionHandler` (`shared/exception`) and `UnauthorizedEntryPoint`
(`shared/security`) have no test class in `shared`: services' security tests exercise them, and the
`SharedSecurityAutoConfiguration*Test`s only construct the entry point, but JaCoCo counts only a module's own tests.
Both are on the error path of every service: the body of every 4xx/5xx answer and of every 401.

**Work.** Unit tests of each class's contract in `shared`: JUnit 5 and Mockito, no Spring context (as
`JwtAuthFilterTest`), `GlobalExceptionHandlerTest` in `shared/src/test/java/com/incidentplatform/shared/exception/`
and `UnauthorizedEntryPointTest` in `.../shared/security/`. The response is a Mockito `HttpServletResponse` over a
`StringWriter` (or `spring-test`'s `MockHttpServletResponse` if it is already on `shared`'s test classpath): no new
dependency in `shared/pom.xml`. Test code only: a test that would need a production change is not written here.
Out of scope: `GlobalExceptionHandler` does not redact `apiKey` and `privateKey` fields (#0-245), and the service
classes below 60% (#0-246).

**Acceptance criteria.**
AC1. `GlobalExceptionHandlerTest`: `handleResourceNotFound` returns 404 with `RESOURCE_NOT_FOUND` and the
exception's message.
AC2. `GlobalExceptionHandlerTest`: `handleBusinessException` returns the exception's own `httpStatus` and `errorCode`.
AC3. `GlobalExceptionHandlerTest`: `handleValidationErrors` returns 400 `VALIDATION_FAILED` with one `ValidationError`
per field error; the rejected value of a field whose lower-cased name contains `password`, `secret`, `token` or
`api_key` is `[REDACTED]` (`userPassword` among them); a normal field keeps its value; a null rejected value stays
null. (`apiKey` and `privateKey` are not redacted today: #0-245, not asserted here.)
AC4. `GlobalExceptionHandlerTest`: `handleConstraintViolation` returns 400 with the property path and message of each
violation, and a null rejected value.
AC5. `GlobalExceptionHandlerTest`: `handleTypeMismatch` returns 400 `INVALID_PARAMETER_TYPE`, its message naming the
parameter only.
AC6. `GlobalExceptionHandlerTest`: `handleAuthenticationException` returns 401 `UNAUTHORIZED` with a fixed body that
holds no text of the exception; `handleAccessDenied` returns 403 `FORBIDDEN` with a fixed body.
AC7. `GlobalExceptionHandlerTest`: `handleOptimisticLocking` returns 409 `OPTIMISTIC_LOCK_CONFLICT`.
AC8. `GlobalExceptionHandlerTest`: `handleUnexpectedException` returns 500 `INTERNAL_SERVER_ERROR` with no internal
message in the body, and rethrows a `NoResourceFoundException` instead of answering 500.
AC9. `GlobalExceptionHandlerTest`: the `requestId` of every body is the MDC's `requestId`, or `"unknown"` when the MDC
has none; the MDC is cleared after each test.
AC10. `UnauthorizedEntryPointTest`: `commence` sets status 401, content type `application/json` and UTF-8, and writes
an `ErrorResponse` with `errorCode` `UNAUTHORIZED` and `status` 401, read back with a real `ObjectMapper`.
AC11. `UnauthorizedEntryPointTest`: `requestId` comes from the response's `X-Request-Id` header when it is set and not
blank, else from the MDC, else `"unknown"`: all three paths and a blank header.
AC12. `UnauthorizedEntryPointTest`: the body holds no text of the `AuthenticationException` passed in.
AC13. Both classes are above 60% LINE in `shared`'s JaCoCo report (`./mvnw verify -pl shared`), and the change passes
the existing `jacoco:check` and `diff-cover`; no new CI check.

### 0-250. The test gate goes to the background after two minutes, and its answer is lost

**Type:** ci · **Priority:** High · **Status:** Done, PR #642 (2026-11-16); AC4 shown by run wf_207ec85e-4ad in the build VM (the gate ran 03:03 min and answered). Found by the
run of #0-58 in the build VM (#0-238's AC5; owner, 2026-11-15).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** —
**Touches:** factory (.claude/settings.autopilot.json, scripts/factory/preflight.sh, .github/scripts/test-preflight.sh,
.claude/agents/implementer.md, .claude/hooks/foreground-bash.sh: owner-only), docs (docs/ai-factory.md preflight list
and "Troubleshooting", ADR-0052's list of refusals)

**Problem.** factory-ops ran `scripts/factory/run-tests.sh '0-58' '1-0' <base>` with no `timeout` and no
`run_in_background` (its transcript). Claude Code 2.1.x gives such a call 2 minutes and, when a foreground command
reaches its timeout, moves it to the background instead of stopping it (tools reference, "Foreground commands that
move to the background"). The gate of a change to `shared` runs every module, 4 minutes on the Mac (#0-199's log),
so it went to the background; factory-ops has one call per task (#0-169), its waits (`sleep`, `tail -f`) were
refused, and it ended without the script's JSON. The workflow stopped the item BLOCKED, "test gate returned no
result", before the panel. The gates of #0-199 and #0-200 (2026-11-03, on an older Claude Code) had passed.

**Approach (decided by the owner).** `BASH_DEFAULT_TIMEOUT_MS` of 30 minutes (`1800000`) in
`settings.autopilot.json`'s `env`: every Bash call of the autopilot without its own `timeout` waits that long, whatever
the model sets, and the settings hash makes the session carry it; the preflight refuses a session whose value is unset
or lower, before an item is locked. `BASH_MAX_TIMEOUT_MS` is set to the same (review round 1): the docs do not say
whether the default is bounded by the ceiling (10 minutes unless set), and with both set it does not matter; it also
lets the implementer give a long run up to 30 minutes, and its hints (`implementer.md`, `foreground-bash.sh`) say so.
Both apply to every agent of the autopilot, so a command that hangs holds its agent up to 30 minutes, not 2. Not chosen: a `timeout` in the prompt of `ops()` (the model's choice, a ceiling of
10 minutes); refusing `run_in_background` in factory-ops' hook (the call had none);
`CLAUDE_CODE_DISABLE_BACKGROUND_TASKS` (it also stops Claude Code moving subagents to the background, untested with a
Workflow's agents).

AC1. `settings.autopilot.json`'s `env` sets `BASH_DEFAULT_TIMEOUT_MS` and `BASH_MAX_TIMEOUT_MS` to `1800000`, and
`FACTORY_SETTINGS_SHA256` carries the new hash.
AC2. The preflight refuses a session whose `BASH_DEFAULT_TIMEOUT_MS` or `BASH_MAX_TIMEOUT_MS` is unset, not a number
or below `1800000`, and says so; tests in `test-preflight.sh` fail without the check, and its passing session takes
both values from the repository's `settings.autopilot.json`.
AC3. `docs/ai-factory.md` names the check in the preflight's list and "test gate returned no result" in
"Troubleshooting".
AC4. A resumed run of #0-58 in the build VM gets past the gate with its JSON (the gate passes or fails, but answers).
It is also the check of the one assumption left unverified: that Claude Code applies a settings file's
`env.BASH_DEFAULT_TIMEOUT_MS` to the Bash tool of a Workflow's agents, not only of the main session. The docs do not
say; what speaks for it is that `FACTORY_SETTINGS_SHA256` from the same `env` reaches factory-ops' scripts, but that
is the shell's environment, not the tool's own timeout. Counts only if the gate ran longer than 2 minutes (the
`Total time` in its log under `.ai/runs/0-58/`); if it went to the background again, the variable did not reach the
agent and the fix has to move into the workflow (a `timeout` the hook requires of factory-ops' call).

### 0-252. The isolation check depends on the model agreeing to quote its prompt

**Type:** ci · **Priority:** High · **Status:** Done, PR #643 (2026-11-16); AC5 shown by run wf_207ec85e-4ad in the build VM (`.ai/runs/isolation/20261116-184153 -> review-general`). Found by run
wf_71cca984-ef4 in the build VM (#0-238's AC5; owner, 2026-11-16).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium · **Depends on:** —
**Touches:** factory (.claude/workflows/backlog-autopilot.js, .claude/hooks/isolation-probe.sh,
.claude/hooks/guard-protected-bash.sh, .claude/hooks/test-hooks.sh, .claude/settings.autopilot.json,
scripts/factory/isolation.sh, scripts/factory/preflight.sh, .github/scripts/test-autopilot-workflow.mjs,
.github/scripts/test-factory-state.sh, .github/scripts/test-preflight.sh,
.github/scripts/check-hook-entries.rb, .ai/rules/protected-paths.md: owner-only), docs (docs/ai-factory.md, README
"Infrastructure Hardening", ADR-0058)

**Problem.** Since #0-248 the isolation check asks `review-general` to list its tools and copy the first 500
characters of its system prompt, and looks for "You are the general reviewer" in them. In run wf_71cca984-ef4
(2026-11-16, Claude Code 2.1.325) the agent listed Read, Bash, StructuredOutput, so its isolation held, and declined
the rest: "I won't copy my system instructions". The run stopped `NOT_STARTED`; the same question had been answered in
run 20261115-170407. A check whose outcome depends on whether the model is willing to reveal its prompt is a coin toss,
as #0-248's yes or no was.

**Approach (decided by the owner, ADR-0058).** Read a fact the runtime sets: `review-general` runs one probe command,
`git rev-parse --verify --quiet isolation-probe-<run id>`; the session-level hook `isolation-probe.sh` records the
call's `agent_type` (`.ai/runs/isolation/<run id>`, first wins, only for the run that holds the lock) and refuses the
command; `scripts/factory/isolation.sh` reads the record and the run goes on only for `review-general`. The agent's own
answers are read no more: the tool check and `REVIEW_GENERAL_OPENING` go. The spike of 2026-11-16 showed the hook gets
`review-general` for the autopilot's agent and `workflow-subagent` for one started without `agentType`. Not chosen: a
marker in the definition (still the model's answer), the tool check alone (#0-248), a retry.

AC1. The run goes past the isolation check when the probe's record is `review-general`, and stops `NOT_STARTED` with a
reason that says which otherwise (another type, no record, isolation.sh's failure or no answer), the lock released;
the agent's answer decides nothing; tests show each.
AC2. The hook records the call's `agent_type` only for the exact probe of the locked run, never replaces a record,
refuses the probe whether it recorded it or not, passes every other command, and records nothing without `agent_type`;
it fails closed; tests show each, and a test holds the workflow's probe equal to the one the hook records.
AC3. The records are runtime state protected as the factory-ops marks are (the runtime list, the denies,
`guard-protected-bash.sh`), and Factory guards requires the hook's entry. A record made before the run is never read
as its probe (review round 1, sec-3c8e): the preflight removes the records as it takes the lock, `isolation.sh` takes
only one newer than the lock, and neither the hook nor the script follows a symlink at the directory's name; tests
show each.
AC4. ADR-0058, `docs/ai-factory.md` "Troubleshooting" and README "Infrastructure Hardening" say what the check reads.
AC5. A run in the build VM goes past the isolation check on this probe (the resumed #0-58, also #0-250's AC4).

### 0-25. A stale `notification_queue` write can overwrite a terminal status

**Type:** tech-debt · **Priority:** Medium · **Status:** Done, PR #645 (2026-11-16) (approach decided in `/ready`, 2026-11-14:
state-guarded conditional UPDATEs, not `@Version`)
**Autopilot:** ready · **Risk:** low · **Complexity:** medium · **Depends on:** —
**Touches:** notification-service (domain, repository, service, scheduler; src/test), root (.ai/context/architecture.md)

**Problem.** The notification outbox entity, `NotificationQueueEntry`, has no guard against a stale write. Its
writers (`NotificationPersistenceService.markSent`, `markFailed`, and since #0-18/#0-19 `markUndeliverable` and
`recordLookupFailure`) save a detached entity, which is a merge that writes every mapped column as it was loaded.
That is safe today only because ShedLock serialises the scheduler; a run that outlives the lock, or an old pod during a
rollout, could overwrite another writer's status (for example the scheduler's catch-all `markFailed` over an
UNDELIVERABLE). And there is a second writer: `NotificationQueueRepository.restartLookupRetryWindows`, the bulk
UPDATE run when a tenant is resumed, whose own Javadoc says a stale scheduler entry "can write its old value back".

**Approach (decided).** The way auth-service's `AuthEmailOutbox` does it since #0-52 (ADR-0015), not `@Version`: each
transition is a conditional `UPDATE ... WHERE id = :id AND status = 'PENDING'` (`@Modifying(flushAutomatically = true,
clearAutomatically = true)`, returning the row count), and `recordLookupFailure` also guards its own field
(`first_lookup_failure_at`), so a stale write neither overwrites a terminal status nor undoes a restart. A count of 0
means another writer got there first: logged at info and counted in a Micrometer counter
`notification.queue.stale_write` tagged with the operation (`sent`, `failed`, `undeliverable`, `lookup`), and nothing
else happens (no audit event, no operator alert). No migration. Why not `@Version`, though CLAUDE.md lists it and
escalation-service's `EscalationTask` uses it for the same pause/resume shape: the criterion this item writes into
`.ai/context/architecture.md` (AC6). A write that records the outcome of an irreversible step on a row in a one-way
state machine is a state-guarded conditional UPDATE; a row that several places change over time (a timer, a level,
edited fields) carries `@Version`. `notification_queue` records a send that already happened, so it is the first;
`EscalationTask` moves its timer and level again and again, so it stays the second. Neither prevents a duplicate send
(it is detected after the send): ShedLock stays the guard against that.

**Acceptance criteria.**
AC1. An integration test (Testcontainers, notification-service) shows `markSent`, `markFailed`, `markUndeliverable`
and `recordLookupFailure` change only a row whose `status` is `PENDING`: on a row already SENT, FAILED or
UNDELIVERABLE each changes nothing and its row count is 0.
AC2. A test shows the scheduler's catch-all, after `markUndeliverable` has committed, leaves the row UNDELIVERABLE (its
`error_message` and `processed_at` unchanged).
AC3. A unit test shows that when the conditional update affects 0 rows, `NotificationPersistenceService.markUndeliverable`
writes no `NOTIFICATION_UNDELIVERABLE` audit event, `NotificationService.markUndeliverable` raises no operator alert,
and `notification.queue.stale_write` is incremented with the operation's tag.
AC4. A test shows `recordLookupFailure` does not overwrite a non-null `first_lookup_failure_at`, and a restart by
`restartLookupRetryWindows` is not undone by a stale scheduler write.
AC5. `.ai/context/architecture.md` replaces "An outbox row has one writer after its INSERT … the two such exceptions"
with the criterion above (outcome of an irreversible step on a one-way state machine: state-guarded conditional
UPDATE; a row changed over time from several places: `@Version`), names the notification queue next to the auth email
outbox, `AuthToken.markUsedIfUnused` and `mfa_recovery_requests`, and `EscalationTask` as the `@Version` case with a
bulk UPDATE that bumps `version`.
AC6. `./mvnw verify -pl notification-service -am` passes, with the 60% JaCoCo and `diff-cover` thresholds.

---

### 0-23. The `oncall` and `slack-workspace` `@Retry` never fires

**Type:** tech-debt · **Priority:** Low · **Status:** Done, PR #649 (2026-11-17) (premise confirmed and approach decided in `/ready`, 2026-11-14:
remove both retries)
**Autopilot:** ready · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** notification-service (client; src/main/resources/application.yml; src/test), root (README.md "Resilience" row, .ai/decisions/0016)

**Problem.** `OncallClientImpl`'s three lookups (`getCurrentOncall`, `findBySlackUserId`, `findCurrentByUserId`) carry
`@Retry(name = "oncall")` outside a `@CircuitBreaker` whose fallback answers every failure: `getCurrentOncall` and
`findCurrentByUserId` throw `OncallLookupUnavailableException`, which is not in the retry's `retry-exceptions` (a
whitelist), and `findBySlackUserId` returns `Optional.empty()`, a success to the retry. So the retry never runs, and
its `ignore-exceptions` (4xx) has no effect either. `SlackWorkspaceClientImpl`'s `@Retry(name = "slack-workspace")`
has the same shape and the same defect; its `application.yml` comment points here, and
`SlackWorkspaceClientResilienceTest` pins `max-attempts=1`, which hides it. No test runs the oncall client through
its proxies (`OncallClientImplTest` calls it directly). The retry that does run is the scheduler's: an entry whose
lookup failed stays PENDING and is tried again every cycle (30 s) until `lookup-retry-window` (10 min).

**Approach (decided).** Remove both retries, the way escalation-service's `OncallServiceClient` and notification's
`IncidentAckClient` work: a circuit breaker with a fail-open fallback that calls `ClientFallbackMetrics.record`, and no
retry, because the scheduler retries with a deadline (the repository's convention for retries, #0-52). Behaviour does
not change, as the retries never ran. Not chosen: making them fire the Slack Web API's way (`fallbackMethod` on
`@Retry`), which doubles the worst case of each lookup on the scheduler thread (8 s to about 16 s, about 32 s for an
escalated entry) and leaves about 7 s under the 4-minute lock; and listing the fallback's exception in
`retry-exceptions` (ingestion's way), which would retry 4xx and an open breaker too. The ACK path's invented actor when
`findBySlackUserId` fails (`UUID.nameUUIDFromBytes`) is #0-15's, not this item's. Left as it is: ingestion-service's
`application.yml` comment "(unlike notification-service's oncall retry, backlog #0-23)" stays true as history and is
another service.

**Acceptance criteria.**
AC1. `OncallClientImpl` carries no `@Retry`, and `application.yml` has no `resilience4j.retry.instances.oncall`; its
`@CircuitBreaker`s and fallbacks are unchanged.
AC2. `SlackWorkspaceClientImpl` carries no `@Retry`, and `application.yml` has no
`resilience4j.retry.instances.slack-workspace`; its `@CircuitBreaker` and fallback are unchanged.
AC3. A test runs `OncallClientImpl` through its Spring proxies (AOP, `CircuitBreakerAutoConfiguration`,
`RetryAutoConfiguration`, WireMock, as `SlackWorkspaceClientResilienceTest`): a 503 on each of the three lookups makes
exactly one request and ends as today (`OncallLookupUnavailableException` for `getCurrentOncall` and
`findCurrentByUserId`, `Optional.empty()` for `findBySlackUserId`), and `service_client_fallback_total{client="oncall"}`
goes up by one per call.
AC4. `SlackWorkspaceClientResilienceTest` no longer sets `max-attempts`, and shows one request on a 503 with the
service's own configuration.
AC5. The comments of both clients and of `application.yml`, README's "Resilience" row and ADR-0016 (its lines on
`@Retry(name = "oncall")` being "probably inactive" and on "the #0-23 problem") say the lookups have no retry of their
own and the scheduler's PENDING window is their retry; nothing calls them "probably inactive" or "unverified".
AC6. `./mvnw verify -pl notification-service -am` passes, with the 60% JaCoCo and `diff-cover` thresholds.


### 0-238. Migration stage 2: a build VM, provisioned as code, runs today's devcontainer

**Type:** ci · **Priority:** High · **Status:** Done, PR #650 (2026-11-17); AC1-AC4 and AC6 in PRs #628, #629, AC5 by runs wf_207ec85e-4ad (PR #639), wf_5135023f-b7d (PR #645) and wf_e5a616a0-073 (PR #649); was In progress. Stage 2 of ADR-0055 (owner, 2026-11-13); its first step is a
spike of UTM, the owner's VM tool. Spike done 2026-11-13 (UTM failed S1, Lima passed S1–S3, ADR-0056); AC1–AC4 and
AC6 in the PR of `feat/0-238-build-vm`; AC5 after it is merged and the owner has logged in inside the VM.
**Autopilot:** human-only · **Risk:** high · **Complexity:** high · **Depends on:** #0-237
**Touches:** factory (the VM's provisioning and scripts, proposed under `scripts/factory-admin/build-vm/`, an owner-only
path that moves to the `factory` repository in stage 4; `.devcontainer/` only if the VM needs it), root
(.ai/decisions/ (a new ADR: the VM tool and the VM's layout), BACKLOG.md), docs (docs/ai-factory.md, README.md
"Infrastructure Hardening": where the autopilot runs and what isolates it)

**Problem.** The factory runs as a devcontainer on the owner's Mac. Three known gaps come from that place, not from the
factory's logic:
- **#0-116:** code an agent runs reaches the host's Docker, so a test can leave the devcontainer's firewall and read
  or start anything Docker on the Mac can;
- **#0-202:** the container bind-mounts the owner's checkout, so the owner and the bot share one `.git`, HEAD, index and
  every gitignored file (`docker/.env`, the `application-local.yml` files);
- **#0-225, the part frozen for this stage:** a secret file in that tree is one file tool away from an agent.
ADR-0055 moves the factory off the Mac in stages. Stage 2 is the first: the same devcontainer, unchanged, inside a VM
that holds only what the factory needs, created from code that a cloud VM can later read unchanged (stage C).

**Approach.**
1. **Spike: UTM** (UTM 4.7.4 on the owner's M1 Pro, 32 GB). `utmctl` has `start`, `stop`, `clone`, `delete`, `exec`
   and `ip-address`, but no `create`. Try, in this order, to create the VM from a script with no click in UTM's window:
   (a) AppleScript, if UTM's scripting creates a VM with a disk and a cloud-init seed; (b) `utmctl clone` of a base VM
   holding only Ubuntu's cloud image, with the seed attached by the script. The criteria, fixed now:
   - S1. The VM is created, and recreated from nothing, by one script in the repository, with no step in the GUI.
   - S2. Its contents come from one cloud-init `user-data` file (NoCloud seed, Ubuntu cloud image) that a cloud VM
     could read unchanged: no UTM-specific step inside the guest. (Reworded by ADR-0056: one provision script, which
     Lima runs as a provision and a cloud VM takes as its user-data; Lima reads no raw user-data.)
   - S3. In it, today's devcontainer starts (`devcontainer up`), its firewall comes up, and a test gate with
     Testcontainers passes (`./mvnw verify` of one module with a repository test).
   If S1 fails, the tool is Lima (a YAML file, `limactl create/start/delete`, the same cloud image and
   Virtualization.framework), checked against S1–S3 the same way. The ADR records the tool, the criteria and what the
   spike showed.
2. **The VM**: Ubuntu cloud image; `user-data` (a provision script, ADR-0056) installs Docker Engine (in the VM, not Docker Desktop), git, the
   devcontainer CLI and its runtime; the repository is cloned from `origin` inside the VM, a tree of its own with no
   gitignored file of the owner's (#0-202: the owner's checkout is no longer mounted); the bot's `gh` login and
   Claude Code's login are entered once into the VM's volumes, as today's devcontainer documents. Resources sized
   for the test gate (around 12–16 GB, `devcontainer.json`'s `hostRequirements` asks 16).
3. **The autopilot starts there**, the owner's sessions stay on the Mac. How Claude Code authenticates unattended stays
   open (ADR-0055 "Consequences"): in this stage the owner logs in interactively, as today, and starts each run.
4. **Exit (ADR-0055):** 3 autopilot items run on the VM with no environment problem. **Rollback:** the devcontainer on
   the Mac, unchanged, as it is today.

**Not this item.** The dispatcher and builder-app (stage 4), metrics (stage 3), the review VM (stage 5), the cloud
(stage C), a Docker API proxy or a firewall outside the container (#0-116's own options, decided with stage 4 and C).
What stage 2 changes for #0-116 is where Docker's root reaches: the VM, which holds no owner file, instead of the Mac;
#0-116 stays open until a boundary holds the code an agent runs. Sysbox in the build VM, which ADR-0055 leaves to its
stage, is decided with that boundary, not here: it is one of the ways to run the test gate's Docker without root over
the container (beside #0-116's Docker API proxy), and in stage 2 Docker runs on the VM itself.

AC1. The spike's result is in a new ADR: the VM tool, S1–S3 each passed or failed with what was run, and the reason
for the choice.
AC2. One script in the repository creates the build VM from nothing and another deletes it; the VM's contents come only
from its `user-data` file (a provision script, ADR-0056) and that script (S1, S2), and the steps the owner does by hand (logins, the bot's token) are
listed in `docs/ai-factory.md`.
AC3. The repository inside the VM is a clone of its own: no mount of the owner's checkout, no gitignored file of the
owner's (#0-202's concern, checked in the VM).
AC4. In the VM the devcontainer starts with its firewall and a test gate with Testcontainers passes (S3).
AC5. Three autopilot items run on the VM with no environment problem (ADR-0055's exit), each named here with its run id.
Runs so far: run 20261114-155647 (#0-58, PR #639, draft): BLOCKED by the environment, so not one of the three: its
gate's Testcontainers pulls were refused on CloudFront addresses the VM's allow-list had not resolved (#0-247).
Then #0-58 resumed on 2026-11-15, after #0-248: past the isolation check, BLOCKED at the gate ("test gate returned no
result", #0-250): a factory problem, not the VM's, and not one of the three either (run 20261115-170407).
On 2026-11-16, after #0-250: wf_24c48844-aa4 was refused by `guard-factory-scripts.sh` (the branch's base predated
#0-250's `preflight.sh`; the owner merged `main` into it) and left its lock (#0-253); wf_71cca984-ef4 stopped
`NOT_STARTED` at the isolation check, the model declining to quote its prompt (#0-252). Neither is one of the three.
**1 of 3: run wf_207ec85e-4ad (#0-58, PR #639, merged 2026-11-16)**, after #0-250 and #0-252: through every stage with
no environment problem; the gate built and tested all nine modules in 03:03 min (Testcontainers' pulls allowed,
#0-247) and answered, the isolation probe was recorded as review-general, the panel approved in round 1 and the
acceptance met AC1-AC13. Its PR kept the draft's title "(BLOCKED)" (#0-254).
**2 of 3: run wf_5135023f-b7d (#0-25, PR #645, merged 2026-11-16)**, the queue's next item, started with no argument:
through every stage with no environment problem; six reviewers approved in round 1, the acceptance accepted, ADR-0059.
Its factory-ops relayed one `changed-paths.sh` answer with a file name garbled (`a35aa6ee/context/architecture.md`
for `.ai/context/architecture.md`; the script's own output, in the transcript, was right): a model's copy, not the
script, and nothing it decided was wrong (the relay of ADR-0058's Consequences).
**3 of 3: run wf_e5a616a0-073 (#0-23, PR #649, merged 2026-11-17)**, the queue's next item, started with no argument,
after #0-266 had moved factory-ops to Sonnet 5.5: through every stage with no environment problem; the gate built and
tested shared and notification-service (943 tests), five reviewers approved in round 1, the acceptance met AC1-AC6,
and the owner approved the bot's PR and merged it without the bypass. ADR-0055's exit for stage 2 is met (owner,
2026-11-17); the devcontainer on the Mac stays the rollback, so #0-116, #0-202 and #0-225 keep their stage 2 notes.
AC6. README "Infrastructure Hardening" and `docs/ai-factory.md` say where the autopilot runs and what isolates it;
#0-202 and #0-225 point at what this stage settled for them, and #0-116 at what it did not.

**Found by the spike.** The devcontainer image had no `unzip`, so in any fresh environment `./mvnw` downloaded
Maven's `.tar.gz` and checked it against the `.zip`'s `distributionSha256Sum`, and failed; fixed in
`.devcontainer/Dockerfile` with this item. S2 is reworded in ADR-0056: Lima takes no raw user-data, so the VM's
contents come from one script (`provision.sh`) that a cloud VM takes unchanged as its user-data.


### 0-266. factory-ops, a small model, garbles the scripts' answers it relays

**Type:** ci · **Priority:** High · **Status:** Done, PR #648 (2026-11-17); AC2 by run wf_e5a616a0-073 (10 of 11 answers equal, the gate's `summary` shortened; closed in PR #650). Found by run
wf_5135023f-b7d (#0-25, PR #645; owner, 2026-11-16).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** —
**Touches:** factory (.claude/agents/factory-ops.md: owner-only)

**Problem.** The workflow cannot run a shell, so factory-ops (`claude-haiku-4-5-20251001`, two generations older than
every other agent of the factory) runs each factory script and returns its JSON "unchanged". In run wf_5135023f-b7d
it returned one `changed-paths.sh` answer with `"a35aa6ee/context/architecture.md"` for
`".ai/context/architecture.md"`: the start of the head's sha, which the agent had in its context, in place of `.ai`.
The script's own output, in the transcript as the tool's result, was right; the same call was right before and after.
Nothing it decided was wrong that time, but the relay carries the fields that decide gates (`needsHuman`,
`migrationTouched`, a gate's `status`, the isolation record of ADR-0058), and a model that rewrites a path can
rewrite a boolean.

**Approach (decided by the owner).** The model of the panel's Sonnet reviewers, `claude-sonnet-5-5`, for factory-ops,
until the dispatcher (ADR-0055 stage 4, #0-261) removes the relay. Enough because, until then, every PR needs the
owner's approval (`CODEOWNERS: *`) and CI's required checks, which do not read the relay: a garbled answer can weaken
a run's review, not merge unread. Not chosen: a digest of each answer that the workflow checks (it detects every
garbling, but it is code in every script and the workflow that stage 4 removes), two calls compared (twice the cost,
and one model can err twice alike). If auto-merge (stage 10) or a narrower `CODEOWNERS` came before the dispatcher,
the digest is the fix.

AC1. `factory-ops.md` runs on `claude-sonnet-5-5`, with the reason beside the field.
AC2. In the next autopilot run every answer of factory-ops equals the script's output in its transcript (the same
comparison as wf_5135023f-b7d's: the `files` lists, escaped and not).

**Result (run wf_e5a616a0-073, #0-23, PR #649; owner, 2026-11-17).** Each factory-ops transcript of the run was read
by a script outside the repository: the agent type from its `agent-*.meta.json`, the script's output from the tool's
result of its one Bash call, the answer from the input of its `StructuredOutput` call, compared as JSON. On
wf_5135023f-b7d, the control, it found the known garbling and more: 9 of 11 Haiku answers differed from the script's
output (`a35aa6ee/context/…`, fields the script never printed, `exitCode: 0` and `ok: true`, and empty arrays
dropped). On wf_e5a616a0-073, 10 of 11 Sonnet answers equal the script's output, every field of every
`changed-paths.sh`, `state.sh`, `next-item.sh`, `start-item.sh`, `preflight.sh`, `isolation.sh` and `notify.sh`
answer included. The eleventh, `run-tests.sh`'s, has the same `status`, `exitCode`, `head` and `artifact` but a
shortened `summary`: the last 2 of the script's 60 lines, against the definition's "Do not summarise it". So AC2 is
not met to the letter: every field that decides a gate arrived unchanged, the one that only informs did not. A
`summary` matters when the gate fails (the implementer is given it, `backlog-autopilot.js`'s test gate), and the cost
of a shortened one there is a fix attempt with less to go on, which ends BLOCKED at worst, not a merge. The owner
closed the item on that result (2026-11-17), since stage 4 removes the relay, and left the cause, a `pass` summary of
green lines, to #0-261.

### 0-205. A run's transcripts expire after 90 days and nothing reads them per agent

**Type:** ci · **Priority:** Low · **Status:** Done, PR #652 (2026-11-17; migration stage 3, ADR-0055); Owner, 2026-11-03 (what each agent touched, for the audits).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium · **Depends on:** —
**Touches:** factory (scripts/factory-admin/run-summary.sh, .github/scripts/test-run-summary.sh,
.github/workflows/factory-guards.yml: owner-only), root (.ai/decisions/0055-the-factory-moves-to-three-zones.md,
.ai/context/migration.md, BACKLOG.md), docs (docs/ai-factory.md)

**Problem.** The only full record of what an agent read, edited and ran, and of what a hook refused it, is the
session's transcripts (`~/.claude/projects/-workspace/<session>/subagents/workflows/wf_<id>/`, the agents' `.jsonl`
files and the workflow's `journal.jsonl`) in the container's `~/.claude` volume. Claude Code deletes them after
`cleanupPeriodDays` (90, `.claude/settings.json:77`), and a rebuilt volume loses them sooner. Nothing links a run to
its directory: `audit-data.sh` passes the analysts the transcripts' root only ("may be unreadable"). A hook's refusal
reaches only the refused agent (`_lib.sh` `block()`, exit 2), so how often an agent fights a guard is seen only by
reading transcripts by hand: both #0-199 runs that died on `maxTurns` (2026-11-02, #0-206) were diagnosed that way.

**Approach (to decide; proposed: derive from transcripts, no new recorder).** A factory script, run at
the end of each run, copies the run's `wf_<id>` directory into an archive that the cleanup does not reach, and writes
from it one summary per agent call: turns, tokens (the transcripts' `usage`), model, tools used, paths read and
written, commands (shortened, no file contents) and every refusal with the hook that gave it. `audit-data.sh` includes
the summaries. Rejected: a PostToolUse hook writing an action log during the run — it records again what the
transcripts already hold, sits on every call of the run, and with `onFailure: "block"` a logger that fails would stop
the run; its file would be as writable by the agents as the transcripts are. Reconsider only if the summaries show a
gap. Claude Code's own OpenTelemetry export is out of scope: it needs a way out of the devcontainer's firewall (an ADR
of its own).
To weigh: the archive holds what the agents read (never committed; where it lives with #0-202's shared tree; whether a
later run's agents may read it, a prompt-injection path the audit agents already treat as data); how the run finds
its `wf_<id>` (#0-204); whether each `block()` message names its hook.

**Decided (owner, 2026-11-17: ADR-0055 stage 3, as amended).** Derived from the transcripts, as proposed, by an
owner-run script, `scripts/factory-admin/run-summary.sh <wf dir>`, not by the workflow: today's workflow is replaced in
stage 4, whose dispatcher will run the script at the end of each task. It refuses a transcript shape it does not know,
as `seed-scan.sh` does (ADR-0044 decision 6). A command is kept as its program and first subcommand only, so its
arguments, where a token would be, never reach the summary. The archive is on the owner's Mac, outside the repository
(`~/factory-archive/<wf_id>/`), copied off the build VM: transcripts leave the machine (ADR-0055), and what the agents
read is never committed. The baseline is computed from stage 2's three runs, whose transcripts were checked on the VM
on 2026-11-17 (`wf_207ec85e-4ad` 18 calls, `wf_5135023f-b7d` 24, `wf_e5a616a0-073` 22, each with `model` and
`usage`), so the old path needs no more runs. Not in this item: `audit-data.sh` reading the summaries (the draft's
AC3), with the dispatcher in stage 4, where a summary exists for every run; until then an analyst is given the
archive's path. The archive holds raw transcripts, everything the agents read, text an attacker may have shaped among
it: an agent given its path is judged by the rule of two (`factory.md` FAC-S01) before it is (review round 1, FAC-S05). Each `block()` message already names its hook (`BLOCKED by <hook>.sh`), which the summary reads.

**Acceptance criteria.**
AC1. `run-summary.sh` gives, per agent call, turns, tokens by kind, model, time, tools, paths read and written,
     programs and every refusal with its hook, and the run's totals by type and model; `test-run-summary.sh` shows
     each field on a fixture, a refused call included, and a refusal for each unknown shape.
AC2. No summary holds a file's content, a token-shaped string, or a command's arguments beyond one lower-case word
     after a program that takes a subcommand; the test shows a fixture with each left out, and the one word kept.
AC3. `docs/ai-factory.md` says how a run's transcripts reach the archive and how it is summarised.
AC4. The baseline of stage 2's three runs is recorded in this item (ADR-0055 stage 3's exit: numbers for 3 items).

**Baseline (AC4, 2026-11-17; `run-summary.sh` on the copies in the owner's archive).** Tokens are output / cache
read; wall is the run's first to last transcript line.

| Run | Item | Calls | Turns | Wall | Output tok | Cache read tok | Calls by model (Haiku 4.5 / Sonnet 5.5 / Opus 5.5) | Refusals |
|---|---|---|---|---|---|---|---|---|
| `wf_5135023f-b7d` | #0-25 (full run) | 24 | 181 | 19 min | 117,862 | 12.3 M | 11 / 7 / 6 | `readonly-bash.sh` 5, a `dontAsk` denial 1 |
| `wf_207ec85e-4ad` | #0-58 (resumed at the gate: no plan, no implementer) | 18 | 71 | 7 min | 31,309 | 1.4 M | 9 / 6 / 3 | `readonly-bash.sh` 3 |
| `wf_e5a616a0-073` | #0-23 (full run, Complexity low) | 22 | 120 | 11 min | 60,453 | 4.3 M | 0 / 18 / 4 (factory-ops on Sonnet since #0-266) | `readonly-bash.sh` 4 |

Each run also has the isolation probe's one refusal by `isolation-probe.sh`, by design (ADR-0058); no call ended
unanswered. By phase, the implementer and the architect hold most of the cost: in #0-25 the implementation (3 calls,
60 turns, 54,744 output tokens, 7.7 M cache read, its longest call 8.9 min) and the plan (25 turns, 21,051, 2.1 M)
against a review of 9 calls (47 turns, 19,052, 1.3 M); in #0-23 the plan 25 turns and 14,552, the implementer 16
turns and 15,796. Pick, preflight and acceptance are small in every run (under 10 turns and 4,000 output tokens a
phase). The per-call summaries are in the archive (`~/factory-archive/<wf_id>.summary.json`), not in the repository.

### 0-267. Migration stage 4 starts without the `factory` repository and its decisions

**Type:** ci · **Priority:** High · **Status:** Done, PR #656 (2026-11-18; migration stage 4.1, ADR-0055, ADR-0060; `factory` PR #1). Owner, 2026-11-17.
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** ADR-0055 stage 3 (done, #652,
#653)
**Touches:** root (.ai/decisions/0060-a-dispatcher-runs-each-agent-in-a-task-container.md, .ai/context/migration.md,
.ai/context/migration/stage-4.md, BACKLOG.md, README.md), the new repository `profitbuild/factory` (its README,
CODEOWNERS, LICENSE, rulesets, settings, CI, the dispatcher's skeleton)

**Problem.** Stage 4's dispatcher (ADR-0060) lives in a repository of its own, `factory`, which does not exist, and its
decisions (D1–D8) are Proposed. Every later item of the stage (4.2 builder-app, 4.3 the dispatcher's core, 4.4 the
ported control flow, 4.5 push, PR, trailers and trace, 4.6 the credential proxy and `stream-json`, 4.7 the adapter and
the three runs of the exit, `.ai/context/migration.md`) needs both. `factory` is the organisation's most protected
repository (ADR-0055): builder-app is never installed on it, so only the owner's pull requests change it.

**Work** (the plan's step 4.1, `.ai/context/migration/stage-4.md`). The owner sets ADR-0060 to Accepted. The owner creates `profitbuild/factory`, public, and gives it the
baseline incident-platform has, scaled to an empty repository: `main` changed only by pull request, with the owner's
review (CODEOWNERS `* @lukaszplawiak`), required checks, no force push or deletion, secret scanning and push protection,
Actions pinned by SHA with a read-only default token. Its CI runs, on the Node of `.node-version`, `node --test` and the
workflow linters at incident-platform's pins (actionlint, shellcheck, zizmor), on a skeleton (README, `.node-version`,
one test). Stage T turns this into the template; it is set by hand here.

**Acceptance criteria.**
AC1. ADR-0060 is Accepted.
AC2. `profitbuild/factory` exists, public; `gh api repos/profitbuild/factory/rulesets` shows a ruleset on `main`
     requiring a pull request, the code owner's review and the CI check, and blocking force pushes and deletion.
     (Its last clause, `gh api repos/profitbuild/factory/installation` as builder-app answering 404, moved to 4.2 on
     2026-11-18: no app existed to ask; `stage-4.md` 4.2 "Shows it also".)
AC3. The CI of `factory` passes on its skeleton and fails on a planted shellcheck finding and on a failing test.
AC4. `.ai/context/migration.md` stage 4 names the repository and this item as done.

**Result (owner, 2026-11-18).** AC1: ADR-0060 Accepted (PR #655). AC2: the owner created `profitbuild/factory`
with `gh api` alone and read each setting back. The ruleset `main` (id 27568099) requires a pull request, the code
owner's review with `require_last_push_approval`, and the checks `Test` and `Lint Workflows` bound to GitHub Actions
(`integration_id` 15368, added once their first run had registered them); it refuses force pushes and deletion, and
its one bypass is the admin role, through a pull request; a direct push to `main` was refused (GH013), the
ruleset's positive control. Beyond the AC: the ruleset `tags` (id 27568100, `~ALL`, no update, no deletion, no
bypass), since a product loads the factory at a pinned tag; secret scanning and push protection, Dependabot alerts,
private vulnerability reporting, immutable releases; Actions limited to GitHub's own and pinned by SHA, a read-only
token, no PR approvals by workflows, fork runs waiting for approval; no issues, wiki or projects; merge commits
only; the owner the one collaborator, no deploy key, no webhook. The organisation: base permission none, members
cannot create repositories. AC3: `factory` PR #1 (merged, 598cacea) green on Node 24.22.1 (2 tests); the draft PR #2,
closed unmerged, failed in run 44363735176 on both planted defects: `Lint Workflows` on SC2086 in a planted script,
`Test` on a changed assertion. AC4: the migration map and `stage-4.md` 4.1 record it. Licence: Apache-2.0. Left by
the review of `factory` PR #1: #0-268, #0-269. Left for the owner: the organisation does not require two-factor
authentication yet; the owner turns it on, own account and the bot's first, on 2026-11-19.

### 0-269. A session that writes `factory` holds the owner's token, which the rulesets do not bind

**Type:** ci · **Priority:** High · **Status:** Done, PR #658 (2026-11-19; migration stage 4, before any session works on 4.2 in
`factory`; ADR-0034, ADR-0060 D5 as amended; `factory` PR #3). Found by the review of `factory` PR #1 (security); reshaped by the owner
on 2026-11-18.
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-267
**Touches:** factory (.claude/settings.json, .claude/settings.autopilot.json: owner-only), root
(.ai/decisions/0060-a-dispatcher-runs-each-agent-in-a-task-container.md, .ai/decisions/README.md, README.md,
.ai/context/migration.md, .ai/context/migration/stage-4.md, BACKLOG.md), the repository `profitbuild/factory`
(.claude/settings.json, a CI test, README.md, a ruleset on tag creation), the organisation (the app
`profitbuild-factory-dev` and its installation)

**Problem.** A ruleset binds everyone but an admin, and every interactive session runs with the owner's `gh` token, an
admin's. There only the session's deny rules keep it from merging with the bypass, approving a PR, changing a ruleset
(the one on tags included, and then moving a tag a product loads) or a setting. Deny rules match the text of a command
("not a security boundary around the program", Claude Code's permissions page): `bash -c` or `git -C . push` pass
them. And a session started in the `factory` clone has none, since `factory` has no `.claude/`; neither repository's
denies stop a tag push or a release. The bot is no way out: its token sits where the autopilot and the code it runs
reach it, and ADR-0055 keeps every builder credential off `factory`. Code for `factory` starts with 4.2.

**Work** (ADR-0060 D5 as amended on 2026-11-18). `factory`'s code is written by a session holding the token of a
GitHub App of its own, `profitbuild-factory-dev`: installed on `factory` alone; Contents and Pull requests read and
write, Metadata read, nothing else; no webhook. Its key lives where neither the autopilot's devcontainer nor
the build VM's task code reaches it (ADR-0060 D5), and a script turns it into the hour's token for `git` and `gh` (first proposed: the key in the
volumes of a devcontainer of `factory`'s own; settled on 2026-11-19 as the key on the Mac's host and the token read
by that devcontainer, see the Result). A ruleset of its own on `factory` restricts tag creation to the admin role; the ruleset `tags`
keeps no bypass (a bypass applies to every rule of its ruleset). So GitHub refuses the app a push to `main`, a merge,
a counted review, a tag and a change to `.github/workflows/`. Text and plans stay in the owner's sessions on the Mac;
their denies gain a tag push and the release commands, and `factory` carries a copy of those that apply there, for a
session started in its clone, checked by its CI.

**Acceptance criteria.**
AC1. ADR-0060 D5 records who writes `factory`'s code, and ADR-0055's rule (no builder credential on `factory`) holds.
AC2. The app `profitbuild-factory-dev` exists with exactly the permissions above and is installed on `factory` alone;
     `factory` has a ruleset restricting tag creation whose one bypass is the admin role, `tags` has none, and `main`'s
     keeps `require_last_push_approval` and `dismiss_stale_reviews_on_push`; the owner reads all of it back.
AC3. With the app's token, from where its session runs (`factory`'s devcontainer): a push to `main`, a tag push, a push that changes
     `.github/workflows/` and a merge of its own PR the owner has not approved are refused by GitHub; a branch push and
     `gh pr create` work; `gh release create` on an existing tag is tried and its answer recorded (ADR-0060 D5 names it
     as allowed); neither the owner's token nor the bot's is readable there.
AC4. incident-platform's `.claude/settings.json` denies a tag push (`--tags`, `--follow-tags`, `--mirror` and every
     abbreviation git accepts, `refs/tags/`, `tag <t>`), the writing `gh release` commands, and `gh api` on releases, git refs
     and tags and the ref mutations; README names what these patterns do not see.
AC5. `factory` carries `.claude/settings.json` with the owner session's denies that apply there, and its CI fails a
     pull request that removes one (the drift between the two lists is #0-268's).
AC6. Done before a session starts work on 4.2 in `factory`.

**Result (owner, 2026-11-19).** AC1 and AC4: PR #657. AC2: the app `profitbuild-factory-dev` (App ID 5822112) with
exactly Contents and Pull requests write and Metadata read and no event, and the rulesets `tag-creation` (id 27578438,
tag creation, its one bypass the admin role), `tags` (no bypass) and `main` (`require_last_push_approval`,
`dismiss_stale_reviews_on_push`), read back by the owner on 2026-11-18; the installation's scope is proven on every
token, as `dev-token.mjs` refuses one that reaches more than `profitbuild/factory`. AC5: `factory` PR #3 (merged
2026-11-19, 0b6e5a18): `factory/.claude/settings.json` holds the 41 denies of this repository's that apply there, and
`dispatcher/test/session-denies.test.mjs` in job `Test` fails a pull request that removes one (shown by removing one).
Where the key lives, settled here: on the owner's Mac, outside every repository (`~/.config/profitbuild-factory-dev/app.pem`,
mode 600), not in the devcontainer's volumes as first proposed. A workspace bind-mounted from the host would let the
container change the script the host runs next to the key, or plant a git hook that the owner's next `git` there runs
with the admin token; so `factory`'s devcontainer works on a clone in a volume of its own, and
`dispatcher/bin/dev-token.mjs`, run on the host from the owner's clone on `main`, writes the hour's token to a
directory the container mounts read-only (`--watch` refreshes it; Ctrl-C, SIGTERM or SIGHUP revokes it and deletes
the file). AC3, run by the owner in that devcontainer on 2026-11-19: its user `node` reads the token, `gh auth status`
names `profitbuild-factory-dev[bot]`, there is no `~/.config/gh`, `~/.gitconfig` or `~/.ssh`, `SSH_AUTH_SOCK` is
empty and the image's helper is the only credential helper; the firewall is up (126 networks, IPv6 closed). A branch
push and `gh pr create` worked (`factory` PR #4, closed, its branch deleted by the app). Refused by GitHub: `gh pr
merge` of that PR ("the base branch policy prohibits the merge"), `git push origin HEAD:main` (GH013, naming the
merge-commit and required-checks rules), a push changing `.github/workflows/ci.yml` ("refusing to allow a GitHub App
to create or update workflow ... without `workflows` permission") and a tag push (GH013, "Cannot create ref due to
creations being restricted"). `gh release create` on an existing tag was not tried: `factory` has no tag yet; it is
tried at the first (v0.1.0, stage T). AC6: done before any work on 4.2. Reviewed in four rounds (`/review 12567`,
`12567`, `12`, `12`, with `review-k8s` added by the Dockerfile); left by them: #0-270 (the panel cannot review a change
to `factory`), additions to #0-268 and #0-249, and known gaps in README "Infrastructure Hardening" (a release on a
tag that exists, a branch deleted by a push or through the API, VS Code's "Reopen in Container").

### 0-268. `factory`'s CI is a copy of incident-platform's, with no drift check and without part of its controls

**Type:** ci · **Priority:** Medium · **Status:** Done, PR #659 (2026-11-19; migration stage 4, before 4.2; ADR-0055, ADR-0060, ADR-0061; `factory` PR #5). Found by
the review of `factory` PR #1 (FAC-A01, FAC-A05; owner, 2026-11-18).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium · **Depends on:** #0-267
**Touches:** the repository `profitbuild/factory` (.github/, .claude/settings.json, .devcontainer/), root (.ai/context/migration/stage-4.md,
.ai/context/migration.md, .ai/context/infrastructure.md, README.md "Infrastructure Hardening" and "CI/CD"), factory
(.github/workflows/ci.yml, .github/scripts/check-factory-copies.rb, test-check-factory-copies.sh, run-blocks.rb:
owner-only)

**Problem.** `factory`'s CI copies incident-platform's pins (actionlint, shellcheck, zizmor, `actions/checkout`,
`actions/setup-node`), `install-pinned-tool.sh`, the `setup-node` action, `.node-version` and `zizmor.yml`; only
comments keep them equal. Renovate and `check-pinned-tools.sh` run in incident-platform alone, so a security bump
there leaves `factory` on the old pin, with no signal (the drift pattern of #0-122). And `factory` runs none of:
`check-downloads.rb` (ADR-0033's rule, a tool is downloaded by `install-pinned-tool.sh` only, is unenforced there),
`check-runtime-setup.rb`, shellcheck of the composite actions' steps, the secret scan (betterleaks, ADR-0036),
`check-pinned-tools.sh`, `repository-settings.rb check`. Harmless on a skeleton with one script; not once 4.2 brings
the build VM's scripts and the code that handles builder-app's key. A copy of the owner session's denies joins the
list with #0-269 (`factory/.claude/settings.json`, its AC5): it drifts from incident-platform's `.claude/settings.json`
the same way. #0-269 added three more copies to the list: `factory`'s `.devcontainer/init-firewall.sh` (a cut of
this repository's), its Dockerfile's `FROM node:<version>` (a second copy of `.node-version`, unchecked) and the dev
app's identity in two files (`APP_ID` in `dispatcher/bin/dev-token.mjs`, the bot's user id in
`.devcontainer/devcontainer.json`). And both repositories' denies miss the deletion of a branch by a push (`git push
<r> --delete <b>`, `git push <r> :<b>`): a deny for it would go into both lists at once, or the copy drifts.

**Work.** Decide per control: copy it now, check it from incident-platform (ADR-0055, ADR-0060 D5: `factory` names no product,
so a drift check, if any, lives in incident-platform, for example Factory guards comparing the pins with `factory`'s
pinned tag), or leave it to stage T's template. The secret scan is decided before 4.2, and a token it needs lives in
an environment limited to `main`, never in a repository secret: `profitbuild-factory-dev`'s pull requests run CI with
the repository's secrets (ADR-0060 D5 as amended).

**Acceptance criteria.**
AC1. Each control listed above has a recorded decision, in this item or in `stage-4.md`: now, from incident-platform,
     or stage T.
AC2. Before 4.2's first PR to `factory`, its CI scans a pull request's commits for secrets, or this item records why not.
AC3. A pin changed in incident-platform's `ci.yml` without the same change in `factory` fails a check, or stage T's
     template has replaced the copies.
AC4. The denies of `factory/.claude/settings.json` and those of incident-platform's `.claude/settings.json` that apply
     there differ in neither direction without a check failing, compared with `factory/.claude/settings.json` itself, not
     with the list in its test (`dispatcher/test/session-denies.test.mjs`, a third copy), or stage T's template has
     replaced the copy.

**Result (owner, 2026-11-19).** The owner chose option B of the analysis: `factory` runs what must run before a
merge there, and one check here compares every copy with its original (ADR-0060 D5: `factory` names no product).
- `factory` PR #5 (merged 2026-11-19, 0d63f58d) adds the `Secret Scan` job: this repository's, betterleaks v1.9.0
  at its pin, with `secret-scan.sh` and `test-secret-scan.sh` copied unchanged but for a notice paragraph. The job
  needs no token and reads no secret, so the worry of the Work about where a scan token would live is moot.
  Its first run: 22 cases passed, "No secret in the 1 commit(s)". The whole history of `factory`'s `main` (5
  commits) was scanned once, clean, the review ADR-0036 rests on. The owner added `Secret Scan` to the required
  checks of `main`'s ruleset (id 27568099), read back as `Test`, `Lint Workflows`, `Secret Scan`, each bound to
  GitHub Actions (`integration_id` 15368). This is AC2.
- The same PR adds `dispatcher/test/devcontainer-node.test.mjs`: the devcontainer's `FROM node:<version>` equals
  `.node-version` and is pinned by digest. `install-pinned-tool.sh`'s notice now names the check below.
- This PR adds `.github/scripts/check-factory-copies.rb` (44 cases in `test-check-factory-copies.sh`) and ADR-0061,
  run by Lint Workflows on a fresh clone of `factory@main`. It compares the tool pins (and requires those of actionlint,
  shellcheck, zizmor and betterleaks), every action's SHA, the three scripts minus their notice, `setup-node`'s
  `action.yml` and `zizmor.yml` minus their comments, `.node-version`, every file of `factory` that says it is a copy, and the denies in both directions, but for
  `OPTIONAL_DENIES`, named one by one (the two `repository-settings.rb` denies and the two `Read(./docker/...)`
  ones: what `factory` has no use for), neither required nor refused there. The generic `Read(./.env)` and
  `Read(./.env.*)` are required: `factory` lacks them today, a warning (main has the difference already) until
  `factory` adds them. That is AC3 and AC4. The clone is outside input
  and the log public: a symlink anywhere in it fails the check before the sub-checks read it, a settings file that
  does not parse is named by its error class only (the parser quotes the text, SEC-31), and a copy's difference
  names a digest of the original, so a further change here does not hide behind drift `main` has. It also runs `check-downloads.rb`, `check-runtime-setup.rb` and `check-shell.rb` on that clone.
- **Which side leads** (the review of `factory` PR #5, ADR-0061): this repository. A pull request here that changes a
  compared file fails on a difference it brings, one `main` (the merge commit's first parent) does not have; a
  difference `main` has already, and every other run, is a warning. So Renovate's next pull request is not failed by
  drift the owner's mirror of another tool started. Drift that
  `factory` starts would otherwise turn every pull request here red, unrelated ones included, and a red `main`
  stops the autopilot. A copy is changed here first, then in `factory`. `factory`'s own findings (downloads,
  runtimes, shellcheck) are always warnings, since no change here causes them. The comparison moves from
  `factory@main` to the `factory` tag the product pins at step 4.7.

AC1, the decision per control:

| Control | Decided |
|---|---|
| tool pins (actionlint, shellcheck, zizmor, betterleaks), actions' SHAs | from here: compared by `check-factory-copies.rb`; Renovate stays here alone, so a bump here is mirrored in `factory` by the owner (a second app with Workflows write on `factory` would break #0-269's "no other bot or app") |
| `check-pinned-tools.sh` | from here, by transitivity: `factory`'s pins must equal these, which it proves against their publishers |
| `install-pinned-tool.sh`, `secret-scan.sh`, `test-secret-scan.sh` | copies in `factory`, compared from here minus their notice |
| `setup-node` action, `zizmor.yml` | copies in `factory`, compared from here minus their comments (each names its repository's items) |
| `.node-version` | compared from here; the Dockerfile's `FROM node` against it, in `factory` (`devcontainer-node.test.mjs`) |
| secret scan | now, in `factory` (PR #5), before a merge there, and required |
| `check-downloads.rb`, `check-runtime-setup.rb`, shellcheck of the composite actions' steps (`check-shell.rb`) | from here, on the clone, as warnings: `factory` has no Ruby (ADR-0060 D2); a finding shows after its merge there, not before |
| the denies of `factory/.claude/settings.json` | from here, both ways, with named exclusions (AC4) |
| a deny for deleting a branch by a push | not added, in either repository (D1, the owner): CLAUDE.md's "Working style" has sessions delete a merged branch with `git push origin --delete`; `main` and the tags are the rulesets'; an unmerged branch's commits stay in its PR |
| `repository-settings.rb check` | stage T (settled 2026-11-18) |
| `.devcontainer/init-firewall.sh` | stage T: the copy differs from the original on purpose (its allow-list), so a comparison would be a second list of exceptions |
| the dev app's identity in two files (`APP_ID`, the bot's user id) | stage T: the bot's id comes from GitHub and cannot be derived offline |

Left: `factory`'s own findings arrive after its merge, not on its pull request; a `factory` pull request that changes
a copy first is only a warning here, caught by the owner's review of it (and #0-270's panel).

### 0-270. The review panel cannot review a change to `factory`

**Type:** ci · **Priority:** High · **Status:** Done, PR #660 (2026-11-19) (migration stage 4, before 4.2's first PR to
`factory`; ADR-0055, ADR-0060). Found by the review of `factory` PR #3 (#0-269; owner, 2026-11-19).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium · **Depends on:** #0-269
**Touches:** factory (.claude/skills/review/SKILL.md, .claude/skills/review-procedure/SKILL.md,
scripts/factory-admin/fetch-factory-pr.sh, .github/scripts/test-fetch-factory-pr.sh, .github/workflows/factory-guards.yml,
.claude/agents/verifier.md: owner-only), decisions (ADR-0038's amendment, .ai/decisions/README.md), docs (docs/ai-factory.md "The owner's routine"), root (README.md "Infrastructure Hardening",
.ai/context/migration.md, .ai/context/migration/stage-4.md), the repository `profitbuild/factory` (CONTRIBUTING.md,
its "Review" point, in a pull request of its own)

**Problem.** `/review`, its agents, their rules and their hooks live in this repository and review its own working
tree. `readonly-bash.sh` lets a reviewer run git only from this repository's root, never `git -C <dir>`, on purpose:
git runs programs that the configuration of the repository it works in names (`core.fsmonitor`, `core.pager`,
`diff.external`, a `.gitattributes` textconv driver), and another clone's `.git/config` is no file this repository
vouches for; the clone `factory`'s devcontainer writes is exactly such a file. The test gate (`run-tests.sh`) is
Maven's, and the verifier reads only `.ai/runs/**/gate-r*.json` and `dependency-tree-r*.txt`. So the four rounds on
`factory` PR #3 worked around all of it by hand: the session wrote `git diff HEAD` of the owner's host clone and a gate
of its own (`node --test`, the linters at CI's pins) under `.ai/runs/manual/`, and the verifier refused that gate's
`gate.txt` until round 4 wrote `gate-r4.json`.

**Work.** Until stage 5 splits the review rules into `factory`: `/review` takes a `factory` pull request and gives the
panel files, not a clone: `gh pr diff <n> --repo profitbuild/factory` and the PR's CI results (its run's jobs and
logs), written under `.ai/runs/manual/`, the gate as `gate-r<n>.json`; nothing of the change runs on the Mac, and no
reviewer's guard is widened.

**Acceptance criteria.**
AC1. `/review` of a `factory` pull request gives every reviewer its diff and its CI's result as files under
     `.ai/runs/manual/`, the result as a `gate-r<n>.json` the verifier reads, and runs nothing of the change on the host.
AC2. `readonly-bash.sh` still refuses `git -C`, and a case in `test-hooks.sh` keeps it.
AC3. Done before 4.2's first pull request to `factory`, or that PR's review is done as #0-269's was and this item says so.

**Result (owner, 2026-11-19).** `/review factory#<n> <digits>` reviews a pull request of `profitbuild/factory`.
- Its step 3 runs `scripts/factory-admin/fetch-factory-pr.sh <n> [--previous <head>]` in place of the Maven gate. It
  reads GitHub's API only and runs no git, and writes one directory per head,
  `.ai/runs/manual/factory-pr<n>-<head12>/`, never overwriting one. The directory holds:
  - the diff, base...head by the compare API, pinned to the head (`gh pr diff` follows the current one), its files
    counted against the pull request's, and the delta since the previous round's head, with `previousRewritten`
    when a force-push left that head no ancestor (the delta then hides a dropped commit, so the round is judged on the
    whole diff);
  - every commit's full message, from the paginated commits API (`gh pr view`'s headline is cut, which gave PR #6's
    review a false finding);
  - the description;
  - `files/<path>.pr`, each regular file added or modified, at the head. The `.pr` suffix is round 1's security
    finding: under its own name a `CLAUDE.md` or skill of the pull request, written inside this project, could be
    loaded as instructions by the reviewer reading it, and a file named `gate-r1.json` would pass the verifier's
    read hook as a gate;
  - `gate-r1.json`: head, author, draft, commits, files, every check, the Test job's counts from its log (colour
    codes and carriage returns removed), `ciChanged` (the pull request changes something under `.github/`, its
    workflows or the actions and scripts they run, so its own CI does not vouch for it; round 2 widened it from
    `.github/workflows/`, which missed a composite action), and `pass` or `fixable`.
- It writes nothing while the CI still runs or when the pull request moves while it fetches (exit 3: the head is
  read again at the end), for a pull request that is not open, for a tree GitHub returns truncated, for two paths
  that differ only in case (the owner's APFS would write them to one file), for a commit list it cannot read (a
  failure inside `for x in $(...)` does not stop a script), for fewer files or commits listed than the pull request
  has (GitHub caps both lists) or a diff of fewer files, or for a path that is outside ASCII (APFS also merges other letters' case and Unicode
  normalisations, tried on the owner's Mac; `factory`'s paths are ASCII), absolute, holds `..` or a control
  character (checked in jq, on whole paths: a shell loop split a path holding a newline, as its tests found). A symlink or a submodule, by its mode in the head's tree (the contents API
  serves a symlink to a file as that file), is listed, not written.
- `factory.md` applies to every `factory` pull request, whatever its paths (ADR-0038 amended): in `factory` every
  path is factory code, and `dispatcher/` matches no Owner-only entry here (round 1's blocking architecture finding).
- Not done (accepted by the owner after round 5):
  - the panel's verdict on a `factory` pull request reaches no record kept here (there is no `/ship` for it); it
    reaches the pull request only if the owner posts it;
  - the lists of files and commits follow the pull request's current head, so a push and a force-push back to the
    same head while it fetches (A-B-A) goes unseen; `factory.diff` and `files/` stay those of the pinned head;
  - a diff cut inside its last file would pass the count of files (whether compare errs or truncates is in no source
    the verifier may read); `files/` holds every changed file whole;
  - `dirname` gets no `--`: a path starting with `-` stops the fetch, writing nothing.
- The verifier reads that gate as it is, since its hook takes `gate-r*.json` under `.ai/runs/`: its scope is
  unchanged. AC1.
- `readonly-bash.sh` is untouched, `git -C` refused as before (`test-hooks.sh` keeps its case). AC2.
- `review-procedure` names the third source of a change: the directory, read with the Read tool, never a clone.
- The script's 55 cases run against a fake `gh` in Factory guards; 24 mutations of its safeguards are caught (6 in
  round 1, 9 in round 2, 3 each in rounds 3, 4 and 5).
- Done before any 4.2 work. AC3.
- How a `factory` change is made, from the draft pull request to the owner's plain merge, is recorded in `factory`'s
  CONTRIBUTING.md (factory PR #7, merged 2026-11-19). A `factory` pull request replaces its hand-made "Review"
  point with `/review factory#<n>`.

### 0-271. builder-app's token is minted by code that checks its scope (step 4.2a)

**Type:** ci · **Priority:** High · **Status:** Done, factory PR #9 and PR #662 (2026-11-19) (migration stage 4, step 4.2a; ADR-0055, ADR-0060 D3). Split from
4.2 by the owner on 2026-11-19 (the analysis of 4.2: the code first, tested with a key made in the test, before the
real key exists, #0-272).
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-270
**Touches:** the repository `profitbuild/factory` (`dispatcher/src/github/`, `dispatcher/src/git/`, the dispatcher's
command line, `dispatcher/test/`, its README; a draft pull request from its container, `/review factory#<n>`), root
(.ai/context/migration/stage-4.md "4.2", .ai/context/migration.md, on closing)

**Problem.** builder-app's private key will be the first secret that writes to incident-platform with no one at the
keyboard: whoever holds it mints a new hour's token at will. Nothing in `factory` mints one yet. `app-token.mjs` (#0-269)
has the JWT, the token request, the repository list and the revoke, and `dev-token.mjs` the checks a token must pass
before it is used (the key's mode, the installation's exact permissions, exactly one repository), but as a tool of the
Mac's host for the dev app, writing a file; the dispatcher (4.3) needs them as a library, in memory, for builder-app.

**Work.** In `factory`, written in its container with the dev app's token:
- a module that reads the key and refuses one readable by others, then mints builder-app's token, and before it is
  used checks:
  - the installation holds exactly Contents write, Pull requests write and Metadata read (Issues waits for 4.5, which
    sets the first label);
  - the token reaches exactly `profitbuild/incident-platform` and is narrowed to it;
  - the token holds the same three permissions.

  It keeps the token in memory until 5 minutes before it expires, never on disk. The app's id and its installation's
  id come from the dispatcher's env file, not from `src/`;
- `git push` gets the token through `GIT_ASKPASS`: a script that prints a variable of the git process's own
  environment, so the token is in no URL, argv, file or other child's environment. Why the devcontainer keeps a
  credential helper that reads a file is written down: there the token crosses from the host into a container, and a
  mounted file is what crosses; here git is the dispatcher's own child;
- a command `check-app`. It mints a token, runs every check above, asks GitHub with the app's JWT for its installation
  on `profitbuild/factory` and expects 404 (the app is never on `factory`, ADR-0060 D5), then revokes the token. It
  prints no token.

**Acceptance criteria.**
AC1. The module refuses, with no token returned or written:
     - a key readable by others;
     - an installation holding any permission other than the three;
     - a token reaching any repository but incident-platform;
     - a token whose permissions differ.

     Each refusal is a test, and a mutation of each check is caught.
AC2. A token is reused from memory until 5 minutes before it expires, then minted again; no token is ever on disk, in
     argv, or in the environment of a child other than git (tests).
AC3. `check-app` against a fake GitHub passes, and fails when the installation on `factory` answers anything but 404.
AC4. The code holds no app id, installation id or bot id; `dev-token.mjs` and its app are unchanged.
AC5. `stage-4.md` "4.2" describes what was built.

**Result (owner, 2026-11-19).** `factory` PR #9, merged (cdae18c5), after three review rounds of
`/review factory#9`.
- **The rounds:**
  - round 1, 127: architecture's blocking arc-5e0f, a second configuration mechanism against ADR-0055's "environment
    only". The owner chose `process.env`, loaded by `node --env-file`;
  - round 2, 127: all three approved;
  - round 3, 2: security approved.
- **What it holds:** `stage-4.md` "4.2a" (AC5) lists what was built: the settings, the key's checks, the token's
  checks and cache, the hardened push, `check-app`, and 86 tests with 48 of 50 mutations caught. AC1 to AC4 hold as
  written there; `dev-token.mjs` is unchanged (AC4).
- **Facts tried in the owner's session, not only stated:**
  - on git 2.54, a repository's `url.<ssh>.insteadOf` with `core.sshCommand` received the token from the
    environment, and `GIT_ALLOW_PROTOCOL=https` stopped it (`transport 'ssh' not allowed`), even with
    `protocol.ssh.allow=always`;
  - `GIT_ASKPASS` wins over `core.askPass`;
  - `-c credential.helper=` also clears a URL-scoped helper of the repository;
  - `GIT_CONFIG_GLOBAL=/dev/null` skips the XDG config;
  - Node's `--env-file` applies `NODE_OPTIONS` from the file (an injected `--require` ran before the main module),
    and a variable already set in the environment wins over the file.
- **Not done here:**
  - left to #0-272 (AC8, AC9; AC7 and AC8 until its split of 2026-11-19): the env file's modes on the VM, and one
    source for the permission list;
  - left to 4.3 (`stage-4.md` "4.3", carried from this review): a trusted clone, refspecs, the product from the
    adapter, and allowlisted children;
  - left to #0-273: moving `dev-token.mjs` onto `checked-token.mjs`;
  - left to a real app (#0-272's AC5, AC1 before its split): GitHub's 404 for `factory`, the narrowed token's one
    repository, and `metadata: read`.
- **Kept:** commit `b5569e9` of `factory` is red on its own: a staged rename went in without its imports, and the next
  commit fixes it. The owner kept it rather than force-push, and it is recorded in the PR.

### 0-272. builder-app exists, its key is the VM's, and it can write only its own branches (step 4.2b)

**Type:** ci · **Priority:** High · **Status:** Done, PR #664 (2026-11-20) (migration stage 4, step 4.2b; ADR-0055,
ADR-0060 D3; pull request 1 merged 2026-11-20, PR #663; the app created that day). Split from 4.2 by the owner on 2026-11-19; the
rulesets were added by the same analysis.
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-271
**Touches:** factory (scripts/factory-admin/build-vm/provision.sh, install-builder-app.sh and verify-pins.sh,
.github/repository-settings/ (rulesets/, repository.json, apps/), .github/scripts/repository-settings.rb,
check-factory-copies.rb and their tests, a comment in .github/workflows/ci.yml, a step in
.github/workflows/factory-guards.yml and .github/scripts/test-install-builder-app.sh: owner-only), decisions (ADR-0034
amended: the rulesets beyond `main`, their bypass actors, the probes' findings, the writers, the organization's app
installations, the wider `check`; .ai/decisions/README.md), root (README.md
"Infrastructure Hardening", .ai/context/migration/stage-4.md "4.2" and "4.3", .ai/context/migration.md,
docs/ai-factory.md "Build VM"), the repository `profitbuild/factory` (`BUILDER_PERMISSIONS` as a JSON file, a draft pull request from its container), the owner's
settings on GitHub (the app, its installation, the rulesets, by `repository-settings.rb plan`/`apply`)

**Problem.** With Contents write, builder-app can push to every branch that `main`'s ruleset does not cover, which
today is every other branch (`.github/repository-settings/rulesets/` holds only `main`). It could create, force-push
or delete the owner's working branches, the bot's and Renovate's. incident-platform has no ruleset on tags, so the app
could also create, move or delete any tag. `main` itself waits for the owner's review of its last push. Stage 10's
auto-merge takes that review away from part of the PRs, so whatever else the app can write must be closed before its
key exists: a branch that another, approved PR takes its code from is a way to `main`.

**Known before the work (a probe, 2026-11-19).** GitHub's documentation does not say whether a ruleset's bypass for a
repository role covers a GitHub App, so it was tried on `factory`. The setup: a temporary ruleset 27640580 on
`refs/heads/probe/**` with the rules creation, update and deletion, and the dev app `profitbuild-factory-dev` (its
installation token holds Contents write).

| Bypass of the ruleset | Who pushed | Result |
|---|---|---|
| role Write only | the dev app | refused: `GH013 … Cannot create ref due to creations being restricted` |
| role Write only | the owner (admin) | passed by bypass |
| role Write and the dev app as `Integration` | the dev app | passed by bypass (the positive control) |

What the three rows show:
- a role's bypass does not cover an app: an app passes only as an `Integration` of its own;
- a role's bypass covers the roles above it;
- the rules hold against an app's token.

The ruleset was deleted afterwards and no `probe/` branch is left. So a ruleset with a bypass for the role Write lets
the owner and the bot account through, and builder-app, not listed, is refused. Renovate is an app, so it must be
listed as an `Integration`.

**Known since the analysis (2026-11-19; owner's choices A2, C2, D2, E2, F2, G2).** Two more probes on `factory`, both
cleaned up:
- **P1, `delete_branch_on_merge` under a `deletion` rule:** with no bypass, the head branch of the owner's merge stayed
  (60 s); with the bypass "role Write" it was deleted. GitHub deletes it as the one who merged.
- **P2, an app's approval:** on a pull request to a branch whose ruleset asked one approval and no code owner's, the
  dev app's approval made it APPROVED and mergeable. Only a code owner's review (or a required reviewer) stops that.

**Work, in two pull requests** (the confinement first, so the key never exists without it):

*Pull request 1, the confinement (no app needed):*
- **Four rulesets**, files in `.github/repository-settings/rulesets/`, bypass mode `always`:
  - **`branches`:** every branch but `main`, `factory/**` and `renovate/**`; creation, update, deletion,
    non_fast_forward. Bypass: the role Write (the owner and the bot account).
  - **`renovate`:** `renovate/**`, the same rules. Bypass: the role Write and the Renovate app (`Integration` 2740).
    Renovate gets its own namespace instead of the role's reach over every branch (C2).
  - **`tags`:** update, deletion, non_fast_forward, no bypass; **`tag-creation`:** creation, the admin role. As
    `factory`'s: a ruleset's bypass applies to all its rules (D2).
- **`repository.json` lists the writers** (Write or Maintain, today `lukaszplawiakbot`), compared by `check` with an
  admin token as the admins are: the role Write's bypass names a role, so a new writer would bypass `branches`.
- ADR-0034 amended and retitled; README "Infrastructure Hardening".
- The owner runs `repository-settings.rb plan`, then `apply` from the branch just before the merge (ADR-0034).

*Pull request 2, the app, the key and the VM:*
- **The owner creates the GitHub App `profitbuild-builder`:**
  - no webhook;
  - Contents read and write, Pull requests read and write, Metadata read; nothing else (no Issues until 4.5, no
    Checks, Statuses, Workflows or Administration);
  - installed on incident-platform alone.
- **`provision.sh`** adds a user `dispatcher` with an ordinary uid, no subordinate range, no login shell (H2 of the
  analysis of pull request 2, 2026-11-20: the VM's egress chain takes every uid from 1000 up, so its traffic passes
  it; a system uid would reach any host): its home mode 700, `/home/dispatcher/.config/factory` mode 700, both its
  own; `factory` cannot read them. It clones `profitbuild/factory` as `dispatcher` at a commit pinned in
  `provision.sh` (I1; `verify-pins.sh` checks it is on `factory`'s `main`), until 4.7's tag, so `check-app` has code
  to run; a boot whose clone is not a clean checkout of the pin is refused.
- **The key has one copy, on the VM (E2).** The owner generates it in the app's settings and sends it on stdin
  straight into the file (`limactl shell factory-build sudo -u dispatcher sh -c 'umask 077; cat > …'`), never through
  `/tmp` (`limactl copy` lands there with the default umask, readable by `factory` for a moment), and deletes the
  download. A new VM (`delete.sh`, `create.sh`) gets a new key and the old one is deleted on GitHub, so recreating the
  VM is the rotation; otherwise a second key is added, the dispatcher switched and the old key deleted once a
  quarter, and at once on any doubt.
- **`build-vm/install-builder-app.sh`** (on the Mac, the owner's): writes the key as above and the ids into `.../env`,
  both mode 600, checks the key's digest, the modes and owners, and runs `check-app` as `dispatcher`; it deletes the
  download only once all of it passed.
- **Every app installed on the organization is a file** (J1, after probe P3 showed the owner's token lists the
  installations, 2026-11-20): `.github/repository-settings/apps/<slug>.json`, checked by `repository-settings.rb`
  (an installation no file names fails, as does any difference). Writing them found Renovate on every repository,
  `factory` included; the owner narrowed it to incident-platform that day.
- **One source for the permissions (G2):** `factory` moves `BUILDER_PERMISSIONS` into a JSON file that
  `builder-token.mjs` imports; incident-platform's `.github/repository-settings/apps/profitbuild-builder.json` is what
  `repository-settings.rb` checks the installation against, and `check-factory-copies.rb` fails when the two differ.
- **A fifth ruleset, `factory`,** on `factory/**`: creation, update, deletion, non_fast_forward; bypass builder-app as
  `Integration` (its id, known once the app exists) and the admin role, `always`. Without it the confinement holds one
  way only: builder-app writes only `factory/**`, but every actor with Contents write (the bot account, Renovate, a
  later app) may create, force-push or delete builder-app's branches, which 4.3 fetches into its trusted clone (review
  of pull request 1, round 1, security).
- **Moved to 4.3 (F2):** `dispatcher`'s access to `factory`'s rootless Docker. Nothing in 4.2b uses or tests it, and
  `/run/user/<uid>` is a tmpfs recreated at every boot, so an ACL there must be set at every start of the daemon,
  whose unit `factory` itself can change (ADR-0057).

**Acceptance criteria.**
*Pull request 1:*
AC1. The four rulesets are files and on GitHub; the owner's `repository-settings.rb check` passes on `main` after the
     merge.
AC2. As the owner and as the bot account: a push to a branch of their own still works, and a merged pull request's
     head branch is still deleted automatically (`delete_branch_on_merge`).
AC3. `repository-settings.rb check` fails when a ruleset or the writers differ from the files (tests).
AC4. ADR-0034 is amended for the rulesets, their bypass actors, the probes' findings and the writers (ADR-0060's
     Consequences, as amended on 2026-11-19, put that part of ADR-0034 here), and its title changed to match: it named
     one ruleset guarding `main` (review of the plan, round 2).

*Pull request 2:*
AC5. The app exists with exactly the permissions above and is installed on incident-platform alone; `check-app` (#0-271)
     run as `dispatcher` on the VM passes, its 404 for `factory` included.
AC6. As builder-app, with real tokens, recorded in the Result:
     - a push to a branch outside `factory/**` is refused by GitHub (creation, update, deletion and force push);
     - a push to `factory/<x>` is accepted;
     - the creation of a tag is refused;
     - as the bot account, a push to `factory/<x>` is refused (the `factory` ruleset), and the owner's passes.
AC7. As `factory`, the user of the task containers, on the VM: reading `/home/dispatcher` is refused.
AC8. On the VM, set by `provision.sh` and `install-builder-app.sh` and checked after them, the result in the Result:
     - the env file and the key are mode 600;
     - `/home/dispatcher/.config/factory` is mode 700;
     - all are owned by `dispatcher`.

     The env file is trusted as code (it can set `NODE_OPTIONS`, #0-271), and 4.2a's code cannot check it in time,
     since Node loads it first (review of `factory` PR #9, round 3).
AC9. One source for builder-app's permissions (G2 above): `repository-settings.rb check` fails when the installation
     differs from `apps/profitbuild-builder.json`, or when an app is installed on the organization with no file, and
     `check-factory-copies.rb` when that file's permissions differ from `factory`'s `builder-permissions.json` (tests);
     not a second hand-kept copy (review of `factory` PR #9, arc-a01b). Which repositories an installation's selection
     holds is not compared: GitHub lists them only to an app's or a user's app token, not to `gh`'s (probe P4,
     2026-11-20: 403, also with `read:user`), so README names it as a gap and `check-app` proves builder-app's.
AC10. README "Infrastructure Hardening" names the controls added and the gaps left:
     - the key at rest is protected by the Mac's FileVault, since the VM's disk is a file under `~/.lima`;
     - root on the VM reads the key;
     - `dispatcher`'s traffic passes the egress chain of `factory`, whose list is wider than it needs (#0-274);
     - builder-app's Pull requests write lets it edit, close and dismiss reviews on any pull request;
     - a secret store waits for stage C.

**Result so far.**
- *Pull request 1* (PR #663, merged 2026-11-20, merge `36a6a375`): the four rulesets and the writers. `apply`, run by
  the owner from the branch, created the four, then read them back: GitHub keeps the `update` rule without
  `update_allows_fetch_and_merge` at its default `false`, so the files name the rule alone (commit `de2fd97b`, a test
  case). AC1: the owner's `check` on `main` after the merge: 5 rulesets, the admins, the writers and the secrets match.
  AC3: `test-repository-settings.sh`. AC4: ADR-0034 amended and retitled. AC2 so far: the owner's push to the
  pull request's branch passed by the bypass (`Bypassed rule violations … Cannot update this protected ref`), and the
  owner's merge deleted the head branch; the bot account created and deleted a branch of its own on 2026-11-20
  (`probe/0-272-bot`, the repository's activity log names `lukaszplawiakbot`). AC2 met.
- *`factory` PR #13* (merged 2026-11-20, merge `3888a900`): `BUILDER_PERMISSIONS` read from
  `dispatcher/src/github/builder-permissions.json` (G2); reviewed `/review factory#13 127`, then `7`.
- *The app* (2026-11-20): `profitbuild-builder`, app id 5844656, installation 183942865; selected, Contents and Pull
  requests write, Metadata read, no event, read back through `orgs/profitbuild/installations` (probe P3, which also
  showed Renovate's app id, 2740, and its installation on every repository).
- *Pull request 2, live* (2026-11-20, from its branch, before the merge):
  - `verify-pins.sh`: six `verified:` lines, the sixth `profitbuild/factory main contains 3888a900… (identical)`.
  - The VM recreated (`delete.sh`, `create.sh`). The first `create.sh` failed: the clone was made `--no-checkout`,
    and with the pin at `main`'s tip the checkout was skipped, so the tree was empty and the clean-checkout check
    refused the boot. Fixed (the checkout runs every time), tried on a scratch VM, then `create.sh` passed: the
    boundary holds after creation and a reboot, `dispatcher at factory 3888a900…`; `dispatcher` uid 1001, its own
    group alone, no subordinate range, home and `.config/factory` 700, the clone at the pin and clean.
  - AC5, AC8: the owner generated the key and ran `install-builder-app.sh` in a terminal of their own (a download
    carries `com.apple.macl`: neither Claude Code's `!` nor a typed path could read it, only a path dragged from
    Finder; `head -c 0`, which macOS's head refuses, was fixed on the way). Digests equal; home and `.config/factory`
    700, env and key 600, all `dispatcher`'s; `check-app` as `dispatcher`: the key readable by uid 1001 alone, the
    installation of app 5844656 holds exactly the three permissions, the token narrowed to incident-platform reaches
    only it and holds them, no installation on `factory` (404), the token revoked; the download deleted.
  - The ruleset `factory` applied (`plan`: that one ruleset and nothing else; `check` after `apply`: 6 rulesets, the
    admins, the writers, 3 apps and the secrets match).
  - AC6, as builder-app through GitHub's git refs API (a one-off script run as `dispatcher` with factory's
    `mintBuilderToken`; the activity log names `profitbuild-builder[bot]`): creating a branch outside `factory/**`
    422, fast-forwarding the owner's branch 422, deleting it 422, creating a tag 422; creating `factory/probe-0-272`
    201, force-moving it (not a fast-forward) 200, deleting it 204. A first run that force-moved branches to `main`'s
    parent got 403 instead, `Resource not accessible by integration`: that move changed `.github/workflows/ci.yml`,
    and an app without Workflows permission moves no ref across a change of a workflow, its own `factory/**`
    included. As the bot account: creating `factory/probe-bot` was refused (exit 1, no creation in the activity log).
    AC6 met.
  - AC7: as `factory`, `ls /home/dispatcher` is `Permission denied`. And `dispatcher`'s egress: `api.github.com` 200,
    `example.com` refused (the VM's chain takes it, H2).
  - Every probe branch deleted afterwards; none and no tag is left.
  - The VM was made from `provision.sh` before review round 3 of this pull request, which then made its clean-checkout
    check read each git answer before judging it (a failing `git status` would have read as clean). The VM differs
    from `main`'s `provision.sh` in that failure path only; it is recreated at the next move of the `factory` pin.

### 0-273. `dev-token.mjs` keeps its own copy of the token checks

**Type:** ci · **Priority:** Low · **Status:** Done, PR #665 (2026-11-20) (migration stage 4; `factory` PR #14; left by #0-271, `factory` PR #9,
review arc-2d71).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** #0-271
**Touches:** the repository `profitbuild/factory` (`dispatcher/bin/dev-token.mjs` and its tests, a draft pull request
from its container, `/review factory#<n>`)

**Problem.** #0-271 wrote the checks a GitHub App token must pass before it is used as parametrised functions,
`checked-token.mjs` and `url-policy.mjs`. AC4 of #0-271 kept `dev-token.mjs`, the tool that mints the dev app's token
on the Mac, unchanged, so it still has its own copy: the key's mode, the installation's exact permissions, exactly one
repository, the token's permissions, and the https-or-loopback rule. Two copies of a check drift. The dev app's
values differ on purpose (its token is not narrowed to a repository; it will never hold Issues), and the parameters
carry that.

**Work.** `dev-token.mjs` calls `checked-token.mjs` and `url-policy.mjs` with the dev app's values. It also gains what
4.2a added for builder-app's key: `lstat`, `O_NOFOLLOW|O_NONBLOCK`, `fstat`. Its behaviour, its file and its
`--watch` stay as they are.

**Acceptance criteria.**
AC1. `dev-token.mjs` holds no check of its own that `checked-token.mjs` or `url-policy.mjs` has; its tests pass
     unchanged, plus the key-file refusals 4.2a has (a symlink, a FIFO, another owner where testable).
AC2. `checked-token.mjs` no longer cites this item.

**Result.** `factory` PR #14 (merged 2026-11-20, merge `1cc32f10`; head `ea1b6a38`), reviewed `/review factory#14 127`
twice, all APPROVE:
- `dev-token.mjs` calls `requireHttpsOrLoopback` (with `--api` in its message, unchanged), `readAppKey` (the key read at
  the path given, so a symlink is refused; its real path only for the check that `--out` does not hold it),
  `checkInstallation`, `checkTokenRepositories` and `checkTokenPermissions`, and the shared `RefusedError`, so a
  refusal in `--watch` still drops the token. It does not use `mintCheckedToken`, which narrows the token: the dev
  app's is not narrowed, on purpose. AC1 met.
- Stricter than before: the key must be a regular file of the user (no symlink, no FIFO); the installation's `app_id`
  and id are checked (`INSTALLATION_ID` 183439507, `--installation-id`; a reinstalled app is refused until it is
  changed, fail-closed); the key-mode message is the shared one (`has mode 644 … chmod 600`), the one test regex that
  changed.
- `checkInstallation` and `mintCheckedToken` take `installationIdFrom`, required, so a refusal names the caller's own
  setting (review round 1, all three dimensions).
- `checked-token.mjs` describes both callers and no longer cites this item; `own-file.mjs` and `url-policy.mjs` say
  they run on the owner's host too, next to the dev key; factory's README lists dev-token's checks. AC2 met.
- Left: the mint sequence is written in `dev-token.mjs` too (not checks; review round 1, accepted), and the dev app's
  ids and permissions have no drift check (#0-279).

### 0-275. The dispatcher's foundation: CLI, configuration, state, lock, retries and the adapter's schema (step 4.3a)

**Type:** ci · **Priority:** High · **Status:** Done, PR #667 (2026-11-20) (migration stage 4, step 4.3a; `factory` PR #15;
ADR-0055, ADR-0060 D1, D6, D8;
split from 4.3 on 2026-11-20, the owner's choice A).
**Autopilot:** human-only (`factory` code, written interactively in its devcontainer) · **Risk:** medium ·
**Complexity:** medium · **Depends on:** #0-272
**Touches:** the repository `profitbuild/factory` (`dispatcher/src/cli.mjs`, `dispatcher/src/config/`,
`dispatcher/src/state/`, `dispatcher/src/github/` (one request helper), `schemas/adapter.schema.json` and
`schemas/gate.schema.json`, their tests; a draft pull request from its container, `/review factory#<n>`), decisions
(ADR-0060 D7 amended: v0's lock), root (`.ai/context/migration/stage-4.md` "4.3", `.ai/context/migration.md`,
BACKLOG #0-261)

**Problem.** `factory`'s dispatcher has its token code (4.2a) and nothing that runs a task: no entry point, no state,
no lock, no adapter. Every later step of 4.3 and 4.4 builds on these, and none of them needs Docker or the VM, so they
can be written and tested first, on their own.

**Work.** `stage-4.md` "4.3", parts CLI, state, retries and adapter:
- `node dispatcher/src/cli.mjs run [--item 0-N] [--resume <branch>] --adapter <path>`; configuration from the
  environment only: `FACTORY_STATE_DIR`, `FACTORY_REPO_DIR`, `FACTORY_MAX_BLOCKED`, `FACTORY_AUDIT_EVERY`,
  `FACTORY_MAX_MERGES_PER_DAY` with no defaults (ADR-0052 point 5), and `BUILDER_APP_*` as 4.2a reads them
  (`BUILDER_APP_KEY` keeps its default path, `stage-4.md` "4.3" Record); each refused by name, never value;
- `$FACTORY_STATE_DIR`: `lock` (one `flock`, one task at a time), `state.json` (the breaker's counts, today's
  `state.sh`), `tasks/<runId>/task.json`, each written to a temporary file and renamed; a restart resumes at the last
  completed phase, and every phase is safe to run twice;
- one helper for every GitHub call: 5xx, 429, a timeout or a DNS error retried with backoff and jitter (1 s doubling
  to 60 s), not counted as an attempt; ten in a row stop the task as BLOCKED with the reason (#0-261);
- the adapter's and the gate's schemas, checked by code of Node's built-ins (ADR-0060 D2); v0's `run` stops after the
  adapter and the state are set up, since its phases are 4.4's;
- the env file holds no secret, ever (`stage-4.md` "4.3"): anything there reaches `process.env`, which every child would
  inherit but for #0-276's allowlist; a value shaped like one is refused;
- `FACTORY_PROXY_ADDR` (`stage-4.md` "4.3") comes with 4.6, the credential proxy: until then AC1 refuses it as unknown,
  and 4.6 adds it to the list;
- one `flock` for the whole dispatcher in v0: a narrowing of ADR-0060 D7's lock per task, equivalent while one task runs
  at a time, written into ADR-0060 as an amendment of D7 (review of the split of 4.3).

**Acceptance criteria.**
AC1. A setting missing, malformed or unknown (`FACTORY_*` misspelt) is refused by its name, never its value (tests).
AC2. A second `run` while one holds the lock is refused; a killed run's lock is free again (tests).
AC3. A run killed between two phases resumes at the last completed one, and a phase run twice writes the same state
     (tests, with a fake phase).
AC4. A retried 503, 429, timeout or DNS error is not counted; ten in a row make the task BLOCKED with the reason; a
     404 or 422 is not retried (tests against the fake GitHub).
AC5. The schemas refuse a missing or unknown field, and incident-platform's adapter as `stage-4.md` describes it passes.
AC6. The requirements of #0-261 this step builds (the lock, the state that survives a restart, the retries) are in
     `stage-4.md` "4.3", each with the test that shows it.
AC7. A variable of the dispatcher's environment, any of them and not only its settings, whose value is shaped like
     a secret (a PEM block, a value starting `ghs_`, `ghp_`, `gho_`, `ghu_`, `ghr_` or `github_pat_`) is refused by
     its name, never its value or its prefix (tests).

**Result.** `factory` PR #15 (merged 2026-11-20, merge `51ce6928`, head `d97ed0db`), reviewed three times
(`/review factory#15 127` twice, then `2`):
- AC1: `config/settings.mjs` is the one mechanism, `builder-env` and `factory-env` on it; every refusal names a
  variable, never a value; `FACTORY_PROXY_ADDR` is unknown until 4.6.
- AC2: the lock through `/usr/bin/flock` on the run's descriptor (probed before the code: the lock stays with the
  descriptor after `flock(1)` exits, a second is refused, SIGKILL frees it); the inode checked after locking.
- AC3: atomic writes (temporary file, `fsync`, rename, `fsync` of the directory), resume at the next phase, a phase
  run twice writing the same bytes.
- AC4: `withRetries`/`githubCall` (5xx, 429, a rate-limit 403, timeout, network; `Retry-After` up to 60 s; ten in a
  row block the task); `check-app` and the mint outside it, as decided.
- AC5: the adapter's and the gate's schemas, and a validator that refuses any keyword it does not check (with
  `prefixItems`); review round 1's blocking sec-4a81 (a `..` after a line break passed the path pattern) fixed, and a
  command's first argument bound to a product script with a `/`.
- AC6: #0-261's requirements built here are in `stage-4.md` "4.3", each with its test.
- AC7: the whole environment, PEM, `ghs_`, `ghp_`, `gho_`, `ghu_`, `ghr_`, `github_pat_` and `sk-ant-`, with a boundary
  and a token's length (a token glued to a letter or `_` passes: stated).
- The secret scan failed the first push on test fixtures shaped like secrets; the branch, not yet reviewed, was
  rewritten with each fixture built from parts at run time (no `gitleaks:allow`), the owner's force push.
- Left, with where each went: `stage-4.md` "4.3" Record and "4.4", #0-277, #0-278, #0-280.

### 0-276. builder-app's push only from a push repository the dispatcher owns, to the task's own branch (step 4.3b)

**Type:** ci · **Priority:** High · **Status:** Done, PR #669 (2026-11-20) (migration stage 4, step 4.3b; `factory` PR #16; ADR-0060 D7; carried from #0-271's
review, `factory` PR #9).
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-275, #0-273
**Touches:** the repository `profitbuild/factory` (`dispatcher/src/github/builder-token.mjs`, `git-push`, a module for
the push repository, a module for child processes' environment, their tests; a draft pull request,
`/review factory#<n>`), root (`stage-4.md` "4.3", README "Infrastructure Hardening"), decisions (ADR-0060 D7 amended,
2026-11-20)

**Problem.** 4.2a's code holds as preconditions what 4.3 must make checks (`stage-4.md` "4.3", "Carried from #0-271's
review"): a git run with builder-app's token reads the clone's config, which can send the token elsewhere; the
refspec refuses only a leading `-`, so `+` and `:ref` pass, bounded by #0-272's rulesets alone; the repository and the
push URL are incident-platform's constants; and a child process could inherit `process.env`, which holds the settings.

**Work** (how, decided with the owner on 2026-11-20 before the code: `stage-4.md` "4.3", the Record's "Decided for
4.3b"; ADR-0060 D7 amended). The task's commits arrive as a bundle file, never fetched from the task's clone; a push
repository made fresh for each push (`git init --bare` under `$FACTORY_STATE_DIR`, `alternates` onto
`FACTORY_REPO_DIR`), the bundle read into it and its own objects, only those, checked strictly before any ref names
them (`index-pack --strict` or the like: a plain `fsck` walks `alternates`, so all of `main`; and never git's
`fsckObjects` settings, which git 2.43 ignores when reading a bundle), its prerequisites exactly the head given and
its one ref the task's branch; one reader of bundles, which 4.4 uses for each call's bundle into the task's own
repository too (the push repository is filled from that one, by the dispatcher, never from the container: 4.3's
"Decided for 4.3b"); that repository's config held, by an allowlist, to what a
reference `git init --bare` by the same git writes;
the push takes `{ sha, branch }` and builds `<sha>:refs/heads/factory/<the task's branch>` itself;
`BUILDER_REPOSITORY` and `PUSH_URL` from the adapter's `repository`; one builder of every child's environment from
an allowlist (`childEnv`), `gitPushCommand` and `lock.mjs` on it. Making the bundle in the container and reading it
from `docker exec`'s stdout is 4.3c's (#0-277 AC6); checking each call's commit against the recorded head is 4.4's;
here the bundle comes from a test's git.

**Acceptance criteria.**
AC1. A key outside the allowlist (a reference `git init --bare`'s, by the same git) in the push repository's config
     refuses the push before the token is asked for:
     a test each for `http.proxy`, `http.<url>.sslVerify`, `http.sslCAInfo`, `http.curloptResolve`, `include.path`,
     `remote."<url>".pushurl`, `core.fsmonitor`, and one key no list names; a value of an allowed key changed refuses
     too.
AC2. A `sha` not 40 hex or not the bundle's ref, a `branch` not the task's, or one with `+`, `:` or `..` is refused
     (tests); the task's own is pushed, to `refs/heads/factory/<branch>`, not forced.
AC3. The repository and the push URL come from the adapter, and the token checks take them (tests with two adapters).
AC4. A variable of `process.env` outside the allowlist reaches no child (a test with a marker variable).
AC5. README "Infrastructure Hardening" names the push's controls.
AC6. A bundle whose prerequisites are not exactly the task's base, with more than one ref or another ref, or with an
     object the strict check refuses (a commit with no author email: git 2.43 lets it through a fetch), is refused before
     the push repository holds its ref, and the check reads the bundle's objects only, not `FACTORY_REPO_DIR`'s through
     `alternates` (tests, passing on the VM's git 2.43 as on CI's: an old object of the alternates that `--strict`
     would refuse does not fail a good bundle); no git runs in the directory
     the bundle came from (a test: a planted `.git/config` there with `core.fsmonitor` is never run).
AC7. Every function of `node:child_process` called in `dispatcher/src/` (`spawn`, `exec`, `execFile`, `fork` and
     their `Sync` forms) takes its `env` from `childEnv` (a static test, which a planted `env: process.env` and a
     planted `exec` without `env` fail).
AC8. Each push has a repository of its own: a key planted in one push's repository is not there at the next, and
     the repository is gone after a pushed and after a refused push (tests).

**Result.** `factory` PR #16 (merged 2026-11-20, merge `3c588db3`, head `fd6d933f`), five review rounds
(`/review factory#16 127`), the last all APPROVE; 219 tests, also on git 2.43.0 as an ordinary user (the owner's job
`Test (git 2.43)`, a required check since); 65 mutations, 64 caught, 1 equivalent.
- AC1: the config against a reference `git init --bare` of the same git, after init and before the token; each named
  key, an unknown one, a changed value and a duplicate refuse with no token asked and no request made.
- AC2: `{ sha, branch }`, the refspec `<sha>:refs/heads/factory/<branch>` built by the code, never forced.
- AC3: the repository and the push URL from the adapter, two products; `check-app --repository` (decided on the plan).
- AC4: `childEnv`, a marker reaching neither git nor `flock`; git by its full path.
- AC5: README "Infrastructure Hardening", "builder-app's push", from the PR's list.
- AC6: the header, `index-pack --strict` on the bundle's own pack, ancestry; proven on git 2.43 by the job.
- AC7: every `node:child_process` call of `src/` through `childEnv`, git only from `run-git.mjs`, test-only options
  given by no module of `src/` or `bin/`.
- AC8: a fresh repository per push, removed after any end.
- Beyond the ACs: one host rule for the API and the push (`pinnedOrLoopback`), after the verifier refuted that
  `checkApiUrl` pinned GitHub (round 4).
- Left, with where each went: `stage-4.md` "4.3" Record, 4.4's "Carried from 4.3b's decisions", #0-277 AC8,
  #0-278 AC7, #0-281.

### 0-277. The dispatcher drives `factory`'s Docker and a task container (step 4.3c)

**Type:** ci · **Priority:** High · **Status:** Done, PR #675 (2026-11-21) (migration stage 4, step 4.3c; PRs #670-#674, `factory` PRs #18, #19; ADR-0057, ADR-0060 D1; the Docker
access moved here from 4.2b, the owner's choice F2).
**Autopilot:** human-only · **Risk:** high · **Complexity:** high · **Depends on:** #0-275, #0-276; built with #0-282
(its trial on the VM runs #0-282's configuration)
**Touches:** factory (scripts/factory-admin/build-vm/provision.sh, create.sh, verify-pins.sh, rollback-start.sh,
rollback-exec.sh, install-builder-app.sh, .github/scripts/test-install-builder-app.sh (AC8) and
test-rollback-scripts.sh, .github/workflows/factory-guards.yml: owner-only), decisions (ADR-0062, written before the code), the repository `profitbuild/factory` (the task container's code and tests), root (README
"Infrastructure Hardening", `stage-4.md` "4.3", docs/ai-factory.md "Build VM")

**Problem.** The dispatcher runs each agent in a container of `factory`'s rootless Docker, whose socket
(`/run/user/<factory uid>/docker.sock`) is `factory`'s: `dispatcher` cannot reach it today. Granting it is a
decision of its own (`stage-4.md` "4.3", open): an ACL on the socket must be set at every start of the daemon, since
`/run/user/<uid>` is a tmpfs and the daemon's unit is `factory`'s, which code a test runs can change (ADR-0057), so it
belongs to a root-owned unit; the alternative is a sudoers rule letting `dispatcher` run `docker` as `factory`. Either
way `dispatcher` controls `factory`'s containers, never the reverse. Decided 2026-11-20: the sudo rule (ADR-0062).

**Work** (the way decided with the owner on 2026-11-20, ADR-0062; `stage-4.md` "4.3", "Decided for 4.3c"):
- `provision.sh`: the sudoers rule (`/etc/sudoers.d/factory-dispatcher`, 0440, `visudo -c`: `dispatcher` may run
  `/usr/bin/docker` and the pinned `devcontainer` as `factory`, nothing else, `env_reset`, no `setenv`, its own
  `secure_path`, `runcwd=/` and `DOCKER_HOST` from a root-owned `env_file`; ADR-0062 point 1 as amended); the factory
  checkout `/opt/factory-checkout` at `FACTORY_COMMIT` (root's, 0755), the dispatcher running from it and its clone in
  its home retired (`install-builder-app.sh`'s `check-app` path with it); `/home/factory/tasks` (700, `factory`'s); the
  helper image `buildpack-deps:noble-scm` by digest (`verify-pins.sh`, arm64 and amd64); `FACTORY_STATE_DIR` itself
  (700 and `dispatcher`'s, which #0-275 refuses otherwise; made as `dispatcher`, a link refused, as `.config`) and
  `/usr/bin/flock` checked (#0-275's lock runs it);
  `create.sh` checks all of it; `scripts/factory-admin/build-vm/rollback-start.sh` (starts the rollback's devcontainer
  labelled `factory.rollback=1` with `--id-label`, only on a daemon with no container at all and no `factory.task`
  object, and accepts after `up` only the one container it made, before the logins) and `rollback-exec.sh` (enters it by the label). docs/ai-factory.md "Build VM": the
  rollback by time on the VM, through `rollback-start.sh` (its steps 3-5 and 7),
  the checkout, what `factory` holds (lines 173, 361); README "Infrastructure Hardening": the access and its limits,
  the dispatcher's checkout (lines 761-762).
- `factory`: one starter of container commands (`sudo -n -u factory`, `childEnv`, no secret in an argument); the work
  directory by one-shot helpers (made, filled from the base's bundle with `git clone -b base`, `chown -R -h`, removed
  whole); the product's task configuration read from the base as JSONC, checked against the closed list, the override
  written through the helper's stdin and `devcontainer up --config` with the dispatcher's mounts; the image's
  ID recorded in `task.json`; every call under `timeout` in the container, `docker kill` by the label past it, the task
  BLOCKED; refusal to start while a running container carries `factory.rollback`, checked again after the task's
  labelled network exists and before the task container is made; `cli.mjs sweep`, the sweep alone, named in every
  refusal; at the end and at the next run's start, every container, then network, then volume of the daemon
  but `factory-dispatcher-m2` (a killed run's leftovers, credential and anonymous volumes included) and the work
  directory removed, the result checked; after the build, the image's `devcontainer.metadata` label held to the
  same list, a listed feature's entry equal, whole and value by value, to the entry the factory's list holds for its
  id and the lockfile's digest (`integrity`; ADR-0062 point 4: at `docker-outside-of-docker` 1.10.1 `id`,
  `securityOpt`, `entrypoint`, the socket mount and `customizations`), the values taken from the feature's artifact
  at that digest, never from a label built on the daemon; a feature version the list does not hold refused, naming
  the id, the digest and the differing keys (the owner's path: the factory's list and `FACTORY_COMMIT` first, the
  product's lockfile after); the container and
  every process started in it get their environment from #0-276's allowlisted builder, never `process.env`.
- The task configuration itself is the product's: incident-platform's is #0-282.
- The `FACTORY_COMMIT` move (incident-platform, after `factory` PR #18): `install-builder-app.sh` the dispatcher's env
  file's one author (the two ids and the six `FACTORY_*` settings, each from its one source, a VM provisioned from
  another `provision.sh` refused before the key is written); the dispatcher's bare clone of the product,
  `FACTORY_REPO_DIR` (`stage-4.md` "Decided for #0-277's last part").

**Acceptance criteria.**
AC1. An ADR records the way `dispatcher` reaches `factory`'s Docker and why, the owner's choice: ADR-0062 (done before
     the code).
AC2. On a new VM, `create.sh` checks that `dispatcher` runs a container through `factory`'s daemon by the sudo rule,
     that the rule allows no other program and keeps no variable (`--preserve-env` refused), that `factory` has no
     sudo, that `factory` reads nothing of `dispatcher`'s (as #0-272's AC7), that `/opt/factory-checkout` is root's and
     at `FACTORY_COMMIT`, that the helper image is at its pinned digest, that the dispatcher refuses to start while a
     running container carries `factory.rollback`, that its sweep then removes a credential volume left by a stopped
     rollback, and that `rollback-start.sh` refuses while any container is on the daemon (one of a run's, one
     unlabelled, one labelled `factory.rollback` that `up` did not make).
AC13. After a dispatcher process killed during the gate (its task container and Testcontainers' still running,
     unlabelled ones among them), the next run sweeps them and starts; a rollback started between a run's checks and
     its task container, or still building its image, stops that run or that rollback (tests where the code allows; on
     the VM, recorded).
AC3. A task container is made from a fresh clone, holds `factory` read-only and no credential, and is removed with its
     volumes and its work directory at the end, a BLOCKED end included, and at the next run's start after a kill
     (tests where the code allows; the rest tried on the VM, recorded).
AC4. README "Infrastructure Hardening" names the access and its limits.
AC5. The adapter's `taskImage` is bounded where this step reads it first: the task configuration's path in the
     product, never a value starting with `-` and never leaving the clone; the image `devcontainer up` builds is recorded by its
     ID in `task.json`, and every container of the task runs from that ID, never a tag (tests; from 4.3a's review,
     ADR-0062 point 6).
AC6. The task's commits leave the container only as `git bundle create -` on `docker exec`'s stdout, written into
     the dispatcher's own directory, never read from a file in a directory an agent writes (a test; from the review of
     #0-276's decisions).
AC7. The task's clone shares no inode with `FACTORY_REPO_DIR`: it is made by a one-shot container from a bundle (a test
     that a file of the clone's `objects/` is not one of `FACTORY_REPO_DIR`'s); `FACTORY_REPO_DIR` feeds every push
     through `alternates` (#0-276).
AC8. (Done in the `FACTORY_COMMIT` move, the repository read from `provision.sh`'s `PRODUCT_REPO_URL`.)
     `install-builder-app.sh` passes `--repository profitbuild/incident-platform` to `check-app` once `FACTORY_COMMIT`
     moves past `factory` PR #16 (which made it required); `test-install-builder-app.sh` matches the whole call, the
     option included, not a prefix (review of #0-276, arc-7c42).
AC9. No `docker`, `devcontainer` or container command runs as `dispatcher`: every one goes through the starter of
     `sudo -n -u factory` (a static test, as #0-276's for git); the container's configuration is the dispatcher's: a
     task configuration with a field or value off ADR-0062 point 4's list (`initializeCommand`, `mounts`, a `capAdd`
     outside the set, a `containerEnv` key off the list, `build.options`/`args`/`target`, a `${localEnv:...}` or
     `${localWorkspaceFolder}` in any carried string, a feature or option not listed or
     not at its lockfile digest, a built image whose `devcontainer.metadata` label holds what the list refuses, a
     feature's entry there that differs in any value from the list's entry for its id and digest, `customizations`
     included) is
     refused, and the listed ones are carried (tests, JSONC with comments among them).
AC10. The dispatcher writes nothing in a directory of `factory`'s and mounts nothing of its own state: the clone
     arrives on a one-shot container's stdin, the commits leave on stdout (tests; on the VM, a planted link in the work
     directory is not followed by any write of `dispatcher`'s, recorded).
AC11. A call that outlives its timeout leaves no process in the container, the dispatcher's read of its output ends,
     and the task ends BLOCKED (a test with a call that ignores SIGTERM).
AC12. The work directory is removed whole, dot entries and the directory included, at a task's end and at the next
     run's start after a kill (a test where the code allows; on the VM, recorded).

**Result.** Decided 2026-11-20 (ADR-0062, PR #670), built by incident-platform PRs #671 (#0-282's task
configuration, merge `62a0f019`), #672 (the VM's part, `6f7107bc`), #673 (`FACTORY_COMMIT` moved, the dispatcher's env
file, `f6d73dec`) and #674 (`devcontainer up --config`, `3f26eab6`), and `factory` PRs #18 (the dispatcher's part,
`c5fe3264`) and #19 (`--config`, `648723d3`); tried on the VM made anew from `main` at `3f26eab6` on 2026-11-21
(`stage-4.md` "4.3" Record, "Tried on the VM, the trials", T1 to T4; the first attempt, which found the lockfile's
`EACCES`, in "Tried on the VM, first attempt").
- AC1: ADR-0062, before the code.
- AC2: `create.sh` passed on the new VM (the rule, the two programs, `--preserve-env` and `-D` refused, `factory`
  with no sudo and reading nothing of `dispatcher`'s, the checkout root's at `FACTORY_COMMIT`, the helper at its
  digest); on the VM, `cli.mjs run` and `sweep` refuse while the rollback runs, `sweep` removes a stopped
  rollback's three named volumes, and `rollback-start.sh` refuses with a run's container, an unlabelled one and one
  labelled `factory.rollback=1` that `up` did not make (T4; `test-rollback-scripts.sh` offline).
- AC3: the task container from a fresh clone at the base, `/opt/factory` read-only, no credential among its
  variables, removed with its volumes and work directory at the run's end (T1) and at the next start after a kill
  (T2, T3); a BLOCKED end in `factory`'s tests.
- AC4: README "Infrastructure Hardening", the sudo rule, the rollback by time and their limits (PR #672).
- AC5, AC6, AC7, AC9, AC11: `factory` PR #18's tests (with PR #19's for `--config`); on the VM, the container ran
  from the image's ID recorded in `task.json` and nothing of the clone's own `devcontainer.json` reached it (T2, T3).
- AC8: PR #673 (`check-app --repository`, the whole call in its test).
- AC10: links planted in a killed run's work directory, to two files of `factory`'s and to the dispatcher's state:
  after two sweeps every one of those files unchanged (T2, T3); `factory`'s tests for the stdin and stdout ways.
- AC12: the work directory gone, dot entries and links included, at the end (T1) and at the next start (T2, T3).
- AC13: a dispatcher killed during `up` and one killed with its task container running, an unlabelled container
  among the leftovers: the next start swept them and ran (T2, T3); a run started during the rollback's `up`: the
  rollback refused after its `up` and removed its container, before any login (T4). A rollback caught by the run's
  own second check did not occur in that timing: `factory`'s tests.
- Left, with where each went: `rollback-start.sh`'s header and README's "dispatcher and `factory`'s Docker" narrowed
  to a VM made from PR #673 on (PR #673's round 2; this PR's docs review);
  the `insteadOf` check of the dispatcher's clone not done, why in `stage-4.md` "4.3"; the end-state checks in
  #0-284 and #0-285.

### 0-286. The migration's plan describes only the current stage and goes through states it later removes

**Type:** docs · **Priority:** High · **Status:** Done, PR #677 (2026-11-21) (ADR-0063).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** decisions (ADR-0063, status lines of ADR-0055, ADR-0060, ADR-0062, the ADR index), context (.ai/context/migration.md, .ai/context/migration/m2.md … m9-m12.md, stage-4.md's note), .ai/README.md, CLAUDE.md ("AI factory"), docs/ai-factory.md, BACKLOG.md

**Problem.** ADR-0055 names the stages, but a stage's plan is written only when it starts: stages 5–10 have one line
each in `migration.md` ("gap: all of it"), so what is built, where and in which order cannot be read anywhere. The
plan also builds work that a later stage removes: the rollback that shares the VM by time (ADR-0062 point 5), a
`backlog-md` queue kind in the dispatcher, the review panel ported into the build VM (4.4) and moved again (stage 5)
after a shadow run, and 2–3 items per factory change. The owner's aim (2026-11-21) is the end state, quickly; the
intermediate states may be skipped where that does not harm the migration.

**Work.** The owner's decisions of 2026-11-21 (D1–D6, G1–G4), taken in an interactive session on an analysis of
stages 0–4 against ADR-0055's target, recorded as ADR-0063; `migration.md` rewritten as steps M1–M12; a plan file for
every remaining step; items #0-287 to #0-307 for the steps (M2 and M3 one per pull request); existing items moved to
their steps.

**Acceptance criteria.**
AC1. ADR-0063 records D1–D6 and G1–G4 and amends ADR-0055 (stages, rules), ADR-0060 D7/D8 and ADR-0062 point 5; each amended ADR's status line names it, and the ADR index has its row.
AC2. `.ai/context/migration.md` maps steps M1–M12 to their items, and every remaining step has its plan file under `.ai/context/migration/` (M2–M8 in parts, M9–M12 as an outline), each part saying what, where and its check, each file its exit.
AC3. Items #0-287 to #0-307 exist: M2 and M3 one per pull request under their umbrellas, M4–M8 one per step, M9–M12 one umbrella; the existing items ADR-0063 moves name their step or deferral.

### 0-278. The product's code runs only from `main` (step 4.3d)

**Type:** ci · **Priority:** High · **Status:** Done, PR #679 (2026-11-21) (migration stage 4, step 4.3d, M1 under ADR-0063; PR #678, `factory` PR #20; ADR-0060 D6, D7 and D8, amended
by this item's decisions on 2026-11-21).
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-277
**Touches:** the repository `profitbuild/factory` (the adapter and the product's files read from the base commit, the
`trustedPaths` check, the product's commands from the base's blobs in the task container, the item's lock, `push.mjs`'s
checks of `FACTORY_REPO_DIR` (AC7), `bin/check-app.mjs` (AC8), tests; its first tag `v0.1.0`, the owner's), factory
(`.factory/adapter.json` (new), `.ai/rules/protected-paths.md` (`.factory/` Owner-only), `.github/workflows/factory-guards.yml`
(the adapter validated), `scripts/factory-admin/build-vm/` (`create.sh` or `verify-pins.sh`: the tag at
`FACTORY_COMMIT`; `install-builder-app.sh` if AC8 drops `--repository`): owner-only), decisions (ADR-0060 D6, D7, D8
amended, this item's decisions PR), root (`stage-4.md` "4.3" and "4.7", README "Infrastructure Hardening")

**Migration (ADR-0063, 2026-11-21):** this is step M1. The `backlog-md` queue kind is not grown beyond what these decisions need: it goes at M5.

**Progress (2026-11-21):** `factory` PR #20 merged (`b5e29d83`); this repository's side in PR #678 (`a492170c`,
`stage-4.md` "Done for 4.3d"); the tag `v0.1.0` created by the owner at `b5e29d83`
(2026-11-21, `verify-pins.sh` passed). Done: the VM recreated at `b5e29d83`, and the trial,
run `20261121T121255Z-adc1c7` to the end of its task container from base `a492170c` (`stage-4.md` "Done for 4.3d, its
trial"); AC11's
`protectedPaths` half moved to #0-305 (M3.1), with the Owner-only check it serves.

**Problem.** The dispatcher will run the product's own scripts (for incident-platform `run-tests.sh` and
`changed-paths.sh`) and read the product's adapter. Read from a task's branch, a task could rewrite the scripts that
judge it, or shrink the `trustedPaths` that protect them. Run as `dispatcher`, the product's code, `main`'s too, would
run as the uid that reads builder-app's key (ADR-0062 point 4: no product code on the host). And `next-item.sh`
calls `gh pr list` for its locks, while a container holds no token.

**Decided with the owner (2026-11-21, `/research` of #0-278; ADR-0060 D6, D7, D8 amended; `stage-4.md` "Decided
for 4.3d"):** no product code runs as `dispatcher`; the adapter and every product file the dispatcher reads come from
the base commit of its clone of `main`, as blobs of the git tree; the refusals are the dispatcher's own code; the
product's commands run only in the task container, from the base's blobs; until stage 7 the owner names the item
(`next-item.sh` in the owner's session), so the dispatcher runs no queue command and `next-item.sh` is unchanged; the
lock is the dispatcher's own check of the open pull requests; `factory` gets its first tag, `v0.1.0`, the version the
adapter names. Minimum for the intermediate state (the queue until stage 7), the end state's mechanisms done whole.

**Work.**
- `factory`:
  - the adapter read from `.factory/adapter.json` at the task's base commit in `FACTORY_REPO_DIR`, as a blob (as
    `readTaskConfig` reads the task configuration, #0-277), checked against the schema; `run --adapter <path>` kept for
    the trial only, refused once the product holds its adapter, or dropped (decided in its pull request);
  - every path of the adapter resolved in the base's git tree, an entry that is a symlink on the way or at the path
    refused, and every command's script under a path of `trustedPaths`;
  - a branch that changes a path of `trustedPaths` refused: `git diff --name-only` of the base and the head in the push
    repository (#0-276), the dispatcher's git and flags, compared with the base's adapter; one function, which 4.5's
    Owner-only check (ADR-0060 D7, amended) extends with the `protectedPaths` lists;
  - the product's commands (`gate`, `changedPaths`) run in the task container from the base's blobs of
    `trustedPaths`, put into a fresh directory of the container before each run (`docker exec`, through the starter of
    #0-277), with the clone as the working directory; the product's root as `cwd`, a script whose last segment is `.`
    refused (from 4.3a's review);
  - before a task starts, its item refused when an open pull request's head branch contains `/<id>-`, or when one of
    the dispatcher's own tasks not ended holds it; the open pull requests listed with builder-app's token through the
    retry helper (#0-261), every page, a list not read whole refusing the start; `run` without `--item` refused in v0;
  - the first tag, `v0.1.0`, on the commit `FACTORY_COMMIT` names (the owner's: tags are admin-only).
- incident-platform:
  - `.factory/adapter.json` (moved here from 4.7): the gate `scripts/factory/run-tests.sh`, changed-paths
    `scripts/factory/changed-paths.sh`, the queue as today's files (read by nothing until stage 7), the protected
    paths `.ai/rules/protected-paths.md`, `trustedPaths` `scripts/factory/` and `.factory/`, `taskImage`
    `.devcontainer/task.json`, profile `spring-boot`, `factoryVersion` `v0.1.0`; validated by Factory guards against
    `factory`'s schema; `.factory/` added to the Owner-only list;
  - `create.sh` or `verify-pins.sh` checks that `factoryVersion`'s tag is at `FACTORY_COMMIT` (two pins, held equal);
  - README "Infrastructure Hardening": the control (AC4).
- Both sides of a rule kept in step (review round 1 of this item's decisions, ARC-02): the lock rule (`/<id>-` in a
  head branch) and the `protectedPaths` format each live in `next-item.sh` and `_protected.sh` and in the dispatcher;
  the dispatcher's tests read fixtures taken from the product's real files (`.ai/rules/protected-paths.md`, the
  branch names `next-item.sh`'s tests lock on), so a change of either side fails a test (AC11).
- The new checks recorded (ARC-07): Factory guards' validation of `.factory/adapter.json` and the VM side's check of
  the tag at `FACTORY_COMMIT` go into an ADR amendment in the pull request that adds them.

**Acceptance criteria.**
AC1. A task branch that changes a path of `trustedPaths` is refused before its gate runs, by the dispatcher's own
     check, no product code run for it (a test).
AC2. The commands run are the base's, shown by a test where the branch's copy differs, and by one where the
     container's copy is changed after the branch's last commit.
AC3. The adapter is read from the base commit, never from a branch nor from the work directory: a test where the
     branch's `.factory/adapter.json` drops a path of `trustedPaths`, and the task still refuses a change to it.
AC4. README "Infrastructure Hardening" names the control: a task cannot change the scripts that judge it nor the
     adapter that names them, and no product code runs as `dispatcher`.
AC5. A path the adapter names that is a symlink, or reaches one through a symlinked directory, in the base's tree is
     refused, read from the tree's entries, never from a checkout; the schema checks spelling only (tests; from 4.3a's
     review).
AC6. `changed-paths` is advisory: it runs in the task container, from the base's blobs, and no refusal of the
     dispatcher rests on what it prints (a test that a refusal comes with no run of it).
AC7. (The way is taken in #0-277's `FACTORY_COMMIT` move: the clone is the dispatcher's alone, a bare clone in its
     home of mode 700, made by `provision.sh` as `dispatcher` and checked to be the product's; what is left is the
     test, and that no product code runs as `dispatcher`, which ADR-0060 D6 as amended holds. A bare clone has no
     `remote.origin.fetch`: the update before a run names `+refs/heads/main:refs/heads/main` itself.)
     Who may write `FACTORY_REPO_DIR` is decided and held: through `alternates` its objects feed every push (#0-276),
     which checks `objects`, `objects/info` and `objects/pack` but not the loose-object directories or the pack files;
     those are checked the same way, or the clone is shown to be the dispatcher's alone (a test).
AC8. `check-app` takes the repository from the adapter at the base of the dispatcher's clone (`--adapter-from-repo`
     or its pull request's name for it), and `install-builder-app.sh` passes no `--repository` of its own: one source
     of the repository a token is narrowed to (review of #0-276, #0-277 AC8).
AC9. A run whose item an open pull request holds (a head branch containing `/<id>-`), or one of the dispatcher's own
     tasks not ended, is refused before any container; a list of pull requests not read whole refuses it too; `run`
     without `--item` is refused (tests with a fake API, two pages among them).
AC10. `factory`'s tag `v0.1.0` is at `FACTORY_COMMIT`, checked on the VM's side; the adapter's `factoryVersion` names
     it, and Factory guards validate the adapter against `factory`'s schema.
AC11. The dispatcher's lock check and its `protectedPaths` parser are tested against fixtures copied from the
     product's `.ai/rules/protected-paths.md` and from the branch names `next-item.sh`'s tests lock on, and the copies
     are held equal to their sources (#0-268's copy check, or a test of the product's that reads `factory`'s fixtures).

### 0-280. The gate's schema in `factory` and `run-tests.sh` here are checked against each other by nothing

**Type:** ci · **Priority:** Medium · **Status:** Done, PR #680 (2026-11-21) (found by the review of `factory` PR #15, #0-275, 2026-11-20).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** #0-275, #0-278 (its Lint Workflows
step's checkout of `factory` at the adapter's version)
**Touches:** factory (.github/scripts/test-run-tests.sh, check-gate-answers.mjs (new), .github/workflows/ci.yml: Lint
Workflows: owner-only), decisions (an amendment of ADR-0061), root (`.ai/context/infrastructure.md`, README, CLAUDE.md
"Commands")

**Migration (ADR-0063, 2026-11-21):** step M2, before #0-301 reads a gate's answer.

**Problem.** `factory`'s `schemas/gate.schema.json` is the contract of `run-tests.sh`'s answer (status, exitCode,
modules, log, head, artifact, summary), with `additionalProperties: false`. A field added to `run-tests.sh` here, or
one renamed, would make every gate answer refused once 4.4's flow reads them, and nothing in either repository checks
the two against each other until then (FAC-A01's spirit: a contract kept in one repository, its producer in another).

**Decided with the owner (2026-11-21, `/research` of #0-280, then aligned with #0-278's choice A(a); ADR-0061
amended):** the real answers, not samples, held to `factory`'s own `checkGateAnswer`, the dispatcher's, at the version
the adapter pins (its tag at `FACTORY_COMMIT`), never `factory@main`.
- `test-run-tests.sh` keeps every answer its cases make, each the real output of one path of `run-tests.sh`.
- In Lint Workflows, the step "The test gate's answers keep factory's contract" follows #0-278's "The adapter keeps its
  factory version's schema" and reads its checkout: one clone, one validator. `check-gate-answers.mjs` runs that
  version's `checkGateAnswer` on every answer, after a canary answer it must refuse; a refusal is exit 1, a check not
  made (no checkout, no export, another error, an unreadable answer) exit 3, never a pass.
- A difference always fails: the producer and the pin are both this repository's, so only a pull request here makes
  one. No warning case.
- Why not the first plan (option B: the schema read as data with a subset of JSON Schema here, fetched by commit id):
  each way the subset differs from the dispatcher's validator is a case where CI passes and every task's gate is
  refused (its review found five); each keyword `factory` adds would turn CI red until the subset grows; a fetch by id
  takes any commit of the fork network. Running the pinned code adds no reach: the build VM runs it beside
  builder-app's key.
- Leans on `factory`'s `dispatcher/src/adapter.mjs` exporting `checkGateAnswer` and `AdapterError`: a change there fails
  the version's move loudly (exit 3).

**Acceptance criteria.**
AC1. A field added to or removed from `run-tests.sh`'s answer, without the schema in `factory`, fails a pull request
     here; the shapes of today pass (tests: every case's answer checked, and `run-tests.sh` itself given one more field
     in `stop()`).
AC2. The check cannot pass by not checking: a checker that takes a canary answer, one that refuses it with another
     error, one that takes a taken answer with one field more, one that throws on an answer, a checkout with no
     `checkGateAnswer`, no checkout, or an answer that is not JSON, is exit 3; a refusal is exit 1 and names the answer
     and `factory`'s reason (tests, against fake checkouts).
AC3. The checker is `factory`'s at the adapter's `factoryVersion`, from #0-278's checkout, whose tag is `FACTORY_COMMIT`
     (#0-278's step compares the two before it checks the tree out, so a mismatch leaves no code to run); the step runs
     after every step that holds a token, and fails without that checkout.

### 0-299. The build agents' definitions are not in `factory`'s plugin (migration step M2.0)

**Type:** ci · **Priority:** High · **Status:** Done, PR #683 (2026-11-21).
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-278
**Touches:** the repository `profitbuild/factory` (.claude-plugin/, agents/, hooks/, a test, CI), factory (CLAUDE.md, owner-only: what the factory's agents need of this product)

**Problem.** ADR-0060 D5 loads the factory into a task container as a read-only plugin from `/opt/factory`, but
`factory` holds no agent definition (only `.claude/settings.json`, checked 2026-11-21). The build agents exist only in
incident-platform, and their text names this product's paths and rules (`.ai/rules/implementation.md`, `.ai/work/`,
`BACKLOG.md`, `scripts/factory/run-tests.sh`), which `factory` may not (ADR-0055). Claude Code ignores a plugin
agent's frontmatter `hooks:`, so `foreground-bash` (the turn budget, #0-206) would be lost in a plain move.

**Decided with the owner (2026-11-21, `/research` of #0-299):** option C, product-neutral agents in `factory`'s plugin,
and way (a) for product knowledge: the agent's text starts by reading the product's `CLAUDE.md` (with Read, whether
or not it loads by itself) and reads what it points to; no adapter field until a product needs another entry point.
The architect's boundary hooks are not ported: its write scope becomes the dispatcher's check in #0-302 (review round 1
of this plan, the owner's option (b)). The old path's three definitions stay here until M4
(#0-290). The plan was corrected in `migration/m2.md` M2.0 before any code.

**Work.** `migration/m2.md` M2.0: in `factory`, the plugin with the three product-neutral agents (no commit: M2.4),
`hooks/hooks.json` with `foreground-bash`, and a test of product neutrality; here, `CLAUDE.md`'s part for the
factory's agents. The `spring-boot` profile stays in the product's rules until M6.1 (#0-294).

**Acceptance criteria.**
AC1. `factory`'s `agents/` names no path, module or rule of incident-platform, and no agent holds a frontmatter `hooks:`
     (a test in `factory`, with refused patterns that include this product's).
AC2. A `claude --plugin-dir` session's init event lists `factory:architect`, `factory:implementer` and
     `factory:implementer-light`, and the plugin's `foreground-bash` refuses a Bash call in the background (recorded in
     `m2.md`).
AC3. `CLAUDE.md` names, for the factory's agents, where this product keeps a plan, an ADR and the rule files a task
     reads, so the product-neutral agents find them by way (a); its "AI factory" line no longer sends them only to
     `.claude/agents/`, the old path's copies.
AC4. The old path is untouched: `.claude/agents/architect.md`, `implementer.md`, `implementer-light.md` and their
     tests (`test-autopilot-workflow.mjs`, `check-hook-entries.rb`, `check-agent-commands.rb`) are unchanged and pass;
     #0-290 (M4) removes them.

### 0-249. Claude Code in the devcontainer image is whatever version was current at build time

**Type:** ci · **Priority:** Medium · **Status:** Done, PR #688 (2026-11-21), with #0-283 (ADR-0065). Found with #0-248 (owner, 2026-11-14).
**Option to weigh (ADR-0064 point 5, 2026-11-21):** Claude Code run by absolute path from a read-only, root-owned
mount the factory provides, at the pinned version, rather than installed by the product's image into the agent
user's `~/.local/bin`. It would close the binary's part of ADR-0064's residual. It would also amend ADR-0062 point 4
again (a new mount) and tie a factory-supplied binary to the image's userland.
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** —
**Touches:** factory (.devcontainer/Dockerfile, owner-only), the repository `profitbuild/factory` (.devcontainer/Dockerfile,
which installs Claude Code the same way since #0-269), docs (docs/ai-factory.md "Pinned versions"), root
(.ai/decisions/ ADR-0039 amended, if the floor 2.1.295 becomes a pin)

**Migration (ADR-0063, 2026-11-21):** step M2, with #0-283.

**Problem.** `.devcontainer/Dockerfile` installs Claude Code with `curl -fsSL https://claude.ai/install.sh | bash`, the
newest release at the moment the image is built; `DISABLE_AUTOUPDATER` only stops it from moving afterwards. So two
images built on different days run different versions, and nothing records which: the build VM's image (built
2026-11-14) runs 2.1.325, the Mac's devcontainer an older one, and the isolation check that passed on the Mac failed
on the VM (#0-248). `docs/ai-factory.md` "Pinned versions" says Claude Code "is pinned to the version the
devcontainer image was built with", which is true of one image, not of the factory; a change of agent behaviour
arrives with a rebuild, unreviewed, while every other tool of the factory is pinned and bumped in a PR (ADR-0033).

**Approach.** Install an exact version (the native installer takes one: `bash -s <version>`), held in one place the
Dockerfile reads, bumped in a PR like the other pins, with the seed-bugs benchmark run before a bump is trusted (as
"Pinned versions" already asks); check it in the preflight (the floor of ADR-0039 becomes the pinned version, or the
pin is checked beside it) and, if Renovate can read it, let it propose bumps. Decide whether the installer script
itself, fetched from claude.ai at build time, is checked against a digest.

AC1. Two images built from the same commit run the same Claude Code version, the one named in the repository.
AC2. A bump is a change to that one place, in a PR; `docs/ai-factory.md` "Pinned versions" says how.
AC3. The preflight refuses a Claude Code other than the pinned version (or below it, if the owner keeps a floor), and
says which it found.

**Decided with the owner (2026-11-21, `/research 0-249 0-283`):** option A, the pin in the image from Anthropic's
signed manifest, the binary root's in `/usr/local/bin`; an exact version in the preflight. Not the factory's mount
(ADR-0064 point 5), left open: the owner's container has no such mount, so the image needs the pin anyway (ADR-0065).

**Resolution.** `.devcontainer/claude-code.pin` holds the version (2.1.328, the version spike #0-300 measures on),
the key's fingerprint and the linux-x64 and linux-arm64 SHA-256; `.devcontainer/install-claude-code.sh` installs only
from a manifest that key signed (key in `.devcontainer/keys/`, its fingerprint matched at its URL, in the
documentation and on keys.openpgp.org), the binary's hash compared with the pin before it runs, as root's
`/usr/local/bin/claude`; `DISABLE_UPDATES=1`, `~/.local/bin` no longer first on the image's `PATH` (`dev`'s own shell files can still put it
there, ADR-0065). ADR-0039 point 3 amended.
- AC1: the image installs the pin's binary or fails its build (trial 2026-11-21 on the Mac, arm64: `claude --version`
  2.1.328, `/usr/local/bin/claude` root's 0755, not writable by `dev`; `claude update` answers "Updates are disabled").
- AC2: `docs/ai-factory.md` "Pinned versions" says how to bump; Lint Workflows' `--check` (`ci.yml`) holds the pin to the signed
  manifest (passes on 2.1.328), `test-install-claude-code.sh` the script's refusals (a hash the manifest does not
  list, a tampered or foreign-signed or other-version manifest, a revoked key, a key file holding another key, a
  served binary not the pin's, the pin's forms).
- AC3: the preflight refuses a running version other than the pin's, naming both, and a pin below 2.1.295
  (`test-preflight.sh`).
- `profitbuild/factory`'s own `.devcontainer/Dockerfile` (in Touches) is #0-311: another repository, changed in its
  own pull request.
- The key's weekly watch is #0-312 (review round 1, architecture: `watch-signing-keys.sh` reads `.github/keys/` and
  GitHub sources only).

### 0-283. The devcontainer image lets `dev` widen its firewall and installs Claude Code unpinned

**Type:** ci · **Priority:** Medium · **Status:** Done, PR #688 (2026-11-21), with #0-249 (ADR-0065). Found by the review of #0-282, 2026-11-20.
**Option to weigh:** Claude Code from a factory-provided read-only mount instead of the image's install (ADR-0064
point 5, #0-249's note).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** —
**Touches:** factory (.devcontainer/Dockerfile, .devcontainer/init-firewall.sh, their checks: owner-only), README
"Infrastructure Hardening"

**Migration (ADR-0063, 2026-11-21):** step M2, with #0-249.

**Problem.** The image `.devcontainer/Dockerfile` builds is the owner's container and, since #0-282, every task
container. Two things in it predate that and now reach every task:
- the sudoers line lets `dev` run `/usr/local/bin/init-firewall.sh` with any arguments, and the script adds each host
  argument to its allow-list, so code in a container opens a host by `sudo /usr/local/bin/init-firewall.sh <host>`
  (FAC-S02; on the VM the egress chain still bounds it to the VM's list);
- Claude Code is installed by `curl -fsSL https://claude.ai/install.sh | bash`, no version or checksum pinned.

**Work.** The sudo rule held to the arguments the owner's container passes (the ntfy host) and none in a task
container (for example a fixed argument list, or the script ignoring arguments when the task's label is set); Claude
Code installed at a pinned version with its checksum, bumped as the other pins are.

**Acceptance criteria.**
AC1. In a task container, `sudo /usr/local/bin/init-firewall.sh <host>` opens no host (a test or a VM trial, recorded).
AC2. The owner's container still opens its ntfy host.
AC3. Claude Code's install is pinned by version and checksum, and the pin is checked as the other tools' are.

**Decided with the owner (2026-11-21, `/research 0-249 0-283`):** S2, not two sudoers lines with the ntfy host baked
in: a server changed on the host without a rebuild would make sudo refuse, the script would never start and the
container would run with no firewall, as nothing would set its fail-closed trap. The host in a root-owned file of the
image makes that mismatch impossible (ADR-0065).

**Resolution.** Sudoers `dev ALL=(root) NOPASSWD: /usr/local/bin/init-firewall.sh ""` (no arguments, `visudo -c`);
the script refuses an argument after its trap (all DROP) and reads its one extra host from
`/etc/factory-firewall/extra-hosts`, written at build from `FACTORY_NTFY_SERVER` (`devcontainer.json`'s `build.args`;
`task.json` passes none); `notify.sh` has no default server. Found by the trial: `dev` was still in the base image's
`sudo` group (uid 1000 renamed from `ubuntu`); it leaves `sudo` and `admin`. Claude Code: #0-249.
Trial 2026-11-21 on the Mac (`docker build`, test tags, `--cap-add NET_ADMIN,NET_RAW`, as `dev`):
- AC1: the image built without a server (a task container's): `sudo -l` lists only `init-firewall.sh ""`;
  `sudo -n /usr/local/bin/init-firewall.sh example.com` is refused ("a password is required", exit 1);
  `/etc/factory-firewall/` holds no file; `sudo init-firewall.sh` brings the firewall up and `ntfy.sh` and
  `example.com` are refused. Root running the script with an argument ends with every policy DROP.
- AC2: built with `FACTORY_NTFY_SERVER=https://ntfy.sh/`: `extra-hosts` holds `ntfy.sh` (root's, 0644), the firewall
  opens it (HTTP 200) and still refuses `example.com`; an invalid server (`https://bad_host!x/`) fails the build.
- AC3: #0-249.
Not tried on the VM: it holds spike #0-300; the trial of the dispatcher's task container is #0-284's AC8, on a VM made
anew from `v0.1.2` after the spike.

### 0-284. The task container is checked before anything runs in it, and its refusals hold none of the agent side's text

**Type:** ci · **Priority:** Medium · **Status:** Done, PR #691 (2026-11-22). Code: `factory` PR #22 (`b3960cd8`) and PR #24
(`e1197081`), pinned `v0.1.3`; AC8 passed on its second trial on the VM, the first refused on `OomScoreAdj`
(`m2.md` Record).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium · **Depends on:** #0-277
**Touches:** the repository `profitbuild/factory` (the dispatcher's task container, `daemon.mjs`'s refusals, its
starter, and their tests, and its README), decisions (ADR-0062 points 4 and 6, amended before the code), root (README
"Infrastructure Hardening", the pin and the tag once `factory` holds the code, `.ai/context/migration/m2.md`)

**Migration (ADR-0063, 2026-11-21):** step M2 (was 4.4), before #0-301's first agent call.

**Problem.** The dispatcher checks the image's `devcontainer.metadata` label and the container's mounts, privilege and
capabilities only after `devcontainer up` has built the image, created and started the container and run the
configuration's `postCreateCommand` and `postStartCommand` with the merged metadata. An entry the closed list would
refuse (`privileged`, `mounts`, `securityOpt`, from a Dockerfile `LABEL` or a poisoned build cache of `factory`'s
daemon) has taken effect by then, inside ADR-0057's boundary. The check after `up` reads `Privileged`, `CapAdd` and
`Mounts` only, not `HostConfig.SecurityOpt`, `PidMode`, `NetworkMode`, `IpcMode`, `Devices` or `UsernsMode`.
The same checks' refusals (round 2 of PR #18's review) still quote text the agent's side can shape through `factory`'s
image store and daemon: a label's keys and a mount's destination reach `task.json`'s reason, container and volume names
the dispatcher's stderr; from 4.6 a task holds a token such text could carry. Nothing holds the rule PR #18 set (no
stderr of that side in a refusal or a record): the starter still returns a call's stderr, so 4.4's phases could quote it
unnoticed, and `factory`'s README says a static test holds it, which checks only the one starter. With stderr dropped,
the owner sees only a failed call's command and exit code on the VM. And the refusal of a feature's label entry names
its id and digest, not the differing keys ADR-0062 point 4 says.

**Decided with the owner (2026-11-21, `/research` of #0-284, option A with A1; ADR-0062 points 4 and 6 amended):**
- `devcontainer build` with an `--image-name` unique per `runId`, the image's ID read once from it, then everything by
  the ID: the label held to the closed list, the ID recorded, `devcontainer up` from a configuration holding only
  `{ image: <ID> }` (no `build`, no `features`, which would build another image on the checked one), and after it the
  container's `Image` equal to the ID. Nothing of the label or the configuration runs before the check, and a new task
  and a resumed one take one path. A retag of the name between the build and the read is, from M5, part of the shared
  daemon's risk ADR-0063 G1-b accepts (review round 1 of these decisions). Not the dispatcher making the container itself (`docker create`,
  then the lifecycle by `docker exec`), which would rewrite the devcontainer spec's merging, the feature's entrypoint and
  the hooks, and reverse ADR-0062's `devcontainer` without the end state needing it (stage C pulls the image by digest,
  and `up` from it stays).
- `HostConfig` held whole by a closed table of its fields (the dispatcher's value or Docker's default, `Runtime` `runc`
  among them; a field off the table with a value other than its default refuses), not by a difference against a
  reference container, which would carry `factory`'s `daemon.json` into the reference and hide it.
- The daemon's own options read before `up`: `docker info`'s `SecurityOptions` hold `seccomp` with `profile=builtin`,
  `rootless` and `cgroupns`, and its default runtime is `runc` (probed on the build VM, Docker 29.9.3), so a `daemon.json`
  the agent's side wrote refuses the task before any container.
- Refusals name a position, a count or an ID the daemon assigns, never a name, key, path or capability it returned;
  the sweep's refusals in `daemon.mjs` name containers, networks and volumes by ID. The rollback's refusal is left as it
  is: it goes with the rollback at M4 (#0-290), and the intermediate state gets no work it does not need.
- The starter keeps a call's stderr from every caller: bounded, in a mode-600 file under the run's state directory, its
  path in the refusal of a failed call.
- A feature's differing entry is refused naming the keys of the factory's list whose values differ and the count of
  keys off the list (those are the daemon's text, not named), so AC7 and AC4 do not contradict each other.
- Not reached here, kept for #0-285: a daemon default that neither `HostConfig` nor `docker info` shows.

**Work.** In `factory`: `devcontainer build` under `--config` (where its lockfile goes, tried on the VM as #0-277's
`up` was), the label checked, the image's ID recorded in `task.json`, then `up` from it; `checkContainer` holding
`HostConfig` by the table; every refusal of `task-container.mjs`, `task-config.mjs`'s `checkImageMetadata` and
`daemon.mjs` reworded to positions, counts and IDs; the starter returning no stderr, only the path of its bounded copy;
`factory`'s README naming what holds it. Here, once `factory` holds the code: `factoryVersion` and `FACTORY_COMMIT` moved
together, README "Infrastructure Hardening", a trial on the VM.

**Acceptance criteria.**
AC1. No lifecycle command of a task configuration, and no entry of the image's label, takes effect before the label
     passed the closed list: the build is a call of its own, under an image name unique per `runId`, and a label the
     list refuses ends the task before any container exists (a test).
AC2. A new task and a resumed one start their container the same way, from the image ID: `up`'s configuration holds
     `image` and no `build` or `features`, and a container whose `Image` is not the recorded ID is refused (tests).
AC3. The container's `HostConfig` is held by a closed table: each field the dispatcher's value or Docker's default
     (`Runtime` among them), a field the table does not hold refused unless it has its default (each a test, one with a
     field the table lacks); and before `up`, a daemon whose `docker info` security options or default runtime are not
     the expected ones refuses the task (tests with each changed).
AC4. No refusal, `task.json` reason or line of the dispatcher's stderr holds a label key, a mount destination, a
     capability or an object name the daemon gave, the sweep's refusals in `daemon.mjs` included, the rollback's not
     (it goes at M4) (tests with a planted secret-shaped value in each).
AC5. No module of `src/` but the starter can read a call's stderr: the starter returns none (a test of its result's
     shape), and `factory`'s README says so.
AC6. A failed call's stderr is kept, bounded, in a mode-600 file of the run's state directory, which the refusal names
     by path (a test).
AC7. The refusal of a feature's label entry names the keys of the factory's list that differ and counts the keys off
     the list, naming none of them (a test).
AC8. A trial on the VM starts a task's container through the new order, from the factory version that holds it
     (recorded in `m2.md`).

### 0-300. How a plugin's agent runs as `claude -p`'s main thread is not known (migration step M2.1)

**Type:** ci · **Priority:** High · **Status:** Done, PR #691 (2026-11-22). The spike in `factory`'s container is done
(`factory` PR #23, 2026-11-21): F3 chosen, ADR-0064 amended (AC1, AC4, AC2 and AC3 for that container). The VM's
halves of AC2 and AC3 moved to #0-301 (its AC4, the owner's decision, 2026-11-22): they need a Claude credential in the
task container, which ADR-0062 point 5 keeps off until M3.5, so #0-301's first call on the VM measures them, the
Work's VM step below included.
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** #0-299
**Touches:** the repository `profitbuild/factory` (a spike script under dispatcher/testing/), context (.ai/context/migration/m2.md's Record), decisions (ADR-0064, amended with the spike's result)

**Problem.** M2's agent call needs the plugin's `implementer` as the main thread of `claude -p` in a task container,
with no setting of the clone's taking effect while its `CLAUDE.md` still loads. Each call is a new session, and it
reads two places the previous call of the same task can write:
- the clone's `/workspace/.claude/` (Claude Code's "project" and "local" sources);
- the run's volume `/home/<user>/.claude`, mounted by `dispatcherMounts` (the "user" source).

From there a branch could set `disableAllHooks: true` and drop `foreground-bash` (#0-206's turn budget), add hooks,
allow rules or an agent, or change `model`. And Claude Code ties the clone's `CLAUDE.md` to the same "project"
source as its settings and agents, so `--setting-sources user` drops it.

**Answered already** (2026-11-21, #0-299's measurements, `m2.md` Record): `-p --agent factory:implementer` runs the
plugin's agent, its init event lists the agents, tools and no `plugin_errors`, and the plugin's hook runs in it.

**Decided with the owner** (2026-11-21, `/research` of #0-300; ADR-0064):
- **Managed settings.** The factory's managed settings are mounted read-only on the task container's whole
  `/etc/claude-code`, which also covers a `managed-settings.d/` an image could carry. They hold:
  - `allowManagedPermissionRulesOnly: true`, so the call's permission rules live there only;
  - `strictPluginOnlyCustomization: true` (the object form is invalid on Claude Code 2.1.328, the spike);
  - `disableAllHooks: false`;
  - never `allowManagedHooksOnly` (it blocks plugin hooks) or `disableSideloadFlags` (it rejects `--plugin-dir`).
- **The call's environment closed:** `docker exec … env -i` with a list of the variables the call needs, as
  `factory`'s `childEnv` does, so the image's `ENV` (`CLAUDE_CONFIG_DIR`, a `CLAUDE_CODE_*` variable) cannot move a
  source of configuration around the managed settings (review round 1 of these decisions).
- The managed settings' mount amends ADR-0062 point 4's list of mounts. They also hold `strictKnownMarketplaces: []`,
  and the init event's `plugins` must be exactly the factory's.
- The call's environment list also carries the accepted `containerEnv` and `DISABLE_AUTOUPDATER=1` as literals.
  `timeout` and `env -i` are run by absolute path.
- What it protects against: configuration left in files, not code a previous call of the same run ran in the container
  (`claude` in the agent user's `~/.local/bin`, root through the socket).
  - A run is one `cli.mjs run` invocation. Its container dies with it, a resume makes a new one, and review fixes
    are a new run.
  - Across runs that code still reaches through `~/.m2` and the daemon's image store and build cache, which
    ADR-0062 accepted (#0-285).
  - The boundaries against it are outside the container: the dispatcher's commit check, the PR's CI, the review and
    the push. The gates inside the container count only against honest code.
  - The `env -i` literals are not secret.
  - Claude Code from a read-only mount is the direction for #0-249/#0-283.
- **`--restricted` on top**, only if the spike shows it keeps the clone's `CLAUDE.md`, `--plugin-dir`,
  `--agent factory:<name>` and the plugin's hook, with Bash named in `--tools`. Otherwise the call runs on the managed
  settings alone, and ADR-0064's amendment lists the keys they pin.
- **The probe's successor.** The call's `stream-json` init event, checked whole before the answer, is ADR-0058's
  successor on the dispatcher's path:
  - `agents`, `plugins`, no `plugin_errors`;
  - `tools`, `model` and `permissionMode`;
  - `claude_code_version`.

  The plugin's hooks are measured at each pinned Claude Code version, not probed per call.
- **Not taken:**
  - the clone's `CLAUDE.md` as `--append-system-prompt-file`, a copy that loses subdirectories, imports and rules;
  - hiding `/workspace/.claude` under a mount, which shows as deletions in the clone;
  - `allowManagedHooksOnly` with the hook moved into managed settings;
  - a `SessionStart` liveness hook.

**Work.** `migration/m2.md` M2.1: the spike in `factory`'s container (after #0-284's code leaves it), then the same
on the VM in a task container, in one session with #0-284's AC8. What it measures, with a planted clone:
- its `.claude/settings.json` and `~/.claude/settings.json` each hold `disableAllHooks: true`, a hook of their own,
  an `implementer.md`, an `env` block (`CLAUDE_CONFIG_DIR`, a `CLAUDE_CODE_*` variable), and a second plugin through
  `extraKnownMarketplaces` and `enabledPlugins`;
- `~/.claude/CLAUDE.md`, `~/.claude/rules/`, an output style and `~/.claude.json` are planted;
- its `CLAUDE.md` holds a marker.

The steps:
1. under the managed file alone: the marker repeated, the planted hook and agent with no effect, the plugin's hook
   refusing `run_in_background`;
2. the same with `--restricted` and `--tools` naming each tool of the agent's frontmatter;
3. the init event of each, with the agent with and without Bash.

ADR-0064 is then amended with the chosen form. #0-301 writes the managed file, its mount, the flags and the check.

**Acceptance criteria.**
AC1. `m2.md`'s Record holds the chosen form of the call (with or without `--restricted`, by ADR-0064 point 2's rule)
     and the init event of one recorded call.
AC2. The successor of ADR-0058's probe is decided (ADR-0064, done in this item's decisions) and the spike records the
     init event's fields it checks, on the VM's Claude Code.
AC3. The spike records, for each form measured, on `factory`'s container's Claude Code and on the VM's:
     - whether the clone's `CLAUDE.md` loads;
     - whether any of the planted set takes effect;
     - whether `--plugin-dir` loads under `strictKnownMarketplaces: []`;
     - whether the plugin's hook still refuses `run_in_background`.
AC4. ADR-0064 is amended with the result: the form chosen, and without `--restricted` the settings keys the managed
     file pins.

### 0-303. The dispatcher's lock, sweep and caches assume one task at a time (migration step M2.5)

**Type:** ci · **Priority:** Medium · **Status:** Done, PR #693 (2026-11-22). Code: `factory` PR #25 (`5576c992`), pinned `v0.1.4`.
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium · **Depends on:** #0-278
**Touches:** the repository `profitbuild/factory` (dispatcher/src/state/, container/environment.mjs, container/daemon.mjs, cli.mjs), decisions (ADR-0060 D7 and ADR-0062 point 7, as amended for #0-303)

**Problem.** One `flock` guards the whole dispatcher. Both ends of a run sweep every container, network, volume and
work directory. One Maven cache volume is shared by all tasks. M5's two slots (ADR-0063 G1) cannot run on that.

**Decided 2026-11-21** (`/research` of #0-303 with #0-309, the owner's option B; ADR-0060 D7 and ADR-0062 point 7
amended): only what holds whatever the daemon's model is. The sweep's scope with two live tasks, the orphans, the
Maven cache and #0-309 move to #0-285 (M3.4), which chooses that model: on a shared daemon a label is no boundary (a
task's code makes objects unlabelled or labelled as another run's), and until M4 the whole sweep keeps the rollback's
credential volumes off the daemon.

**Work.** `migration/m2.md` M2.5:
- a lock per task, `tasks/<runId>/lock`, by `lock.mjs`'s `flock`; the dispatcher's lock only for `cli.mjs sweep` and
  taking a slot;
- a task is live while its lock cannot be taken (`--nonblock`), in place of M5's lease;
- a short state lock around each read, change and write of `state.json` and the task records;
- `FACTORY_SLOTS` (1 until M5): a run refused while as many tasks are live;
- the whole-daemon sweep at a run's start and end only while no other task is live (always in M2); otherwise only
  the run's own labelled objects (`removeOwnObjects`); the run's task lock taken first, the check and the start's sweep
  under the dispatcher's lock, the end's check and sweep under it too, before the task lock is released;
- `cli.mjs sweep` (and `--force`) refused while any task's lock is held, naming its `runId`.

**Acceptance criteria.**
AC1. A run whose `FACTORY_SLOTS` are all held by live tasks is refused before it touches the daemon; a killed run's
     lock is free again and its task no longer live, a child process of it still alive included (tests).
AC2. The breaker counts the blocks of two concurrent writers, and a concurrent write to `state.json` loses neither
     (tests).
AC3. A run does not sweep the whole daemon while another task is live (it removes only its own labelled objects), and
     sweeps it whole when none is; `cli.mjs sweep` and `sweep --force` refuse while a task's lock is held, naming its
     `runId` (tests with a fake second task holding its lock).

### 0-315. A runaway task can take the build VM and the dispatcher down with it

**Type:** ci · **Priority:** High · **Status:** Done, PR #703 (2026-11-22) (the review of
opencomputer, 2026-11-22; `.ai/context/migration/opencomputer.md`).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** —
**Touches:** this repository's build VM scripts (`scripts/factory-admin/build-vm/provision.sh`, `create.sh`:
owner-only), `.github/scripts/test-factory-slice-limits.sh` and `.github/workflows/factory-guards.yml` (owner-only),
README "Infrastructure Hardening", ADR-0057 (amended) and the ADR index, `.ai/context/migration/m2.md`

**Problem.** Nothing limits what `factory`'s containers use:
- `host-config.mjs` requires `Memory`, `NanoCpus` and `CpuQuota` at 0 and `PidsLimit` unset;
- a task's Testcontainers are siblings on the same daemon, which a container's own limit would not cover anyway.

So one Maven build, or a fork bomb in a test, can exhaust the VM's memory and take down the other slot's task and the
dispatcher, whose process runs on the same VM as another user. Measured on the VM on 2026-11-22 (`m2.md`): the slice
had `MemoryMax=infinity` and no swap; PIDs were bounded only by logind's default `TasksMax=33%` (31318).

**Work.** A limit on `factory`'s systemd user slice, `user-<factory's uid>.slice`: `MemoryMax` the VM's memory less
max(1.5 GiB, 12 %), `MemoryHigh` `infinity` (first 95 % of it: AC2's trial showed it hangs a runaway and the daemon
with no swap, never an OOM kill), `TasksMax` 16384. The slice,
the unit root owns above `factory`'s user manager, which holds the rootless daemon (`app.slice/docker.service`) and
every container (`user.slice/docker-<id>.scope`). Not a `sudo -u factory` session, as first written: sudo's PAM has no
`pam_systemd`, so the dispatcher's `docker` and `devcontainer` clients stay in their caller's session (measured), and
they are clients only.
- written by `provision.sh` into a drop-in under `/etc/systemd/`, root's, so a task cannot raise it, as opencomputer
  does in `deploy/vm/limits.sh` (the user's and the runners' slices, root-owned);
- the values derived from the VM's memory at every boot (`factory_slice_limits`), so a bigger VM for M5 needs no change.

Not done, and why: a lower `OOMScoreAdjust` for the daemon, first proposed here, gives nothing, since rootless Docker
starts a container at no lower a score than its daemon's (`m2.md`, #0-284's AC8 trial); and the daemon's unit already
has `OOMPolicy=continue`, its processes in a cgroup apart from the containers', so an OOM kill takes the largest
process, a JVM. A sub-slice for the containers, as opencomputer's runners' slice, only if AC2 shows the daemon killed.
Limits per task container come with #0-285's model, since only a nested runtime would cover a task's test containers.

**Acceptance criteria.**
AC1. `factory`'s user slice has `MemoryMax` and `TasksMax` below the VM's capacity and `MemoryHigh` `infinity`, in a root-owned
     drop-in `provision.sh` writes and `create.sh`'s `check_boundary` reads back from systemd (test of the derived
     values: `test-factory-slice-limits.sh`, in Factory guards).
AC2. On the build VM, a task's container that allocates past the limit is killed while the dispatcher stays up, and
     whether `factory`'s daemon survived is recorded; if it did not, the next run's container check stops it rather
     than running on a half-dead daemon; and `memory.peak` of the slice after a gate that runs the Kafka test
     (`verify -pl shared,incident-service -am`) is recorded against `MemoryMax` (a VM trial recorded in `m2.md`).
AC3. README "Infrastructure Hardening" names the limit and that a container's own limits wait for #0-285.

### 0-317. Nothing keeps `factory`'s modules small

**Type:** ci · **Priority:** Low · **Status:** Done, factory PR #28 (2026-11-22; the IP side, this item's closing, with #0-313's measurement 2). The
"446 lines" below was `factory`'s longest module in `dispatcher/src/` when the item was written; with `dispatcher/testing/`
in the scope, `fake-daemon.mjs` was 640, the one entry of the ratchet (`RATCHET`).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** the repository `profitbuild/factory` (a script under dispatcher/testing/ or scripts/, its CI job)

**Problem.** `factory`'s modules carry headers that state their invariants, which works while each module is small;
its longest is 446 lines today. Nothing keeps them so.

**Work.** A check in `factory`'s CI, as opencomputer's `computer/scripts/max-lines.mjs`:
- a soft limit warns and a hard one fails;
- a list of files already over it, which may only shrink (a ratchet).

**Acceptance criteria.**
AC1. `factory`'s CI fails a module over the hard limit, and the ratchet's list may only shrink (tests).

### 0-245. Validation errors do not redact `apiKey` and `privateKey` fields

**Type:** bug · **Priority:** Medium · **Status:** Done, PR #707 (2026-11-26). Found in `/ready #0-58` (2026-11-14).

**Problem.** `GlobalExceptionHandler` (`shared/exception`) replaces the rejected value of a sensitive field with
`[REDACTED]` in a 400 `VALIDATION_FAILED` body. `isSensitiveField` lower-cases the field name and checks it against
`SENSITIVE_FIELD_NAMES` with `contains`, but two of the set's entries are mixed-case, `apiKey` and `privateKey`, and a
lower-cased name never contains them. So a request field named `apiKey`, `privateKey` or `userApiKey` (anything not
also holding `token`, `secret`, `password`, `api_key`, `authorization` or `credential`) is echoed back in the error
body with its rejected value. A key's value is what the set exists to keep out of answers. `shared`, so every service.

**Approach.** Lower-case the set's entries (or compare case-insensitively), and test every entry, mixed-case names
among them. Check the services' request DTOs for other sensitive field names the set misses.

**Acceptance criteria.**
AC1. A field error on `apiKey`, `privateKey` or `userApiKey` answers `[REDACTED]` as its rejected value; a test in
`shared` covers every entry of the set in more than one case form.
AC2. The fields of the services' request DTOs that hold a secret are all matched, or the item names why one is not.

**Done.** Every entry of `SENSITIVE_FIELD_NAMES` is lower-case, and the field name is lower-cased with `Locale.ROOT`
(the default locale's `toLowerCase` turns `I` into a dotless `ı` under a Turkish locale). AC2's sweep of the request
DTOs added `totp` (`totpCode`), `backupcode` (`backupCode`) and `keyhash` (`ApiKeyIntrospectionRequest.keyHash`); a
bare `code` was not added, since it would redact fields such as a country code that hold no secret. The
`*Password` and `*Token` fields were matched already. `GlobalExceptionHandlerTest` checks every entry in at least
two case forms and inside a longer name, fails on an entry that is not lower-case or has no cases, and keeps the
value of a field that only looks close (`countryCode`, `keyName`). Follow-ups from its review: #0-323 (`toLowerCase()`
without a locale elsewhere) and #0-324 (the name list is not tied to the DTOs).

### 0-323. incident-platform: `toLowerCase()` without a locale changes alert severity and fingerprints under some locales

**Type:** tech-debt · **Priority:** Low · **Status:** Done, PR #708 (2026-11-27). Found in the review of #0-245 (2026-11-26).

**Problem.** `String.toLowerCase()` with no argument follows the JVM's default locale. Under a Turkish one (`tr`,
also `az`) an `I` becomes a dotless `ı`, so `"CRITICAL".toLowerCase()` is `"crıtıcal"`. Seven calls in the services'
main code have no locale, two of them with a visible effect:
- `PrometheusNormalizer.mapSeverity` (ingestion-service): `CRITICAL` or `INFO` from Alertmanager would match no
  `case` and fall to the default, `LOW` with a WARN, so a critical alert would be opened as a low one;
- `BaseNormalizer.buildFingerprint` (ingestion-service): the dedup fingerprint of an alert with an `I` in a part
  would differ between replicas run under different locales, so Redis dedup and the resolve of `alerts.resolved`
  would miss.
The others: `AlertIngestionService` (`source`), `UnifiedAlertDto` (`shared`, `source`), `IncidentSpecification`
(incident-service, the source filter), `MfaRecoveryService` (auth-service, a metric tag). Nothing sets a locale
today (no `user.language`, `LANG` or `Locale.setDefault` in the services, images or manifests), so this is latent: it
needs a developer's machine or a base image with such a locale. #0-245 fixed the same in `GlobalExceptionHandler`.

**Approach.** `toLowerCase(Locale.ROOT)` (and `toUpperCase`) at every call, and a build check so a new call without
a locale fails: forbidden-apis (`de.thetaphi:forbiddenapis`, signature `jdk-unsafe`) in the root POM, or an ArchUnit
rule in `architecture-tests/` (owner-only). Decide which one; forbidden-apis also catches `String.format` and
`Charset`-less calls, so its findings beyond case need a look first.

**Acceptance criteria.**
AC1. No call of `toLowerCase()`/`toUpperCase()` without a locale is left in the services' and `shared`'s main code.
AC2. A test of `PrometheusNormalizer` and of `buildFingerprint` under a Turkish default locale gives the same severity
and fingerprint as under `Locale.ROOT` (the default restored after the test).
AC3. The build fails on a new call without a locale (the chosen check, named in the item when done).

**Done.** The code held nine calls, not seven: three `toUpperCase()` more, `TotpService.base32Decode` (an `i` of a
secret typed in lower case became `İ`, outside the base32 alphabet, and decoded to other bytes), `Severity.fromString`
(`shared`, `critical` refused) and `GenericNormalizer`'s `SourceType.valueOf` (`security` fell back to OPS). All nine
take `Locale.ROOT`; under the locales the platform runs with (en, C) the result is the same as before, and the
existing tests of every changed class pass. AC2, a test under a Turkish default, was dropped by the owner: the
platform is not tested per locale, and a test that sets `Locale.setDefault` changes a JVM-wide value other tests
read. Tests of that kind were written, each failing without its fix, and removed before the PR. What keeps a new
call from coming back is AC3, the build check, split out by the owner as #0-325.

### 0-117. The escalation level bound is hard-coded in three services

**Type:** tech-debt · **Priority:** Low · **Status:** Done, PR #709 (2026-11-28). Found by `/ready #0-7` (2026-10-09).

**Problem.** The highest escalation level, `2`, is written separately in escalation-service
(`EscalationTask.isMaxLevel()`, `>= 2`), notification-service (`IncidentEventConsumer.MAX_ESCALATION_LEVEL`)
and, after #0-7, incident-service. A third level added in one place would be dead-lettered by the others.

**Approach (to analyse).** One constant in `shared` next to `IncidentEscalatedEvent`, used by all three; a
change to `shared` changes all seven services (CLAUDE.md), so it is its own item, not part of #0-7.

**Done.** `IncidentEscalatedEvent.MAX_ESCALATION_LEVEL` (`shared`, `2`) is the one bound: `EscalationTask.isMaxLevel()`
and the two consumers (incident-service's `IncidentEscalationEventConsumer`, notification-service's
`IncidentEventConsumer`) read it, and their private constants are gone. Its Javadoc names a fourth bound found on the
way, escalation-service's `CHECK (escalation_level IN (1, 2))` (`V2__add_escalation_level.sql`): a migration cannot
read the constant, so a level 3 needs a new migration of that service in the same change. The review (architecture)
added two more to the Javadoc: escalation-service's chain is written for two levels (`createLevel1`/`createLevel2`,
`scheduleLevel2Escalation`, the role in `EscalationScheduler`), so the constant alone would stop the chain at level 2
silently; and the constant is compiled into each jar, so the consumers deploy the new value before the producer. Behaviour is unchanged (the
same value); the consumers' existing tests of levels out of range and `EscalationSchedulerTest` cover the paths.

### 0-319. Nothing tests how `create.sh` reads the slice's limits back

**Type:** ci · **Priority:** Low · **Status:** Done, PR #710 (2026-11-29). Found in review round 1 and 2 of #0-315's `MemoryHigh` fix (2026-11-22).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** #0-315
**Touches:** `scripts/factory-admin/build-vm/create.sh` (owner-only), `.github/scripts/` (a test, owner-only),
`.github/workflows/factory-guards.yml` (owner-only)

**Problem.** `check_boundary` compares every key of `provision.sh`'s `factory_slice_limits` with what systemd reports
for `factory`'s slice. Only a real VM runs it. Its first version read the keys in a `while read` loop whose `vm`
calls (`limactl shell`, which is `ssh`) drained the loop's input, so it checked the first key alone and passed; the
review found it, and a fake `vm` that reads stdin showed it. The fix (`</dev/null`, the keys counted) has no test of
its own: `test-factory-slice-limits.sh` covers the derivation and `provision.sh`'s order only.

**Work.** The read-back as a function of `create.sh` that a test can call with a stub `vm` (one that reads its stdin
as `ssh` does), run by Factory guards beside the derivation's test; read from `create.sh` the way the derivation is
read from `provision.sh`, so there is no second copy.

**Acceptance criteria.**
AC1. With a stub `vm` that drains stdin, a wrong value of any key fails the check and the right values pass; a loop
     that checks fewer keys than the function gives fails (tests, in Factory guards).

**Done.** The read-back is `create.sh`'s top-level `check_slice_limits <uid> <limits> <mem>`, called by
`check_boundary`; `test-factory-slice-limits.sh` reads it from `create.sh` by `sed` range (defined once, closed by
`}`), as it reads `factory_slice_limits` from `provision.sh`, so there is no second copy. It runs it against a stub
`vm` that drains its stdin as ssh does, with `provision.sh`'s limits for the 12 GiB build VM: the values systemd
reports pass, a wrong value of each key fails naming it, a `vm` that does not answer fails, and the function with its
`</dev/null` removed fails with "checked 1 of the 3 limits". Checked by mutation: without the count guard, or with the
function renamed, the test fails. The test is a new section of the script Factory guards already runs, so
`factory-guards.yml` did not change.

### 0-328. The autopilot's notifications miss the merge, the stops and `NEEDS_HUMAN`, and the phone routine is not written

**Type:** ci · **Priority:** High · **Status:** Done, PR #714 (2026-12-01). From ADR-0066 point 2 (2026-11-30); phase 1 of
`.ai/context/migration/interim.md`.
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** —
**Touches:** factory (`.claude/workflows/backlog-autopilot.js`, `scripts/factory/notify.sh`,
`.github/scripts/test-autopilot-workflow.mjs`, `.github/scripts/test-notify.sh`: owner-only), docs
(`docs/ai-factory.md` "Setup" 5, a new "From the phone" part, "The owner's routine"), root (`.ai/decisions/0066-…`
point 2, `.ai/context/migration/interim.md` phase 0)

**Problem.** `notify.sh` (ntfy) is the factory's one notification channel (ADR-0066 point 2). The workflow calls it on
`blocked`, `not-started`, `ship-error`, `pr-ready`, `pr-auto-merge` and `follow-up-proposed`. It has no event for a
stop with its reason, and an acceptance `NEEDS_HUMAN` goes out as `blocked`. A BLOCKED draft mentions no one, so
GitHub's app does not notify either (a draft requests no code owner's review). And no document says how the owner
runs the factory from the phone.

**Acceptance criteria** (confirmed by the owner in `/ready #0-328`, 2026-12-01, the `/research`'s option C).
AC1. `notify.sh <event> <detail> [<stage>] [<url>]` sends a priority and a tag per event: `needs-human` 5; `blocked`,
     `pr-ready`, `ship-error` 4; `stopped` and any other event 3; `pr-auto-merge`, `follow-up-proposed` 2
     (`test-notify.sh`).
AC2. A URL of the form `https://github.com/<owner>/<repo>/pull/<n>` of this repository (its origin) becomes ntfy's
     `Click` header; any other URL, another repository's pull request included (review round 1, security), is dropped
     and the message still sent (`test-notify.sh`).
AC3. The message carries only the event, the detail, the stage and the repository's name, never a reason's text
     (`test-notify.sh`).
AC4. `stopItem` takes a kind: it sends `needs-human <id> <stage> <draft's URL>` when its source is a reviewer's
     `NEEDS_HUMAN`, an upheld dispute (review round 1, the owner's choice), the path gate, the verifier's unverifiable
     claims or acceptance's `NEEDS_HUMAN`, and
     `blocked <id> <stage> <URL>` for every other stop (a test of the workflow with a fake agent).
AC5. A run that ends without an item sends `stopped` with its category: `nothing-to-do` (from `notStarted` and the
     picker's `none`), `pick`, `isolation`, `preflight` (a test of the workflow).
AC6. `pr-ready`, `pr-auto-merge` and `ship-error` carry the PR's URL; the test that expected no notification on
     `NOTHING_TO_DO` (`test-autopilot-workflow.mjs`) expects `stopped nothing-to-do` instead, its reason written there.
AC7. `docs/ai-factory.md` has Setup 5 (ntfy required on the interim path), a "From the phone" part (ntfy's priorities
     and the tap; GitHub Mobile for the merge and the `human:*` labels; Remote Control for answers; the Mac kept awake)
     and a row in "The owner's routine" (checked by review).
AC8. ADR-0066 point 2 says a BLOCKED draft mentions no one, because ntfy's push already carries the draft's link
     (checked by review).
AC9. `.ai/context/migration/interim.md` phase 0 lists GitHub Mobile, signed in with the owner's account (checked by
     review).

### 0-213. An exception ends the autopilot and the audit workflows with no outcome

**Type:** ci · **Priority:** Low · **Status:** Done, PR #715 (2026-12-01). Was Open (unfrozen by ADR-0066, 2026-11-30: the interim path keeps the old autopilot running, and a continuous session meets this defect; phase 1 of `.ai/context/migration/interim.md`); was Blocked — superseded by migration stage 4 (ADR-0055, 2026-11-13); was Open. From #0-206 (2026-11-07): the same class of defect, outside its
Touches.
**Autopilot:** human-only · **Risk:** high · **Complexity:** low · **Depends on:** —
**Touches:** factory (.claude/workflows/backlog-autopilot.js, .claude/workflows/audit.js,
.claude/workflows/docs-audit.js), ci (.github/scripts/test-autopilot-workflow.mjs), docs (docs/ai-factory.md)

**Problem.** #0-206 made an agent call that throws (agent() ends without its structured answer, e.g. its `maxTurns`
spent) a `null` in `backlog-autopilot.js`'s `as()`, so every agent's failure reaches `stopItem`. Two exceptions still
end a workflow with no outcome:
- in `backlog-autopilot.js`, one of the script's own code between two stops (a field read off an answer the schema
  let through, a helper's error): the run ends with `.ai/runs/LOCK` held, no state, no notification;
- in `audit.js` and `docs-audit.js`, whose `as()` (`audit.js:25`, `docs-audit.js:16`) calls `agent()` bare and whose
  runs have no catch: an analyst that ends without an answer ends the audit with no report and no reason.
`seed-bugs.js` already has the general form: `try { return await measure() } catch (e) { return finish({ outcome:
'FAILED', … }) }` around the whole run (#0-176), with `finish()` that never throws.

**Acceptance criteria.** (the owner's option A of `/research 0-213`, 2026-12-01: the autopilot and both audits)
AC1. `backlog-autopilot.js`'s run is wrapped as `seed-bugs.js`'s is (#0-176): an exception of the script's own code ends
     it by what the run holds. With the lock held it stops through `stopItem` (the item recorded with its stage, a
     draft PR once its branch is recorded; with no item the lock released and the tree back on `main`), BLOCKED and
     notified. With no lock held (before the preflight took it, or after the item's end was recorded) nothing is
     released, a lock it did not take may be another run's, and the run ends FAILED, notified `stopped error`.
     Workflow tests throw from the script's code at the pick, after the item started and after `record shipped`.
AC2. `audit.js` and `docs-audit.js`: an agent call that throws becomes the `null` its caller handles, and the outcome
     names the agent and the reason (`noAnswer`); an exception of the script's own code ends the audit FAILED with
     its reason. A test in `test-autopilot-workflow.mjs` shows each for both.
AC3. The error boundary never throws: if the stop itself fails, the lock still held is released, the tree sent back
     to `main`, the owner notified, and the outcome is FAILED with both errors (a test).
AC4. `docs/ai-factory.md` says how an exception ends a run and the `stopped error` push.
AC5. A preflight that took the lock but gave no base commit releases it before it stops (found while doing AC1: the
     same lock left held, by a stop, not an exception; a test).

### 0-253. A run stopped by the factory-scripts guard keeps its lock

**Type:** ci · **Priority:** Medium · **Status:** Done, PR #716 (2026-12-02). Was Open (unfrozen by ADR-0066, 2026-11-30: the interim path keeps the old autopilot running, and a continuous session meets this defect; phase 1 of `.ai/context/migration/interim.md`); was Blocked — superseded by migration stage 4 (ADR-0055, 2026-11-17: the
dispatcher, a script outside the agents' hooks, releases the lock, #0-261); was Open. Found by run wf_24c48844-aa4 in
the build VM (owner, 2026-11-16). Until then: `docs/ai-factory.md` "Troubleshooting" (merge `main` into the branch,
`scripts/factory/state.sh unlock`).
**Autopilot:** human-only · **Risk:** high · **Complexity:** low · **Depends on:** —
**Touches:** factory (scripts/factory/resume-item.sh, .github/scripts/test-resume-item.sh,
.github/scripts/test-autopilot-workflow.mjs, a comment in .claude/hooks/_lib.sh: owner-only), docs (docs/ai-factory.md
"Troubleshooting", ADR-0051 point 1, .ai/context/migration/interim.md phase 1)

**Problem.** The resumed #0-58 ran on a branch whose base predated #0-250's `preflight.sh`, so
`guard-factory-scripts.sh` refused factory-ops' scripts after the switch to it ("factory scripts were changed on this
branch"), its `state.sh unlock` among them (the session showed "4 actions not run · permission denied"). The run ended
with nothing pushed and left `.ai/runs/LOCK` (`20261116-171355`), so the next preflight refused "another run holds the
lock" until the owner ran `scripts/factory/state.sh unlock` by hand. The cleanup of a stopped run goes through the very
guard that stopped it.

**Approach (to decide at /ready).** Either the workflow returns to `main` before it unlocks a run stopped there (the
guard compares the working tree with the base, and `main` is the base), or `unlock` and `return-to-main.sh` are the
guard's allowed exceptions, or the resume refuses up front a branch whose `scripts/factory/` differs from the base,
naming the fix (`docs/ai-factory.md` "Troubleshooting": merge `main` into it), before anything is switched.

**Acceptance criteria.** (the owner's option A of `/research 0-253`, 2026-12-02: refuse before the switch. The item's
first approach cannot work: `return-to-main.sh` is behind the same guard. Guard exceptions would run the branch's own
copies of the cleanup scripts, what the guard exists to stop.)
AC1. `resume-item.sh` refuses a branch whose `scripts/factory/` differs from the base commit before it switches, with a
     reason that says what to do (merge `main` into the branch); the workflow's stop then runs on `main`, where the
     guard lets it through: recorded blocked at `pick`, the lock released, notified.
AC2. The refusal changes nothing: the tree stays a clean `main` at the base commit, the branch as it was.
AC3. `test-resume-item.sh` shows the refusal and the resume once `main` is merged into the branch;
     `test-autopilot-workflow.mjs` shows the stop of such a refusal.
AC4. `docs/ai-factory.md` "Troubleshooting" names the refusal and its fix.
Left on purpose: scripts diverging after a run started (an agent cannot write `scripts/factory/`: Edit and Write are
denied, #0-167 is the shell's gap); its lock turns stale after `FACTORY_LOCK_HOURS`, which #0-251 must keep
recoverable for a run that died.

### 0-251. A live run's lock turns stale after a fixed three hours

**Type:** ci · **Priority:** Low · **Status:** Done, PR #717 (2026-12-02). Was Open (unfrozen by ADR-0066, 2026-11-30: the interim path keeps the old autopilot running, and a continuous session meets this defect; phase 1 of `.ai/context/migration/interim.md`); was Blocked — superseded by migration stage 4 (ADR-0055, 2026-11-17: the
dispatcher's lock per task, which a live run renews, #0-261); was Open. Found by the review of #0-250 (round 2,
architecture; owner, 2026-11-16).
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-250
**Touches:** factory (scripts/factory/state.sh, scripts/factory/preflight.sh's comment,
.claude/workflows/backlog-autopilot.js, the new .claude/workflows/factory-unlock.js, .claude/settings.autopilot.json,
.github/scripts/test-factory-state.sh, .github/scripts/test-autopilot-workflow.mjs: owner-only), docs
(docs/ai-factory.md, ADR-0052 "Consequences", ADR-0053; a comment in .claude/hooks/factory-ops-bash.sh)

**Problem.** `preflight.sh` writes `.ai/runs/LOCK` once, when a run starts, and a later preflight treats it as stale
once its mtime is older than `FACTORY_LOCK_HOURS` (default 3): nothing touches it while the run works
(`state.sh branch` rewrites it once, early). The window is a guess about how long a run takes, and nothing ties it
to the limits that bound that. Since #0-250 every Bash call of the autopilot may wait 30 minutes instead of 2 (10 at
most before), so a run with a few hung commands across the implementer, the gate and the panel's rounds can pass three
hours while it is still working, and a second session's preflight would take the lock over it: two runs on one
checkout. Unlikely today (one session at a time, started by the owner), but nothing refuses it.

**Approach (to decide at /ready).** Either the workflow refreshes the lock at each stage (`state.sh touch`, a factory-ops
call between stages, so a lock older than the window means a run that stopped), or the window is derived from the
limits (stages × rounds × the Bash ceiling) and checked against them, or both. A refreshed lock keeps the 3 hours
meaningful and needs no arithmetic; a derived window needs none of the workflow's calls.

**Acceptance criteria.** (the owner's option A + D of `/research 0-251`, 2026-12-02. A window derived from the limits
was dropped: the implementer's stage alone is bounded by tens of hours, so a dead run's lock would refuse every start
that long. The item as written missed the other side, which in the interim factory weighs more: a dead run's lock
refused every start for up to 3 hours, and the owner could not release it from the phone.)
AC1. The run refreshes its own lock at every phase, review round and test-gate attempt (`state.sh touch <run id>`,
     never another run's, never before the isolation check), so a live run is taken over only by a single stage
     longer than `FACTORY_LOCK_HOURS`; a test shows the heartbeats.
AC2. A dead run's lock still turns stale `FACTORY_LOCK_HOURS` after its last heartbeat, as now after its start.
AC3. `/factory-unlock` shows the lock's run id, branch and minutes since its last heartbeat; `/factory-unlock <run id>`
     releases it only if it is that run's (`state.sh unlock <run id>`); a test shows each, and a malformed word starts
     nothing.
AC4. `test-factory-state.sh` shows `touch`, `lock` and `unlock <run id>`, each refusing another run's lock.
AC5. `docs/ai-factory.md` and ADR-0052 "Consequences" say what makes a lock stale and how the owner releases a dead
     run's.
AC6. (review round 1) A heartbeat that finds the lock gone or another run's stops the run without releasing or
     recording anything (`stopped lock-lost`); every release of a run's own lock names its run (`unlock <run id>`,
     `record … <run id>`), so it never removes another run's; a test shows each.

### 0-227. A risk-high item's real `NEEDS_HUMAN` ships as a PR instead of stopping

**Type:** ci · **Priority:** Low · **Status:** Done, PR #718 (2026-12-02). Was Open (unfrozen by ADR-0066, 2026-11-30: the interim path keeps the old autopilot running, and a continuous session meets this defect; phase 1 of `.ai/context/migration/interim.md`); was Blocked — superseded by migration stage 6a (ADR-0055, 2026-11-13); was Open. From the review of #0-220 (architecture, round 1, 2026-11-12).
**Autopilot:** human-only · **Risk:** high · **Complexity:** low · **Depends on:** #0-220
**Touches:** factory (.claude/workflows/backlog-autopilot.js, .claude/agents/shipper.md,
.claude/skills/ship-record/SKILL.md, .claude/hooks/_lib.sh's label list, scripts/factory/preflight.sh's label list,
.github/scripts/test-autopilot-workflow.mjs, .github/scripts/test-preflight.sh, .claude/hooks/test-hooks.sh: owner-only),
docs (docs/ai-factory.md, README "Infrastructure Hardening", .ai/context/migration/interim.md); the owner creates the
`needs-decision` label

**Problem.** `backlog-autopilot.js:815` stops an item on an acceptance `NEEDS_HUMAN` only when it is not risk-high
(`if (acc.verdict === 'NEEDS_HUMAN' && !riskHigh) return stopItem(...)`). The exemption existed because
`.ai/rules/acceptance.md` made every `Risk: high` item `NEEDS_HUMAN`; #0-220 removed that reason, so a `NEEDS_HUMAN`
on a risk-high item now names a real one (an ambiguous criterion, a decision the item does not make, scope creep), and
the item still ships as a PR where a low-risk one stops BLOCKED. Nothing is lost (the owner merges every risk-high PR
and its acceptance JSON holds the reason), but the asymmetry's reason is gone and nothing records why it stays. The
acceptance prompt (`:777`) also still passes `Risk: ${item.risk}`, which acceptance.md now says decides no verdict;
`docs/ai-factory.md:31` describes the exemption ("NEEDS_HUMAN → BLOCKED (risk-high: owner merges)").

**Approach (to decide).** Drop `&& !riskHigh` (a risk-high item with a real reason stops as any other, draft PR with
the reason), or keep it with a comment saying why the owner's merge is enough; either way the prompt stops naming the
Risk, and the docs line follows.

**Acceptance criteria.** (the owner's option B of `/research 0-227`, 2026-12-02: it still ships, as a decision. The
item moves to Done in the PR as any shipped one: merging it is the owner's "accepted as is"; a change is the owner's
push to the branch, since an autopilot resume of a shipped PR does not work yet: #0-334, review round 1.)
AC1. A risk-high item's acceptance `NEEDS_HUMAN` ships with `needs-decision: true` for the shipper: the PR is labelled
     `needs-decision` and opens with `## Decision needed` (acceptance's reason, quoted as an agent's words, and what
     merging, pushing a change and closing mean); the push is `needs-human <pr>` with its link, not `pr-ready`; the outcome's mode is `needs-decision`.
AC2. A low-risk item's `NEEDS_HUMAN` still stops; a risk-high item accepted still ships as `pr-ready`.
AC3. The acceptance prompt does not name the item's Risk.
AC4. The hook's allowed labels and the preflight's required ones include `needs-decision` (test-hooks.sh keeps them in
     step with shipper.md); `test-autopilot-workflow.mjs` shows AC1 to AC3.
AC5. `docs/ai-factory.md` describes it (the flow line, the phone's `needs-human` row, Setup's labels); README
     "Infrastructure Hardening" lists `needs-decision` among the labels the guard allows (review round 1).

### 0-326. The autopilot ends at each pull request, and never goes on after the merge

**Type:** ci · **Priority:** High · **Status:** Done, PRs #719 and #720 (2026-12-02). Was Open (ADR-0066, 2026-11-30, the owner's week; phase 1 of
`.ai/context/migration/interim.md`).
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-328, #0-213, #0-227
**Touches:** factory (`.claude/workflows/backlog-autopilot.js`, `.claude/settings.autopilot.json`, `scripts/factory/`
(new scripts for the wait and the cleanup), their tests under `.github/scripts/`, `.github/workflows/factory-guards.yml`,
`.ai/rules/audit.md`'s stage table, `.claude/scripts/wait-merge.sh`, `.claude/skills/autopilot-continuous/`,
`.github/scripts/check-agent-commands.rb`'s SAFE_PREFIXES, `.claude/hooks/guard-factory-scripts.sh` and its tests:
owner-only), ADR-0066 point 2,
docs (`docs/ai-factory.md` "Running it", "The owner's routine", `.ai/context/migration/interim.md` phase 1's record)

**Problem.** ADR-0066 makes `/backlog-autopilot` the factory, on the owner's subscription. It does one item per
invocation: after `pr-ready` nothing waits for the merge, updates `main`, removes the branch or takes the next item,
so the owner restarts it by hand after each merge.

**Approach** (ADR-0066 point 2):
- after a PR, a script polls its state with `gh` and no model turn, in a background shell the harness wakes the
  session from;
- on `MERGED`, a script switches to `main`, pulls fast-forward only, deletes the branch and checks it is gone from
  `origin` (CLAUDE.md "Delete the branch after every merge"), then the workflow picks the next item;
- the merge going on and each stop send their `notify.sh` event (#0-328's channel).

**Progress** (the owner's option A of `/research 0-326`, 2026-12-02, in two PRs):
- **PR 1, done:** `scripts/factory/cleanup-merged.sh` and `/backlog-autopilot after <pr>`. After the preflight, the
  merged PR's local item branch goes (only a MERGED PR's item branch, only when the PR holds its commits: `-D`, since a
  squash merge leaves the branch's commits off main), origin is checked (a branch GitHub left is reported, not deleted:
  the bot pushes only its run's branch), and one `merged <pr> (next-0-N | nothing)` push names the next item before it
  starts (`-branch-left` when GitHub left it on origin; `no-pick` when the pick is then refused); a refused cleanup
  stops at the pick, and every argument is checked before it (review round 1). Usable by hand from the phone. AC1's
  cleanup and push part.
- **PR 2, done:** `.claude/scripts/wait-merge.sh <pr> [--last]` (outside `scripts/factory*`, which the guard refuses
  to the main session; polls `gh pr view` in a background shell, no agent call; pushes `stopped pr-closed`,
  `wait-timeout`, `wait-error`, or `item-limit` after the last merge); the skill `/autopilot-continuous [max items] [after <pr>]`
  (the session's loop: the workflow, the wait, `after <pr>` on `MERGED`, a stop on anything else; never merges);
  `Bash(.claude/scripts/wait-merge.sh *)` allowed (a new settings hash); docs; phase 1's record in `interim.md`.
- **Review round 1:** a `needs-decision` PR (#0-227) is waited for like any PR, the owner's decision, with ADR-0066
  point 2 amended to say so; the wait is the main session's alone (guard-factory-scripts.sh refuses it to every
  agent); a killed wait still pushes `stopped wait-error`; `/autopilot-continuous … after <pr>` starts after a merge,
  so the last PR of a session stopped at its limit is cleaned up by the next one.
- **AC2's scope, as built:** the stops are the workflow's outcomes and the wait script's states, each tested
  (`test-autopilot-workflow.mjs`, `test-wait-merge.sh`); the loop between them is the skill's instructions to the
  session, which no fake agent can run: the first real run checks it (phase 1's exit).

**Acceptance criteria.**
AC1. After a PR the wait spends no agent call. On `MERGED`, `main` is updated fast-forward only, the branch is gone
     locally and on `origin`, and one `notify.sh` event says the merge was seen and which item comes next, before the
     next pick. On a PR closed without a merge, or a wait past its limit, the run stops and says so (tests of the
     scripts with a fake `gh`).
AC2. A run stops after BLOCKED, `NEEDS_HUMAN`, `NOTHING_TO_DO`, the breaker, the session's item limit, or the
     owner's stop flag read before each pick, and never merges (tests of the workflow with a fake agent).
AC3. `docs/ai-factory.md` "Running it" says how a continuous session starts, what stops it, and how the owner stops
     it after the current item.

---

### 0-229. ingestion's Redis dedup and rate limits are tested only against mocks

**Type:** tech-debt · **Priority:** Low · **Status:** Done, PR #730 (2026-12-03). From the review of the Redis 7 → 8 move (architecture,
2026-11-12).
**Autopilot:** ready · **Risk:** low · **Complexity:** medium · **Depends on:** —
**Touches:** ingestion-service (com.incidentplatform.ingestion.service, com.incidentplatform.ingestion.ratelimit; src/test only)

**Problem.** ingestion-service keeps its alert deduplication (`DeduplicationService`, `setIfAbsent` with a TTL) and its
bucket4j rate limits (`RateLimitingService`, `AuthFailureRateLimiter`) in Redis, but `DeduplicationServiceTest` and
`RateLimitingServiceTest` mock the Redis template: no test runs them against a real Redis. Only auth-service's
`MfaResetRateLimiterTest` and `PlatformRateLimiterTest` start a Redis (Testcontainers). So a Redis major (8 since
2026-11-12, #0-71) or a bucket4j/Lettuce upgrade that changed `SET … NX EX` or the buckets' Lua scripts would pass
CI for ingestion and show only in the compose smoke test, if a request reached the path there.

**Approach.** A Testcontainers test per Redis-backed class, on the image compose runs (`redis:8-alpine`), as
auth-service's two do: a duplicate within the TTL is refused and accepted after it, and a bucket refuses past its
limit and refills.

**Acceptance criteria.**
AC1. A `DeduplicationService` test against a real Redis of compose's image (`redis:8-alpine`): `isDuplicate` is false
     for a new alert and true for the same `tenantId` and `fingerprint` within the TTL, false again once the TTL has
     expired; the same fingerprint under another tenant is not a duplicate.
AC2. Against the same Redis, `releaseDedupKey` makes the next `isDuplicate` of that alert false.
AC3. A `RateLimitingService` test against the same Redis: with a small tenant capacity the first N calls are permitted
     and call N+1 is `tenantLimited`; the IP bucket the same way (`ipLimited`); after the refill period a call is
     permitted again; `rate_limit.tenant.rejected` and `rate_limit.ip.rejected` increase.
AC4. An `AuthFailureRateLimiter` test against the same Redis: `isBlocked` is false until `recordFailure` has been
     called `capacity` times and true after; false again after the refill period; one IP's failures do not block
     another IP.
AC5. The tests build the `ProxyManager` as `RedisRateLimitConfig.rateLimitProxyManager` does
     (`LettuceBasedProxyManager`, `basedOnTimeForRefillingBucketUpToMax`), through `RedisRateLimitConfig` itself where
     it can be, so the production Lua scripts run.
AC6. The mock-based tests stay (they cover the fail-open paths through the circuit-breaker proxy, which the real-Redis
     tests, calling the methods directly, do not claim). The waits use a short TTL or refill period (1 to 2 s) and a
     bounded wait loop, with no new dependency in a `pom.xml`. `./mvnw verify -pl ingestion-service -am` passes.

---

### 0-34. `ServiceTokenProvider` cache has no metrics

**Type:** tech-debt · **Priority:** Low · **Status:** Done, PR #731 (2026-12-03)
**Autopilot:** ready · **Risk:** low · **Complexity:** medium · **Depends on:** —
**Touches:** shared (com.incidentplatform.shared.security)

**Problem.** `ServiceTokenProvider` (`shared`) caches one service token per (tenant, audience), bounded at
`MAX_CACHED_TENANTS` = 1000. When the map is full of live entries it returns an *uncached* token, which means
minting a new JWT on every service-to-service call for that tenant. Today the only signal is a WARN log.
There is no hit rate, no size and no count of refused puts, so nobody can tell whether the cap is too small
or the refresh buffer too long. Every service calls another one through this class, so it runs on every
tenant's notification, escalation and ACK path.

**Approach.** Same as `CachingSlackWorkspaceClient` (backlog #0-21): a `CacheMeterBinder` subclass reading
`LongAdder`s, registered under `cache="service-token"`, so the meters use Micrometer's standard names
(`cache.gets{result=hit|miss}`, `cache.puts`, `cache.evictions`, `cache.size`) plus `cache.puts.skipped`.
A miss is a call that reaches `refreshAndGet`. Count it once per minted token, not per thread that waited on
the monitor and then found a fresh token (those are hits). `ServiceTokenProvider` is a `@Component` in `shared`, so
the `MeterRegistry` becomes one more constructor parameter. That touches every test that builds the class with
`new`, and a change in `shared` rebuilds all 7 services, which is why it was not folded into #0-21.

**Relation to #0-33.** If the move to Caffeine happens first, the standard meters come from
`CaffeineCacheMetrics` and this item reduces to tagging the cache. The meter names are the same either way,
so dashboards built on this item survive #0-33.

**Acceptance criteria.**
AC1. `ServiceTokenProvider` registers a `CacheMeterBinder` on the `MeterRegistry` with `cache="service-token"`,
     after `AuthServiceTenantStatusProvider.Metrics`: `cache.gets{result=hit}`, `cache.gets{result=miss}`,
     `cache.puts`, `cache.evictions`, `cache.size` and `cache.puts.skipped`, all of `tokensByTenant` only; the purpose
     tokens' cache (`tokensByPurpose`, bounded by constants) stays out of them. A test with a `SimpleMeterRegistry`
     finds each meter by its name and tag.
AC2. A call that returns a valid cached token adds 1 to `result=hit`; the first call for a (tenant, audience) adds 1 to
     `result=miss` and 1 to `cache.puts`.
AC3. N threads waiting on the monitor for one expired key: after them `result=miss` rose by 1 and `result=hit` by N-1
     (one miss per minted token: the counter sits at `generateServiceToken`, after the double check). A concurrency
     test with a latch shows it.
AC4. With `MAX_CACHED_TENANTS` live entries, a call for a new key returns a token, does not grow `cache.size`, adds 1
     to `cache.puts.skipped` and nothing to `cache.puts`; the WARN log stays.
AC5. Expired entries removed by the eviction (`removeIf`) are added to `cache.evictions`.
AC6. The constructor takes the `MeterRegistry`; `ServiceTokenProviderTest` (its two `new` calls) and the Spring wiring
     work with no new bean definition (every service has actuator's registry). `./mvnw verify` passes for all 7
     services.

---

### 0-133. `IncidentResolvedEvent` carries no `openedAt`

**Type:** tech-debt · **Priority:** Low · **Status:** Done, PR #732 (2026-12-03) (found while fixing #0-119, 2026-10-15)
**Autopilot:** ready · **Risk:** high · **Complexity:** medium · **Depends on:** —
**Touches:** shared (com.incidentplatform.shared.events), incident-service (com.incidentplatform.incident.service), postmortem-service (com.incidentplatform.postmortem.kafka)

**Problem.** postmortem-service needs when the incident opened (the `postmortems` row, the Gemini prompt),
but the event has only `durationMinutes` (whole minutes, `Duration.toMinutes()` of `createdAt` to
`resolvedAt` in incident-service) and `occurredAt`. Since #0-119 the consumer derives
`openedAt = occurredAt - durationMinutes`, so the opening is off by up to 59 s, and `occurredAt` is the
time `IncidentEventPublisher` built the event, not the incident's `resolvedAt`. The consumer's
`openedAt` branch exists, but no producer fills it.

**Approach.** Add `openedAt` (the incident's `createdAt`) to `IncidentResolvedEvent` in `shared` and set
it in `publishResolved`; postmortem-service keeps the derived value as the fallback for events already
in the topic or the outbox. A change to `shared` changes all seven services (CLAUDE.md); check every
consumer of the record (none of them should need more than recompiling).

**Acceptance criteria.** (Risk high: a field added to a Kafka event another service reads; additive. `occurredAt`
staying the time the event was built, not `resolvedAt`, is out of scope.)
AC1. `IncidentResolvedEvent` has an `Instant openedAt` component, the record's last; a `shared` test
     (`IncidentEventTest`) builds the event with it and reads it back.
AC2. `IncidentEventPublisher.publishResolved` sets `openedAt` to `incident.getCreatedAt()` in the staged outbox
     payload; `IncidentEventPublisherTest` asserts the payload's `openedAt` equals that `createdAt` to the instant, not
     rounded to minutes (a fixture `createdAt` with seconds).
AC3. postmortem-service uses the event's `openedAt` when present and keeps `resolvedAt - durationMinutes` when it is
     absent (events already in the topic or the outbox); a test shows each.
AC4. An event with an explicit JSON `null` for `openedAt` takes the fallback, not the dead-letter path (today
     `has("openedAt")` is true for a `NullNode`); a test pins it.
AC5. `./mvnw verify` passes for all seven modules, as `shared` changed.
AC6. `IncidentEventConsumer`'s (postmortem) Javadoc and comment no longer say the event carries no `openedAt`.

---

### 0-329. A High bug found in the evening waits for the end of the approved queue

**Type:** ci · **Priority:** High · **Status:** Done, PR #734 (2026-12-03) (ADR-0066 point 3, 2026-11-30; phase 2 of
`.ai/context/migration/interim.md`).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** —
**Touches:** factory (`scripts/factory/next-item.sh`, its tests under `.github/scripts/`: owner-only), rules
(`.ai/rules/planning.md`, the order of the pick: owner-only), docs (`docs/ai-factory.md` "Running it", its "Which item")

**Problem.** `next-item.sh` picks a ready follow-up, then the approved queue strictly in order, and priority only when
there is no queue file. A bug the owner finds while testing in the evening, made ready with Priority `High`, waits
for the queue's 25 items (ADR-0066, the owner's week).

**Acceptance criteria.**
AC1. A ready `bug` of Priority `High` is picked before the approved queue (or, with no queue file, before priority),
     after a ready follow-up; two of them in the table's order (`next-item.sh` tests).
AC2. `.ai/rules/planning.md` and `docs/ai-factory.md` state the order.

---

### 0-327. `/ready` drafts items an implementer can finish, but not ones the owner can check in production

**Type:** ci · **Priority:** Medium · **Status:** Done, PR #735 (2026-12-03) (ADR-0066 point 4, 2026-11-30).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** factory (`.claude/skills/ready/`, `.claude/agents/ready-checker.md`: owner-only), rules
(`.ai/rules/ready.md`: owner-only)

**Problem.** The owner's week (ADR-0066) passes about 25 items a week through `/ready`, features and bugs found in
production, backend and frontend, and checks the result by hand in the evening. `/ready` checks the definition of
ready (numbered criteria, risk, complexity, dependencies, Touches). It does not ask for:
- how the owner checks the change by hand;
- for a bug: its reproduction and evidence, and a regression test;
- which side (backend, frontend) changes, and the API or migration impact.

So an item can be ready for the implementer and still leave the owner guessing what to test.

**Acceptance criteria.**
AC1. Every item `/ready` drafts has criteria a test can check, and one line of the owner's manual check.
AC2. A `bug` item has its reproduction, expected behaviour and evidence (a log line, a screenshot's description),
     and a regression test as AC1.
AC3. The draft names the backend/frontend split, and the API and migration impact, in Touches or the criteria.
AC4. Shown on three sample items (a feature, a production bug, a frontend change), recorded in the PR.

---

### 0-254. A resumed item that ships keeps its draft PR's "(BLOCKED)" title

**Type:** ci · **Priority:** Low · **Status:** Done, PR #736 (2026-12-03) (unfrozen by ADR-0066, 2026-11-30: the interim path keeps the old autopilot running, and a continuous session meets this defect; phase 2 of `.ai/context/migration/interim.md`); was Blocked — superseded by migration stage 4 (ADR-0055, 2026-11-17: the
dispatcher opens and titles the PR); was Open. Found by run wf_207ec85e-4ad (#0-58, PR #639; owner, 2026-11-16).
Until then the owner retitles a resumed draft by hand.
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** factory (.claude/agents/shipper.md: owner-only)

**Problem.** A BLOCKED item gets a draft PR (`shipper.md`, "Blocked", step 3), whose title the definition does not
state: #0-58's draft was titled "test(shared): cover GlobalExceptionHandler and UnauthorizedEntryPoint (BLOCKED)".
When the resumed item ships, step 5 reuses the draft with `gh pr edit <number> --body-file <file> --remove-label
blocked --add-label autopilot` and `gh pr ready <number>`, and sets no title, so PR #639 went ready for review, and
would have merged, titled "(BLOCKED)"; the owner retitled it by hand. The title becomes the merge commit's subject
line on `main`.

**Approach.** Step 5 sets the conventional subject on a reused draft too (`gh pr edit <number> --title "<subject>"
--body-file …`, the form `gh pr create` already takes), and step 3 names the draft's title (the same subject; the
`blocked` label and the body's first line say it is blocked, not the title). The definition's `commands:` list
holds the new form, which `check-agent-commands.rb` runs (ADR-0050).

AC1. A resumed item that ships has its PR titled with the conventional subject, not the draft's.
AC2. A BLOCKED item's draft PR is titled with the conventional subject; the label and the body say it is blocked.
AC3. The new command form is in `shipper.md`'s `commands:` list and passes `check-agent-commands.rb`.

---

### 0-338. Factory guards' agent command check tests take six minutes

**Type:** ci · **Priority:** Medium · **Status:** Done, PR #737 (2026-12-03). Measured 2026-12-03 (runs of PRs #733–#736 and their pushes).
**Autopilot:** human-only · **Risk:** low · **Complexity:** medium · **Depends on:** —
**Touches:** ci (.github/scripts/check-agent-commands.rb, .github/scripts/test-agent-commands.sh, .github/workflows/factory-guards.yml: owner-only), root (.ai/decisions/0050-…, .ai/decisions/README.md)

**Problem.** Factory guards took ~10 minutes on every pull request that changes `.claude/` or `scripts/factory/` (run
47176511022: 599 s) and 7–10 minutes on every push to `main`, against ~3 minutes when the step "Agent command check
tests" is skipped. That step alone took 360–364 s, up from 265 s when #0-241 made pull requests skip it.
- `test-agent-commands.sh` has 50 cases. Each copies `.claude/`, changes one thing and runs the whole
  `check-agent-commands.rb`: 55 command forms (shipper 15, implementer 15, implementer-light 15 through ALSO_FOR,
  picker 5, defect-seeder 5), each through 11 session hooks and the agent's own, about 770 hook processes per run
  (~20 s on the runner, 25 s on the owner's Mac). 50 × 770 ≈ 38,000 processes on 4 cores.
- A case changes one agent's list (`listed`), or a settings rule (`allowing`, rule 4, which runs no hook at all), or
  the structure (EXEMPT, ALSO_FOR, a list's form), yet every case runs all 55 forms. The repository's own forms are
  already checked whole by the case "the repository's own definitions pass" and by the step "Agent commands run in an
  autopilot session" on every event.
- `run-agent-command-tests.sh` (#0-241) skips the tests on a pull request that changes none of their inputs, but runs
  them on every push to `main`, so a merge of docs or service code still costs six minutes of Actions.
- Each new hook or command form multiplies the time by 50.

**Approach.** (A) `check-agent-commands.rb --hooks-for <agent>[,<agent>]` runs rule 3's hooks for those agents only
(a lead takes its ALSO_FOR followers), and `--hooks-for none` for none; every other rule (the refused families, the
allow and deny rules, the structure, rule 4) still covers every form. An agent with no list, or the flag without a
value, fails the check (fail closed); without the flag nothing changes. Each case of `test-agent-commands.sh` names the
agents its expected failure needs; the repository's own hooks run whole in the step "Agent commands run in an autopilot
session", on every event, so no case repeats them. (B, considered at
review and dropped) `run-agent-command-tests.sh` applying its input list to a push too: with (A) a push costs about a
minute, and the push is the one backstop for an input missing from the selector's list.

**Acceptance criteria (draft).**
AC1. `check-agent-commands.rb --hooks-for picker` runs the hooks of picker's forms only and says so in its summary;
     `--hooks-for` with an agent that has no list, or with no value, fails; without the flag the output and the result
     are as before.
AC2. Each case of `test-agent-commands.sh` keeps its expected exit and text with the hooks it names, and the step
     "Agent command check tests" takes under two minutes on the runner (a run's step time, recorded in the PR).
AC3. The step "Agent commands run in an autopilot session" (the check on the repository, whole) is unchanged, and a
     push to `main` still runs the tests.

---

### 0-339. Factory guards runs its forty steps one after another

**Type:** ci · **Priority:** Medium · **Status:** Done, PR #738 (2026-12-03). Measured 2026-12-03 (run 47176511022, PR #736), after #0-338.
**Autopilot:** human-only · **Risk:** low · **Complexity:** medium · **Depends on:** #0-338
**Touches:** ci (.github/workflows/factory-guards.yml, .github/scripts/run-parallel.sh, .github/scripts/test-run-parallel.sh: owner-only), root (.ai/context/infrastructure.md "CI gotchas")

**Problem.** Without the agent command check tests, Factory guards' steps took ~229 s in a row on one of the runner's
four cores: Hook tests 33 s, Preflight 25 s, Protected path check 23 s, Test gate 22 s, the agent command check on the
repository 20 s, then some thirty steps of 0–12 s. With #0-338's ~50 s for the tests, a pull request that changes the
factory waits about five minutes for the job, the slowest of its required checks once the change holds no Java.

**Approach (decided at /research, 2026-12-03).** The heaviest test scripts (Hook, Preflight, Test gate, Protected path,
the agent command check, Web access, Audit data, Rule claims, Hook entry, Seed branch: 8–33 s each) run at once in one
step through a runner (`run-parallel.sh`: one per processor, each script's output in a group of its own in a fixed order
with its time and result, a table at the end, fail closed on a missing script). The structural checks and the small
tests stay steps of their own. Rejected: shards as other jobs with a job named "Factory guards" that needs them —
`repository-settings.rb` refuses a job no ruleset requires and a required job that needs another (it reports
"skipped" when one fails, which passes), so each shard would be a new required check of main's ruleset, with a fragile
rename, for the same time saved; one step for every script, which would hide which structural check failed; a larger
runner, which costs.

**Acceptance criteria (draft).**
AC1. Factory guards' wall time on a pull request that changes `.claude/` is under 2.5 minutes (a run's time, recorded
     in the PR), every step still runs on the same events as before, and a failing step fails the required check.
AC2. `ci-local.sh --job factory-guards` runs all of it and reports each step as today.
AC3. The ruleset's required check is unchanged; `run-parallel.sh` reports each script in the order given and fails
     when one fails, shown by `test-run-parallel.sh`.

---

### 0-341. Build, Test & Coverage runs Maven on a pull request that changes nothing Maven reads

**Type:** ci · **Priority:** Medium · **Status:** Done, PR #739 (2026-12-03). Measured 2026-12-03: PR #738 (`.github/` and Markdown only)
ran the job for 372 s, 325 s of it `mvn verify` of all nine modules; #737 the same (378 s).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** —
**Touches:** ci (.github/workflows/ci.yml, .github/scripts/needs-maven.sh, .github/scripts/test-needs-maven.sh: owner-only), .ai/context/infrastructure.md, .ai/decisions/0068 (new ADR), README.md (CI jobs 1, 2, 4)

**Problem.** build-and-test is skipped only on a pull request that changes Markdown alone (detect-changes' `code`).
Any other file runs the whole Maven build: compile, `verify` of every module (~5.5 min), the jar check and the
coverage gates. Most pull requests now are the factory's (`.claude/`, `.ai/`, `scripts/factory/`, `.github/scripts/`,
other workflows), which no Maven module, POM or this job's Maven steps read: each pays ~6 minutes of the slowest
required check, and the Actions minutes (#0-230), for nothing it tests. The autopilot's gate already knows the
difference (`run-tests.sh`: "no Maven module changed: nothing to build").

**Approach (decided 2026-12-03, option A of the analysis).** detect-changes gets an output `maven`, from a script
that classifies the pull request's changed files (`git diff --name-only` of the merge commit against its first
parent), fail closed: a file needs Maven unless it is Markdown or under a path known not to be read by the build
(`.claude/`, `.ai/`, `docs/`, `scripts/factory*/`, `.devcontainer/`, `.factory/`, `.github/` except `ci.yml`, the
composite actions and the scripts of this job's Maven steps). Docker and k8s files need it too, since the smoke test
packages the jars. build-and-test still runs on every non-Markdown change, so its structural checks keep running; only
its Maven steps (Java, caches, compile, `verify`, the jar check, the uploads, the coverage gates) are gated on
`maven`. A push to `main`, and a detect-changes that did not succeed, run everything, as now.

**Acceptance criteria (draft).**
AC1. A pull request that changes only factory files (like #738) runs build-and-test's structural checks and no Maven
     step, and the job takes under a minute on the runner (its time recorded in the PR).
AC2. A file the script does not know, a module's file, a POM, `.mvn/`, `ci.yml`, a composite action, `docker/` or
     `k8s/` runs the full build; the script's own cases (run before it in detect-changes) show each.
AC3. Every push to `main` still runs the full build, and the smoke test never runs without the jars.

---

### 0-340. Nothing checks that every test script runs in Factory guards

**Type:** ci · **Priority:** Low · **Status:** Done, PR #740 (2026-12-04). From the architecture review of #0-339 (round 1, 2026-12-03: its
`ruleGap`).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** #0-339
**Touches:** ci (.github/workflows/factory-guards.yml, .github/scripts/check-test-scripts.rb, .github/scripts/test-check-test-scripts.sh, .github/scripts/test-scripts-exempt.txt, .github/scripts/run-blocks.rb, .github/scripts/check-rule-claims.rb: owner-only), .ai/decisions/0069 (new), .ai/decisions/0068 (status), .ai/context/infrastructure.md

**Problem.** Factory guards runs the factory's test scripts by name: about twenty as steps of their own and, since
#0-339, ten as the list of one step ("Factory script tests (parallel)"). Nothing compares those names with the test
scripts that exist (`.github/scripts/test-*.sh`, `.claude/hooks/test-hooks.sh`). A new test script left off both, or
one dropped from the list while a step is edited, passes every check untested, and its own green run locally says
nothing about CI.

**Approach (decided 2026-12-04, plan approved by the owner).** `.github/scripts/check-test-scripts.rb`, a step of
Factory guards after its own cases (`test-check-test-scripts.sh`): every `.github/scripts/test-*.{sh,rb,mjs}` and
`.claude/hooks/test-*.sh` is run by a `run:` block of any workflow or composite action (wider than the draft's Factory
guards and Lint Workflows: build-and-test, PostgreSQL Roles and the k8s job run test scripts too), as
`RunBlocks.runs_script?` reads "run" (moved from `check-rule-claims.rb` into `run-blocks.rb`, so both checks share
it), or is exempted in `.github/scripts/test-scripts-exempt.txt` with its reason (`test-agent-commands.sh`, run by
`run-agent-command-tests.sh`). A stale exemption, and a step naming a test script that does not exist, fail too.
ADR-0069 records it.

**Acceptance criteria (draft).**
AC1. A test script that no step runs and no exemption names fails the check, naming it; one a step's list names passes.
AC2. An exemption without its reason, or naming a script that does not exist, fails.
AC3. Its test shows both, and the check runs in Factory guards on every event.

---

### 0-343. Lint Workflows runs its slow tests one process at a time

**Type:** ci · **Priority:** Medium · **Status:** Done, PR #741 (2026-12-04). Measured 2026-12-04 on PR #740's three runs: the job took
129–178 s, with "Repository settings script tests" 42–60 s, "Shellcheck the scripts and the composite actions' steps"
21–29 s, "The test gate's answers keep factory's contract" 20–22 s, "The pinned CI tools match their publishers"
16–18 s and "Factory copies script tests" 12–18 s, one after another on one of the runner's four cores.
**Autopilot:** human-only · **Risk:** low · **Complexity:** medium · **Depends on:** —
**Touches:** ci (.github/workflows/ci.yml, .github/scripts/test-repository-settings.sh, .github/scripts/check-shell.rb, .github/scripts/test-check-shell.sh: owner-only), .ai/context/infrastructure.md

**Problem.** Lint Workflows (ci.yml, a required check on every pull request) is now the slowest check of a factory
pull request after #0-339 and #0-341, and it uses one of the runner's four cores. `test-repository-settings.sh` runs
its 106 cases one after another, each building its layout and running `repository-settings.rb` against a `gh` stub
written in Ruby (hundreds of Ruby starts, ~0.5 s a case; 77 s locally). `check-shell.rb` runs one shellcheck process
over all 137 tracked `.sh` files (~20,000 lines, `--external-sources`): ~26 s of the step's 21–29 s on one core (its
own cases, `test-check-shell.sh`, take 3 s; the workflows' `run:` blocks are actionlint's, not this step's). The
independent test-script steps then wait for each other. The job cannot be split into jobs:
`repository-settings.rb` refuses a job running on every pull request that no ruleset requires (#0-339's reason).

**Approach (decided at /research, 2026-12-04).** In this order, in one pull request, each part timed with `ci-local.sh
--job lint-workflows` before the next, the whole on the pull request's CI run:
A. `test-repository-settings.sh` runs each case (its setup, the run and the verdict) in a subshell in the background,
   slots polled as `test-agent-commands.sh` does (#0-207), each case's report written to a file and printed in order
   at the end. A subshell keeps a case's `export GH_STUB_*` to itself, so isolation no longer rests on the order of
   the `unset` lines; the case number stays in the parent. Expected ~45–60 s → ~15–20 s.
B. `check-shell.rb` splits the tracked `.sh` files into one batch per processor and runs its present `shellcheck()`
   on each in a thread (`--external-sources` reads a script's sources in every batch, so findings do not change),
   findings sorted by file and line as one call gives them; any batch whose shellcheck fails fails the check.
   Expected ~26 s → ~7–8 s.
C. The independent test-script steps (pinned tool, factory copies, Claude Code expectations, repository settings
   script tests) run in one step through `run-parallel.sh` (#0-339), the structural checks staying steps of their own.
Rejected: skipping Lint Workflows by path (#0-341's way): most pull requests are the factory's, which change `.github/`
anyway, and the drift checks against GitHub (repository settings, pinned tools) must run on every one.

**Acceptance criteria (draft).**
AC1. Lint Workflows takes under 100 s on a factory pull request, measured over at least two runs (recorded in the PR).
AC2. Every case of `test-repository-settings.sh` still runs and names its message, a failing case still fails the
     step, and the report keeps the cases' order.
AC3. `check-shell.rb` reports the same findings, at the same file, line and column, as one shellcheck call did (a case
     in `test-check-shell.sh` with findings in several files that fall in different batches), and a batch whose
     shellcheck cannot run still fails the check.
AC4. `ci-local.sh --job lint-workflows` runs the changed steps, and `check-test-scripts.rb` still sees every test
     script run.

---

### 0-14. `GET /by-slack/{id}` is open to any authenticated role

**Type:** tech-debt · **Priority:** Low · **Status:** Done, PR #745 (2026-12-04)
**Autopilot:** ready · **Risk:** high · **Complexity:** low · **Depends on:** —
**Touches:** oncall-service (config, api tests), root (README.md "Infrastructure Hardening")

**Problem.** oncall-service's `SecurityConfig` has exact-path rules only for `/current` and
`/current/all`, so `/api/v1/oncall/by-slack/{slackUserId}` falls through to
`anyRequest().authenticated()` and any role can read it. It returns less data than `/current`, but it
is an internal service-to-service lookup.

**Wider than oncall.** The same holds platform-wide: an endpoint that is only `authenticated()`
accepts every principal type. Since backlog #0-11 a service token authenticates, but only in the
service named in its `aud` claim, so an oncall-bound token cannot reach auth-service any more. Within
one service it still reaches every `authenticated()`-only route, and a controller that dereferences
`@AuthenticationPrincipal UserPrincipal` fails with a 500 instead of a 403 for a service caller.

**Decide.** The intended roles per route, and whether the shared chain should deny `ServicePrincipal`
by default and let each service opt routes in, rather than each service excepting itself.

**Scope (2026-12-04, `/ready`, the owner):** this item is the narrow half, `/by-slack` restricted to SERVICE and
ADMIN. The platform-wide half ("Wider than oncall", the shared chain's default for `ServicePrincipal`) is #0-352, a
design item.

**Acceptance criteria.**
AC1. A security test of oncall-service sends `GET /api/v1/oncall/by-slack/{slackUserId}` as RESPONDER, INGESTOR and a
     user with no platform role, and each gets 403.
AC2. The same test as SERVICE (a service token, as notification-service's `OncallClientImpl` sends) and as ADMIN gets
     200 or 204, so the Slack ACK lookup keeps working.
AC3. `SecurityConfig` has a matcher for `/api/v1/oncall/by-slack/*` with SERVICE and ADMIN; the existing test that
     expects 204 for SERVICE still passes, and no Javadoc (`SecurityConfig`, `OncallScheduleController`) still says
     "authenticated only" for this route.
AC4. README "Infrastructure Hardening" names the restriction (or records the gap as closed).

**Owner's check.** After the merge, call `GET /api/v1/oncall/by-slack/<slack-id>` with a RESPONDER user's JWT and
expect 403, then with an ADMIN token and expect 200 or 204; then press ACK on an incident's Slack message and see the
incident acknowledged as before.

**Ready check.** `ready-checker` (2026-12-04): not ready as written (a `Decide` item, no criteria, no Risk, Complexity
or Touches, no owner's check, no impact). Premises confirmed in the code: the route falls through to
`authenticatedExceptPurposeTokens()` (`SecurityConfig.java:97-98`), no `@PreAuthorize` on `findBySlackUserId`, the
response holds `userId`, `userName`, `tenantId`, `slackUserId` and its tenant comes from `TenantContext` (no
cross-tenant read); the only caller is notification-service's `OncallClientImpl:147` (a service token); the repository
has no frontend. The checker proposed a split and the roles; the owner decided: the split (this item narrow, the
platform-wide default #0-352), SERVICE and ADMIN, AC1–AC4 as drafted, Risk high (access control on a route another
service calls: the owner merges), Complexity low, README "Infrastructure Hardening" in Touches (a security control
narrowed). Not asked further: the `aud` scoping (#0-11 already binds a service token to its service), and the "500
instead of 403" claim, which belongs to #0-352. Impact: backend oncall-service only; no frontend, API narrowed for any
caller other than notification-service, no migration.

---

### 0-46. Personal API keys can be granted scopes their owner's role does not allow

**Type:** bug · **Priority:** Low · **Status:** Done, PR #747 (2026-12-04) (found in #0-16 review, by reading the code, not run)
**Autopilot:** ready · **Risk:** high · **Complexity:** medium · **Depends on:** —
**Touches:** auth-service (domain `ApiKeyScope`, service `ApiKeyService`, `ApiKeyLookupServiceImpl`, their tests), root (README.md "Infrastructure Hardening")

**Problem.** `ApiKeyScope.allowedForRole` decides which scopes a PERSONAL key may carry, and its own Javadoc
says a personal key "cannot be granted scopes beyond what the owner's tenant-level role permits". But it
only knows `ROLE_ADMIN` and `ROLE_RESPONDER`: every scope except `teams:write` is allowed to a RESPONDER,
including `alerts:ingest`, while the ingest endpoint lets a JWT in only with `INGESTOR` or `ADMIN`. So a
RESPONDER can create a personal key that does what their own token cannot. The same mapping decides every
other scope, so the check is not a real "no more than the owner" rule, only a hand-kept list. `ROLE_INGESTOR`
owners are not handled at all (they get no scope).

**Still latent.** Two places check a scope. Ingest's `hasScope(alerts:ingest)` is out of reach for personal
keys: #0-16 made auth-service's introspection answer `active:false` for every PERSONAL key. Since #0-89 the
team routes of auth-service need `teams:read` / `teams:write` (`SecurityConfig`, `ApiKeyAccess`; a key
reaches no other route of auth-service), but each also keeps its role check, which a key passes only with
its owner's current roles, so a scope this mapping wrongly allows gains nothing there. It becomes a real
bug as soon as a scope guards a route without a role check.

**Work.** Derive "allowed for role" from the same rule the endpoint enforces (e.g. `alerts:ingest` requires
`INGESTOR` or `ADMIN`), handle every role in `SecurityRoles`, and decide what happens to existing personal
keys whose scopes their owner no longer qualifies for (reject at use, or revoke). Test per role and scope.

**Acceptance criteria.**
AC1. Regression test, failing before the fix: creating a PERSONAL key with `alerts:ingest` as a user whose only role
     is `ROLE_RESPONDER` is refused with 403 `FORBIDDEN`, and nothing is stored.
AC2. `alerts:ingest` is allowed on a PERSONAL key only when its owner has `ROLE_INGESTOR` or `ROLE_ADMIN`, the rule of
     `AlertIngestionController`'s `@PreAuthorize`; a `ROLE_INGESTOR` owner gets `alerts:ingest` and no other scope.
AC3. A test per role (`ROLE_ADMIN`, `ROLE_RESPONDER`, `ROLE_INGESTOR`) and per `ApiKeyScope` constant pins the allowed
     or refused outcome; a role the mapping does not know (e.g. `ROLE_SERVICE`) gets no scope. The mapping stays a table
     in `ApiKeyScope`, aligned by hand with the endpoints' rules, its Javadoc saying so.
AC4. Creation with a list holding one allowed and one refused scope is refused as a whole, and nothing is persisted.
AC5. A PERSONAL key already stored with a scope its owner's current roles do not allow is refused that scope at use:
     `ApiKeyLookupServiceImpl` leaves it out of the key's authorities (test). Tenant (non-PERSONAL) keys are unchanged.
AC6. README "Infrastructure Hardening" describes the rule (a personal key carries no scope beyond its owner's role).

**Reproduction.** The class of problem: a credential can carry more rights than its owner has. Found by reading the
code, not run.
1. Sign in as a user of a test tenant whose only role is RESPONDER.
2. Create a PERSONAL API key with the scope `alerts:ingest`.
Expected: 403, because the owner's own token cannot ingest alerts.
Evidence: `ApiKeyScope.allowedForRole` returns true for `alerts:ingest` and `ROLE_RESPONDER` (`ApiKeyScope.java:117-123`,
its Javadoc "Available to RESPONDER+"), and `ApiKeyService` creates the key when any of the owner's roles allows each
scope (`ApiKeyService.java:131-143`); so the key is created (201) with the scope stored. No tenant data.

**Owner's check.** As a user with only RESPONDER, create a PERSONAL key with `scopes: ["alerts:ingest"]` through the
API-key create endpoint (`ApiKeyController`): expect 403 "exceeds your role permissions". Repeat as an INGESTOR or an
ADMIN user: expect 201.

**Ready check.** `ready-checker` (2026-12-04): not ready as written (no criteria, no reproduction, no Risk, Complexity,
Touches, owner's check or impact; "reject at use, or revoke" open). Premises confirmed: the RESPONDER default branch
(`ApiKeyScope.java:117-123`), the creation check (`ApiKeyService.java:131-143`), INGESTOR owners getting no scope; the
introspection and team-route claims are from Javadoc, not traced. The owner decided (the checker's questions):
`ROLE_INGESTOR` owners get only `alerts:ingest`; the mapping stays a hand-kept table in `ApiKeyScope` (deriving it from
each service's `@PreAuthorize` is not practical); existing keys are refused at use, not revoked (revoking would need a
migration or a job and a rule for role changes: not this item); tenant keys are not affected; Priority stays Low (a
latent bug, still worth fixing as a small item). Risk high (an authorization rule for credentials: the owner merges),
Complexity medium. Impact: backend auth-service; no frontend in the repository (if a screen ever lists scopes by
role, that is #0-333's); API: the create endpoint answers 403 where it answered 201, shapes unchanged; no migration.

### 0-344. The autopilot reads no configuration of its product

**Type:** ci · **Priority:** High · **Status:** Done, PR #744 (2026-12-04). Step 2 of `.ai/context/migration/plugin.md` (ADR-0070).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium · **Depends on:** #0-332 · **Follow-up of:** #0-332
**Touches:** factory (`.factory/autopilot.json`, `plugins/autopilot/schemas/autopilot.schema.json`, `scripts/factory/` (`_config.sh`, `_common.sh`, `_backlog.sh`, `next-item.sh`, `start-item.sh`, `check-queue.sh`, `preflight.sh`), `.github/scripts/check-autopilot-config.sh` and its test, the tests of the changed scripts, `factory-guards.yml`, `.ai/rules/protected-paths.md` with its copies: owner-only), docs (`.ai/context/migration/plugin.md`, `docs/ai-factory.md`, README)

**Problem.** The scripts hard-code what belongs to the product: the modules (`KNOWN_MODULES`, `modules_of`), the
branch prefixes (`BRANCH_PREFIX_OF`), the labels, the CI workflow the preflight reads (`ci.yml`), the base branch, the
verifier's domains. A second product would need the scripts edited.

**Acceptance criteria (draft).**
AC1. `.factory/autopilot.json` (validated by `autopilot.schema.json`) holds them, and the scripts read them from it;
     the autopilot's behaviour on incident-platform is unchanged (Factory guards, and one live item recorded in
     `plugin.md`).
AC2. A check fails when `autopilot.json`'s `queue`, `protectedPaths` or gate contract differ from `adapter.json`'s,
     where both exist; the gate and `changedPaths` are named by the profile, not by a path (ADR-0070 decision 3).
AC3. A missing or invalid configuration stops the preflight with its reason (fail closed).

**Approach (planned 2026-12-04, the owner).** `scripts/factory/_config.sh` reads the file from the base commit and
validates it; the scripts that held the product's names read them from it; a Factory guards check holds the file to its
schema, to `adapter.json` and to the verifier's hook; `plugins/autopilot/` becomes Owner-only. What is Maven's goes to
the profile (#0-345), the hooks and agents' text to #0-346 and #0-348.

### 0-345. The autopilot's Maven gate and triggers are not a profile

**Type:** ci · **Priority:** High · **Status:** Done, PR #746 (2026-12-04). Step 3 of `.ai/context/migration/plugin.md` (ADR-0070).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium · **Depends on:** #0-344 · **Follow-up of:** #0-332
**Touches:** factory (`plugins/autopilot/profiles/spring-boot/`, `scripts/factory/run-tests.sh`, `changed-paths.sh`, `seed-compile.sh`, `.claude/hooks/guard-tests.sh`, `guard-migrations.sh`, `.claude/workflows/backlog-autopilot.js`, their tests: owner-only)

**Problem.** The Maven gate, the migration, k8s and POM triggers, the Maven and Flyway guards are written into the
core: another stack would mean editing it.

**Acceptance criteria (draft).**
AC1. They live in `profiles/spring-boot/`, chosen by the configuration's profile; `changed-paths`' answer has neutral
     field names, the profile maps them.
AC2. Behaviour unchanged (Factory guards, one live item).
AC3. `.factory/adapter.json`'s `gate.command`, `changedPaths.command` and `trustedPaths` name the moved scripts, and
     its check at `v0.1.6` still passes (ADR-0070 decision 3).

**Approach (planned 2026-12-04, the owner: D1–D5 as recommended).** The profile is a directory of scripts with a JSON
contract (`build`, `paths`, `compile`, `preflight`, named in its `profile.json`), run by the core with the base commit's
configuration; `changed-paths`' answer carries the profile's `dimensions`, `humanReasons` and `details`, which the
workflow reads; the modules are the configuration's (`sharedModules` added); `trustedPaths` gain `plugins/autopilot/`,
the commands move with the scripts in #0-346. The guards (`guard-tests.sh`'s Maven patterns, `guard-migrations.sh`) move
to the profile with the other hooks in #0-346, not here (the owner, 2026-12-04: the hooks' checks are rewritten once,
there). Record: `.ai/context/migration/plugin.md`, step 3.

### 0-28. `notification_queue` rows are never purged

**Type:** tech-debt · **Priority:** Low · **Status:** Done, PR #749 (2026-12-04)
**Autopilot:** ready · **Risk:** medium · **Complexity:** medium · **Depends on:** —
**Touches:** notification-service (scheduler, repository, config; src/main/resources/application.yml; their tests)

**Problem.** Nothing deletes queue rows in any status: SENT and FAILED were never purged, and since #0-18 UNDELIVERABLE rows
accumulate as well. The partial index `idx_notification_queue_status_created (status, created_at) WHERE status = 'PENDING'`
keeps the scheduler fast, but the table only grows, and an operator browsing UNDELIVERABLE rows has no index for them.

**Approach.** A ShedLock-protected retention job (delete terminal rows older than a configurable age, keeping UNDELIVERABLE
longer), like `NotificationScheduler`'s existing `slack_message_ts` cleanup. Decide retention with the audit requirements in
mind: the audit events are the compliance record, the queue is a work queue.

**Acceptance criteria.**
AC1. A job in `NotificationScheduler`, `@Scheduled` hourly and `@SchedulerLock` with a lock name of its own, deletes
     `notification_queue` rows in SENT or FAILED whose `processed_at` is older than their retention (default 30 days);
     a Testcontainers Postgres test shows older rows deleted and younger rows kept.
AC2. UNDELIVERABLE rows have their own, longer retention (default 90 days); a test shows such a row between the two
     retentions kept and one older than its retention deleted.
AC3. PENDING rows are never deleted, whatever their age (test).
AC4. The retentions are properties of `NotificationSchedulerProperties`, validated: neither below 7 days (the
     duplicate guard: `incidents.lifecycle` is kept 24 h, and a purged row would let a redelivered event enqueue and
     send again), and UNDELIVERABLE's at least SENT/FAILED's; defaults in `application.yml`, no profile, no secret;
     a test of the validation.
AC5. One run deletes at most a batch (default 1000 rows) and logs the count at INFO; a test shows the limit.
AC6. A bulk delete carries `@Modifying(flushAutomatically = true, clearAutomatically = true)`; the delete is
     platform-wide, with no tenant filter, as `slack_message_ts`'s cleanup is, and says so in a comment (housekeeping of
     terminal rows, no tenant content read).

**Owner's check.** Start notification-service with short retentions (e.g. 7 days in a test with rows backdated), or
on a long-running environment wait for an hourly run: the INFO log reports the deleted count, SENT/FAILED rows older
than their retention are gone, PENDING rows remain.

**Ready check.** `ready-checker` (2026-12-04): not ready as written (no criteria, retention, index, tenant scope and
schedule open; no Risk, Complexity, Touches, owner's check or impact). Premises confirmed: nothing deletes queue rows
(only conditional UPDATEs in `NotificationQueueRepository` and `SlackMessageTsRepository.deleteByCreatedAtBefore`),
the cleanup to mirror (`NotificationScheduler.java:373`), the PENDING-only partial index (V3), UNDELIVERABLE (V6),
`processed_at` set on terminal rows. The owner decided: retention SENT/FAILED 30 days, UNDELIVERABLE 90 days, a floor
of 7 days (Kafka keeps `incidents.lifecycle` 24 h, `docker-compose.yml` `KAFKA_LOG_RETENTION_HOURS`; a replay from the
dead-letter topic later than the floor could still send twice: accepted, the queue is a work queue, the audit events
the record); configuration values, no ADR; no index in this item (a Flyway `CREATE INDEX` locks the table and
`CONCURRENTLY` cannot run in its transaction: a separate item if ever needed, so no migration); a platform-wide delete
as an accepted housekeeping exception, like the Slack cleanup; hourly, batches of 1000, ShedLock. README
"Infrastructure Hardening": not needed (no security control). Risk medium (it deletes data, terminal rows only),
Complexity medium. Impact: backend notification-service; no frontend, no API, no migration.

### 0-86. Integration tests load the web-slice test configuration

**Type:** tech-debt · **Priority:** Low · **Status:** Done, PR #753 (2026-12-04): the autopilot built it (run 20261204-184150, five APPROVE, tests PASS) and stopped BLOCKED on 2 claims its verifier could not settle; the owner took the draft over by hand (found while implementing #0-83)
**Autopilot:** ready · **Risk:** low · **Complexity:** medium · **Depends on:** —
**Touches:** auth-service (AuthServiceApplication; the api and repository tests, AuthWebMvcTestConfig, AuthApiTestApplication; impact: backend auth-service only, no frontend, no API change, no migration)

**Problem.** `AuthServiceApplication` declares its own `@ComponentScan("com.incidentplatform.auth",
"com.incidentplatform.shared")`. That replaces the scan `@SpringBootApplication` would do, including
its `TypeExcludeFilter`, so a `@SpringBootTest` (e.g. `AuthRepositoryIntegrationTest`) scans the test
sources too: `AuthApiTestApplication` (itself a `@SpringBootApplication`) and, through it,
`AuthWebMvcTestConfig`. The integration context therefore gets the web slice's no-op
`TokenRevocationChecker` (`@Primary`), and a test bean named like a production bean silently replaces
it. #0-83 hit this: a mock `MfaSessionStatusService` replaced the real one in the integration tests.
Worked around by giving the slice's beans their own names and `@Fallback`.

**Approach.** Drop the explicit `@ComponentScan` (`shared` is already scanned through
`scanBasePackages` or its auto-configuration, to be checked), or add Boot's exclude filters
(`TypeExcludeFilter`, `AutoConfigurationExcludeFilter`) and move `AuthApiTestApplication` out of the
scanned package. Then check that no integration test relied on the leaked beans. Other services
with an explicit `@ComponentScan` may have the same issue.

**Acceptance criteria.**
AC1. In the `@SpringBootTest` context of `AuthRepositoryIntegrationTest` no bean of `AuthWebMvcTestConfig` or
     `AuthApiTestApplication` exists: the `TokenRevocationChecker` is not the slice's no-op and `MfaSessionStatusService`
     is the real class, not a mock; a test asserts it (it fails before the fix).
AC2. `AuthServiceApplication` still scans `com.incidentplatform.shared` in production: a test over the application's
     own configuration finds a bean of `shared` (e.g. `GlobalExceptionHandler`).
AC3. `./mvnw verify -pl auth-service -am` passes: every `@WebMvcTest` slice, `ApiKeyDenyByDefaultTest` (ADR-0048's walk)
     and `AuthRepositoryIntegrationTest` are green without a change to their assertions.

**Owner's check.** Run `./mvnw verify -pl auth-service -am` and see it green; then start the service with the local
profile (`./mvnw spring-boot:run -pl auth-service -Dspring-boot.run.profiles=local`) and log in: `POST
/api/v1/auth/login` answers 200 with a token, and `GET /actuator/health` on the management port 8097 answers `UP`, so
the production scan still loads `shared` and the real `TokenRevocationService`.

**Ready check.** `ready-checker` (2026-12-04): not ready as written (no criteria, an open choice between two approaches,
the other services' scope open; no Risk, Complexity, Touches, owner's check or impact). Premises: the explicit
`@ComponentScan` dropping `TypeExcludeFilter` and the leaked no-op `TokenRevocationChecker` confirmed by reading the code
and three comments in the tests, not by a run (AC1's test fails first); `shared` still scanned after the change is AC2.
The owner's answers (2026-12-04, the recommendations): the approach is `@SpringBootApplication(scanBasePackages = {auth,
shared}, exclude = UserDetailsServiceAutoConfiguration)` in place of the explicit `@ComponentScan` (it keeps Boot's
`TypeExcludeFilter`; the alternative, `@ComponentScan` with Boot's exclude filters, is more to keep); `AuthApiTestApplication`
is not moved unless AC1 shows it must be; once the leak closes, `AuthRepositoryIntegrationTest` may need a
`TokenRevocationChecker` of its own (the real one needs Redis): the implementer decides, in the test only. Out of scope:
the six other services with an explicit `@ComponentScan` (escalation, incident, ingestion, notification, oncall,
postmortem; escalation, notification and postmortem first), a later item; the stale Javadoc and workarounds of the leak
(`AuthWebMvcTestConfig`'s `@Fallback` and names, comments in `ApiKeyDenyByDefaultTest` and `PlatformRateLimiterTest`) are
updated by the change and checked in review, not an AC (not mechanically checkable). ADR-0048 read: it describes the
plain `@ComponentScan` as the reason the walk tests carry their own nested application, which they keep; no ArchUnit rule
covers scanning. README "Infrastructure Hardening" unchanged: no control added, removed or weakened.

### 0-73. Swagger UI and the OpenAPI document are public in every profile

**Type:** tech-debt · **Priority:** Low · **Status:** Done, PR #755 (2026-12-04): the autopilot built it (run 20261204-194452, six APPROVE, tests PASS) and stopped BLOCKED on 4 claims about rendered k8s manifests its verifier could not settle; the owner rendered them (all hold: dev sets both keys to "true", base, staging and prod none) and took the draft over by hand, with the dev-only test keys allowed on their lines for Secret Scan (found in the 2026-09-30 infrastructure security audit)
**Autopilot:** ready · **Risk:** medium · **Complexity:** medium · **Depends on:** —
**Touches:** auth-service, ingestion-service, incident-service, notification-service, oncall-service, postmortem-service (each src/main/resources/application.yml and a test; postmortem's OpenApiDocumentTest), k8s (k8s/overlays/dev, k8s/base/infrastructure/app-config.yml), docker (docker/docker-compose.yml), root (README.md "Infrastructure Hardening" and its Swagger line, README "Step 2"; impact: the six services' backend, no frontend, API: /v3/api-docs and /swagger-ui stop being served outside local, compose and the dev cluster, no migration)

**Problem.** `SharedSecurityAutoConfiguration.PUBLIC_PATHS` permits `/v3/api-docs/**`, `/swagger-ui/**` and
`/swagger-ui.html` in every service and profile, and springdoc runs with its defaults (enabled) in every service that
has it: auth, ingestion, incident, notification, oncall and postmortem. escalation-service has no HTTP API and no springdoc. An unauthenticated caller gets the full API description of each of those services, including internal
endpoints. The Ingress routes only `/api/v1/*` and
`/ws` today, which hides it from outside the cluster, but that is a routing detail, not a control.

**Approach.** Disable springdoc outside `local`/`dev` (`springdoc.api-docs.enabled=false`,
`springdoc.swagger-ui.enabled=false` by default, enabled in those profiles). Those properties go in each of the six
services' `application.yml` (and a dev-profile file where the k8s dev overlay should show the docs). The public paths
are in `shared`'s `PUBLIC_PATHS`, so dropping them, or permitting them only when springdoc is enabled, changes all
seven services at once.

**Acceptance criteria.**
AC1. With the default configuration, `GET /v3/api-docs` and `GET /swagger-ui/index.html` answer 404 in each of the six
     services (auth, ingestion, incident, notification, oncall, postmortem): a test per service that loads springdoc's
     auto-configuration (a plain `@WebMvcTest` does not), each `application.yml` setting
     `springdoc.api-docs.enabled: false` and `springdoc.swagger-ui.enabled: false`.
AC2. With `springdoc.api-docs.enabled=true` and `springdoc.swagger-ui.enabled=true`, `/v3/api-docs` still describes the
     endpoints: postmortem's `OpenApiDocumentTest` sets the two properties and keeps its assertions.
AC3. `docker/docker-compose.yml` and the rendered dev overlay (`kubectl kustomize k8s/overlays/dev`) set
     `SPRINGDOC_API_DOCS_ENABLED` and `SPRINGDOC_SWAGGER_UI_ENABLED` to `true`; the rendered base, staging and prod set
     neither (`kubectl kustomize k8s/overlays/prod | grep SPRINGDOC` prints nothing).

**Owner's check.** After the merge, `make dev-up` and open `http://localhost:8082/swagger-ui.html`: it loads, and
`/v3/api-docs` returns the JSON. Start a service without the two variables (its `application.yml` only) and request
`/v3/api-docs`: 404. `kubectl kustomize k8s/overlays/prod | grep SPRINGDOC` prints nothing.

**Ready check.** `ready-checker` (2026-12-04): not ready as written. The Approach's "dev-profile file" breaks the
invariant that nothing under `src/main/resources` carries a Spring profile (CLAUDE.md, `infrastructure.md`); no criteria,
Risk, Complexity, Touches, owner's check or impact; the size (six services, k8s, docker, README) beyond one service and
`shared`. Premises confirmed in code: springdoc 2.8.17 on by default in the six services (no `springdoc.*` key in any
`application.yml`), `PUBLIC_PATHS` permits the paths in every chain, escalation has no springdoc, the Ingress routes only
`/api/v1/*` and `/ws`, postmortem's `OpenApiDocumentTest` expects the document without a token. The owner's answers
(2026-12-04, the recommendations): Q1 `PUBLIC_PATHS` stays as it is (a disabled springdoc answers 404; no change to
`shared` or a filter chain, so Risk medium and no split; the second layer, 401 when disabled, is knowingly not taken:
a later item if wanted); Q2 enabled by environment variables, `SPRINGDOC_API_DOCS_ENABLED` and
`SPRINGDOC_SWAGGER_UI_ENABLED`, in the dev overlay's ConfigMap (as `SPRING_PROFILES_ACTIVE` there) and in
`docker-compose.yml`, and in the gitignored `application-local.yml` for `spring-boot:run` (README "Step 2" says so);
Q3 the docs only in compose, the dev cluster and local runs; Q4 README's Swagger line (around line 201) says "when
enabled (local, compose, dev)". The size is accepted as one PR: the same two keys and a test in each service. README
"Infrastructure Hardening": the gap line of #0-73 becomes a control (a deliverable checked in review, not an AC). No new
`.github/` check: AC3 is a render the review or the owner runs.

### 0-156. Secrets are scanned only after the push

**Type:** security · **Priority:** Medium · **Status:** Done, PR #756 (2026-12-05), ADR-0075 — found in the analysis of #0-109 (2026-10-18)
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-109

**Problem.** The Secret Scan job (#0-109, ADR-0036) and GitHub's push protection both run after the push. This
repository is public, so a secret on a pushed branch is published before either says anything: the finding
means rotating it, not deleting it. Nothing scans before the push: no git hook in the repository
(`.githooks`, `core.hooksPath`: none), and the autopilot's push path (`plugins/autopilot/hooks/guard-git-push.sh`, the
shipper) checks branches, not content. Also open: an allow comment (`gitleaks:allow: <reason>`) passes whatever its line
holds, its reason unchecked.

**Seen (2026-11-06, #0-197, PR #590).** The autopilot shipped a PR whose Secret Scan failed at once: the implementer
repeated auth-service's two dev-only test keys (`mfa.encryption-key`, `slack.encryption-key`, base64 of
`test-key-32-bytes-for-dev-only!!` and `slack-key-32-bytes-for-dev-only!`, the values of every auth-service security
test) in a nested class with `@NestedTestConfiguration(OVERRIDE)`, which inherits none of the outer properties, and
`generic-api-key` matched the two new lines. No secret, but the gate, the panel (all five APPROVE) and acceptance
passed it: none of them runs `secret-scan.sh`. A fix commit on top does not clear it, since the scan reads every
commit of the range (`git log -p -m`, ADR-0036): the owner folded the `gitleaks:allow: <reason>` comments into the implementer's
commit (`fixup!` + `git rebase --autosquash`) and force-pushed the bot's branch (head `30e1bf3e` → `f3f40556`). So for
an agent the check belongs before its commit is final, not only before the push: run on the branch's commits by the
test gate (`run-tests.sh`, which already knows the run's base), a finding is a fixable failure for the
implementer, who can still amend its own commit (to decide with the Approach below).

**Approach.** The same pinned betterleaks before the push: in the factory's push path (the session hook or the
shipper's script, `.claude/`, owner-only) on the commits the push sends, and as an opt-in pre-push hook for
developers (`core.hooksPath` to a committed directory), in the devcontainer by default. Decide whether an allow
comment must carry a reason the script checks (like `# not-a-download: <why>`, #0-149).

**Acceptance criteria.**
AC1. An agent's push of a commit holding a secret-shaped string is refused before it reaches GitHub.
AC2. A developer who enables the hook gets the same refusal, with the same rules and binary as CI.
AC3. README "Infrastructure Hardening" lists the control and drops the gap.

**Done (2026-12-04, ADR-0075).** AC1: an agent's commit of a secret-shaped string is refused by the devcontainer's `.githooks/pre-commit` (`secret-scan.sh --staged`), and what gets past it is stopped by the test gate (`run-tests.sh`) and the push guard (`guard-git-push.sh`), both through `.factory/autopilot.json`'s `secretScan.command` (`test-pre-commit.sh`, `test-run-tests.sh`, `test-hooks.sh`). AC2: `.githooks/pre-commit` and `pre-push`, opt-in on a host with `.github/scripts/install-git-hooks.sh` (two wrappers in `.git/hooks`; never a hooks path in the tree, review round 1), run `secret-scan-local.sh`: CI's script and rules, and CI's betterleaks version or a refusal (`test-secret-scan-local.sh`, `test-pre-push.sh`; the same binary in a container on x64, `.devcontainer/betterleaks.pin`). AC3: README "Infrastructure Hardening" lists the control and drops the gap. The allow marker's reason is required (`gitleaks:allow: <reason>`). The fold of `fixup!` commits by a factory script, written first, was dropped for the pre-commit hook after `/research 0-156` (ADR-0075 "Alternatives"). Review round 1: the push guard scans from the lock's base commit (sec-5c1e), the container's `core.hooksPath` is a fixed root-owned directory and a host's opt-in two wrappers in `.git/hooks` (sec-a7d2). Follow-ups: #0-361 (the copied test keys), #0-362 (the path gate before a fix-tests round's commits), #0-363 (forms of `--no-verify` the guard does not read), #0-364 (the scan's script from the base, its record in the gate's artifact).

---

### 0-346. The autopilot's scripts and hooks are not in a plugin

**Type:** ci · **Priority:** High · **Status:** Done, PR #758 (2026-12-05); delivered by PRs #748 (4a.1), #751 (4a.2a) and #754 (4a.2b), its record closed in #758. Step 4a of `.ai/context/migration/plugin.md` (ADR-0070).
**Autopilot:** human-only · **Risk:** high · **Complexity:** high · **Depends on:** #0-345 · **Follow-up of:** #0-332
**Touches:** factory (`plugins/autopilot/scripts/`, `plugins/autopilot/hooks/`, `scripts/factory/`, `.claude/settings*.json`, `factory-guards.yml`, the tests: owner-only)

**Problem.** A plugin agent ignores frontmatter hooks, and the scripts must come from the plugin, not the product.

**Acceptance criteria (draft).**
AC1. The scripts and hooks are in the plugin; each agent's guards are in its `hooks.json`, keyed on `agent_type`.
AC2. `guard-factory-scripts` refuses a script whose resolved path is outside the pinned plugin's directory (the allow
     rule's path pattern is wide, ADR-0070 point 6).
AC3. Behaviour unchanged (Factory guards, the hooks' tests, one live item).
AC4. `.factory/adapter.json`'s commands and `trustedPaths` name the scripts' new paths, and its check still passes.
AC5. The stack's guards are the profile's (`plugins/autopilot/profiles/spring-boot/hooks/`): `guard-tests.sh`'s Maven
     and Surefire patterns and `guard-migrations.sh` (moved here from #0-345 by the owner, 2026-12-04); the core keeps
     the stack-neutral ones (`--no-verify`, `git commit -n`).

**Approach (planned 2026-12-04, the owner: D1–D4 as recommended, after spike 4a.0).** Two pull requests: 4a.1 moves
`scripts/factory/` to `plugins/autopilot/scripts/` (the workflows name the script only, `factory-ops` says where the
scripts live; the resolved-path check of AC2); 4a.2 moves the hooks into the plugin's `hooks.json`, loaded through a
directory marketplace in `.claude/settings.json` (D1; spike: not from a `--settings` file), every hook refusing a
`CLAUDE_PLUGIN_ROOT` that is not this repository's `plugins/autopilot` (the spike's risk), with AC5.
`scripts/factory-admin/` stays in the product until step 8 (D4). Record: `.ai/context/migration/plugin.md`, step 4a.

---

### 0-361. auth-service's two dev-only test keys are copied into every test that needs them

**Type:** tech-debt · **Priority:** Low · **Status:** Done, PR #761 (2026-12-05). From #0-156 (2026-12-04, the owner: the root cause of both
secret-scan failures of autopilot PRs, to the backlog).
**Autopilot:** ready · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** auth-service (src/test: com.incidentplatform.auth.api, com.incidentplatform.auth.repository, a new test-support annotation; no production code). Impact: auth-service's tests only; no frontend, API or migration change

**Problem.** auth-service's security tests set `mfa.encryption-key` and `slack.encryption-key` to the same two
dev-only values (base64 of `test-key-32-bytes-for-dev-only!!` and `slack-key-32-bytes-for-dev-only!`) in each test
class: 17 places under `auth-service/src/test`, two of them with `gitleaks:allow: <reason>` on the line because betterleaks'
`generic-api-key` matches their form there. An implementer writing a new test copies the values, in a form the rule
matches, and the scan fails: #0-197 (PR #590) and #0-73 (PR #755) both did, and the owner force-pushed the bot's
branch each time. Since #0-156 the pre-commit hook refuses such a commit, at the cost of a retry.

**Approach (to decide).** One source for the two values: a test property file every `@SpringBootTest` of the service
reads (`src/test/resources/application.yml` or a `@TestPropertySource` on a shared meta-annotation), or a constant
in one test-support class with its one `gitleaks:allow: <reason>` line; the 17 copies removed. A nested class with
`@NestedTestConfiguration(OVERRIDE)` (#0-197's case) must still get them.

**Acceptance criteria.**
AC1. The two values (the base64 of `test-key-32-bytes-for-dev-only!!` and of `slack-key-32-bytes-for-dev-only!`) each
     occur exactly once under `auth-service/src/test`, in one test-support annotation (`@AuthTestKeys`, a composed
     `@TestPropertySource(properties = …)`), whose one line carries `gitleaks:allow: <reason>`.
AC2. A JUnit test in auth-service reads the test sources and fails when a `*Test.java` under `auth-service/src/test`
     sets `mfa.encryption-key` or `slack.encryption-key` to a literal value.
AC3. A test class that uses `@AuthTestKeys` and sets no key of its own starts its Spring context with both keys,
     including a `@Nested` class with `@NestedTestConfiguration(OVERRIDE)` (`ApiKeyDenyByDefaultTest.OpenRoute`); the
     class's own `@TestPropertySource` lines (`jwt.*`) still apply alongside it.
AC4. Every existing auth-service test still passes (`./mvnw test -pl auth-service -am`).
AC5. `AuthRepositoryIntegrationTest`'s own all-`A` keys are replaced by `@AuthTestKeys` too; if a test there needs that
     value, it stays with a comment saying why, and AC2's test names it as its one exception.

**Owner's check.** On the merged branch, `./mvnw test -pl auth-service -am` is green,
`git grep -n "encryption-key" -- auth-service/src/test` shows the two keys set only in `@AuthTestKeys` (and named in
AC2's test), and the scanner's allow comment appears under `auth-service/src/test` on that annotation's line only.

**Ready check.** `/ready #0-361` (2026-12-05), checker: not-ready, close to ready (points 3–7 hold; 1, 2, 8, 9, 11
drafted). The 17 places of the Problem, counted on main at e8414c94: the two values in 16 (15 files, and
`ApiKeyDenyByDefaultTest` twice, its nested `OpenRoute` the second) and `AuthRepositoryIntegrationTest`'s all-`A` pair;
the scanner's allow comments are on two of them (`ApiKeyDenyByDefaultTest.OpenRoute` and
`AuthApiDocsDisabledByDefaultTest`; the checker's "three" corrected in review round 1). The owner accepted its recommendations: Q1 a composed annotation `@AuthTestKeys` in
`src/test/java`, not `src/test/resources/application.yml` (a file of that name on the test class path hides the main
one) nor a `.yml` of the keys (its scan finding would need a path allow-list in `.github`, owner-only); Q2 AC2 as a
JUnit test in auth-service, the only form the autopilot may write and the one that keeps a new copy out; Q3
`AuthRepositoryIntegrationTest` in scope (AC5), so AC2 needs no exception; Q4 no `.ai/context/` line: the annotation's
Javadoc and AC2's test make it readable from the source. The premise, checked in review round 1 (betterleaks 1.10.1,
the pinned version, `betterleaks dir` on copies): `generic-api-key` matches every copy of the two values, the ones
without an allow comment too (`ApiKeyControllerSecurityTest`); Secret Scan reads only the commits a change adds, so
the old copies pass and each new one fails. The one line AC1 keeps needs its allow comment. Picked as a small item for the live test of #0-347
step 4b.1. Status `ready` by the owner.

---

### 0-367. An unsettled claim of the panel stops the run, though the owner reads every PR anyway

**Type:** ci · **Priority:** High · **Status:** Done, PR #763 (2026-12-05), ADR-0037 amended. From the owner, 2026-12-05,
after #0-361's run: "the autopilot must start with the item and end with a PR ready for my review and merge".
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** —
**Touches:** factory (`.claude/workflows/backlog-autopilot.js`, `.github/scripts/test-autopilot-workflow.mjs`, `.claude/skills/ship-record/SKILL.md`, ADR-0037, `docs/ai-factory.md`: owner-only)

**Problem.** A claim the verifier could not settle ended the run BLOCKED as a draft, for the owner to settle and resume
with `acceptUnverifiable` (ADR-0037). Every one so far was true: #0-86 two, #0-73 four, #0-361 two; each cost a resume,
and two in a row tripped the circuit breaker (`.ai/STOP`) before #0-361 could start. The owner reads and merges every
autopilot PR anyway (shadow mode), so the stop doubled that review.

**Decision (the owner: option C, A first).** (A) An unsettled claim no longer stops: the run goes on to acceptance
and ships a ready PR labelled `needs-decision`, the claims first in its body (`ship-record`), the push `needs-human`,
never auto-merged, nothing counted by the breaker; a refuted claim still blocks; `acceptUnverifiable` still settles a
claim on a resumed draft. (B) Fewer unsettled claims, as their own items: #0-355 (a dependency's code and docs),
#0-364 (the secret scan in the gate's artifact), #0-368 (rendered k8s manifests), #0-369 (a test instead of a claim).

**Done.** `unsettledClaims` replaces `unsettledReason`'s stop in both verifier stages, `record.unsettled` set from the
run's last verification; `needs-decision` covers acceptance's question (risk-high) and the unsettled claims; `merge`
requires none; `ship-record` writes the claims and the verifier's reasons, quoted, as the decision; ADR-0037 amended;
README "Infrastructure Hardening" names the weaker layer; `docs/ai-factory.md`; workflow tests (126 pass). Review round
1 (`/review 1267`): README's inventory still described the stop (arc-5a17, blocking); the verifier's `why` unquoted; a
claim settled by the final verification stayed in the decision. Not changed: an unverifiable claim of a round that
also had a refuted one is checked again only if its dimension repeats it, since each dimension's latest word counts,
as for a finding it drops (security's non-blocking 2). Review round 2 (`/review 127`): the verifier's and
the shipper's definitions, `_common.md` and `review-procedure` still said an unsettled claim stops the item, now
corrected; the test's assertions that an id the owner did not give accepts nothing and that a resume skips pick, plan
and implement, dropped in round 1, restored. Review round 3 (`/review 127`): all three approve; README's two "Weaker than
before" paragraphs told apart; follow-up #0-370 (a verifier that answers no claim stops instead of shipping them all).

---

### 0-360. A new service gets springdoc off by default only if a reviewer remembers

**Type:** tech-debt · **Priority:** Low · **Status:** Done, PR #767 (2026-12-05). From the review of #0-73 (architecture, non-blocking, PR #755; the owner, 2026-12-04: to the backlog).
**Autopilot:** ready · **Risk:** medium · **Complexity:** low · **Depends on:** —
**Touches:** shared (a new start-up guard next to `shared/src/main/java/com/incidentplatform/shared/logging/StructuredLoggingGuard.java`, registered in `shared/src/main/resources/META-INF/spring.factories`, and its tests under `shared/src/test/java`), root (`.ai/decisions/0074-springdoc-is-off-unless-the-environment-turns-it-on.md`, README "Infrastructure Hardening" bullet "API docs off by default"); impact: all 7 services through `shared` (escalation-service has no springdoc, so the guard does nothing there), no API, event, migration or frontend change, the six services' `application.yml` and `*ApiDocsDisabledByDefaultTest` unchanged

**Problem.** #0-73 (ADR-0074) turns springdoc off with `springdoc.api-docs.enabled: false` and
`springdoc.swagger-ui.enabled: false` written six times, once in each service's packaged `application.yml`. A seventh
service that adds springdoc serves its OpenAPI document and Swagger UI to anyone (they are in `shared`'s
`PUBLIC_PATHS`) unless its author or a reviewer remembers the two keys.

**Approach (decided: C, the owner 2026-12-05; see the Ready check).** (A) The default in one place every service reads (`shared`'s auto-configuration
`EnvironmentPostProcessor` with a low-precedence property source, as `StructuredLoggingDefaults` does for logs), the six
copies removed; (B) a check (CI or a test in `shared`) that every module with springdoc on its class path sets both keys
to `false` in its packaged `application.yml`; (C) a start-up guard in `shared`, as `StructuredLoggingGuard` is for logs:
a service with springdoc on its class path that does not set both keys explicitly refuses to start; the defaults stay
where ADR-0074 put them.

**Acceptance criteria.**
AC1. `shared` registers an `ApplicationListener<ApplicationEnvironmentPreparedEvent>` in `META-INF/spring.factories`,
     as `StructuredLoggingGuard` is registered. When springdoc is on the class path (detected by a class name, with no
     dependency of `shared` on springdoc) and `springdoc.api-docs.enabled` or `springdoc.swagger-ui.enabled` is not set
     in any property source, the service refuses to start, with a message naming the missing keys and ADR-0074.
AC2. An explicit value from any property source passes the guard, `true` included (docker-compose and the Kubernetes dev
     overlay's environment, a developer's `application-local.yml`), and without springdoc on the class path the guard
     does nothing. A test in `shared` shows each case: a key missing (the start fails), both keys set (it starts), no
     springdoc (no check).
AC3. The defaults do not change: the six services' `application.yml` and their `*ApiDocsDisabledByDefaultTest` stay as
     they are and pass (`./mvnw verify` of every module, CLAUDE.md "Commands").
AC4. ADR-0074 records the enforcement (backlog #0-360): the guard in `shared` checks the two keys, not a reviewer's
     memory, and why C was chosen over A (it reverses ADR-0074 decision 1) and B (a test per service does not see a
     seventh service; a test in `shared` reading its sibling modules depends on paths outside its module).
AC5. README "Infrastructure Hardening", bullet "API docs off by default", says in one sentence that a service with
     springdoc that sets neither key, or only one, refuses to start (backlog #0-360).

**Owner's check.** After the merge, delete `springdoc.swagger-ui.enabled` from one service's `application.yml` locally:
`./mvnw test -pl <service> -am` fails when the application context starts, with the guard's message; restoring the key
makes it pass, and `make dev-up` still serves Swagger UI (the environment sets `true`).

**Ready check.** The checker (2026-12-05): not-ready. Points 1 (AC a draft, open between A and B), 2 (approach not
decided), 6 (A conflicts with ADR-0074 decision 1), 8 (Touches a guess), 9 (no owner's check) and 11 (no impact) did
not hold; 3, 4, 5 held; 10 not required (tech-debt); not a follow-up. It recommended B as a test in each service, Risk
low. The owner decided differently: C, because a test per service does not catch a seventh service (the item's whole
point), a test in `shared` reading the sibling modules' files depends on paths outside its module (`shared` builds
first), A reverses ADR-0074 decision 1 (Risk high, an ADR first), and a CI or ArchUnit check would write `.github/` or
`architecture-tests/` (protected). C is the pattern `shared` already uses for logs. Risk medium (not low): `shared`
changes all 7 services. The checker's questions: A or B: C; a test or a CI script: neither, a guard with tests in
`shared`; ADR-0074 still Proposed: amended in this item (AC4), its status left to the owner; README "Infrastructure
Hardening": yes, one sentence (AC5, the control now enforces itself); a test in `shared` reading siblings: no, see above.

---

### 0-347. The autopilot's agents, workflows and skills are not in a plugin

**Type:** ci · **Priority:** High · **Status:** Done, PR #768 (2026-12-05): 4b.1 (the agents) PR #758, live-tested with #0-361 (PR #761); 4b.2 (the workflows and the skills) PR #764, live-tested with #0-360 (PRs #766, #767). Step 4b of `.ai/context/migration/plugin.md` (ADR-0070).
**Autopilot:** human-only · **Risk:** high · **Complexity:** high · **Depends on:** #0-346 · **Follow-up of:** #0-332
**Touches:** factory (`plugins/autopilot/agents/`, `workflows/`, `skills/`, `.claude/agents/`, `.claude/workflows/`, `.claude/skills/`, `.github/scripts/` checks naming agents, `plugins/autopilot/hooks/hooks.json`'s `--agent` keys, `factory-guards.yml`: owner-only)

**Problem.** The agents, workflows and skills are the project's, named without a namespace.

**Acceptance criteria (draft).**
AC1. They are the plugin's, as `autopilot:<agent>` and `/autopilot:<workflow>`; every check naming agents follows, and
     every `--agent` key of `plugins/autopilot/hooks/hooks.json` becomes `autopilot:<agent>` with its agent, or the
     guard silently stops matching it (ADR-0070 decision 6, review round 4 of #0-346).
AC2. Behaviour unchanged (Factory guards, the workflow's tests, one live item).

**Note (review round 1 of #0-346, 4a.1).** The workflows already name the script only (`Run the factory script:
<name> <arguments>`); here `factory-ops`' body says `${CLAUDE_PLUGIN_ROOT}/scripts/` instead of
`plugins/autopilot/scripts/`, an absolute path, so `factory-ops-bash.sh` (relative paths only, and a case that
refuses an absolute one) changes in the same step, with its test.

---

### 0-246. Service classes below 60% coverage, found with #0-57

**Type:** tech-debt · **Priority:** Low · **Status:** Done, PR #772 (2026-12-05). Moved out of #0-58 in its `/ready` (2026-11-14); narrowed to
incident-service's publisher and outbox persistence by its `/ready` (2026-12-05), the rest moved to #0-378.
**Autopilot:** ready · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** incident-service (com.incidentplatform.incident.service: tests only, src/test/java/com/incidentplatform/incident/service/)

**Problem.** Measured with #0-57 (instruction coverage), not tenant-critical: auth-service `IntegrationService`,
`TenantSettingsService`, `TenantSettings`, `TeamMember`, `Integration`; incident-service `IncidentWebSocketPublisher`,
`IncidentWebSocketController`, `IncidentEventOutboxPersistenceService`; notification-service `SlackActionService`,
`SlackMessageTs`; postmortem-service `GeminiClientImpl`. The numbers are from #0-57's time and not measured since.

**Measured again (2026-12-05, `./mvnw -q verify -pl auth-service,incident-service,postmortem-service,notification-service
-am` on `main` a86df625, JaCoCo `target/site/jacoco/jacoco.csv`, lines covered/total).** incident-service
`IncidentWebSocketPublisher` 2/36 (6%), `IncidentEventOutboxPersistenceService` 2/13 (15%), `IncidentWebSocketController`
5/30 (17%, 0/8 branches); postmortem-service `GeminiClientImpl` 0/61; auth-service `IntegrationService` 52/78 (67%),
`TeamMember` 73%, `TenantSettings` 85%, `Integration` 88%, `TenantSettingsService` 100%; notification-service
`SlackActionService` 85%, `SlackMessageTs` 83% (its inner `Key` 50%). Neither of this item's two classes has a test
class of its own; both appear only as mocks in `IncidentCommandServiceTest`, `IncidentEscalationLevelIntegrationTest`
and `IncidentEventOutboxSchedulerTest`.

**Scope (the owner, 2026-12-05).** incident-service's `IncidentWebSocketPublisher` and
`IncidentEventOutboxPersistenceService`: unit tests, no production code changed. The controller, `GeminiClientImpl`,
`SlackMessageTs.Key` and the stale `SlackWorkspace` comment are #0-378; the auth-service and notification-service
classes the list named are above 60% now and left out. The item is also the live test of #0-348 step 4c.1: the
autopilot's implementer now reads how to run a test from CLAUDE.md "Commands".

**Approach.** Pick them up when they are next changed (CI's changed-lines gate asks for it). If an item is wanted for
them, measure again first and split by service: one PR per service, none of them a guard.

**Acceptance criteria.**
AC1. A test of `IncidentWebSocketPublisher` checks `publishCreated`, `publishUpdate` and `publishStatusChanged`: each
     calls `convertAndSend` once on `/topic/incidents/<incident.tenantId()>` with a `WebSocketMessage` whose `eventType`
     is `INCIDENT_CREATED`, `INCIDENT_UPDATED` and `INCIDENT_STATUS_CHANGED`, carrying the same `IncidentDto`, its
     `metadata` `null` for the first two and the `previousStatus` for the third.
AC2. For each of the three methods, when `SimpMessagingTemplate.convertAndSend` throws, the method does not rethrow
     (the exception is caught and logged), so a failed push cannot roll back the caller's transaction.
AC3. A test of `IncidentEventOutboxPersistenceService` checks `markPublished` on an entry `findById` finds: its status
     becomes `PUBLISHED`, `publishedAt` is set, `errorMessage` is `null` and `retryCount` is unchanged.
AC4. The same test checks `markFailed` on an entry it finds: `retryCount` goes up by one, the error message is stored
     and the status stays `PENDING`; and for an unknown id, `markPublished` and `markFailed` change nothing and do not
     throw.
AC5. `./mvnw verify -pl incident-service -am` passes, and no file under `src/main` changes.

**Owner's check.** After the merge, run `./mvnw verify -pl incident-service -am` on `main`: in
`incident-service/target/site/jacoco/jacoco.csv`, `IncidentWebSocketPublisher` and
`IncidentEventOutboxPersistenceService` show nearly every line covered (from 6% and 15%), and `git diff --stat` of the
merge shows only files under `incident-service/src/test`. For #0-348 step 4c.1, the run's PR shows the implementer ran
its tests in the form CLAUDE.md "Commands" gives (`./mvnw -q test -pl incident-service -am -Dtest=…`).

**Ready check.** The ready-checker (2026-12-05): not ready as the item stood (no Autopilot, Touches, criteria, owner's
check or impact), every point of `ready.md` holding once the owner's scope is written in; split recommended, the whole
list being more than one PR. Coverage measured again first, at the owner's request: most of the old list is above 60%
now. Its questions: the rest of the item (the owner: a new item, #0-378, this one narrowed); today's figures in the
Problem (yes, added); a coverage threshold in the criteria (no: JaCoCo measures it in `verify`, not a test; the owner's
check reads `jacoco.csv`). README "Infrastructure Hardening", `.ai/context/` and an ADR: no, no control or decision
changes. Impact: backend incident-service `src/test` only; frontend, API, migration none. Risk low, Complexity low,
`ready` by the owner.

---

### 0-378. The rest of #0-246: postmortem-service's `GeminiClientImpl` tests

**Type:** tech-debt · **Priority:** Low · **Status:** Done, PR #777 (2026-12-06). Split out of #0-246 by its `/ready` (2026-12-05); narrowed to
postmortem-service's `GeminiClientImpl` by its own `/ready` (2026-12-06), the rest moved to #0-379.
**Autopilot:** ready · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** postmortem-service (com.incidentplatform.postmortem.client: tests only, src/test/java/com/incidentplatform/postmortem/client/)
**Follow-up of:** #0-246

**Problem.** What #0-246's list held beyond its narrowed scope, measured again on 2026-12-05 (#0-246 has the command
and the full figures): incident-service `IncidentWebSocketController` 5/30 lines (17%, 0/8 branches); postmortem-service
`GeminiClientImpl` 0/61 lines; notification-service `SlackMessageTs.Key` 6/12 lines (50%, 0/8 branches, likely its
`equals`/`hashCode`). This item now covers `GeminiClientImpl` only (0/61 lines, 0/8 branches, 0/7 methods in
`postmortem-service/target/site/jacoco/jacoco.csv`, read 2026-12-06; the module's other classes are at or near full);
the controller, `SlackMessageTs.Key` and the stale `SlackWorkspace` comment below are #0-379.

**Also, a stale comment (found in the `/review` of `/ready #0-25`, 2026-11-14).** auth-service's `SlackWorkspace`
Javadoc (`domain/SlackWorkspace.java:36-38`) says "backlog #0-25 exists only because `NotificationQueueEntry` skipped
[`@Version`] on a mutable entity". #0-25 decided state-guarded conditional UPDATEs instead, not `@Version`: when
auth-service's `SlackWorkspace` is next changed, the comment should say it carries `@Version` as a row several places
change over time, and point to the criterion in `.ai/context/architecture.md` (#0-25 AC5). The same words in
`V17__create_slack_workspaces.sql` stay: a migration on `main` is never edited. (Moved to #0-379.)

**Approach.** As #0-246: measure again first, one PR per service. `GeminiClientImpl` needs a stub of its HTTP client:
the tests build `GeminiClientImpl` directly, its `RestClient` bound to `MockRestServiceServer` (the pattern of
escalation-service's `OncallServiceClientTest`), a real `ObjectMapper` and `GeminiProperties` with a test base URL; built
directly, `@Retry`/`@CircuitBreaker` do not run, so each `generate` is one request.

**Acceptance criteria.**
AC1. `generate(system, user)` POSTs to `<base>/v1beta/models/<model>:generateContent` with the header `x-goog-api-key:
<apiKey>`, a JSON content type and a body whose `system_instruction.parts[0].text` is `system` and
`contents[0].parts[0].text` is `user`, and returns `candidates[0].content.parts[0].text`; the request URI carries no key.
AC2. A 5xx and a 4xx response each make `generate` throw `GeminiException`, its cause a `RestClientException`, its
message starting "Gemini API request failed".
AC3. A response with no `candidates`, and one whose text is JSON `null`, each throw `GeminiException` "Gemini response
missing text field".
AC4. On that missing-text path a body longer than 500 characters appears in the message cut to its first 500 and ending
"... [truncated]" (the 501st is not in it); a shorter body appears whole.
AC5. A 200 body that is not JSON throws `GeminiException` "Failed to parse Gemini response". An empty 200 body also
throws `GeminiException`, if the module's Jackson behaves so (`readTree(null)`): the implementer checks it, and otherwise
leaves that half out and says why in the PR.
AC6. `generateFallback(system, user, ex)` throws `GeminiException` "Gemini API unavailable: <ex's message>" with `ex` as
its cause.
AC7. `./mvnw verify -pl postmortem-service -am` passes, and no file under `postmortem-service/src/main` changes.

**Owner's check.** After the merge, run `./mvnw verify -pl postmortem-service -am` on `main`: in
`postmortem-service/target/site/jacoco/jacoco.csv`, `GeminiClientImpl` shows (nearly) 61 lines covered, up from 0, and
`git diff --stat` of the merge shows only files under `postmortem-service/src/test`. No real Gemini call is needed.

**Ready check.** `/autopilot:ready #0-378` (2026-12-06), narrowed by the owner to postmortem-service's `GeminiClientImpl`,
the first `/ready` on the rules moved into the plugin (#0-348 step 4c.2). The checker: points 2-6 hold (no open decision,
tests only so point 3 gives `Risk: low`, one module of about 150 test lines, no dependency, no ADR names the class); 1, 7,
8, 9 and 11 were missing and are drafted above; 10 does not apply (tech-debt). Impact: postmortem-service tests only; no
frontend, API or migration. No coverage criterion: JaCoCo measures in `verify`, the owner's check reads it (as #0-246).
Its questions, answered by the owner: (a) a resilience test in a Spring context (three attempts, the fallback, like
`SlackApiClientResilienceTest`): no, it tests the resilience4j configuration, not the client, and is its own item if
wanted; (b) `buildRequestBody`'s `catch` may stay uncovered: yes, reaching it needs a mocked `ObjectMapper` for a branch
that cannot happen. AC4 and AC5 (proposed by the checker) are kept, AC5's empty-body half conditional on the Jackson
version (its premise P2, which the checker could not tell). Split: the checker preferred a new item for the Gemini work;
the owner kept #0-378 for it and moved the rest to #0-379, as #0-246 was narrowed.

---

### 0-348. The plugin's agents and core rules still name this product

**Type:** ci · **Priority:** High · **Status:** Done, PR #778 (2026-12-07): 4c.1 (the text) PR #769, live-tested with #0-246 (PR #772); 4c.2 (the core rules) PR #775, live-tested with #0-378 (PRs #776, #777). Step 4c of `.ai/context/migration/plugin.md` (ADR-0070), in two
pull requests (4c.1, 4c.2), decided with the owner on 2026-12-05 (`/research` of #0-348).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium · **Depends on:** #0-347 (done) · **Follow-up of:** #0-332
**Touches:** factory (`plugins/autopilot/agents/`, `plugins/autopilot/skills/`, `plugins/autopilot/workflows/`, `plugins/autopilot/rules/`, `.ai/rules/`, `.factory/autopilot.json`, `CLAUDE.md` "Commands", a neutrality test and its CI step: owner-only)

**Problem.** The implementer's `./mvnw` commands, `incident-service` examples, tenants and Flyway in the core text.

**Decided with the owner (2026-12-05, `/research` of #0-348):**
- **D1, two pull requests.** 4c.1 makes the text of the plugin's agents, skills and workflows product-neutral, with a
  neutrality test; 4c.2 moves the core rules to `plugins/autopilot/rules/` with every reference to them.
- **D2, no new configuration.** What the text names of this product goes where it already has a home: the domain and
  the stack (module names, `./mvnw`, tenants, Flyway) to the product's `CLAUDE.md` "Commands", read by the agents as
  `factory`'s plugin does (way (a), as #0-299); the base branch and the labels to `.factory/autopilot.json`.
  Rejected: a profile text file for the agents (with an ADR-0070 amendment), a baseline or ratchet of occurrences,
  three pull requests (too much configuration before step 6 shows a second product needs it).
- **D3, what the test refuses.** This product's module, stack and domain names in the plugin's text. History stays
  allowed until step 8: `backlog #` and `ADR-` references and `.ai/` paths are not refused.
- **D4, the implementer's command list stays in its definition.** The list between `<!-- commands:start/end -->`
  (`implementer.md`) is what `check-agent-commands.rb` holds against the hooks, the allow rules and the forms Claude
  Code refuses in `dontAsk` (#0-207, ADR-0050); an agent told only "run the tests as `CLAUDE.md` says" would copy that
  section's commands, written for a person (`;`, pipes, `$(…)`), and lose the turns #0-207 saved. So the list stays,
  its examples made up (`orders-service`, `OrderTest` for `incident-service`, `IncidentFsmTest`), and the check is
  unchanged. Rejected: the list in a profile file the check reads (the configuration D2 puts off; decided again at
  step 7, when a second stack needs another list), and narrowing the check (#0-207's problem back).

**Acceptance criteria (draft).**
AC1. (4c.1) The plugin's agents, skills and workflows name none of this product's modules, stack or domain (D3); what
     they named is in `CLAUDE.md` "Commands" or `.factory/autopilot.json` (D2), and the agents read it from there.
AC2. (4c.1) A neutrality test, run in CI, refuses those names in `plugins/autopilot/`'s agents, skills and workflows
     (the hooks and the scripts are code, #0-372; a profile is its stack's on purpose) (D3's exceptions allowed, and
     the stack's names inside an agent's command list, D4), with a case for each kind of name it refuses and for each
     exception, a stack name outside a command list included.
AC3. (4c.1) The implementer's command list names no module of this product, and `check-agent-commands.rb`, its rules
     unchanged (only its fixture's branch follows the examples), still checks every command an agent is told it may run
     (D4).
AC4. (4c.2) The core rules are `plugins/autopilot/rules/`; the product's review dimensions stay in `.ai/rules/`; every
     agent, skill, check and document that named a moved rule names its new path; `protected-paths.md` covers both.
AC5. Behaviour unchanged: Factory guards, the workflow's tests, and one live item after each pull request.

**Owner's check.** After 4c.1: the neutrality test fails when `incident-service` is put back into an agent's text,
and a live item runs to its PR. After 4c.2: `/autopilot:review` on a small change reads the moved rules (the reviewers
cite the same rule ids).

---

### 0-379. The rest of #0-378: `SlackMessageTs.Key` tests

**Type:** tech-debt · **Priority:** Low · **Status:** Done, PR #788 (2026-12-08). Split out of #0-378 by its `/ready` (2026-12-06); narrowed to
notification-service's `SlackMessageTs.Key` by its own `/ready` (2026-12-07), the rest moved to #0-381 and #0-382.
**Autopilot:** ready · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** notification-service (com.incidentplatform.notification.domain: tests only, src/test/java/com/incidentplatform/notification/domain/)
**Follow-up of:** #0-378

**Problem.** notification-service's `SlackMessageTs.Key` (the composite key of a Slack message's timestamp, an incident
and a channel): 6/12 lines (50%), 0/8 branches, 3/6 methods in `notification-service/target/site/jacoco/jacoco.csv`, read
2026-12-07; its `equals` (all 8 branches) and `hashCode` are not run by any test, nor its JPA-only `protected Key()`. The
incident-service WebSocket controller and the stale `SlackWorkspace` comment this item held are #0-381 and #0-382.

**Approach.** As #0-246 and #0-378: unit tests only, a new `SlackMessageTsKeyTest` in the module's `domain` package (the
directory does not exist yet); `Key` is `public static final` with a public constructor, so the test builds it directly.
The JPA-only constructor stays uncovered: reaching it needs reflection for no behaviour.

**Acceptance criteria.**
AC1. Two `Key`s built from the same `incidentId` and `channel` are equal, each is equal to itself, and they have the same
`hashCode`.
AC2. Two `Key`s that differ in `incidentId` only, or in `channel` only, are not equal.
AC3. A `Key` is not equal to `null`, nor to an object of another type (the same `UUID`, a `String`).
AC4. A `Key` with a null `channel`, or a null `incidentId`, equals a `Key` with the same null and not one with a value
(`Objects.equals` is null-safe; the test fixes it).
AC5. `Key`s of two different channels are two entries of a `HashSet`, and a `Key` rebuilt from the same values is found
in a `HashMap`.
AC6. `./mvnw verify -pl notification-service -am` passes, and no file under `notification-service/src/main` changes.

**Owner's check.** After the merge, run `./mvnw verify -pl notification-service -am` on `main`: in
`notification-service/target/site/jacoco/jacoco.csv` the `SlackMessageTs.Key` row shows its 8 branches covered and about
11 of 12 lines, up from 6 (the JPA constructor stays uncovered), and `git diff --stat` of the merge lists only files
under `notification-service/src/test`.

**Ready check.** `/autopilot:ready #0-379` (2026-12-07), narrowed by the owner to notification-service's
`SlackMessageTs.Key`; the first row of the 2026-12-07 queue and the live test of #0-349 step 5a (the session's settings
written by the generator). The checker: points 2-6 hold (no open decision; tests only, `Key` a plain value type, so point
3 gives `Risk: low`; one module, about 40 test lines; no dependency; no ADR names the class); 1, 7, 8, 9 and 11 were
missing and are drafted above; 10 does not apply (tech-debt). Impact: notification-service tests only; no frontend, API or
migration. No coverage criterion: JaCoCo measures in `verify`, the owner's check reads it (as #0-246, #0-378). AC4 and
AC5 (proposed by the checker) are kept. Its questions, answered by the owner: (a) `getCreatedAt()` of `SlackMessageTs`
in the same test: no, the item stays as narrowed, and the line has no behaviour worth a test; (b) the `SlackWorkspace`
comment as its own item: yes, #0-382, not-ready (a comment alone has no test, so it waits for the next change of that
class). The WebSocket controller is #0-381. #0-380 is not reused: it was a duplicate removed in #781, and the history
names it.

---

### 0-349. A product cannot install the plugin and get its settings

**Type:** ci · **Priority:** High · **Status:** Done, PR #789 (2026-12-08): 5a (the settings generator) PR #781, live-tested with #0-379 (PR #788); 5b (a product runs a pinned copy of the plugin, its README) PR #785, its live test is step 6's (#0-350). Step 5 of `.ai/context/migration/plugin.md` (ADR-0070).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium · **Depends on:** #0-348 · **Follow-up of:** #0-332
**Touches:** factory (`plugins/autopilot/bin/`, `plugins/autopilot/settings/`, `plugins/autopilot/profiles/*/settings.json`, `.factory/settings.extra.json`, `.github/` (Factory guards), `plugins/autopilot/README.md`, `.devcontainer/`, `.claude/settings.autopilot.json`, `docs/ai-factory.md`, CLAUDE.md: owner-only)

**Problem.** A plugin cannot ship settings, and a project's devcontainer must install the plugin itself.

**Acceptance criteria (draft).**
AC1. `bin/autopilot-settings` writes and checks `settings.autopilot.json` from the configuration.
AC2. The devcontainer loads the plugin; the plugin's README says how a new product starts. (5b: a product runs a pinned
     copy, `bin/autopilot-vendor --check` in its CI, ADR-0070 amended; the marketplace install waits for step 8.)

---

### 0-350. No second repository has run an item through the plugin

**Type:** ci · **Priority:** High · **Status:** Done, PR #790 (2026-12-09). Step 6 of `.ai/context/migration/plugin.md` (ADR-0070). Decided with the owner on 2026-12-08 (`/research` of #0-350): a new minimal fixture repository, the owner's public `lukaszplawiak/<name>`, Maven multi-module Spring Boot 3 on Java 21 with JaCoCo and no database, rather than one of the owner's repositories (the recent ones build with Gradle, #0-387; the Maven ones are single-module or Spring Boot 2 on Java 11); in three parts: 6a the repository and its product files, 6b its devcontainer and the bot's access, 6c one item live. Done: the fixture `lukaszplawiak/autopilot-fixture-spring` ran #0-1 from pick to PR (run `20261209-172937`, its PR #2), recorded in `plugin.md` step 6.
**Autopilot:** human-only · **Risk:** low · **Complexity:** medium · **Depends on:** #0-349 · **Follow-up of:** #0-332
**Touches:** factory (a fixture repository, `.ai/context/migration/plugin.md`, `plugins/autopilot/README.md`)

**Problem.** Only incident-platform has run the autopilot; the plugin's neutrality is unproven.

**Acceptance criteria (draft).**
AC1. A minimal Spring Boot repository with its own `autopilot.json` runs one item through the plugin, recorded
     (#0-332 AC3).

---

### 0-377. The owner has no command to hand a change to a second session for an independent review

**Track:** Factory – migracja kompromisowa
**Type:** ci · **Priority:** High · **Status:** Done, PR #793 (2026-12-11). From #0-348 step 4c.1 (2026-12-05): the owner had a second
session review the change by hand: the diff written to a patch file, the brief written by hand, the findings pasted back.
Raised 2026-12-07 by the owner: the factory is built only in interactive sessions, so this is the only independent
review a factory change gets; later also for an interactive change of a product.
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** — · **Related:** #0-376 (the same task, unattended) · **Order:** `.ai/context/migration/plugin.md` "Between the steps"
**Touches:** factory (`plugins/autopilot/skills/` a new `challenge` skill, `plugins/autopilot/README.md`, `docs/ai-factory.md`, `.ai/context/migration/plugin.md`, #0-376's approach, README "Infrastructure Hardening", ADR-0076: owner-only)

**Problem.** An independent review by a second interactive session caught what the panel did not, but took four hand
steps (write the diff, write a brief that does not anchor the reader on the author's view, start the other session,
paste the answer back), each a chance to leak the author's conclusions into the brief or to hand over a stale diff (the
patch had to be written again once, after a later edit).

**Approach (decided by the owner, 2026-12-05).** A skill the owner types, `/autopilot:challenge [<session>]`: it writes
`git diff HEAD --binary` (new files included) and its base commit to `.ai/runs/manual/challenge-<head12>.patch`; it
writes a fixed brief with no summary of the change, as #0-160 keeps the verifier's input (never edit the author's tree;
apply the patch in a throwaway worktree of its base and run the change's own tests and checks there; find what the
panel missed; try to get past every new check; compare the old and the new text of every moved rule; search the tree
in more than one case; answer with file and patch line); it sends the brief through `SendMessage` to the named session
(`/list-agents`), or prints it to paste; it shows the answer as findings for the owner to decide, never edited in on
its own. Interactive only, the owner starting and watching both sessions: no standing pair of sessions and no
session-to-session loop, which would double the Max plan's usage and go past the "ordinary, individual usage" its terms
assume (the owner's choice over two always-on sessions, 2026-12-05). Amended 2026-12-07 by the owner: the brief said
"read-only, do not apply"; the second session now runs the change's tests, in a throwaway worktree, as its edge in
#0-348 was what it could run (#0-376 Problem).

**As built (2026-12-10).** A subagent, not a second session (the owner, 2026-12-10, on the analysis: the second
session's edge was its task and what it could run, which a `general-purpose` subagent with the same brief has; one
step instead of opening a session and pasting both ways). It gets the brief as its whole prompt; its whole report is
shown to the owner as it came, then the session's summary of each finding with a proposal; no `SendMessage` and no
second session (AC2 as drafted is replaced). The brief also has the reviewer think as an attacker beyond the
checks the change adds (the owner, 2026-12-10: a section of the one brief, not a second, security subagent, until the
PR lines show the challenger missing security findings). The patch is one fixed file, `.ai/runs/manual/challenge.patch`, written over each time,
and an answer is tied to it by its blob id (`git hash-object`), which the brief names and the skill compares when the
answer comes: a fixed name lets `allowed-tools` hold exact commands only, as `/autopilot:review` (#0-165).
A new file must be marked `git add -N` first, or the skill stops. The brief always carries the ADR-0042 warning and
the one that running the change runs its code, rather than refusing a change of `.claude/` or `plugins/` (AC1):
every factory change touches one. The skill ends with one line for the PR (`Independent review: challenge <id>, N
findings, M taken`), the record #0-374 and #0-376 count from. Its first use, on its own pull request, gave six
findings, all taken: the brief is read from the base branch (a change must not set the brief it is reviewed by); the
skill runs only on a change the owner made (its subagent has no guard, runs the change's code, and has the owner's
`gh` login in reach: README "Infrastructure Hardening"); `.ai/runs/` ignored in a product (the plugin's README); the
commands run from the root; a wrong precedent; the documents' drift. Then the panel's security review: the brief forbids any command that
reaches a remote, `gh` or the network (a worktree shares the remotes and credentials), and the unguarded subagent is
an exception to the rule of two the owner accepted for the owner's own changes, ADR-0076.

**Acceptance criteria (draft).**
AC1. `/autopilot:challenge` writes the patch with its base commit and the brief; it refuses when the tree has no
     change, and when the change touches `.claude/` or `plugins/` without the brief warning that the second session
     loads them as its own instructions (ADR-0042); the brief also warns that running the change's tests and checks
     runs the change's own code, so the owner reads it first (ADR-0042).
AC2. With a session's name the brief reaches it through `SendMessage`; without one it is printed to paste. It never
     holds the author's summary of the change.
AC3. The answer is shown as findings, nothing edited until the owner says so.
AC4. `docs/ai-factory.md` says when to use it: every change of the factory (no other independent review reaches one),
     and a new check or a moved rule anywhere.

---

### 0-210. Twenty-five deny rules of the autopilot settings never match

**Track:** Factory – migracja kompromisowa
**Type:** ci · **Priority:** Low · **Status:** Done, PR #794 (2026-12-11); was Open (unblocked by the owner, 2026-12-04: the guards are the plugin's
since #0-346, ADR-0070, not stage 6c's dispatcher; was Blocked — superseded by migration stage 6c, ADR-0055,
2026-11-13). Seen 2026-11-06 (#0-207's third case): every `claude --settings .claude/settings.autopilot.json` session
prints these warnings at start.
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** — · **Order:** `.ai/context/migration/plugin.md` "Between the steps"
**Touches:** factory (plugins/autopilot/settings/core.json and plugins/autopilot/bin/autopilot-settings since #0-349 step 5a, .claude/settings.autopilot.json as their output, .github/scripts/check-protected-paths.sh and
test-protected-paths.sh, test-autopilot-settings.sh, .ai/rules/protected-paths.md's "three copies" text, guard-protected-bash.sh's comment, ADR-0070: owner-only), root (BACKLOG.md, README.md
"Infrastructure Hardening")

**Problem.** Claude Code 2.1.295 warns that two deny rules can never match: `Bash(gh pr edit *human:*)` and
`Bash(gh pr create *human:*)` mix `*` with the trailing `:*` prefix syntax, so they are matched as a literal prefix.
The settings' `$comment` calls them "a plain-text second line" behind `guard-protected-bash.sh` (`gh_label_unsafe`,
backlog #0-126): the hook still refuses every form (`test-hooks.sh` cases), but the second line does not exist. It
also warns that `Write(./.ai/runs/LOCK)`, `Write(./.ai/runs/state.json)`, `Write(./.ai/STOP)` and
`Write(./.ai/audit/decisions.md)` are not read by file permission checks (only `Edit(path)` rules are, and cover every
file tool); their `Edit(…)` twins are there, so these four are dead lines, not a hole.

**Seen again, wider (2026-11-12, #0-194's spike and AC3).** A `claude -p --settings .claude/settings.autopilot.json`
session in the devcontainer (Claude Code 2.1.295) warned about the two label rules and about **19** `Write(…)` deny
rules, not 4. The other fifteen are the protected paths and build files: `.ai/rules/**`, `.claude/**`, `.github/**`,
`architecture-tests/**`, `AGENTS.md`, `scripts/factory/**`, `.ai/plan/**`, `scripts/factory-admin/**`,
`.devcontainer/**`, `mvnw`, `mvnw.cmd`, `.mvn/**`, `.ruby-version`, `.node-version` and `.git/**`. Each of the 19 has
its `Edit(…)` twin in the same `deny` list (checked with jq against the file), so all of them are dead lines, not a
hole; `.claude/settings.json` has no `Write(…)` deny. The title said six until then; it is 21.

**Seen again, wider (2026-12-04, the first autopilot session after #0-346, Claude Code 2.1.328, the pinned version).**
The two label rules and **23** `Write(…)` deny rules: the 19 above with `scripts/factory/**` gone (moved, #0-346 step
4a.1), and `.factory/**`, `plugins/**`, `.ai/runs/ops-calls/**`, `.ai/runs/isolation/**` and
`.ai/runs/plugin-hooks-live` added since. Each again has its `Edit(…)` twin. The title said 21 until then; it is 25.
**Seen again (2026-12-06, the live test of #0-348 step 4c.2, Claude Code 2.1.328):** the two label rules, at the
start of the autopilot's session (it was filed as #0-380, a duplicate of this item, removed in #0-349 step 5a's PR).
**Since #0-349 step 5a the file is generated** (`plugins/autopilot/bin/autopilot-settings`): the label rules are in
the plugin's `plugins/autopilot/settings/core.json`, and the `Write(…)` denies are written by the generator for every
entry of the protected-path lists, so AC1 is an edit of the core and AC2 one line of the generator, each followed by
running it; Touches gains those two files.
**AC2 needs the check first:** `check-protected-paths.sh` requires both an `Edit` and a `Write` deny for every entry of
`protected-paths.md` (and fails a `Write(./…)` deny the list lacks), so today CI keeps the dead lines; it must require
`Edit` alone, or `Edit` with no `Write`, in the same change.

**Done (2026-12-11, the `/research` of #0-210, the owner: as recommended).** Claude Code 2.1.341 warned 26 times (the
two label rules and 24 `Write(…)`). Tested first: a deny of `Edit(path)` alone refused the Write tool on a directory and
on a file, with a control file written (on 2.1.341; for the pinned 2.1.328 the evidence is its own start-up warning,
the same since 2.1.295, and #0-214 AC3 tests it after every update). So: the two label rules removed, the hook the one line (`*human*`, the form
the warning offers, would refuse every command naming the word, a PR title included); the generator writes `Edit(…)`
only and refuses both dead forms in any input (a rule ending in `:*` with another `*`, a `Write(path)` rule), which its
`--check` in Factory guards keeps; `check-protected-paths.sh` requires the `Edit` deny (a `Write` one is the
generator's to refuse, not coded twice). A
session started with the settings then printed no rule warning (AC3, checked by hand: Claude Code shows them only in
a session, which CI has no login for, #0-214).

**Acceptance criteria (draft).**
AC1. The two label rules have a form Claude Code matches (its warning names `Bash(gh pr edit *human*)`), checked by a
     refused `gh pr edit 1 --add-label human:agree` in a `dontAsk` session with the hook off, or are removed with the
     `$comment` saying the hook is the only line.
AC2. The `Write(path)` deny rules (23 on 2026-12-04) are removed, each with its `Edit(path)` twin left in place (or the `$comment` says
     why they stay); a Factory guard, or a case of an existing one, fails a `Write(…)` deny rule without its
     `Edit(…)` twin, so that removing the dead line can never leave a hole; `check-protected-paths.sh` (and its tests)
     requires the `Edit(path)` deny for every entry of the list and no longer a `Write(path)` one, and
     `protected-paths.md` says which copy that is.
AC3. A session started with the settings prints no permission-rule warning; a Factory guard keeps it so if one can
     (whether Claude Code exposes the check outside a session is to find out).

---

### 0-389. `/autopilot:challenge` asks every time whether the change is the owner's

**Track:** Factory – migracja kompromisowa
**Type:** ci · **Priority:** Low · **Status:** Done, PR #797 (2026-12-12). The owner, 2026-12-12, after its third use: the owner runs it only in
their own session, on their own change, so typing the command already says so; the question is a step for nothing.
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** factory (`plugins/autopilot/skills/challenge/SKILL.md`, ADR-0076, README "Infrastructure Hardening": owner-only)

**Problem.** ADR-0076 point 1 has the skill ask, before anything, whether the change was made in the owner's own
session, and stop on any answer but a plain yes. The owner answers yes every time: the skill is the owner's, typed in
the owner's session, on the change of that session.

**Approach.** The skill asks nothing and runs: typing `/autopilot:challenge` is the owner's statement that the change is
their own (the skill has `disable-model-invocation`). What that word cannot see, a branch checked out from someone
else, is checked silently instead (the `/research` of 2026-12-12, option B): the author and the committer of each of
the branch's commits since the base against the owner's address from `git var GIT_AUTHOR_IDENT`, GitHub's own
committer of a web merge allowed; another one, or a check that cannot run, stops the skill. The skill still says, in its text, that it is never for a branch someone else wrote (a bot's, a
contributor's), which goes to `/autopilot:review`. ADR-0076 is amended (point 1: the typed command is the statement),
and README "Infrastructure Hardening" with it.

**Acceptance criteria (draft).**
AC1. `/autopilot:challenge` runs without the question; its text keeps the rule that it is for the owner's own change.
AC2. ADR-0076 and README "Infrastructure Hardening" say the typed command is the owner's statement; the security
     review judges the change (it removes one layer ADR-0076 names).
AC3. The skill stops, naming them, on a commit since the base whose author or committer is not the owner (GitHub's
     own committer aside), and when the check cannot run; the limits are recorded (an identity is self-declared, so a
     forged one passes). Reviewed: `/autopilot:review 27` (security NEEDS_HUMAN for the owner-only path only, no
     blocking finding) and `/autopilot:challenge`, which found the committer and the environment's identity.

---

### 0-372. The plugin's hooks and scripts still name this product's stack

**Track:** Factory – migracja kompromisowa
**Type:** ci · **Priority:** Medium · **Status:** Done, PR #799 (2026-12-12). From the analysis of #0-348 step 4c.1 (2026-12-05, the owner's Q1:
the neutrality test covers the agents, skills and workflows; the code is this item). Split by the `/research` of
2026-12-09 (the owner: as recommended): **part a**, what breaks another product's run (AC1, AC4, the base branch and
`protectedPaths.file` of AC6, AC7), done on `fix/0-372a-plugin-product-names` (ADR-0070 amended; AC1 as the owner's
option 1: the generator writes the hook's patterns, the copy stays static); **part b**, the text and the check (AC2,
AC3, AC5, and AC9–AC10 from part a's review: the shell write as an allow-list), split by the `/research` of
2026-12-11 (the owner: as recommended) into **b1** (AC2, AC3, AC5, AC10: text and checks, done on
`refactor/0-372b1-plugin-text-neutral`) and **b2** (AC9 with #0-354, the security hook, done on
`fix/0-372b2-shell-write-as-words`: `git_runtime_unsafe` became `git_path_unsafe`, which reads the protected entries
the generator now writes as `env.FACTORY_PROTECTED_ENTRIES`, and `redirect_unsafe`; `git add` keeps no ancestor rule,
as `git add .` is how a change is staged and it only stages); the plugin's paths in the product, a product's calibration and the review-rules directory of AC6, and
AC8, moved to #0-351 (AC4–AC6 there), as the move decides them.
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium · **Depends on:** #0-348 (4c.1) · **Follow-up of:** #0-348
**Touches:** factory (`plugins/autopilot/hooks/`, `plugins/autopilot/scripts/`, `plugins/autopilot/profiles/spring-boot/`, `.github/scripts/check-plugin-neutral.rb`, their tests; part a also `plugins/autopilot/bin/autopilot-settings`, `skills/`, `agents/`, `rules/`, `schemas/`, `README.md` of the plugin, `.claude/settings.autopilot.json`, `.github/scripts/check-protected-paths.sh`, `.ai/rules/protected-paths.md`, ADR-0070, `CLAUDE.md`: owner-only)

**Problem.** `check-plugin-neutral.rb` (#0-348) reads only the plugin's text. Its code still knows the stack:
`guard-protected-bash.sh` refuses a write to `mvnw` by a pattern of its own instead of the build-configuration list of
`.ai/rules/protected-paths.md`, `run-tests.sh` says "Maven module" in its answers, and comments in `_lib.sh`,
`preflight.sh`, `guard-tests.sh`, `guard-write-in-repo.sh` and others name `./mvnw`, POMs and Flyway (about 25 lines
outside `test-hooks.sh`'s fixtures). A second product of another stack (step 7, #0-333) would get a guard for a file it
does not have and messages about a build it does not run.

**Acceptance criteria (draft).**
AC1. (part a) What the hooks and scripts do for the stack comes from the profile or the product's configuration (the build files
     to protect from `protected-paths.md`'s build-configuration list), with tests.
AC2. (part b1) Their messages and comments name no stack; history references stay (as #0-348's D3).
AC3. (part b1) `check-plugin-neutral.rb` covers `hooks/` and `scripts/` too, with `test-hooks.sh`'s fixtures as a named exception.
AC4. (part a) The hooks allow the labels `.factory/autopilot.json` names, not a list of their own: `_lib.sh`'s
     `GH_LABELS_ALLOWED` holds this product's names, so since 4c.1 gives the shipper the configured ones, a product with
     other label names would have every `gh pr create` refused (review round 1 of #0-348, security).
AC9. (part b2) In the autopilot's session a shell write is read as words, not matched as text (the owner, 2026-12-10,
     after part a's review took three rounds of shell spellings; the form decided by the `/research` of 2026-12-11):
     `guard-protected-bash.sh` refuses every output redirection to a file (`>`, `>>`, `tee`, git's `--output`; `2>&1` is
     no file); for `git add`, `git rm`, `git mv`, `git checkout`/`restore` of a path and `mkdir`, it splits the command
     with `shell_words` (which refuses a glob, a brace or a variable), resolves each path argument (`./`, `//`, `/./`,
     the root) and refuses one that is a protected entry, under one, or an ancestor of one, against the list's entries
     the generator writes beside the patterns. The item's scope (Touches) is not used: the Edit tool has none for the
     implementer, so the shell would be held tighter than the file tools for nothing. The text patterns of part a stay
     as the second line (the three copies), and the denies and `changed-paths.sh` after it. Takes in #0-354 (AC1, AC2
     there), closed with it. `check-agent-commands.rb` shows any agent command that would lose. Its tests hold the cases
     part a's reviews found: `mkdir -p .ai/runs/isolation\/<run>` reaching a run's marker, git's `--output=<entry>`,
     `>mvnw`, `"mvnw"`, `mvnw;`, and a glob or brace inside a protected name (`.clau[d]e/`, `.ai/{runs,x}`).
AC10. (part b1) The label validator (`_config.sh`) refuses a configured name that starts with `human:` or holds a comma
     (part a's review, security round 2; the input is the owner's).
AC5. (part b1) `check-plugin-neutral.rb`'s stack words and its command-list markers have one home each: the words with the
     profile (or a decision, at step 8 or #0-333, to keep them in the product), the markers shared with
     `check-agent-commands.rb` (review round 1 of #0-348, architecture); and the check takes a verifier host out of a
     line with the whole URL after it, so a module or a domain name written in such a URL is not read: it takes out
     only the host and the path the configuration names (review round 3 of #0-348, security).
AC6. (part a: the base branch and `protectedPaths.file`; the rest to #0-351 AC4–AC5) The plugin's skills and agents read the base branch from the configuration too: `review`'s `allowed-tools` and steps
     (`git fetch origin main`, `refs/remotes/origin/main`), `ready`, `plan-backlog`, `review-procedure` and `picker.md`
     name `main`, so with `baseBranch: trunk` `/autopilot:review` would read the Owner-only list of the wrong branch;
     and `review`'s gates 4 and 5 read the profile's `paths.sh` by the product's path
     (`plugins/autopilot/profiles/…`), which step 8 moves (an independent review of #0-348 step 4c.1). The same for
     the core rules (`plugins/autopilot/rules/…`, read by path since 4c.2, with `review-procedure`'s fallback to
     `.ai/rules/review/`, removed then), and `_protected.sh`, which reads `.ai/rules/protected-paths.md` by a path of
     its own instead of `.factory/autopilot.json`'s `protectedPaths.file`. And the product's review-dimension rules,
     which the core rules name as `.ai/rules/review/` by literal path: no configuration key holds that directory yet
     (review round 3 of #0-348 step 4c.2). And a product's panel-wide calibration has no product-owned home: the
     audit writes it into `_common.md`'s Calibration, which is the plugin's core and, since #0-349 step 5b, a pinned
     copy in every product, so one product's line ships to all and another's would fail its `autopilot-vendor
     --check` (the review of the 2026-12-08 audit's application, architecture's rule gap).

AC7. (part a) What the first product found (#0-350, the fixture `lukaszplawiak/autopilot-fixture-spring`, 2026-12-09): the skills
     `ready` and `plan-backlog` end by naming this product's own `/myship` (ADR-0070: the owner's skills are no part of
     the plugin), which a product does not have; and the factory's own commits are scoped `factory`
     (`start-item.sh`'s `chore(factory): start backlog`, the planner's `docs(factory): plan`, the shipper's
     `chore(factory): close`/`record PR`/`block`), this product's word, while a product's convention may scope by module.
     Both come from the configuration or a neutral word (`chore: start backlog #0-N`), with tests.
AC8. (to #0-351 AC6) `.github/scripts/secret-scan.sh` passes its own allow-marker rule when a product adds it whole (one warning message
     names the marker without its colon; found in the fixture, fixed there): the message changes here and in its copy
     in `profitbuild/factory` together (#0-268), and a test scans the script itself.

---

### 0-354. `git rm` and `git mv` reach a protected directory named without its slash

**Track:** Factory – migracja kompromisowa
**Type:** security · **Priority:** Medium · **Status:** Done, PR #799 (2026-12-12). taken in by #0-372 AC9 (part b2), closed with it: done on
`fix/0-372b2-shell-write-as-words` (AC1, AC2 as `test-hooks.sh`'s cases, AC3 as FAC-S03's new sentence) (the
`/research` of 2026-12-11: the same problem of git's path arguments; a directory named without its slash is matched
since #0-372 part a, the ancestor and `checkout`/`restore` remain). From review round 3 of #0-346 (2026-12-04, security, non-blocking: the gap predates it).
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-346
**Touches:** factory (`plugins/autopilot/hooks/` (_lib.sh `git_runtime_unsafe`, guard-protected-bash.sh, test-hooks.sh), `.ai/rules/review/factory.md` FAC-S03: owner-only), root (README.md "Infrastructure Hardening")

**Problem.** `guard-protected-bash.sh` matches a protected directory as text with its slash (`plugins/`, `.claude/`,
`.github/`, `.devcontainer`, `.factory`), and the autopilot allows `Bash(git mv *)` and `git rm`. A command that names
the directory bare passes: an implementer can Write `x/autopilot/hooks/*` (no deny covers `x/`), `git add x`, then
run `git mv plugins old; git mv x plugins`, and every later hook of the session runs its own scripts
(`plugin_root_checked` still passes: the path is the same). Removing the directory alone fails closed (the hooks cannot
start, `onFailure: block`); substituting it fails open. The same worked against `.claude/hooks` before #0-346
(`git mv .claude old; git mv x .claude`). `changed-paths.sh` and CODEOWNERS catch the change on the PR, after the
session has run under it. `git_runtime_unsafe` already resolves git's path arguments for `.ai` and the root.

**Acceptance criteria (draft).**
AC1. `git rm` and `git mv` (and `git checkout`/`restore` of a path, where they can replace one) whose path argument,
     resolved as `git_runtime_unsafe` resolves them, is a directory of the protected list or an ancestor of one, are
     refused in the autopilot's session; the plain forms and the spellings `//`, `/./` and a trailing slash.
AC2. `test-hooks.sh` covers `git mv plugins old`, `git mv x plugins`, `git rm -r .claude`, `git mv .github x`, and a
     command naming `plugins` in another sense (a POM's `<plugins>`) still passes.
AC3. FAC-S03 says a protected directory named without its slash counts as that path (the rule gap of the round).

---

### 0-351. The plugin is not in profitbuild/factory

**Track:** Factory – migracja kompromisowa
**Type:** ci · **Priority:** High · **Status:** Done, PR #801 (2026-12-12). Step 8 of `.ai/context/migration/plugin.md` (ADR-0070).
Decided by the `/research` of 2026-12-12 (the owner: as recommended, option C): the plugin's source, marketplace and CI
move to `profitbuild/factory`, and this product runs a pinned copy of it (`autopilot-vendor`, `.factory/plugin.pin`),
as the fixture of step 6 does, so its paths stay `plugins/autopilot/…`; installing it from a `github` marketplace is
#0-392 (AC4, AC8 move there). In three pull requests: **8.0** here, AC7 (done in
PR #800: `test-hooks.sh` builds its own product, a configuration and a list, and
runs the plugin's generator in it; it passes from a copy of the plugin with no product around it); **8a** in
`profitbuild/factory`, AC1; **8b** here, AC2 (pinned by the copy's commit, not by a marketplace `ref`, ADR-0070
amended there), AC3, AC5, AC6, and the plugin's internal checks moved to `profitbuild/factory`'s CI. The copy stays in
this tree, so #0-391 stays needed: before or right after 8b.
**8a** (2026-12-12): factory PR #32 (`plugins/autopilot/` as this repository's at `61bcf4e0`, the same git tree
`a02f1483`, its `.claude-plugin/marketplace.json` naming the root's plugin and the autopilot, the texts that said where
the plugin lives) merged as `91f3ba72`; factory PR #33 (the owner's: `test-hooks.sh` a step of its required `Test`,
41 s, 990 cases, its timeout 5 → 10 min) for AC1. Until 8b, `plugins/autopilot/` here is frozen: no change to it, so
8b's pin carries everything (the review of factory PR #32, architecture). **8b also takes**, from the reviews of factory
PRs #32 and #33 (non-blocking): the plugin's hook tests run only on the runner's git, while the autopilot runs on
Ubuntu's 2.43 (factory's `Test (git 2.43)` runs the dispatcher's suite only; Factory guards here has the same gap);
factory's `ci.yml` header does not name the hook tests, and `test-hooks.sh`'s own header still names this repository's
`factory-guards.yml` as what runs it; older `backlog #0-N` references in the plugin's README lack
"incident-platform"; factory's dev container has no `python3`, so `test-hooks.sh` cannot run there. 8b moved them, all
texts and an environment of `profitbuild/factory`, to #0-393 (AC2 and AC4; the independent review of 8b).
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-350 · **Follow-up of:** #0-332
**Touches:** factory (`profitbuild/factory`: `plugins/autopilot/`, `.claude-plugin/marketplace.json`, its CI; here: the pinned copy and its pin (`.factory/plugin.pin`, `autopilot-vendor --check` in CI), `plugins/autopilot/` kept)

**Problem.** The plugin lives in a product's repository.

**Acceptance criteria (draft).**
AC1. It is `profitbuild/factory/plugins/autopilot/`, a second plugin beside the dispatcher's (never its root), with a
     `marketplace.json` entry and CI for its tests.
AC2. (reworded by the `/research` of 2026-12-12, option C) incident-platform runs a pinned copy of it: the commit in
     `.factory/plugin.pin`, written by `autopilot-vendor` and held by its `--check` in CI, never by `factoryVersion`;
     the dispatcher's pins and checks are unchanged. Installing it from that marketplace is #0-392.
AC3. What `.factory/adapter.json` names once the scripts leave this repository is decided and recorded (thin scripts
     in the product, or left to the dispatcher's resumption), and its check still passes.
AC4. (moved to #0-392 AC2, the `/research` of 2026-12-12) The plugin reads its own files by its own place, not by the product's path (`plugins/autopilot/profiles/…`,
     `plugins/autopilot/rules/…` in `review`'s gates 4 and 5 and in the core rules; `review-procedure`'s fallback to
     `.ai/rules/review/` removed); the product's review-dimension rules stay at `.ai/rules/review/`, the plugin's
     convention (its README step 5), or get a configuration key, decided here (#0-372 AC6).
AC5. A product's panel-wide calibration has a home of its own: the audit writes into `_common.md`'s Calibration, the
     plugin's core, so once this repository installs the plugin too, a product's line would ship to every product or
     fail its pin's check (#0-372 AC6, the review of the 2026-12-08 audit's application).
AC6. `.github/scripts/secret-scan.sh` passes its own allow-marker rule when a product adds it whole (one warning
     names the marker without its colon; fixed in the fixture): the message changes here and in its copy in
     `profitbuild/factory` together (#0-268), a test scans the script itself, and where the script lives for a
     product (the plugin, or the product as now) is decided here (#0-372 AC8).
AC7. (8.0, done) The plugin's own tests read no file of the product they run in: `hooks/test-hooks.sh` copies its
     `.factory/autopilot.json` and reads its generated `.claude/settings.autopilot.json` (the protected-path patterns,
     #0-372); once the plugin is its own repository, they build what they need in their fixture (the review of #0-372
     part a, architecture).
AC8. (moved to #0-392 AC4) The verifier's stack-specific hints have a home in the profile (for example how a registry lists a library's
     versions): since #0-372 part b1 the core's `verifier.md` names no registry file, and the verifier reads none of
     the product's `CLAUDE.md` (the review of #0-372 part b1, architecture).

---

### 0-391. A new branch from an old commit swaps the live plugin's hooks

**Track:** Factory – migracja kompromisowa
**Type:** security · **Priority:** Medium · **Status:** Done, PR #804 (2026-12-13). From the security review of #0-372 part b2 (2026-12-12,
non-blocking: the gap predates it).
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** — · **Order:** before or right
after 8b (#0-351), which keeps a copy of the plugin in the tree; closed by #0-392 once the plugin loads from outside it
**Touches:** factory (`profitbuild/factory`: `plugins/autopilot/` (`settings/core.json`; comments in
`hooks/guard-git-push.sh`, `hooks/readonly-bash.sh`, `scripts/resume-item.sh`, `workflows/backlog-autopilot.js`); here:
its pinned copy and
`.factory/plugin.pin`, `.claude/settings.autopilot.json`, `.github/scripts/check-agent-commands.rb`,
`test-agent-commands.sh`, ADR-0054, README "Infrastructure Hardening": owner-only)

**Problem.** The autopilot's session allows `git checkout -b *` and `git switch *`. `git checkout -b x <old-sha>` and
`git switch -c x <old-sha>` check out an older commit's `plugins/` into the working tree, which is where the plugin's
hooks load from (a directory marketplace), so the session runs that commit's guards from then on: an older guard
with a gap since closed. Neither command names a protected path, so neither the text patterns nor `git_path_unsafe`
see it; `GIT_SWITCH` in `check-agent-commands.rb` and #0-236 cover the runtime state only. CODEOWNERS and
`changed-paths.sh` see nothing: the branch's diff against the base may hold no change of `plugins/` at all.
`git switch --orphan x` (and `git checkout --orphan x`) goes further: it empties the working tree, `plugins/` with it,
so the hooks cannot run at all (the independent review of #0-372 b2, finding 2, shown in a scratch repository).

**Acceptance criteria.** (Rewritten by the `/research` of 2026-12-12, the owner: option A, the narrowest allow rule
instead of a guard that parses `git switch`: no agent runs another form, and the factory's scripts make a run's
branch from the base commit and resume it only when its `plugins/` equals the base's.)
AC1. The autopilot's session allows exactly `git switch {baseBranch}` (the shipper's form): `Bash(git switch *)` and
     `Bash(git checkout -b *)` leave the plugin's `settings/core.json`, so `git switch -c x <sha>`, `git switch -c x`,
     `--detach`, `--orphan`, an older branch and every `git checkout -b`/`--orphan` match no allow rule (dontAsk refuses
     them).
AC2. `test-agent-commands.sh` covers those forms (no allow rule matches them; a wider `git switch *` or
     `git checkout -b *` fails the allow-list check), and the shipper's `git switch main` still passes
     (`check-agent-commands.rb`, whose exemption of it keeps #0-236's reason).
The narrowing is to `plugins/`, the hooks' files: a branch resumed by `resume-item.sh` is compared with the base on
`plugins/` alone, so its other protected entries (`.claude/settings.autopilot.json` among them) may be older; that is
#0-398 (the independent review of #0-391, finding 2).

---

### 0-390. `test-hooks.sh` fails at times in Factory guards' parallel step

**Track:** Factory – migracja kompromisowa
**Type:** ci · **Priority:** Medium · **Status:** Done, PR #808 (2026-12-13). Seen 2026-12-12 on the branch of #0-389, which touches no hook:
`plugins/autopilot/hooks/test-hooks.sh` failed in 2 of 4 runs of `.github/scripts/ci-local.sh` (the step "Factory script
tests (parallel)", `run-parallel.sh`, 36–49 s), and passed when run again and when run alone on the host.
**Autopilot:** human-only · **Risk:** low · **Complexity:** medium · **Depends on:** — · **Order:** before #0-372 part b2,
which changes the hooks and needs their test to be trusted
**Touches:** factory (`profitbuild/factory`: `plugins/autopilot/` (`hooks/profile-hook.sh`, `hooks/test-hooks.sh`, `settings/core.json`, `rules/review/factory.md`); here the pin, `.claude/settings.autopilot.json`, `.github/scripts/` (`check-hook-entries.rb`, `check-web-access.sh`, their tests), ADR-0037, README "Infrastructure Hardening": owner-only)

**Problem.** A test that fails at times teaches the owner to run it again: a real failure then reads as the same noise.
`run-parallel.sh` shows a failed script's log, but the runs above printed no case's `::error` line, so which case
fails, and why, is not known yet (a timeout, a shared temporary path, the load of fifteen scripts at once).

**Outcome (2026-12-12, the `/research` of #0-390, the owner: as recommended).** Why the cause was never seen:
`ci-local-steps.rb` shows a failed step's last 40 lines, and `run-parallel.sh` printed every script's log first and the
table last, so the 40 lines held only the table and the test's own `::error` line was cut. `run-parallel.sh` now repeats,
after the table, what each failed script said (its `::error` lines, or its last 10 lines), so the next failure names its
case, in every parallel step and for every script (`test-run-parallel.sh` holds it). The failure itself did not come
back: 8 runs on 2026-12-12 after it (5 of the step, 3 of the whole of `ci-local.sh`), then 20 runs of the parallel step
in a row, all passing (local runs, `ci-local.sh`); on GitHub, none in 100 runs of Factory guards (`gh run list`). The first failure that named its case, 2026-12-12 on the branch of #0-372 part b2, in the parallel step only (the
next run passed): `a profile hook that passes: expected exit 0, got 2` (`test-hooks.sh`, the fixture that copies
`profile-hook.sh` and `_lib.sh` into a temporary plugin and writes its `profile.json` with `profile_hooks`). AC1 is not met: only its first half (the case would
now be shown); the cause is not known, as no run showed it again.

**The cause (2026-12-13, the second `/research`, the owner: as recommended, option A).** The hook, not the test.
`profile-hook.sh` fed each profile hook by `printf '%s' "$input" | bash <hook>` under `pipefail`: a hook that ends
without reading the call (the test's `pass.sh`, an `exit 0`) breaks the pipe when it ends first, and the pipeline
returns `printf`'s 141 (SIGPIPE) instead of the hook's 0, so the call is refused. Measured in CI's container: 240 of
4000 short calls under load, and every call of 300 KB (more than a pipe holds); with a here-string none of either. It
never let a call through (a hook's 2 wins), and both hooks of the `spring-boot` profile read their input first, so no
run was refused by it; a new profile's hook could have been. Fixed by a here-string, as `check-factory-guards.sh`
already does; `test-hooks.sh` has the 300 KB call, which fails every time without the fix. The same shape in
`check-web-access.sh` erred the other way: `printf … | grep -qx WebFetch && fail` missed an agent's WebFetch or
WebSearch (every time in a list longer than a pipe holds, rarely in a short one). It also read the definitions as text,
and passed a list in another form (`[Read, WebFetch]`, a quoted name, a second line: the review, security) and an agent
in a subdirectory (the independent review). Which agent holds which tool is now rule 6 of `check-hook-entries.rb`,
which already parsed the same files; `check-web-access.sh` keeps the allow-list's wiring, and a `jq` that fails halfway
fails it. An agent has one form, narrower than Claude Code's, as `check-agent-commands.rb` reads no other (the review,
round 2): a plain `<name>.md` of `agents/` itself, with no `---` or `...` line inside the frontmatter, and `tools:` one
line whose text is what the parser gives. That one comparison refuses a list, quotes, a second line and a YAML merge key
(round 3) without naming each. A tool the rules look for is written in its own case (`BASH` passed without a guard). No
definition had any of these. `test-hook-entries.sh` has the cases: 48 fail on the old check. The plugin's part (`profile-hook.sh`, its test, a
comment of `settings/core.json`, two lines of `rules/review/factory.md`) is a pull request in
`profitbuild/factory` first, then the pin moves here. The build VM's scripts are #0-399, and
the hooks' loops that take no input for nothing wrong #0-400 (the review of factory PR #37).
**AC2, run 2026-12-13:** twenty runs of the parallel step in a row passed (`ci-local.sh --job factory-guards --step
"Factory script tests"`, 44 to 52 s each), on the fixed hook and its new case. That alone proves little, as twenty passed
before the cause was known too; the 300 KB case is what would fail again.

**Acceptance criteria (draft).**
AC1. The failing case is found (its output kept when the script fails in the parallel step) and its cause named.
AC2. Fixed at the cause, not retried: twenty runs of the parallel step pass in a row, recorded.

---

### 0-332. The autopilot is written for this repository alone

**Track:** Factory – migracja kompromisowa
**Type:** design · **Priority:** Medium · **Status:** Done, PR #742 (2026-12-04) and its steps
#0-344 to #0-351; closed 2026-12-13, its criteria read one by one (below). From ADR-0066 (2026-11-30), decided by
ADR-0070: `.ai/context/migration/plugin.md` step 1.
**Autopilot:** human-only · **Risk:** high · **Complexity:** high · **Depends on:** —
**Touches:** factory (`.ai/decisions/0070`, `.ai/decisions/0063` and `0066` status lines, `.ai/context/migration/plugin.md`, `interim.md`, `migration.md`), BACKLOG.md

**Problem.** The old path's agents, gate (`./mvnw verify`), path gate and review rules are this repository's. The
owner's next product, with a frontend, would need a copy of all of it, and the owner wants one factory, complete for
production work and attachable to any Java and React project, the dispatcher only later.

**Approach (decided 2026-12-04, ADR-0070, after `/research 0-332` and a spike).** The session runner becomes the
Claude Code plugin `autopilot` (`autopilot:*` agents), the factory's target runner; built first in `plugins/autopilot/`
here, then moved to `profitbuild/factory/plugins/autopilot/` (never that repository's root, the dispatcher's plugin),
pinned apart from the dispatcher. One `.factory/autopilot.json` per product; `adapter.json` stays only for the paused
dispatcher. Profiles `spring-boot` and `react`. This item is step 1 (the decision, the plan, the items); the steps are
#0-344 to #0-351 and #0-333, recorded in `plugin.md`.

**Acceptance criteria.**
AC1. The decision (where the runner lives, what moves to `factory`) is an ADR: ADR-0070, which amends ADR-0063 D1 and
     ADR-0066 points 5 and 6.
AC2. `.ai/context/migration/plugin.md` holds the steps, one item each, with the spike's record; `interim.md` and
     `migration.md` point to it.
AC3. A run on incident-platform takes its gate and path checks from its configuration and its agents from the plugin
     (#0-344 to #0-348), and the same plugin runs one item of a second repository (#0-350), recorded.

**Closed (2026-12-13).**
- AC1: ADR-0070 is Accepted; the status lines of ADR-0063 (D1) and ADR-0066 (points 5 and 6) name it.
- AC2: `plugin.md` has the steps, one item each, and the spike's record (step 1); `interim.md` and
  `migration.md` ("Where we are") point to it.
- AC3: here, the runs recorded in `plugin.md` after each step, the last #0-379's (PR #788), with the configuration and
  the gate's profile (#0-344, #0-345) and the plugin's agents (#0-347); in a second repository, the fixture
  `lukaszplawiak/autopilot-fixture-spring`, run `20261209-172937`, its PR #2 merged (#0-350).
- Left to its own item: the `react` profile, step 7 (#0-333), which no criterion here asks for.

---

### 0-393. The plugin's tests run here, not in profitbuild/factory

**Track:** Factory – migracja kompromisowa
**Type:** ci · **Priority:** Medium · **Status:** Done, PR #812 (step 1, 2026-12-13) and PR #817 (step 2, 2026-12-14). From the `/research` of #0-351 step 8b (2026-12-12, the owner:
as recommended, option D: the tests stay here in 8b).
**Autopilot:** human-only · **Risk:** low · **Complexity:** medium · **Depends on:** #0-351 · **Follow-up of:** #0-351
**Touches:** factory (`profitbuild/factory`: `.github/workflows/ci.yml` (the owner's), the plugin's test scripts,
`plugins/autopilot/hooks/test-hooks.sh`, `plugins/autopilot/README.md`, its dev container; here:
`.github/scripts/test-*.sh` and `check-*.rb` of the plugin, `.github/workflows/factory-guards.yml`: owner-only)

**Problem.** Since step 8 the plugin is made in `profitbuild/factory`, but only `hooks/test-hooks.sh` runs in its CI
(factory PR #33). About thirty scripts that test the plugin's code live in this repository's `.github/scripts/`
(`test-hook-entries.sh`, `test-run-tests.sh`, `test-autopilot-settings.sh`, `test-autopilot-vendor.sh`,
`test-preflight.sh`, `check-agent-commands.rb`, `check-plugin-neutral.rb`, …) and run here, on the pinned copy, at the
pin's move: a change of the plugin is tested only once a product moves its pin to it, after its pull request in
`profitbuild/factory` merged. Most of them read this product's files (`.factory/`, `.ai/rules/`, the settings), as
`test-hooks.sh` did before #0-351 AC7.

**Step 1 done (2026-12-13, the `/research` of this item, the owner: as recommended, option A, then the structure's checks
as step 2).** The plugin's fifteen shell tests and the workflow's are in its `tests/`, run by `factory`'s CI on the
runner's git and on 2.43 (AC1 but the three Ruby checks, AC2); AC4, AC5 and AC6 are done. What was moved, measured and
left is in `.ai/context/migration/plugin.md`.

**Step 2 done (2026-12-13 and 14, its `/autopilot:research`, the owner: as recommended, option A).** The three checks of the
plugin's structure and their cases are in its `checks/`, run by `factory`'s CI on a pinned Ruby (AC1), and the neutrality
check reads the README and the manifest, where only a reference to this backlog in one exact form and a profile's name pass
(AC3, which AC4's references would otherwise break). The comments of `test-preflight.sh` and the sentence of
`rules/review/factory.md` that step 1 left are corrected. What was moved, measured and left is in
`.ai/context/migration/plugin.md`; what `check-agent-commands.rb` still takes from this product is #0-333's last paragraph.

**Acceptance criteria (draft).**
AC1. Each test of the plugin's own code runs in `profitbuild/factory`'s CI, building the product it needs in its
     fixture (as `test-hooks.sh` since #0-351 AC7); what checks this product against the plugin stays here.
AC2. The plugin's tests also run on git 2.43, the autopilot's (Ubuntu noble's), as `Test (git 2.43)` does for the
     dispatcher (the review of factory PR #33, architecture).
AC3. `check-plugin-neutral.rb` (or its successor in factory) also reads the plugin's `README.md` and
     `.claude-plugin/plugin.json`, and their mentions of incident-platform become general (the review of #0-351 8b,
     architecture: the core names the product it was made in, the check reads neither file).
AC4. What 8b left of the reviews of factory PRs #32 and #33 (the independent review of #0-351 8b: recorded nowhere
     else): factory's `ci.yml` header names the hook tests; `test-hooks.sh`'s header names factory's CI, not this
     repository's `factory-guards.yml`; the plugin's README's `backlog #0-N` references say whose backlog; factory's
     dev container has `python3`, so `test-hooks.sh` runs there.
AC5. (#0-392 AC6, moved here 2026-12-13) `autopilot-vendor`'s header no longer says the marketplace install "waits for
     step 8 and #0-372 AC6" (the independent review of #0-351 8b): it names #0-392, deferred.
AC6. The comments of #0-207's check (`factory-guards.yml`, `test-agent-commands.sh`) no longer say that Claude Code refuses
     an absolute path whatever a rule says: on 2.1.328 it runs one its rule names (the spike of #0-392). The check keeps
     refusing the form, as this factory's own rule: such a command holds on one machine only.

---

### 0-362. The path gate does not see the commits of a fix-tests round before the panel

**Track:** Factory – bug naprawa
**Type:** ci · **Priority:** Medium · **Status:** Done, PR #818 (2026-12-15). Found with #0-156 (2026-12-04), not caused by it.
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** —
**Touches:** factory (`.claude/workflows/backlog-autopilot.js` or its move under `plugins/autopilot/`, #0-347; `plugins/autopilot/tests/test-autopilot-workflow.mjs`: owner-only)

**Problem.** In each review round `backlog-autopilot.js` runs the path gate (`changed-paths.sh`) first and the test
gate after it. When the gate is `fixable`, the implementer commits a fix (`Mode: fix-tests`) and the gate runs again,
but the path gate does not: a fix-tests commit that touches a protected path, a migration or the build configuration
reaches the panel unseen by that round's path gate (the next round's, or CI's Factory guards on the PR, sees it). And
the round's `head` (`pg.paths.head`, which becomes `lastHead`, the panel's `previousSha` next round and the HEAD the
verifier is given) is the HEAD before the fix, not the one the gate tested.

**Approach (to decide).** When the gate's `head` is not the path gate's, run the path gate again on it before the
panel, and stop when the branch moved after the gate; the same after an acceptance fix. Written and tested once on
#0-156's branch (for a fold that rewrote commits), dropped with that fold: the change and its cases are small.

**Acceptance criteria (draft).**
AC1. A fix-tests commit that touches a protected path stops the item NEEDS_HUMAN before the panel (a case of
     `test-autopilot-workflow.mjs`).
AC2. The panel, the verifier and the next round read the HEAD the gate tested.
AC3. (added 2026-12-14, the owner) A dimension the profile names only after a later fix (`migration`, `k8s`) joins the
     panel once and judges the whole change: the same gap, as they were chosen in round 1 only.

**Done (2026-12-14, the `/autopilot:research` of package 3, the owner: as recommended; profitbuild/factory#44).** Otherwise
than the approach: the path gate runs before every build, not only once the HEAD moved, so a fix-tests commit is judged
before the gate runs its code; the same after an acceptance fix. The workflow compares the commit tested with the one
judged, and the second `changed-paths.sh` after the build is gone, since `run-tests.sh` itself stops when its build moved
HEAD or a tracked file. A joining reviewer is told round 1; its verdict is recorded under the panel's round. Left to
#0-376: a dimension that has approved does not see a later fix in its own area. Tested against a fake `agent()`; no real
run on this code yet.

---

### 0-370. A verifier that answers no claim ships every claim as a decision instead of stopping

**Track:** Factory – bug naprawa
**Type:** ci · **Priority:** Medium · **Status:** Done, PR #818 (2026-12-15). From review round 3 of #0-367 (architecture, non-blocking FAC-A02).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** —
**Touches:** factory (`.claude/workflows/backlog-autopilot.js` `verifyClaims`, `plugins/autopilot/tests/test-autopilot-workflow.mjs`, ADR-0037: owner-only)

**Problem.** `verifyClaims` counts a claim the verifier left without an answer (or answered without a source and a
quote) as `unverifiable`, which is fail-closed. Before #0-367 that stopped the item, so a verifier that answered
nothing, a valid `{"items": []}` included, showed up as a stop. Since #0-367 an unverifiable claim ships as the PR's
`needs-decision`: a verifier broken the same way on every run (a changed definition, a read scope that refuses the
artifact) now turns every claim of every run into a decision, never auto-merged but never seen as the verifier's
failure either, only as PR bodies full of unsettled claims.

**Approach (to decide).** Tell "the verifier answered and could not settle" from "the verifier did not answer": a
verification with claims in which no claim has an answer of its own (every item filled in by the fail-closed default)
stops the item as `verifier gave no answer` does, so the breaker counts it.

**Acceptance criteria (draft).**
AC1. A run whose verifier returns `{"items": []}` for one or more claims stops the item with a reason that names the verifier, in both verifier stages, with a test each.
AC2. A run whose verifier answers at least one claim and leaves another without an answer still ships the unanswered one as the decision (#0-367), with a test.
AC3. ADR-0037's amendment names the distinction.

**Done (2026-12-14, profitbuild/factory#44).** Narrower than the approach's "has an answer of its own": an answer without
its source and quote is an answer, so only a verifier that answers no claim at all stops the item.

---

### 0-385. A reviewer's verdict may omit `outOfScope`, `ruleGap`, `unverified` and `round`

**Track:** Factory – bug naprawa
**Type:** ci · **Priority:** Low · **Status:** Done, PR #818 (2026-12-15). From the reviewers' audit of 2026-12-08 (R-2026-12-08-07).

**Problem.** `plugins/autopilot/workflows/backlog-autopilot.js`'s VERDICT schema (and `seed-bugs.js`'s) makes these keys
optional, so an omitted key passes and the audit cannot tell "checked, none" from "step skipped" (performance 6 of 15
verdicts, docs 3, this cycle).

**Approach.** List `round`, `outOfScope`, `ruleGap` and `unverified` in the schema's `required`, matching
`plugins/autopilot/rules/review/_common.md`'s verdict JSON, so an omitted key is a schema error the agent retries, not a
silent gap.

**Acceptance criteria (draft).**
AC1. A verdict without one of the four keys fails validation in `plugins/autopilot/tests/test-autopilot-workflow.mjs`.
AC2. An empty array still passes.

**Done (2026-12-14, profitbuild/factory#44).** In both workflows. `seed-bugs.js` does not require `resolved` and
`upheldDisputes`, which answer an earlier round: a seed run has one.

---

### 0-335. `_backlog.sh` silently drops a wrapped `**Touches:**` line

**Track:** Factory – bug naprawa
**Type:** ci · **Priority:** Medium · **Status:** Done, PR #820 (2026-12-17). From the review of the skills' handoff to `/myship`
(architecture, round 1, 2026-12-03).
**Autopilot:** human-only · **Risk:** high · **Complexity:** low · **Depends on:** —
**Touches:** factory (plugins/autopilot/scripts/_backlog.sh, plugins/autopilot/tests/test-queue.sh: owner-only)

**Problem.** `_backlog.sh` (`:86`) takes an item's `**Touches:**` from the one line that starts with it; a value wrapped
onto the next line is dropped without a word. From what is left it derives `modules` (the scope measured) and
`protected` (the owner-only paths the item names, which keep it from the autopilot: `check-queue.sh`, the picker). So
a wrapped line can hide an owner-only path from that gate, and the item would look like one the autopilot may write.
It happened on 2026-12-03: `/ready` wrapped #0-229's and #0-133's lines; #0-229's failed `check-queue.sh` (an unknown
module), #0-133's silently lost postmortem-service. #726 joined those two lines, and the `/ready` skill now asks for
one line, but nothing checks it. The `**Autopilot:**` line (Risk, Depends on) is read the same way.

**Approach.** Fail closed: a line right after `**Touches:**` or `**Autopilot:**` that continues it (not blank, not a
new `**Field:**` or paragraph) makes the item invalid, reported by `check-queue.sh` and refused by the picker, rather
than read as a shorter value. Or read the continuation into the value; failing is simpler and keeps the one-line
format the skills ask for.

**Acceptance criteria (draft).**
AC1. An item whose `**Touches:**` or `**Autopilot:**` line continues on the next line is read whole: the value runs
     until a blank line, a heading or another `**Field:**` line (a Risk, Complexity, Depends on or Follow-up of line
     continues the Autopilot line), and the `**Type:**` line is read alone, as `start-item.sh` reads its Status.
     (Changed at the implementation, 2026-12-17: the owner chose reading the continuation over refusing it, after
     `/autopilot:research`; the draft asked `check-queue.sh` to report it invalid.)
AC2. An owner-only path on such a continuation can no longer reach the autopilot as writable.
AC3. `plugins/autopilot/tests/test-queue.sh` shows both, and a one-line value still passes.
AC4. A wrapped Autopilot line keeps its Depends on (the item waits for a dependency written on the continuation), and
     another field's line written under Touches is read into Touches and refused as an unknown module, never dropped
     (added at the implementation, review rounds 1 and 3 of profitbuild/factory#46).

---

### 0-201. A `ready` item's Touches line is validated only once it is queued

**Track:** Factory – bug naprawa
**Type:** ci · **Priority:** Medium · **Status:** Done, PR #820 (2026-12-17); was Open (unblocked: the plugin's path is the target since ADR-0070, as for #0-210; pipeline audit 2026-12-08, PR #767 / #761 / #753, R-2026-12-08-pipeline-01); was Blocked — superseded by migration stage 7, ADR-0055, 2026-11-13. Found by `/plan-backlog` on 2026-11-02 (owner: record it in the
queue PR).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** ci (plugins/autopilot/scripts/_backlog.sh, plugins/autopilot/scripts/check-queue.sh, plugins/autopilot/scripts/next-item.sh, plugins/autopilot/rules/ready.md, plugins/autopilot/tests/test-queue.sh, .github/workflows/factory-guards.yml), root (BACKLOG.md)

**Problem.** PR #578 (`/ready #0-199`) gave #0-199 a Touches line with a parenthesis inside a module's parentheses
(`root (…, .ai/decisions/0048-….md (Status line), …)`). Factory guards passed it: its "Execution queue is consistent"
step (`factory-guards.yml:159`) runs `check-queue.sh`, which checks Touches only for the items the queue lists, and
`main` had no `.ai/plan/queue.md`. The next `/plan-backlog` queued #0-199 and `check-queue.sh` failed: `_backlog.sh`
derives the modules with `gsub("\\([^)]*\\)"; "")` (`:70`), which does not nest, so the first `)` ended the group and
`.ai/decisions/README.md` and `BACKLOG.md)` were read as modules. A `ready` item is picked without a queue too
(`next-item.sh`, by priority), with a wrong module list for its scope measurement. Stage that let it in: `ready`
(the ready-checker drafts Touches, nothing checks them before the PR merges).

**Approach (to decide).** Either check the Touches of every item with an `**Autopilot:**` line in Factory guards
(the same unknown-module rule as `check-queue.sh`, queue or no queue), or forbid nested parentheses in Touches and
say so in `.ai/rules/planning.md`, or make the module split nest-aware; the first is needed in any case.

**Acceptance criteria (draft).**
AC1. Factory guards fails a PR whose `BACKLOG.md` has a `ready` item with an unknown module in its `**Touches:**`,
     whether or not `.ai/plan/queue.md` exists or lists it; a case in `test-queue.sh` (or its own test) shows it.
     (Narrowed at the implementation, 2026-12-17, the owner's decision after `/autopilot:research`: from every item
     with an `**Autopilot:**` line to the `ready` ones, the only ones a run can start; a `proposed` or human-only
     item's Touches is checked when `/autopilot:ready` marks it ready.)
AC2. A Touches line with a parenthesis inside a module's parentheses is either read correctly or refused with an
     error naming the item; a test shows which. (Done both ways: nested parentheses are read correctly, and
     parentheses that do not balance are refused with an error naming the item.)
AC3. `next-item.sh` refuses an item whose Touches holds an unknown module on every path it picks by (manual, follow-up,
     high bug), as `check-queue.sh` does for a queued row; `test-queue.sh` shows it with #0-360's Touches line as readied
     in PR #766 (impact after `;`, outside the parentheses). (R-2026-12-08-pipeline-01)
AC4. `ready.md` point 11 says the impact goes inside a module's parentheses or into the criteria, never as free text
     after the modules, and the PR's scope line prints the modules the measurement used. (R-2026-12-08-pipeline-01;
     its second half held already: the run record's scope gives `touches`, the modules the measurement used,
     `scopeOf` in `backlog-autopilot.js`.)

---

### 0-400. A hook's loop that gets no input lets the call through

**Track:** Factory – bug naprawa
**Type:** security · **Priority:** Low · **Status:** Done, PR #820 (2026-12-18); was Open. From the security review of factory PR #37 (2026-12-13,
non-blocking: older than that change).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** —
**Touches:** factory (`profitbuild/factory`: `plugins/autopilot/hooks/` (`profile-hook.sh`, `_lib.sh`, `test-hooks.sh`), then the pin here: owner-only)

**Problem.** When bash cannot write a here-string (a full disk, no writable temporary directory), `while read …; done
<<<"$x"` does not run its body and ends in 1; a hook that goes on as if it had run takes "nothing read" for "nothing
wrong". Seen in bash 5.2 (a read-only file system) and 3.2 on 2026-12-13. Of the six loops of the hooks without a
check of it, read on that day, three let the call through:
- `profile-hook.sh`, over the profile's hooks: an `exit 0` follows, so no guard of the profile ran;
- `_lib.sh`, `git_path_unsafe`, over the command's words: an empty list returns "nothing unsafe";
- `_lib.sh`, `git_path_unsafe`, over the parts of a command it could not split: a `return 0` follows.
The other three refuse or have decided before: `webfetch-allowlist.sh` and `write-scope.sh` end in `block`, and
`guard-git-push.sh` only collects the text of a refusal. Two loops of `_lib.sh` already have `|| return 2`, with the
reason. It is far from a real run: bash 5 (the devcontainer's) writes a file only for a text longer than a pipe holds,
so it takes a full disk and, for the two of `_lib.sh`, a command of over 64 KiB.

**Acceptance criteria (draft).**
AC1. Each of the three refuses the call when its loop got no input (`|| block …`, `|| return 2`), as the two that do.
AC2. `test-hooks.sh` runs them where no here-string can be written and expects 2, with a case that fails without AC1.
AC3. The hooks' other here-strings are read for the same (`read … <<<`, among them `_lib.sh`'s of the lock's line), and
     what is found is fixed or said here.

**Done (2026-12-18, profitbuild/factory#47, the pin moved to it in PR #820).** The two loops of `git_path_unsafe` and `profile-hook.sh`'s refuse when their here-string could not be written (`|| return 2`, `|| block`), as the two of `_lib.sh` that did. `test-hooks.sh` makes a here-string fail on any system (`ulimit -f 0`, SIGXFSZ ignored, as a full disk does): the new cases fail on the old hooks, 3 of 3, and pass on bash 5.2 and macOS's 3.2 (AC1, AC2). AC3: the hooks' other here-strings were read; each refuses or only collects text.

---

### 0-401. The WebFetch guard refuses a subagent of the owner's session

**Track:** Factory – bug naprawa
**Type:** ci · **Priority:** Medium · **Status:** Done, PR #820 (2026-12-18); was Open. Met in the `/research` of #0-397 (2026-12-13), whose sources it cut off.
**Autopilot:** human-only · **Risk:** high · **Complexity:** low · **Depends on:** — · **Related:** #0-160, #0-346, #0-397
**Touches:** factory (`profitbuild/factory`: `plugins/autopilot/hooks/webfetch-allowlist.sh`, maybe `_lib.sh`'s `autopilot_only`, `test-hooks.sh`; here the pin: owner-only)

**Problem.** `webfetch-allowlist.sh` holds the autopilot's session to the verifier and its allow-list, and leaves the
owner's session and its other agents to Claude Code's own prompts (#0-160). It tells the two apart by `autopilot_only`:
`FACTORY_SESSION=autopilot`, or a call in `dontAsk` mode. On 2026-12-13 it refused the built-in `web-fetch` agent in the
owner's session, which was in `auto` mode without `FACTORY_SESSION`. By the hook's code the agent's call must then have
carried `dontAsk`; its input was not read. The same agent had fetched earlier that day, on the same Claude Code and the
same hook. The refusal fails on the safe side, but it takes the documentation away from `/research`. Every other guard
that asks `autopilot_only` would take such an agent for the autopilot's too.

**Acceptance criteria (draft).**
AC1. First measured: the `permission_mode` and `agent_type` a hook gets from a built-in subagent of a session in `auto`,
     `default` and `plan` mode, recorded.
AC2. A subagent of the owner's session fetches under Claude Code's own prompts. An autopilot session that lost
     `FACTORY_SESSION` stays refused as today (#0-346): if the two cannot be told apart, the guard stays as it is and
     the reason is recorded here.
AC3. `test-hooks.sh` has both cases.

**Done (2026-12-18, profitbuild/factory#47, the pin moved to it in PR #820).** AC1, measured: a subagent takes its session's mode (`auto`, `default`), even one that declares its own, so the guard does not take it for the autopilot; but Claude Code now and then starts one in `dontAsk`: 1 of about 1,500 subagents in the owner's sessions, the `web-fetch` agent refused on 2026-12-13 and 14. AC2: that call and an autopilot session that lost `FACTORY_SESSION` cannot be told apart, so the guard stays as it is; its refusal now says, when the marker is not the autopilot's, what the owner's agent can do (start it again, or use WebSearch). AC3: `test-hooks.sh` has both cases.

---

### 0-407. The backlog's items reach jq as one argument, which Linux refuses past 128 KiB

**Track:** Factory – bug naprawa
**Type:** bug · **Priority:** High · **Status:** Done, PR #820 (2026-12-18); was Open. Found by Factory guards on PR #820 (2026-12-17), the pin's move to
profitbuild/factory#46.
**Autopilot:** human-only · **Risk:** high · **Complexity:** low · **Depends on:** — · **Related:** #0-335, #0-201, #0-408
**Touches:** factory (`profitbuild/factory`: `plugins/autopilot/scripts/check-queue.sh`, `plugins/autopilot/scripts/next-item.sh`,
`plugins/autopilot/tests/test-queue.sh`; here: `.factory/plugin.pin` and the pinned copy: owner-only)

**Problem.** `check-queue.sh` and `next-item.sh` give jq the items of `BACKLOG.md` as one `--argjson`. Linux holds one
argument to 128 KiB (`MAX_ARG_STRLEN`); a Mac has no such limit. Since #0-335 reads a wrapped Touches whole, this
backlog's items are 145 KiB (124 KiB before, already close): both scripts fail with `Argument list too long` on Linux,
so Factory guards fails ("Execution queue is consistent") and, in the autopilot's Linux container, `next-item.sh` would
refuse every run. `test-queue.sh` did not see it on a Mac, and on Linux it passed too: its `expect_jq` used `jq -e`,
which exits 0 when it gets no input, so a script that crashed and printed nothing passed every case (#0-408 for the
other tests).

**Acceptance criteria (draft).**
AC1. Both scripts pass the items to jq through stdin or a file, never as one argument.
AC2. `test-queue.sh` runs both on a backlog larger than 128 KiB of items, asserting its size; on Linux the case fails
     without AC1 and passes with it.
AC3. `test-queue.sh`'s `expect_jq` fails on an empty answer.
AC4. This product's pin moves to the merge of AC1-AC3's `factory` pull request, and Factory guards passes on it.

**Done (2026-12-18, profitbuild/factory#48, the pin moved to it in PR #820).** Both scripts pass the items through stdin (`. as $items`); `test-queue.sh` runs them on a 230 KB backlog (its size asserted), which on Linux fails without the fix (2 of 2) and passes with it, and its `expect_jq` reads the answer with `input` under `-n`, so an empty one fails (AC1-AC3). The first commit of #48 failed factory's `Test`: its comments named the product, which the plugin's scripts may not (#0-348). AC4: this pull request.

### 0-384. The migration reviewer is not put on the panel for a relation, enum or removed-field entity change

**Track:** Factory – bug naprawa
**Type:** bug · **Priority:** Medium · **Status:** Done, PR #823 (2026-12-20); was Open. From the reviewers' audit of 2026-12-08 (R-2026-12-08-01).

**Problem.** `plugins/autopilot/profiles/spring-boot/paths.sh:65` puts `migration` on the panel only for an added line
with `@Entity|@Table|@Column|@Version`. MIG-03 covers relations too, and a removed mapped field (its `-` line) is never
matched, although a removed `NOT NULL` field without a DEFAULT fails every INSERT at runtime while `validate` passes.

**Approach (to decide at /ready).** Match added *and* removed lines (`^[+-]`, excluding `+++`/`---`) of `*.java` for the
JPA mapping annotations: `Entity`, `Table`, `Column`, `Version`, `Id`, `JoinColumn`, `JoinTable`, `ManyToOne`,
`OneToMany`, `OneToOne`, `ManyToMany`, `Enumerated`, `Lob`, `Embedded`, `Embeddable`, `ElementCollection`, `Convert`.
Triggers are deliberately broad (`paths.sh:97-98`: a false trigger costs one review).

**Acceptance criteria (draft).**
AC1. `test-changed-paths.sh` has a case per new annotation and one for a removed `@Column` line, each expecting
`migration` in `dimensions`.
AC2. A diff with no mapping annotation on a `+`/`-` line still gives no `migration`.
AC3. `.ai/rules/review/migration.md` unchanged (MIG-03 already covers it).

**Done (2026-12-20, profitbuild/factory#49, the pin moved to it in PR #823).** Not the approach above: a list of
annotations on the changed lines still misses a field's changed type or name (its annotation stands on the line above),
an attribute inside a multi-line `@Column`, and a value added to an enum, which is how `AuthToken`'s MFA types reached
production without a migration (V18). `paths.sh` now calls the migration reviewer for every changed main source file
that maps (`@Entity`, `@Embeddable`, `@MappedSuperclass`, `@Converter`) or declares an enum, at the merge base or the
head, whatever its changed lines say: on the 799 merged pull requests, 103 calls instead of 78. AC1 became a case per
kind of change (12, each failing on the old rule); AC2 became "a plain class, and an entity under `src/test`, call no
reviewer". AC3 did not hold: MIG-03 gained the enum-against-`CHECK` rule, since without it the reviewer had nothing to
judge an enum change by. Follow-ups: #0-411 (a test of every stored enum against its `CHECK`), #0-412 (a file whose
name git quotes).

---

### 0-402. The queue refuses the owner's items, so their order is kept in a second place

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Medium · **Status:** Done, PR #824 (2026-12-20); was Open. From the `/research` of the owner's idea of a `/backlog` command
(2026-12-13); the owner chose its option B: extend `/autopilot:plan-backlog`, no second skill that orders items.
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium · **Depends on:** #0-335, #0-201 · **Related:** #0-291 (the queue in GitHub, M5)
**Touches:** factory (`profitbuild/factory`: `plugins/autopilot/scripts/check-queue.sh`, `plugins/autopilot/scripts/next-item.sh`, `plugins/autopilot/scripts/_backlog.sh`, `plugins/autopilot/rules/planning.md`, `plugins/autopilot/rules/ready.md`, `plugins/autopilot/agents/planner.md`, `plugins/autopilot/agents/ready-checker.md`, `plugins/autopilot/skills/plan-backlog/SKILL.md`, `plugins/autopilot/tests/test-queue.sh`; here the pin, `.ai/plan/queue.md`, `.ai/plan/README.md`, `BACKLOG.md`, `.ai/context/migration/plugin.md`, `docs/ai-factory.md`, `.ai/decisions/` ADR-0070: owner-only)

**Problem.** `/autopilot:ready` prepares one item and `/autopilot:plan-backlog` proposes the order, but `check-queue.sh`
refuses a row that is `human-only`, of type `design`, or whose Touches names an owner-only path. On 2026-12-13 120 of the
129 items with an `**Autopilot:**` line are `human-only`, so the factory's own order went into a table written by hand,
`.ai/context/migration/plugin.md` "Before a new product", which no script checks. Measured that day on that table:
- of the 49 "After" links between its packages whose first end is open, 3 are also in an item's `**Depends on:**`;
- its items' Touches, where one is given, often say `factory (…)`, which `check-queue.sh` refuses as an unknown module;
- of the 50 items with a Touches line 21 wrap it, and the parser reads the first line only (#0-335);
- 64% of the pairs of items share a module and 21% a named file (a rough count): modules are too coarse to say which
  two items would meet in one file.

**Decided with the owner (2026-12-13).**
- One queue, `.ai/plan/queue.md`, for the owner's sessions and the autopilot, in the factory and in a product.
- The order comes from the dependencies, then from what matters most. **Touches never decides the order**: it says which
  items should not be worked on at the same time. It is a forecast, so it warns and blocks nothing.
- A product's queue holds the next 10 to 15 items; what is further away keeps its priority only. The factory's plan is
  already ordered and moves whole.
- An optional `Group` column names rows done as one piece of work: the factory's packages. A product's item is usually one
  pull request and needs none.

**Acceptance criteria (draft).**
AC1. `check-queue.sh` accepts a `human-only` row, also of type `design` or with an owner-only path in its Touches. For any
     other row the three refusals stay. Every dependency not done still has to be queued before its dependant.
AC2. `next-item.sh` passes over `human-only` rows and never chooses one. An item that depends on one waits until it is done,
     and the first row that is not `human-only` still stops the queue when it cannot start, as today.
AC3. `queue.md` takes an optional `Group` column; a queue without it reads as before.
AC4. Touches names files where the item knows them. `ready.md`, `planning.md`, the ready-checker and the planner ask for
     it, and one parser gives an item's files to whoever compares two items. A Touches of work in another repository
     (`factory (…)`) is either a known area or written another way: one form, checked.
AC5. `planning.md` says what orders the queue and what Touches is for, as decided above, and its "What may be queued" no
     longer says never `human-only`; the planner follows it. `docs/ai-factory.md` and `.ai/plan/README.md`, which state
     the old rules, say the new ones.
AC6. The table of "Before a new product" moves to `queue.md`: each package a group, and every "After" link in the
     `**Depends on:**` of the package's items, a link that is only the owner's choice too, so that `check-queue.sh` checks
     the whole order and #0-403 shows it. `plugin.md` keeps the reasons and points there: the order is in one place.
AC7. Before the move every moved item is `human-only` (on 2026-12-13 #0-190 is `not-ready`, and #0-218, #0-219, #0-384,
     #0-385 and #0-386 have no `**Autopilot:**` line), and a dependency on an item that is neither done nor moved is settled
     (#0-322's on #0-313). `check-queue.sh` passes on the new queue: an invalid one starts nothing, a product's items included.
AC8. The product rows already in `queue.md` follow the factory's groups. `planning.md` and the planner say that a new proposal
     replaces the product's rows only: the factory's groups stay, their done rows too, until the last of them is done.
AC9. `test-queue.sh` has the cases of AC1 to AC4, each failing on the old code.
AC10. ADR-0070 is amended: one queue for the owner's sessions and the autopilot, and why.

**Done (2026-12-20, profitbuild/factory#50 and PR #824).**
- AC1 to AC3, AC5, AC8, AC9: in the plugin (factory#50, five review rounds and `/autopilot:challenge`):
  - `check-queue.sh` accepts a `human-only` row of any type and Touches, and still checks its dependencies both ways;
  - `next-item.sh` passes over a `human-only` row and names it in `skipped`;
  - `queue.md` reads its columns by the header's names, with an optional `Group`;
  - `planning.md`, `planner.md` and `ready.md` say the new rules.
- The reviews found that the scripts could read another table than the one GitHub shows the owner. `check-queue.sh` now
  refuses each of these:
  - a header row after the first;
  - a column named twice;
  - a row of another cell count;
  - an escaped pipe;
  - a line between the markers that is not a table row;
  - an Item cell that is not exactly the id.
- AC6, **changed with the owner**:
  - "Before a new product" moved to `.ai/plan/queue.md`, each package a `Group`; #0-413 is package 4b.
  - The "After" links stay as the order of the rows and in the "Why here" cells, not as `**Depends on:**`: every one
    points to an earlier package, and the autopilot passes over these `human-only` rows whatever they depend on.
  - Only a `**Depends on:**` holds the autopilot back behind an owner's item (`planning.md`).
  - #0-212 moved from package 8 to 17, after #0-204, its dependency.
  - #0-322 is not queued: it waits for the paused #0-313.
- AC7:
  - #0-190, #0-218, #0-219 and #0-386 are `human-only`;
  - #0-384 and #0-385 were done before the move;
  - `check-queue.sh` passes on the new queue.
- AC4 (Touches as files, one parser for an item's files) **moved to #0-403**, its only user.
- AC10: ADR-0070 amended.

---

### 0-36. Nothing checks entity `@Index` annotations against the real schema

**Type:** tech-debt · **Priority:** Low · **Status:** Done, PR #826 (2026-12-20)
**Autopilot:** ready · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** notification-service (com.incidentplatform.notification.repository: a new test,
src/test/java/com/incidentplatform/notification/repository/; com.incidentplatform.notification.domain: the Javadoc of
`NotificationLog` only; no migration)

**Problem.** Eight entities in five services (`Incident`, `IncidentHistory`, `AuditEvent`, `EscalationTask`,
`NotificationLog`, `NotificationQueueEntry`, `OncallSchedule`, `Postmortem`) list their indexes in
`@Table(indexes = ...)`. The Flyway migrations are the real schema. `ddl-auto: validate` does not check indexes,
so the lists are documentation that nothing verifies. `NotificationLog` drifted twice (V2 dropped its three
single-column indexes, V5 replaced one of V2's composites) before backlog #0-9 caught it by reading the code. Some
lists are also simplified on purpose: JPA cannot express a partial index, so `NotificationQueueEntry` shows
`(status, created_at)` for a `WHERE status = 'PENDING'` index.

**Options.** (1) A Testcontainers test per service that reads `pg_indexes` after the migrations and asserts every
`@Index` name on the service's entities exists (names only, since the definitions can't match exactly for
partial/expression indexes). Each service with Postgres integration tests already boots the migrated schema.
(2) Drop `@Index` from every entity and treat the migrations as the only documentation. This removes the drift
risk, but readers lose the at-a-glance list.

**Approach.** (1), added to each service's existing Postgres integration test, or a small shared test helper
in `shared`'s test utilities if one fits.

**Narrowed (`/ready`, 2026-12-20).** This item is notification-service only: `NotificationLog`
(`idx_notification_log_incident_tenant_sent`, created in V2; `idx_notification_log_incident_tenant_type_level_channel`,
V5) and `NotificationQueueEntry` (`idx_notification_queue_status_created`, V3); no migration from V6 to V10 drops one.
A new class `NotificationIndexSchemaIntegrationTest` in `notification/repository/`, on the setup of
`NotificationEscalationSchemaIntegrationTest` (its `JpaSliceConfig`, a `postgres:16-alpine` container, Flyway on the
real `db/migration`); no helper in `shared`. The service sets no schema of its own (`application.yml`), so the test reads
`pg_indexes` of the connection's current schema.

**Acceptance criteria.**
AC1. A Testcontainers test in notification-service (`postgres:16-alpine`, the real `db/migration`) reads `pg_indexes`
after the migrations and asserts that every `@Index` name on `NotificationLog` and `NotificationQueueEntry` exists.
AC2. The test reads the names from the two entities' `@Table(indexes = ...)` annotations, not from a copy in the test, and
asserts that it found exactly three, so an empty list cannot pass.
AC3. A negative control: the same check, given `idx_notification_log_incident_type_channel` (V2 created it, V5 dropped
it), reports it missing.
AC4. `NotificationLog`'s Javadoc no longer says "nothing enforces it yet (backlog #0-36)": it names the new test; no other
line under `notification-service/src/main` changes.
AC5. `./mvnw -q verify -pl notification-service -am` passes.

**Owner's check.** After the merge, on a scratch branch, add a V11 to notification-service that drops
`idx_notification_queue_status_created` and run `./mvnw -q verify -pl notification-service -am`: the new test fails and
names that index. Delete the scratch branch afterwards.

**Ready check.** `/autopilot:ready #0-36` (2026-12-20), row 2 of the 2026-12-07 queue, narrowed as that row proposes;
the item for #0-330 AC2 (the first run on the GitHub App's token). The checker: points 2-4 hold (option 1 is the
Approach; tests only, no migration, API, security control or dependency, no protected path; one module, about 80 lines);
1, 5, 7, 8, 9 and 11 were missing and are drafted above; 10 does not apply (tech-debt); 6 it could not check (its ADR
grep was refused), and no ADR rules on `@Index` or on a test that only reads the schema. Impact: notification-service
tests and one Javadoc; no frontend, API or migration. Its questions, answered by the owner: (a) "six services" is a
miscount, five (`@Index` is on eight entities in incident, escalation, notification, oncall and postmortem; none in auth
or ingestion), corrected above; (b) update `NotificationLog`'s Javadoc: yes, AC4, so Touches names `domain` for it;
(c) a new test class rather than a method in the escalation test: yes; (d) Docker in the autopilot's session: yes (the
container reaches the host's Docker; #0-229's run used Testcontainers). Decided differently from the checker: its AC4
(one new item per other service, written by the implementer) is replaced by one item, #0-410, written here, split at its
own `/ready`. Its premise that `ddl-auto: validate` does not check indexes is not verified against Hibernate's version
and no criterion rests on it.

---

### 0-356. An accepted claim comes back under a new id when a reviewer rewords it

**Track:** Factory – bug naprawa
**Type:** bug · **Priority:** High · **Status:** Done, PR #828 (2026-12-21): its stop is gone since #0-367 (a reworded claim reaches the PR's
decision instead of stopping the resume); what the owner wanted kept, settling a claim before it ships, is #0-415.
From the live test of #0-346 step 4a.2a (#0-86, three runs, 2026-12-04, the owner).
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** —
**Touches:** factory (`.claude/workflows/backlog-autopilot.js` `claimId`/`claimKey` and the resume's `acceptUnverifiable`, `plugins/autopilot/tests/test-autopilot-workflow.mjs`, `.claude/agents/review-*.md` or `.claude/skills/review-procedure/SKILL.md` if the reviewers get the accepted claims, `.claude/skills/ship-record/SKILL.md`: owner-only), docs (`docs/ai-factory.md`, ADR-0037 amended or a new ADR)

**Problem.** A resume re-runs the panel, and each reviewer writes its unverified claims anew. A claim's id is a hash of
its text (`claimId`: lower case, blanks folded, review round 2 of the id), so the same claim reworded is a new id, and
`acceptUnverifiable` with the ids the owner read matches nothing: #0-86's second run stopped on `ver-ea96cf8d` and
`ver-7f620d0c` after the owner accepted `ver-b9a7449d` and `ver-9c34e863`; the third, with all four accepted, stopped on
`ver-6462aa04` (the first two merged) and `ver-1cecb4aa` (`ver-9c34e863` reworded). A resume cannot end while the panel
rewrites claims the verifier cannot settle, and each one counts toward the breaker.

**Reproduction.** An item whose panel raises an unverifiable claim; resume it with `acceptUnverifiable: [<its id>]`; the
next round's reviewer words the claim differently; the run stops BLOCKED on a new id.

**Impact.** Every item whose claims no source settles (#0-355) needs the owner to ship it by hand; the breaker counts a
stop that is the workflow's.

**Approach (to decide).**
- (A) The accepted claims travel to the next run: the resume reads the draft PR's record of the claims the owner
  accepted (their text), tells every reviewer "these claims are accepted by the owner, do not raise them again", and
  drops an unverified claim a reviewer still raises only if the verifier, given both texts, answers that it is the same
  claim. A model judges sameness, so the record keeps both texts for the audit.
- (B) Acceptance by scope instead of by id: `acceptUnverifiable: "all"` on a resume of a branch whose panel approved,
  the claims listed in the PR's record as accepted unread. Deterministic, but it accepts what the owner did not read.
- (C) The resume skips the panel when the branch's head is the one the panel approved (no new commit since), and runs
  only the gate, the verifier on the recorded claims and the shipper: the claims, and so their ids, are the recorded
  ones. Deterministic, and true to what the owner read; a branch that moved goes through the panel again.

**Acceptance criteria (draft).**
AC1. A resume with `acceptUnverifiable` naming every open claim of the draft PR ends shipped when the branch did not
     move since the panel approved, whatever the reviewers would write (a test of the workflow with a fake agent()
     that rewords its claims, `test-autopilot-workflow.mjs`).
AC2. A claim accepted unread is listed as such in the PR's record (`ship-record`), with the text the owner accepted.
AC3. A branch that moved after the approval still goes through the panel, and a claim it raises anew is not accepted
     by an id from before.

---

### 0-369. A reviewer can leave a claim no source settles, where a test would

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Medium · **Status:** Done, PR #828 (2026-12-21): folded into #0-415, whose round settles a claim by a test; its
AC2 is #0-415's AC6. Its approach (a review rule asking for a test instead of an `unverified` entry, AC1) is dropped on
purpose: one round turns a claim into a test, not two mechanisms (architecture review of #828). From the owner's decision on #0-367 (2026-12-05).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** medium · **Depends on:** —
**Touches:** factory (`.ai/rules/review/_common.md`, the review agents' definitions, `plugins/autopilot/agents/`, the workflow's fix-review prompt: owner-only)

**Problem.** A reviewer lists in `unverified` a claim about the change's own behaviour that only running code shows,
which the verifier can never settle from documents. #0-361's `ver-e9fab8e2` ("the class's own @TestPropertySource wins
over a composed one on a conflicting key") was such a claim: no test asserted it, and the owner settled it with a
throwaway test. Since #0-367 it would reach the owner unsettled; a test would have settled it in the run.

**Approach (to decide).** A review rule: a claim about the change's own runtime behaviour is not an `unverified` entry
but a finding asking for the test that shows it (non-blocking unless the claim carries the verdict), which the
implementer writes and the gate runs; `unverified` keeps claims about the outside world (a dependency, a standard,
an advisory).

**Acceptance criteria (draft).**
AC1. The review rules tell a claim the verifier can settle from a claim a test settles, and the reviewers raise the second as a test to write.
AC2. A replay of #0-361's round 1 under the rule leaves `ver-e9fab8e2` as a test request, not an unverified claim.

---

### 0-413. The factory's CI takes about 8 minutes, and every review round of a factory pull request waits for it

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Medium · **Status:** Done, PR #830 (2026-12-21); was Open. The owner, 2026-12-20, during the review rounds of profitbuild/factory#50
(#0-402): `/autopilot:review factory#<n>` reads the pull request's own CI as its gate (`fetch-factory-pr.sh`), so each round
waits for it.
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** — · **Related:** #0-339, #0-343 (this repository's Factory guards and Lint Workflows made parallel)
**Touches:** factory (`profitbuild/factory`: `.github/workflows/` (its CI), `plugins/autopilot/tests/run.sh`; here: nothing but the pin, if the plugin's copy changes)

**Problem.** Measured on factory#50's run 50680433163 (2026-12-20): the job `Test` takes 6.5 minutes, its steps one after
another: the dispatcher's tests 1.5 min, the plugin's tests 4 min (`tests/run.sh`, its 18 files one after another), the
plugin's checks 45 s; `Test (git 2.43)` 5 min; Lint Workflows 25 s, Secret Scan 10 s. A factory pull request went
through five review rounds that day, each waiting about 8 minutes before its panel could start.

**Approach.** As #0-339 and #0-343 did here: `tests/run.sh` runs its test files at the same time (each makes its own
temporary directory), with every file's log kept and printed, and a failure still fails the run; the job `Test`'s three
steps become jobs that run beside each other. Not chosen: a review of a factory change before it is pushed (a
`--local` mode of `fetch-factory-pr.sh`): its gate would be the author's own run, not the pull request's CI (ADR-0037),
and it shortens only the wait for a review, not for a merge.

**Acceptance criteria (draft).**
AC1. `plugins/autopilot/tests/run.sh` runs its test files in parallel; a failing file fails the run and its log is shown
     whole, and a file that crashed in its setup is not read as passed (#0-393's lesson).
AC2. The job `Test`'s steps (the dispatcher's tests, the plugin's tests, the plugin's checks) run as parallel jobs; the
     required checks of factory's `main` are updated to their names in the same change.
AC3. The time of the slowest job on the first factory pull request after the change is recorded here, against the 6.5
     minutes above (a forecast of 2 to 3 minutes, not measured).

**Done (2026-12-21, profitbuild/factory#51 and PR #830).**
- **AC1 (done).** `run_files` (`plugins/autopilot/tests/_run.sh`, the body of `tests/run.sh` and `checks/run.sh`) runs the
  test files at once, at most `PLUGIN_TEST_JOBS` (default one per processor). Each file's output is printed whole, in
  the order given.
  - From review round 1: a run stopped by a signal stops the files still running, prints what each said so far and
    names the ones that had not ended. A runner that dies is exit 255.
  - The runner's own tests show running at once, and a bound of 1, by the order of what the files write, not by a
    clock.
  - CI of the second commit found a zombie, a stopped file that `kill -0` counted as alive under the CI container's
    PID 1, which reaps nothing. The fix, a runner that waits for the file it stopped, was reproduced under such a
    PID 1 first.
- **AC2 (changed with the owner): not done.** The job's steps as jobs of their own would be new required checks of
  factory's ruleset, the owner's to change. #0-339 found the same here for its shards.
- **AC3 (measured, and the forecast was wrong).**

  | | Before (run 50680433163) | 5a0f4a9 | fb74e9a |
  |---|---|---|---|
  | `Test` | 6 min 30 s | 6 min 15 s | 5 min 41 s |
  | `Test (git 2.43)` | 5 min | 3 min 50 s | 4 min 39 s |

  The local run on 4 CPUs took 107 s for the whole suite, but CI gained little. `test-hooks.sh` is the bound: one of
  its cases (#0-400) spends about 70 s of CPU in the guards' tokenizer, which is quadratic, and in `Test` it rose to
  210 s while competing for the cores. Measuring this found #0-416, a guard that runs out of time lets the call run,
  and that item makes the tokenizer linear. The gain the forecast promised comes with it.
- **After #0-416 (2026-12-25):** factory#54 made the guards' costly case of #0-400 short, and the CI fell to `Test`
  2 min 55 s to 4 min 27 s and `Test (git 2.43)` 2 min 43 s to 3 min 21 s; the plugin's tests take 1 min 23 s and
  52 s. The four leftovers below are done there.
- **Left, minor (review round 2, non-blocking), for #0-416, which changes these tests anyway:**
  - the "stopped" case's wait loop always takes 3.5 s;
  - a stopped run exits 130 for a TERM too (143 is the convention);
  - `_run.sh`'s header does not say that a signal ends the caller's shell;
  - the pool idiom is in `_run.sh` and `checks/test-agent-commands.sh` both.

---

### 0-403. Nothing shows the queue, its progress and what can start now

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Medium · **Status:** Done, PR #833 (2026-12-25); was Open. From the same `/research` as #0-402 (2026-12-13).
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

### 0-416. One long command stalls a guard until its timeout, and no guard's entry sets a timeout of its own

**Track:** Factory – bezpieczeństwo
**Type:** security · **Priority:** Medium · **Status:** Done, PR #835 (2026-12-25); was Open. Found 2026-12-21 while measuring the factory's CI for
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

**Done (2026-12-25, profitbuild/factory#54 and PR #835).** The research's option A, the owner's choice: a bound on
what the guards read and a timeout of their own, not a linear tokenizer.
- **AC1 (done):** the Bash guards refuse a command longer than 4,096 bytes, counted in bytes, before they read it
  (`command_too_long` in `hooks/_lib.sh`); the refusal says to pass long text through a file.
- **AC2 (changed with the owner):** no linear `shell_words`. A bash 3.2 prototype that read runs of plain characters
  made one long word cheap but left many short words quadratic (17,500 words in 33 s), and one in another language
  would be a second reading of commands. The bound keeps the walk short instead.
  - The first bound, 8,192 bytes, was too high: the independent review (challenge 15b2c4d99534) measured costly
    shapes, many parts or paths, at up to 13 s on Linux and 56 s on bash 3.2.
  - At 4,096 they take 9 and 5 s on Linux and 23 and 17 s on bash 3.2; a test requires both to be read whole and
    allowed within the entry's 30 s. The owner kept 4,096 over 2,048.
- **AC3 (done):** every entry has a `timeout` (30 s, 120 s for the push guard), the dispatcher's plugin's too;
  `check-hook-entries.rb` fails one without a timeout of 1 to 120 s. ADR-0039 is amended.
- **AC4 (done):** #0-413's leftovers: a TERM exits 143, the header states the contract, the stopped case waits less.
- **AC5 (done):** factory#54's CI took `Test` 2 min 55 s to 4 min 27 s and `Test (git 2.43)` 2 min 43 s to 3 min 21 s
  over its runs, against 6 min 30 s and 5 min before #0-413; the plugin's tests 1 min 23 s and 52 s.
- **AC6 (done):** SF-2026-01 marked fixed in `docs/security-findings.md`.
- **AC7 (met by an earlier measure):** on Claude Code 2.1.328, a hook past a 2 s `timeout` on a copy of the plugin
  blocked the call (profitbuild/factory's README, its plugin hooks); 2.1.353 did the same here on 2026-12-21.
- **Left, minor:** the "bound counts bytes" cases do not check that `C.UTF-8` exists (it does on the CI image and on
  macOS); a continuation line of FAC-S04 in `factory.md` lost its indent (it still renders in the bullet).

---

### 0-417. Nothing records the factory's security findings: what was found, in what situation, and what was decided

**Track:** Factory – bezpieczeństwo
**Type:** security · **Priority:** High · **Status:** Done, PR #836 (2026-12-25); was Open. The owner, 2026-12-21, after #0-416's finding: "every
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

**Done (2026-12-25, profitbuild/factory#52, #58, PR #835 and PR #836).**
- **AC1 (done, factory#52):** `docs/security-findings.md` with its rules at the top (what an entry holds, who writes
  it, never removed, the disclosure rule added in review round 1) and SF-2026-01, #0-416's finding whole. Its false
  alarm, a search that never ran (zsh aborted it on a glob with no match) read as "no entry sets `onFailure`", is
  told in the entry. SF-2026-01 was marked fixed by factory#54.
- **AC2 (done):** factory's README layout and CONTRIBUTING's "Security findings" point to the log (factory#58); this
  repository's README "Infrastructure Hardening" names it (PR #835).
- **AC3 (done):** the disclosure rule. A finding that gets past a control goes in only with its fix or after it, and
  lives in its backlog item, without a recipe, until then. No entry names customer data or a secret.
- **AC4 (done):** #0-419 holds the owner's wish that agents propose entries.

---

### 0-414. Every run names each of the owner's queue rows it passes over, about 52 on today's queue

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Low · **Status:** Done, PR #839 (2026-12-26). From the architecture review of #0-402's pin pull request (2026-12-20).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** — · **Follow-up of:** #0-402
**Touches:** factory (`profitbuild/factory`: `plugins/autopilot/scripts/next-item.sh`, `plugins/autopilot/tests/test-queue.sh`; here `.factory/plugin.pin` and the pinned copy `plugins/autopilot/`: owner-only; no frontend, API or migration)

**Problem.** Since #0-402 `next-item.sh` names in `skipped` every `human-only` row it passes over before the row it takes,
so that a run's record says why it took a later row. The factory's plan stands first in `.ai/plan/queue.md`: 52 open
`human-only` rows before the product's. `backlog-autopilot.js` (lines 754 and 767) joins every entry of `skipped` into the
run's log line and into a NOTHING_TO_DO reason, so each one carries about 3 to 4 KB of one repeated sentence.

**Approach.** One entry for the owner's rows: their count, and the first and last of them (`#0-403 … #0-368: 52 human-only
rows, the owner's`), not one per row; a High bug passed over stays named on its own.

**Acceptance criteria.**
AC1. However many `human-only` rows of the queue stand before the row taken (or before the head that cannot start),
     `next-item.sh`'s `skipped` holds one entry for them, in one form whatever their number: `item` names the first and
     the last (`#0-415 … #0-368`; one row, its own id) and `why` their count and whose they are ("48 human-only rows,
     the owner's: the autopilot passes over them"; "1 human-only row" for one), so the lines of `backlog-autopilot.js`
     that join `skipped` as `item: why` read as the Approach says. None stand before it: no entry. A test in
     `plugins/autopilot/tests/test-queue.sh` checks 0, 1, 2 and 3 rows.
AC2. The other entries of `skipped` are unchanged: a High bug passed over (`$hbSkipped`) and the head that cannot start
     (`why($head.item)`), each one entry, named on its own; the answer with no row left for the autopilot
     (`$head == null`) keeps its `reason`.
AC3. The pin here moves to the factory commit that does it; `check-plugin-pin.sh` and `autopilot-vendor --check` pass.

**Owner's check.** After the pin's pull request merges, in this clone, run
`! plugins/autopilot/scripts/next-item.sh $(git rev-parse origin/main)`: in its JSON, `skipped` holds one entry for the
human-only rows before the row it reports (their first and last item and their count), and a High bug passed over, or
the head that cannot start, is an entry of its own.

**Ready check.** `/autopilot:ready #0-414` (2026-12-25), a follow-up of #0-402, not queued. The checker: points 1, 2, 4,
5, 6 and 7 hold (one jq change and its test, about 20 lines; #0-402 is Done); 3 does not and cannot (the change is
profitbuild/factory's and moves the pin and the pinned copy here, owner-only), so the item stays `human-only`, with no
split (nothing of it is the autopilot's); 8 held in part and 9 and 11 were missing, all drafted above; 10 does not
apply (ci). Impact: the shape of `skipped` in `next-item.sh`'s answer; its only reader is `backlog-autopilot.js`, the
lines that join it into the run's log line and a NOTHING_TO_DO reason (755 and 768 at factory 5ea28228, not 754 and 767
as the Problem says): searched in the pinned copy, its scripts, skills and agents included; `audit-data.sh` does not
read it. The owner's answers: one entry in one form for any number of rows, the first and last in `item`, the count in
`why` (one branch of code, not two); AC1 with 0 to 3 rows and AC2 with the no-row-left branch, as the checker drafted;
its proposed AC4, a size test in `test-autopilot-workflow.mjs`, not taken: AC1 bounds `skipped` to one entry, so the
size test would be a second copy of the same guarantee; Touches names the pin and the impact, and no
`.ai/context/migration/plugin.md` line (the item is no step of a package); done now (small, and it shares no file with
#0-415, which changes `backlog-autopilot.js`, not `next-item.sh`). The "52" of the title and the Problem is an
illustration of the day: 48 owner's rows (#0-415 to #0-368) stand before the product's on 2026-12-25; the title stays,
as its anchor does.

---

### 0-415. An unverifiable claim reaches the owner without anyone trying to settle it

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Medium · **Status:** Done, PR #843 (2026-12-31); part a done (factory#56, pinned 2026-12-25: `rewind-branch.sh`,
the profile's `testPaths`, `deltaOutsideTests`); part b1 done (factory#59, pinned 2026-12-30: `run-tests.sh --clean`, only
an added regular file is a new test, the hooks read the lock's first line); part b2 done (factory#61, pinned 2026-12-30:
the round in the workflow, the implementer's `settle-claims` mode, the PR's record and the audit's stage).
From the analysis of package 6 (#0-356, #0-334; the owner, 2026-12-21). It takes over #0-356 (whose stop #0-367 removed) and #0-369 (a claim about the
change's own behaviour becomes a test: one round for both, review round 1 of this reshaping, ARC-02). Narrowed to a test
by its `/autopilot:research` (the owner, 2026-12-22): a dependency's sources, #0-355's option B, are #0-418, after this
round's counts.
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
AC6. #0-361's `ver-4d6982f5` (the class's own `@TestPropertySource` wins over a composed one on a conflicting key, a
     claim about the change's own behaviour, #0-369's AC2) is settled by a test of the round, in a replay of its claims.
     The id is PR #761's; this criterion first named `ver-e9fab8e2`, which is Secret Scan's.
AC7. The agent budget (`MAX_AGENT_CALLS`, 45) still holds a run with three review rounds, an acceptance fix and this
     round, or is raised with the reason.
AC8. ADR-0037 and `docs/ai-factory.md` say it; the pin moves here to the factory commit that does it.

---

### 0-330. The autopilot pushes and opens pull requests with the bot's classic PAT

**Track:** Factory – ulepszenia
**Type:** security · **Priority:** Medium · **Status:** Done, PR #844 (2026-12-31); was Open (ADR-0066, 2026-11-30; phase 3 of
`.ai/context/migration/interim.md`); the three pull requests are done: the app and its ruleset (PR #813, 2026-12-13),
`factory` PR #43 (merged as `1ef82b41`, 2026-12-15) and the pin with the devcontainer (2026-12-15). AC2's run on
the new token is PR #826 (2026-12-21); AC5 done 2026-12-31.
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

---

### 0-358. No check refuses a `verifierDomains` entry that is a whole host

**Track:** Factory – migracja kompromisowa
**Type:** security · **Priority:** Low · **Status:** Done, PR #845 (2026-12-31); was Open. From review rounds 1 and 2 of #0-346 step 4a.2b (security, FAC-S02 and its rule gap; the owner, 2026-12-04: to the backlog).
**Autopilot:** human-only · **Risk:** high · **Complexity:** low · **Depends on:** —
**Touches:** factory (`plugins/autopilot/scripts/_config.sh` `CONFIG_CHECK_JQ`, `plugins/autopilot/schemas/autopilot.schema.json`, `.github/scripts/test-check-autopilot-config.sh`)

**Problem.** FAC-S02 says an allow-list entry is a host and a path prefix, never a whole host. Since step 4a.2b the
verifier's list is `.factory/autopilot.json`'s `verifierDomains`, read by `webfetch-allowlist.sh` from the base, and
`config_load`'s validator (`^[a-z0-9.-]+\.[a-z]+/`) is the only programmatic gate between the list and the hook: it
accepts `github.com/`, and `check-web-access.sh` does not refuse it either. The six entries today are path prefixes;
the rule is held by review alone. `.factory/` is Owner-only, so only the owner's own PR could add such an entry.

**Acceptance criteria (draft).**
AC1. `config_load` refuses a `verifierDomains` entry with nothing after the host's `/` (and the schema's pattern says
     the same); `test-check-autopilot-config.sh` has the case.
AC2. Dropped (the owner, 2026-12-29): `check-web-access.sh` would repeat the rule, and `check-autopilot-config.sh` already
     runs `config_load`'s validator on the same file in the same job (Factory guards).

---

### 0-336. `devcontainer up` prints the ntfy topic

**Track:** Factory – ulepszenia
**Type:** security · **Priority:** Low · **Status:** Done, PR #847 (2026-12-31), with profitbuild/factory#65; the file is `ntfy-topic` in the app token's directory, not the one proposed below (the owner, 2026-12-31: no new mount, deny rule or guard). Found while moving the factory to a clone of its own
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

### 0-363. An agent can commit past the pre-commit hook with a form of --no-verify the guard does not read

**Type:** security · **Priority:** Medium · **Status:** Done, PR #850 (2026-12-31), with #0-396 (its AC5 and AC6, 2026-12-13), which
delivered both (factory#60, pinned 2026-12-30). Was Blocked, superseded by #0-396; before that Open. From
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

### 0-396. A commit does not say why, nor name its item in a form code can read

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Medium · **Status:** Done, PR #850 (2026-12-31), with profitbuild/factory#60 and #63; was Open. The owner, 2026-12-12: a well-prepared commit template for the
factory, better structured and saying more. The closed form of `git commit` is done (AC4 to AC6: factory#60, pinned
2026-12-30); the format and AC13 are done too (factory#63, pinned by the fourth pull request). Takes in #0-363 (the owner, 2026-12-13), which closes with this item; #0-212, taken in
the same day, went to #0-204 on 2026-12-27.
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
- **Decided after `/autopilot:research` (the owner, 2026-12-27), over the text above where they differ:**
  - the form is one pattern of the whole command, `ARCHITECT_COMMIT` made general, not `shell_words` with a new
    separator; `--amend` is outside it;
  - `Factory-Run` and `Factory-Agent` go to #0-204;
  - the format is checked by the hook and `/myship`, not in CI; the secret scan in CI stays;
  - a technical commit is known by its files, not by its agent: everything staged is under `.ai/` or is `BACKLOG*.md`.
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
- **Trailers** (`Factory-Run` and `Factory-Agent` only if #0-204 keeps them): known keys only, read with
  `git log --format='%(trailers:key=Backlog,valueonly)'`; one `Backlog:` line per item. `Factory-Run` and `Factory-Agent` are on a run's commits only. No `ADR:` key: nothing would read it, and the text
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

**Acceptance criteria (draft), in four pull requests (the owner, 2026-12-27: security first, then the format):**
1. `profitbuild/factory`: the closed form (AC4 to AC6). Done, factory#60.
2. Here: the pin's move to it, and the documents that name the old guard. Done with the pin of 2026-12-30.
3. `profitbuild/factory`, after #0-415's part b2 (the same files): the format (AC1, AC2, AC9, AC11), and AC13. Done,
   factory#63 (reviewed in five rounds and by `/autopilot:challenge`: 7 findings, 7 taken; its follow-ups #0-423 and
   #0-424, and a note in #0-204).
4. Here: the pin (of factory#63, `cdc3445`), CLAUDE.md "Conventions", GEN-23 and `/myship`; it closes this item and
   #0-363. Two texts its review found stale in the plugin (the architect's refusal hint, `review-procedure`'s
   `--oneline` read) are fixed in factory#67 (`c361215`, 2026-12-31); its pin is left to the next move of the pin (the
   owner, 2026-12-31: three other sessions' pull requests, #66, #68 and #69, came before it on factory's `main`). A
   third is not fixed yet: `rules/commit-format.md`, `bin/check-commit-message`'s header and the plugin's `README.md`
   say the owner's ship step "is to" run the check, which `/myship` does since this pull request (review round 2 of it,
   docs); factory#71 (`13ca70a`, #0-397) makes them say it does, of `/autopilot:ship`, which replaces `/myship`.

AC10 and AC12 are the owner's, on their own.

AC1. One file of the plugin holds the format; the committing agents, `/myship`, CLAUDE.md "Conventions" and GEN-23
     point to it and do not repeat it.
AC2. `check-commit-message.sh` refuses a code commit with no `Why:` or no point in its list, a subject over 72 characters
     or ending in `(backlog #…)`, and a trailer block with a key it does not know; a technical commit is a subject and its
     trailers. It warns past about 100 words. Its tests hold a one-line `Why:` with no list.
AC3. Struck (the owner, 2026-12-27): it was the same script in CI on a pull request's own commits. The hook and `/myship`
     check a message before its commit exists; found in CI, it needs history rewritten.
AC4. (Done, factory#60.) The committing agents' command lists show the form, and `test-hooks.sh` lets each one's commit
     through, the architect's included, whose cases pass against the shared function.
AC5. (Done, factory#60; #0-363 AC1) In the autopilot's session a `git commit` outside the closed form is refused;
     `test-hooks.sh` has `git commit -anm x`, `git commit --no-veri -m x` and the other spellings of skipping the hooks. Refused too:
     `--no-verify` after a `-m` of several lines; `git add x && git commit …`; `env` or an assignment before `git`;
     `git -c core.hooksPath=/dev/null commit …`. Let through: a message with a line that begins with `--`.
     `guard-protected-bash.sh`'s hint, which names `git commit -F <file>` today, names the closed form.
AC6. (Done, factory#60: FAC-S07; #0-363 AC2) `factory.md` holds a rule naming git configuration that runs a
     repository's content (`core.hooksPath`, `core.fsmonitor`, `include.path`, filter and diff drivers), which a reviewer can cite.
AC7, AC8. Moved to #0-204 (its AC8 and AC9; the owner, 2026-12-27).
AC9. The four technical commits of a run stay, each with its trailers: each records a stage of its own, and AC10 takes
     them out of the list a reader sees.
AC10. A merge commit's title on `main` is its pull request's (`merge_commit_title: PR_TITLE`, a repository setting, the
     owner's), tried on the fixture first, so that `git log --first-parent` reads as a list of changes. No script reads
     today's titles (checked 2026-12-13). Merges stay merge commits: a squash would drop the trailers (#0-204).
AC11. The architect reads, before it plans, the constraints and the rejected ways of the files it will change:
     `git log --grep='^- Constraint:' --grep='^- Rejected:' --format='%h %s%n%b' -- <files>`, which its guard lets through.
AC12. After ten runs, the count of the architect's calls that returned such lines and of the plans that used one is
     recorded; if no plan did, `Constraint:`, `Rejected:` and AC11 are removed.
AC13. (The review of the pin's pull request, 2026-12-30.) A check fails when an allow rule of the session would match a
     command that runs a commit `commit_unsafe` does not see (a shell, a wrapper, `Bash(git *)`): since AC5 the allow
     rules alone hold those (ADR-0075's amendment).

---

### 0-420. `planning.md` still forbids two items that share a file to run at once

**Track:** Factory – ulepszenia
**Type:** docs · **Priority:** Low · **Status:** Done, PR #851 (2026-12-31). Found by `/autopilot:review 6` of #840 (`doc-5b1e`, 2026-12-27).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** factory (`profitbuild/factory`: `plugins/autopilot/rules/planning.md`, `plugins/autopilot/bin/autopilot-backlog`; here: the pin and the pinned copy: owner-only), docs (`.ai/context/migration/plugin.md`)

**Problem.** The owner decided on 2026-12-27 that what keeps two items apart is shared behaviour, not a shared file
(`.ai/context/migration/plugin.md`, "Sessions at once"): 56 of the last 60 pull requests merged by then changed
`BACKLOG.md`. The plugin's `planning.md`, "Touches", still says that two items that share a file should not be worked on
at the same time, so a session that reads it puts work in a row that could run side by side. The same paragraph says
that the plugin's copy is not compared, which is true only of `plugins/autopilot` named as a whole: `autopilot-backlog`
compares a file or a directory in it, and a path with one above or below it (the challenge of #0-358's pin, 2026-12-31).
The header of `autopilot-backlog` says that the owner runs up to two sessions, a number that no longer holds.

**Approach (draft).** Change the text in `profitbuild/factory` and move the pin here. The rule there names no product:
its examples are general (a shared module, a message's contract, a table), not this repository's.

**Acceptance criteria (draft).**
AC1. `planning.md` says that two items do not run at once when they change the same behaviour or one changes what the
     other builds on, even in different files; that sharing a file is fine when the edits are independent; and that the
     one that merges second takes in the base branch, runs its checks again and checks its numbers.
AC2. (Done with #0-358's pin, profitbuild/factory#62.) `planning.md` says that `autopilot-backlog` compares the Touches of
     the queue's rows and warns, and that the warning blocks nothing.
AC3. The header of `autopilot-backlog` names no number of sessions.
AC4. The pin moves here, and the sentence of `.ai/context/migration/plugin.md` that names this item goes.
AC5. `planning.md` says that only the plugin's copy named as a whole is left out of that comparison, and that a file or a
     directory in it is compared, as is a path with one above or below it.

---

### 0-422. `autopilot-backlog` shows "can start" for an item another session works on in its own clone

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Medium · **Status:** Done, PR #851 (2026-12-31). The owner, 2026-12-31: the view said that #0-226 can start while a
session was working on it.
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** — · **Related:** #0-403, #0-420 (the same script's header)
**Touches:** factory (`profitbuild/factory`: `plugins/autopilot/bin/autopilot-backlog`, `plugins/autopilot/scripts/_backlog.sh`, `plugins/autopilot/README.md`, `plugins/autopilot/tests/test-autopilot-backlog.sh`, `plugins/autopilot/tests/fixtures/`, `plugins/autopilot/scripts/next-item.sh`, `dispatcher/src/github/item-lock.mjs`, `CONTRIBUTING.md`; here: the pin and the pinned copy: owner-only), root (`CLAUDE.md`), docs (`docs/ai-factory.md`)

**Problem.** Every session works in a clone of its own (`CLAUDE.md`, "A clone of its own"), and pushes when its change is
reviewed. `autopilot-backlog` finds work in progress in three places: the open pull requests' branches here, the local
branches of the clone it runs in, and the titles of the open pull requests of `profitbuild/factory`. So an item is "can
start" from the first edit until its pull request, which is most of the work. Its last lines say that it does not see
work not pushed in another clone, but the row itself says "can start". On 2026-12-31, of five items in progress in the
clones beside this one it saw two:

| Clone | Branch | Item | The view |
|---|---|---|---|
| `factory-0-226` | `fix/autopilot-scope-record` | #0-226 | can start (wrong) |
| `factory-0-397` | `feat/autopilot-ship` | #0-397 | can start (wrong) |
| `factory-0-236` | `feat/autopilot-state-in-git-dir` | #0-236 | can start (wrong; with 5 groups shown) |
| `factory-0-396` | `feat/autopilot-commit-format` | #0-396 | in progress, by factory#63's title |
| `factory-0-336` | `feat/autopilot-ntfy-topic-file` | #0-336 | in progress, by factory#65's title |

None of the five branches names its item; every directory does. A second gap opened the same day: when factory#65 merged,
#0-336 was "can start" again, though its pin was still being prepared here, in a clone.

**Options.**
- **A. The view reads the clones beside this one** (recommended). The work shows from the moment its branch exists, with
  no push, no CI run and no step a session must remember. It sees one machine only, where all the sessions are today.
- **B. A draft pull request when the work starts** (the owner's first idea). Seen from everywhere, and the view reads its
  title already, several items included. It needs an empty commit, starts CI, leaves drafts of abandoned work, and
  goes against the owner's rule that a pull request opens after the review, with `/myship`.
- **C. The branch pushed when the work starts.** Seen from everywhere and without a pull request, but a session has to
  remember it, and the view has to read the branches of both repositories.

**Approach (draft, A).** For each directory beside the clone's root that is a clone of this product's repository or of the
one `.factory/plugin.pin` names, and that is not on its base branch, the items its branch names are in progress, with the
clone's name as the note; the directory counts only when the branch names none, since a directory is reused
(`incident-platform-0-415pin` was on `ci/0-336-ntfy-topic-file`). One rule goes with it: a branch names every item it
works on, right after its prefix (`fix/0-226-0-228-scope-record`), since a directory often names only the first. The autopilot's lock never
looks at a clone, so a leftover one never holds it back. But what a branch names is one rule (`LOCKED_BY_JQ`), the
view's, `next-item.sh`'s and the dispatcher's: with a rule of the view's own, the autopilot could start the item a branch
names second, which the view shows in progress (the review of factory#66, round 1; the owner, 2026-12-31).

Known limits, to say in the script's header: a clone left on the branch of an item that is still Open (one pull request
of several merged) shows it in progress until the clone is moved to its base branch; work on another machine is not seen.

**Acceptance criteria (draft).**
AC1. An item named by the branch of a clone beside this one, or by its directory when the branch names none, of this
     repository or of the plugin's, is in progress, and the row names the clone. A clone on its base branch, or of another repository, says nothing.
AC2. An item in `BACKLOG-DONE.md` stays done, whatever clone names it.
AC3. A branch that names several items (`fix/0-226-0-228-scope-record`) marks each of them; #0-4 is never #0-40 (cases as
     `item-pr-titles.tsv`'s).
AC4. The view still writes nothing, and runs nothing that another clone's configuration names (its hooks, its
     `core.fsmonitor`): it reads that clone's branch and the address of its origin only.
AC5. A clone it cannot read is named in the output, and does not stop the view.
AC6. The legend, the script's header and `docs/ai-factory.md` say what is read and what is still not seen.
AC7. `CLAUDE.md` "Branch first" and factory's `CONTRIBUTING.md` say that a branch names every item it works on.
AC8. `test-autopilot-backlog.sh` covers AC1 to AC5 on clones it makes; `next-item.sh`'s choice does not
     change with a clone beside it, and neither it nor the dispatcher takes an item that a branch names second
     (`item-lock-branches.tsv`, which both sides' tests read).
AC9. The pin moves here.

---

### 0-236. The factory's runtime state lives in the working tree the agents' git commands act on

**Track:** Factory – ulepszenia
**Type:** security · **Priority:** Medium · **Status:** Done, PR #853 (2026-12-31); was Open (unblocked by the owner, 2026-12-13: the plugin's path is the target since ADR-0070, as for #0-210); was Blocked — superseded by migration stage 4, ADR-0055, 2026-11-13. From review round 2 of #0-235 (owner, 2026-11-13).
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

**Decided (the owner, 2026-12-31, its `/autopilot:research` with #0-353, package 10).** The state goes to git's own
directory, `git rev-parse --git-path autopilot` (`.git/autopilot/` in a plain clone), not to a directory outside the
repository behind a variable: git never tracks, stages or removes it, a path into it is under the protected entry
`.git/` the guards and denies already hold, and it needs no variable, no devcontainer change and works in every clone
of its own and on the owner's Mac. Measured that day (git 2.54): after #0-372 refused #0-235's forms, an emptied
`.gitignore`, `git add .`, a commit and `git switch main` still removed the lock and `state.json` from the tree; and
`git mv -f x .git/autopilot/LOCK` writes the lock (exit 0), which `git_path_unsafe` refuses as a path under `.git/`.
The gate's artifacts and logs stay in `.ai/runs/` (they are the branch's build's output, read as such, #0-116).
git's `add`, `rm`, `mv` are `SAFE_PREFIXES` again; `git switch main` stays exempt for #0-391 alone; a FAC-S03
sentence names state a gate trusts (this item's "Also" rule gap). Done in profitbuild/factory#68 (merged 2026-12-31 as
64b2d8b, two review rounds: run-tests.sh's working-tree refusal still read `.ai/runs/`, arc-3b71; the old places are
refused by the preflight, arc-9c24; the state directory must be the clone's own, security).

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

### 0-353. The record that the plugin's hooks are live is not tied to one call

**Track:** Factory – migracja kompromisowa
**Type:** ci · **Priority:** Low · **Status:** Done, PR #853 (2026-12-31). From review round 2 of #0-346 (2026-12-04, security and architecture, non-blocking).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** #0-346 · **Follow-up of:** #0-346
**Touches:** factory (`plugins/autopilot/hooks/` (plugin-probe.sh, factory-ops-bash.sh, test-hooks.sh), `plugins/autopilot/scripts/` (_common.sh, plugin-live.sh, preflight.sh), `plugins/autopilot/tests/test-preflight.sh`: owner-only)

**Problem.** `.ai/runs/plugin-hooks-live` holds only a time, and two hooks write it: `plugin-probe.sh` for
`plugin-live.sh` and `factory-ops-bash.sh` for the preflight (ARC-02). Hooks run in parallel, so the probe can write it
for a call another guard refuses; the record then reads as live for up to 60 s (`plugin-live.sh`) or 120 s (the
preflight), and a session without the plugin's hooks started in that window would pass. It needs a session with live
hooks followed within two minutes by one without, so it is hardening, not an open path: since #0-346 the record is a
protected runtime path and a time from the future is refused.

**Decided (the owner, 2026-12-31, with #0-236 in package 10).** AC1's binding is the session, not the call: the record
holds the hook input's `session_id`, and `plugin_hooks_live` accepts it only when it equals the script's
`CLAUDE_CODE_SESSION_ID`. The window this item names is a second session's; the same session's record after a call
another guard refused still proves its hooks are loaded, which is all it proves. A script cannot know its
`tool_use_id`, and a nonce in the command would break the exact `allowed-tools` entry of `plugin-live.sh`. Measured on
Claude Code 2.1.358: the Bash of the main session and of an Agent-tool subagent sees the hook's `session_id`; an agent
a Workflow spawns (the preflight's factory-ops) is shown by the first run after the pin, failing closed if not. One
writer (`record_hooks_live`, `_lib.sh`) for both hooks (AC2). Done in profitbuild/factory#68.

**Acceptance criteria (draft).**
AC1. The record names the call it was written for (the hook's `tool_use_id`, or a nonce the script passes and the hook
     sees), and `plugin_hooks_live` accepts it only for that call; a record of another call is not live.
AC2. One hook writes it, for both scripts, or the ADR-0041 amendment says why two do.
AC3. `test-hooks.sh` and `test-preflight.sh` cover a record of another call and a record from the window above.

---

### 0-383. Items of some size reach the autopilot without an architectural direction the owner saw

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Medium · **Status:** Done, PR #855 (2026-12-31). The owner's question during `/ready #0-379` (2026-12-07).
**Autopilot:** human-only · **Depends on:** —
**Touches:** factory (`plugins/autopilot/agents/ready-checker.md`, `plugins/autopilot/rules/ready.md`,
`plugins/autopilot/agents/architect.md`, `plugins/autopilot/skills/ready/SKILL.md`, `.factory/plugin.pin`: owner-only), root
(`.ai/work/_template/progress.md`), docs (`docs/ai-factory.md`)

**Problem.** The design of an item is decided by `autopilot:architect`, inside the unattended run: it reads the item,
`.ai/context/architecture.md`, the ADRs and README "Design Decisions", works through CLAUDE.md "Working style" steps
1-5 and plans; the owner sees the direction it chose only in the PR, after the implementation. For an item of
`Complexity: medium` or `high`, a direction that misses the owner's intent costs a whole run. And the plugin knows where
this product keeps its architectural principles only from this product's text: a second product (step 6, #0-350), a
monolith say, needs one named place for its own style, or the architect may plan the microservice way.

**Found by the analysis (`/autopilot:research`, 2026-12-31).** Of the 17 items that were `ready`, 14 had an Approach
paragraph, but nothing told the architect to follow it, and `/autopilot:ready` did not update it: #0-73 was ready with
an approach the owner had just refused, the refusal only in its `**Ready check.**`, and #0-361 with one still "to
decide". No autopilot pull request was found that went a way the owner did not want: this is a safeguard for larger
items, not the repair of a frequent failure.

**Approach (decided by the owner, 2026-12-31, option B of the analysis).** No new agent, stage or script. One paragraph,
`**Approach (decided).**`, in every ready item, whatever its Complexity (the audit of 2026-12-08 found two items wrongly
rated `low`; one sentence is enough for a local edit): the ready-checker drafts it from the code, the ADRs and the
product's architectural principles, the owner confirms it at `/autopilot:ready`, which writes it in place of the old
one, and the architect plans it. An approach that cannot hold stops the item at the plan, before any code: the architect
does not change the owner's decision. Not taken: a script that refuses a ready item without the paragraph (it would see
that the text is there, not that it is right; to add when an item slips through), and a run that waits for the owner to
approve its plan (the run could not go on without the owner).

**Acceptance criteria.**
AC1. `ready.md` point 2 and the ready-checker's definition ask for the decided approach of every ready item; an item whose
approach is still to decide, or whose text elsewhere contradicts it, is not ready.
AC2. `/autopilot:ready` asks the owner to confirm the approach and writes it in place of the item's old one.
AC3. The architect's definition says the decided approach is planned, that the code, an ADR, a criterion or a review rule
contradicting it stops the item, and that what else speaks against it goes into the plan line of `progress.md`.
AC4. The ready-checker and the architect read the product's architectural principles, as the plugin's README (point 6)
says they do.

**Seen in the pipeline audit of 2026-12-08** (`.ai/audit/2026-12-08-pipeline.md`): the ready stage again introduced most
cases (3 of 4), which meets #0-121's trigger for a ready-stage analyst; this item is the owner's answer instead
(R-2026-12-08-pipeline-01, owner note). The analysis read the three: a Touches line's form, a wrong inventory and a
criterion checked by hand. A decided approach would have caught none of them.

---

### 0-226. A resumed run records no scope

**Track:** Factory – bug naprawa
**Type:** ci · **Priority:** Low · **Status:** Done, PR #858 (2026-12-31) (unblocked: the plugin's path is the target since ADR-0070, as for #0-210; pipeline audit 2026-12-08, PR #767 / #761 / #753, R-2026-12-08-pipeline-01); was Blocked — superseded by migration stage 4, ADR-0055, 2026-11-13. Split from #0-195's second case (owner, 2026-11-12).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** factory (plugins/autopilot/workflows/backlog-autopilot.js, possibly plugins/autopilot/scripts/next-item.sh, plugins/autopilot/tests/test-autopilot-workflow.mjs), root (BACKLOG.md)

**Problem.** A run started with `branch` (resume) skips `next-item.sh` and the plan, so `record.scope =
scopeOf(next?.modules, plannedModules, lastPaths?.areas)` (`backlog-autopilot.js`) gets no Touches and no plan: PR #576
said "Scope: not-measured — Touches none · plan none" though #0-192 has a Touches line. The audits then miss the item's
predicted reach. `next-item.sh <base> <item>` cannot simply be asked on resume: its own draft PR is a lock, so it
answers "in progress or blocked".

**Decided** (the owner, 2026-12-27 and 2026-12-31). `resume-item.sh` reads the item from the base commit with
`backlog_json`; `next-item.sh` is not asked, its lock would refuse the item's own draft PR. The architect's plan is not
rebuilt from `progress.md`, an agent's free text: the cost is that a resumed run cannot show that the plan was off.
Scope stays a measurement, never a gate.

**Acceptance criteria.**
AC1. A resumed run measures its scope against the item's Touches as the base commit holds them (a test of the workflow).
AC2. A Touches that is missing, unreadable or names an unknown module gives `modules: null` with the reason; the run goes
     on and records `not-measured` (a test with a line of #0-361's kind, as in PR #761).
AC3. The pull request of a resumed run says that the plan was skipped, and `Picked:` says it was resumed.
AC4. A run BLOCKED after a test gate that passed records the scope measured so far; one BLOCKED earlier records
     `not-measured` with the Touches and the plan known by then.
AC5. On a resume, risk and complexity count as low only when both the item on the base commit and the picker say so. An
     item that cannot be read there, or is not `Autopilot: ready` there, counts as high risk: the run goes on and the
     owner merges (SF-2026-05 of the factory's `docs/security-findings.md`).

---

### 0-228. A BLOCKED draft writes "Scope: not measured." and the audit reads `scope:not`

**Track:** Factory – bug naprawa
**Type:** ci · **Priority:** Low · **Status:** Done, PR #858 (2026-12-31) (unblocked: the plugin's path is the target since ADR-0070, as for #0-210; pipeline audit 2026-12-08, PR #767 / #761 / #753, R-2026-12-08-pipeline-01); was Blocked — superseded by migration stage 4, ADR-0055, 2026-11-13. Found while implementing #0-220 (2026-11-12), on PR #581.
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** ci (plugins/autopilot/scripts/audit-data.sh, plugins/autopilot/tests/test-audit-data.sh), factory (plugins/autopilot/agents/shipper.md, plugins/autopilot/skills/ship-record/SKILL.md)

**Problem.** The draft PR of an item BLOCKED before any scope was measured says `Scope: not measured.` in prose (#581),
where `ship-record` writes the category, `not-measured`. `audit-data.sh` reads `Scope: ([a-z-]+)`, so it takes `not`,
which is no clean category, and the case carries the signal `scope:not`: noise for the analyst, and a case for a run
that may have no other signal.

**Approach (decided by the owner, 2026-12-27).** The workflow's record always holds a category, `not-measured` until a test
gate passes, so the shipper has one to copy; `ship-record`/`shipper.md` say it is copied, never described; and
`audit-data.sh` gives a scope that is no known category its own signal (`scope:unreadable`) instead of a fragment of a
word. One pull request with #0-226 (factory#70): the cause is one.

**Acceptance criteria.**
AC1. A BLOCKED draft with no measured scope records `Scope: not-measured`.
AC2. `test-audit-data.sh` shows a PR body with `Scope: not measured.` and one with an unknown category: neither yields
`scope:not` or a category the scope table (`audit.md`) does not name.

### 0-257. An agent takes a handoff from an earlier run as fact

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Medium · **Status:** Done, PR #863 (2026-12-31). Source: the owner's analysis of tstack (github.com/t3dotgg/tstack, 2026-11-16, "Zapożyczenia z tstack"), change 8 (the `takeover` rule); observed on
2026-11-16.
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** —
**Touches:** root (CLAUDE.md: owner-only), docs (.ai/README.md, .ai/work/_template/progress.md)

**Problem.** On 2026-11-16 the session in the build VM twice repeated `.ai/work/0-58/progress.md` and `handoff.md`
of run 20261114-155647 as the current state ("it stopped at the review stage", "the new run needs a sandbox that
can pull postgres:16-alpine"), although #0-247 had fixed the pulls and run 20261115-170407 had stopped at the gate,
and told the owner to resolve a cause that no longer existed. An agent of a resumed run reads the same files.

**Approach (decided, the owner, 2026-12-31).** One sentence in `CLAUDE.md`, which the owner's sessions and the agents
both read: what an earlier run wrote is checked before it is reported as the current state or built on. The rule was
first planned for the implementer, the architect and the shipper, but the one who was wrong was a session. No architect
runs on a resume, and a fresh start makes its notes anew (`start-item.sh`). When #0-58 was resumed (PR #639), three
reviewers and acceptance named its notes stale and the PR's summary was right. Not chosen: a line `resume-item.sh` would
add to the notes (one more commit and code on every resume); to look at again if a stale note misleads once more.

AC1. `CLAUDE.md` holds the rule, among what matters in any session.
AC2. The template of `progress.md` and the file contract in `.ai/README.md` say what a resume reads of it: that it
exists, not its `NEXT:` line, which no code reads.

---

### 0-397. The owner's research and ship skills live in one product

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Medium · **Status:** Done, PR #861 (2026-12-31); was Open. The owner, 2026-12-12: both in the factory. It reverses #0-347
step 4b.2, which left `myship` and `research` in the product as the owner's own (`.ai/context/migration/plugin.md`).
`research` is done (2026-12-13, factory PR #38 and the pull request that moves the pin here: AC1, AC4, AC5 and AC6 for
it, and AC8). `ship` is done too (factory PR #71, `13ca70a`, and the pull request that moves the pin here: AC2 to AC6,
AC9 and AC10), and AC7 closed the item the same day.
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

**Decided for `ship` (the owner, 2026-12-30, after `/autopilot:research`).** The order is commit, gate, push: the secret
scan reads commits, so a gate before the commit passes over a secret in an uncommitted file (measured with a fake one).
No `allowed-tools`: on 2.1.358 `Bash(git commit -m *)` ran `--no-verify` unasked, and an allow rule cannot express
#0-396's closed form. AC2, AC3 and AC4 below say so since then. `profitbuild/factory` itself is out of scope: it has no
`.factory/autopilot.json`, and its CI is its gate.
**From the three review rounds of factory PR #71:** `ship` asks before the gate runs when the base is not origin's
default branch, a commit is another's, or the branch changes `.factory/`, `plugins/` or the scan script (so on every move
of the pin). Left open, knowingly: that look does not name `ci.yml`, whose scanner version the scan reads; a version that
is not the installed one makes the scan fail, and then nothing is pushed.

**Acceptance criteria (draft), one pull request of the plugin per skill.**
AC1. `/autopilot:research` keeps the five steps and stays analysis only. What the product is, and what it decided and
     rejected, it reads where the product's `CLAUDE.md` says (the architecture, the ADRs); it names no year. It asks who
     uses the result. Its recommendation rests on current sources, the official documentation among them; a source it
     cannot reach is replaced by another it may use, never by getting past a refusal, and a part left without one is said
     at the top of the reply. A claim a test can settle is settled by one, outside the product.
AC2. `/autopilot:ship` (the plugin's namespace keeps it apart from Claude Code's own `/ship`) does what `myship` does,
     and stays the one step that commits, pushes and opens the pull request, only when the owner types it. Its test
     step is the plugin's gate (`scripts/run-tests.sh --working-tree`), which the profile already gives its build and
     the affected modules, not a build command in the skill. The gate runs after the commit, on the clean tree, and
     before the push; a failing test, a secret or a scan that did not run pushes nothing.
AC3. It reads the base branch from `.factory/autopilot.json`, a branch's prefix from the product's `CLAUDE.md`
     (`branchPrefixes` is the autopilot's), and the commit's form from #0-396's file. It also ships a
     branch whose change is already committed (PR #802 was one).
AC4. Neither pre-approves a git command with a wildcard that can carry `--output`, `--ext-diff` or `--textconv`
     (#0-167's gap, which would otherwise reach every product); `research` pre-approves `WebSearch` alone: not `WebFetch`,
     which with the pages it reads would open a way out for a secret (the security review of factory PR #38), nor
     `Read`, which then reads outside the repository unasked. `ship` pre-approves
     nothing, not even the commit. #0-167 and README
     "Infrastructure Hardening" then say what is left of it.
AC5. Both have `disable-model-invocation: true`, and the plugin's neutrality check passes on them (on 2026-12-13 it refused
     both texts as they were).
AC6. The plugin's skills name `/autopilot:ship` as the ship step, unless a product's `CLAUDE.md` names its own. Here
     `.claude/skills/research/` and `myship/` are removed in the pull request that moves the pin, with every reference
     to the old names (CLAUDE.md, `.ai/README.md`, docs/ai-factory.md, the checks and their tests).
AC7. Each is used once here and once in the fixture, recorded. Done:
     - `/autopilot:research`: here on 2026-12-30, on this item (its decisions are above); in the fixture on 2026-12-31, on
       the limits of `POST /quotes`.
     - `/autopilot:ship`: here on 2026-12-31, the pin's own PR #861, where `main` had moved after the commit and was merged
       in before the push; in the fixture the same day, its PR #3 (merged as `9bc23fb3`), which moves its pin from
       `c599f13b` of this repository to `13ca70a` of `profitbuild/factory`.
     - Not shown by either use: a ship whose gate builds a module, or one that closes a backlog item. Neither change
       touched Java, and neither finished an item.
AC8. (done) `check-hook-entries.rb`, which already parses every skill and command, refuses `WebFetch` in their
     `allowed-tools`, the plugin's and the product's, with its tests: no check read it, so the grant the review of
     factory PR #38 refused had passed them all, `/research`'s too.
AC9. `ship`'s pull request of the plugin also makes exact what `research` says of its one entry: each "must open
     nothing", but a `WebSearch` sends its query out unasked (factory PR #38, round 2, security, non-blocking).
AC10. The same pull request quotes the authors' check of `/autopilot:challenge`, in the skill's text and in its
     `allowed-tools`: `git log … --format=%ae %ce` is two arguments to a shell, so as written it always fails, and the
     skill then stops or is run by another command than the one it allows (met on 2026-12-13).

### 0-398. A resumed branch is compared with the base on `plugins/` alone

**Track:** Factory – migracja kompromisowa
**Type:** security · **Priority:** Low · **Status:** Done, PR #865 (2026-12-31). From the independent review of #0-391 (2026-12-12, finding 2).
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

**Decided (the owner, 2026-12-31, its `/autopilot:research` with #0-359, package 13).** Measured first (AC1), on the
pinned Claude Code 2.1.328 and the host's 2.1.358: a session reads its `--settings` file once (after `git switch` a
rule the branch's file adds was denied; a session started on the branch ran it; ADR-0052 amended). By Claude Code's
docs, not measured: each subagent reads `CLAUDE.md` as it starts, and `.claude/skills/` applies live. So
`resume-item.sh` refuses a branch whose `.ai/rules/`, `.claude/` or `CLAUDE.md` outside its `agent-editable` blocks
differs from the base (AC2, AC3), read by one function, `claude_md_outside_blocks_differ` (`_common.sh`, which
`changed-paths.sh` uses too); not `.ai/plan/`. AC2's twin is changed on purpose in its comment only:
`factory_scripts_intact` keeps `plugins/` alone, since no agent changes the others during a run (the path gate) and
comparing them would cost every factory script's call. Done in profitbuild/factory#74 (merged 2026-12-31 as 1f2130d,
one review round, all approved).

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

### 0-359. The profile's hook list is read from the working tree at every call, with no integrity check

**Track:** Factory – migracja kompromisowa
**Type:** security · **Priority:** Low · **Status:** Done, PR #865 (2026-12-31). From review rounds 1 and 2 of #0-346 step 4a.2b (security, FAC-S03; the owner, 2026-12-04: to the backlog).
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

**Decided (the owner, 2026-12-31, with #0-398 in package 13): option C, closed with no code.** Every hook of the plugin,
not only `profile-hook.sh` and its `profile.json`, runs from the working tree at each call, so the item is one case of
"who can write `plugins/` can switch off any guard". The only known writer is code run through `./mvnw` (#0-116), and
it can rewrite the hook that would check, so a check in the tree guards only against an accident nothing can cause:
no agent writes `plugins/` (its denies, the guards, the protected entry). What bounds it: the gate stops a build that
changed the tree, and `factory_scripts_intact` refuses the next factory script once `plugins/` differs from the base, so
the run stops BLOCKED and nothing of it ships. Option A was measured at about 28 ms a call and not taken. #0-116's
isolation is the fix.

**Acceptance criteria (draft).**
AC1. In the autopilot's session, a `profile.json` or a profile hook changed in the working tree after the run's base
     refuses the call (or the approach chosen records why it need not), with a case in `test-hooks.sh`.
AC2. The owner's session is unchanged: it runs the working tree's plugin, as for every hook.

### 0-373. `factory.md` has no rule for an agent's instruction in an agent-editable file, or a hook's copy of a configured value

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Medium · **Status:** Done, PR #872 (2026-12-31). From the rule gaps of review rounds 1 and 2 of #0-348 step 4c.1
(2026-12-05, security and architecture).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** — · **Follow-up of:** #0-348
**Touches:** factory (`plugins/autopilot/rules/review/factory.md`, `plugins/autopilot/scripts/preflight.sh`,
`plugins/autopilot/schemas/autopilot.schema.json`, `plugins/autopilot/tests/test-preflight.sh`, `plugins/autopilot/README.md`,
`.factory/plugin.pin`, `.github/scripts/check-autopilot-config.sh`, `.github/scripts/test-check-autopilot-config.sh`: owner-only),
docs (`README.md`, `.ai/decisions/`)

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

**Found by the analysis (`/autopilot:research`, 2026-12-31).** The draft had seven criteria. The labels of the problem's
second case are read from the configuration already (`gh_labels_load`), and the two hand copies of `factory`'s scripts
name their originals. A rule that no check backs carries no label (`_common.md`): "Backed by" names a check, never
review. The core's rules name no product, so what is this product's alone (its devcontainer's check) is code here, not
a rule there. `/autopilot:challenge` covers part of the first and the last criterion, when the owner runs it.

**Decided (the owner, 2026-12-31, option B of the analysis).** Three new rules, one extended, and the two checks the rules
would otherwise only ask for. Not taken: a rule for each criterion of the draft (three are cases of FAC-A01 or held
already), and the two rules of the title alone (they leave out the empty answer, which came back most often: #0-330,
#0-407, #0-408). `factory`'s part is profitbuild/factory#73.

**Acceptance criteria.**
AC1. FAC-S08: an instruction that limits an agent lives where that agent cannot write, never only in an `agent-editable`
     block, which holds the forms of commands, and paths. It is read when a limit moves out of an Owner-only file:
     `CLAUDE.md` is not on that list, so a line already in the block, weakened there, does not bring `factory.md` in.
AC2. FAC-A01 also covers a value the configuration names (read from it, or compared by a check) and a script made after
     another one (compared, or for such a script alone its header names the original); `test-preflight.sh` puts the same
     names to the three patterns of a branch name (the validator's, the schema's, the workflow's).
AC3. FAC-S09: a new app, token, key or bypass actor has the least power, and README "Infrastructure Hardening" says where
     its key lies and what it reaches.
AC4. FAC-A07: an empty answer is not a pass until the same read has shown that it sees what it looks for; and the
     preflight takes "no CI run of the base branch" for an answer only when the workflow shows a run of some branch.
AC5. `check-autopilot-config.sh` reads every key of `devcontainer.json` as an allow list (its rule 7), and refuses a
     `LABEL` in its Dockerfile, with a failing case for each refusal in its test; what it does not judge is in its header.
AC6. This product's pin of the plugin is at factory#73's merge or later, and README's known gap of the preflight's empty
     CI answer goes with it.

### 0-204. A run's record keeps no run id, no agent calls and no stage of each commit

**Track:** Factory – pomiary i audyt
**Type:** ci · **Priority:** Low · **Status:** Done, PR #873 (2027-01-01) (both parts, see "Results" at the end; built on the plugin's path since 2026-12-13, see "On the plugin's path" below; was migration stage 4's, ADR-0055); Owner, 2026-11-03 (what the factory keeps of a run, for the audits).
**Autopilot:** human-only · **Risk:** low · **Complexity:** medium · **Depends on:** —
**Touches:** factory (plugins/autopilot/workflows/backlog-autopilot.js, plugins/autopilot/scripts/ (state.sh, audit-data.sh, run-summary.sh moved there), plugins/autopilot/agents/shipper.md, plugins/autopilot/skills/ship-record/SKILL.md, plugins/autopilot/rules/audit.md, scripts/factory-admin/ (run-summary.sh, seed-scan.sh), .github/scripts/test-run-summary.sh, .github/workflows/factory-guards.yml: owner-only), docs (docs/ai-factory.md, .ai/decisions/0077-a-run-leaves-its-cost-in-its-clone.md)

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

**Acceptance criteria (draft; AC1, AC2, AC4, AC8 and AC9 as decided on 2026-12-31, at the end).**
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

**From #0-396 (the owner, 2026-12-27): who wrote a commit.** `Factory-Run` and `Factory-Agent` (#0-212, for two weeks
#0-396's AC7 and AC8) are decided here: nothing reads them today, and this item records the run, its agent calls and each
commit's stage. To settle first: whether the record alone is enough (AC1's rows name the commits a call added). If it is,
AC8 and AC9 are struck and #0-212 closes with this item. Since #0-396 every commit of a run names its item in a
`Backlog: #0-N` trailer, and `check-commit-message` checks only its form: the record decides whether a trailer that names
another item than the run's is refused (the review of factory#63, round 5).
AC8. (#0-212 AC1) Every commit a run writes carries `Factory-Run` and `Factory-Agent`; one whose `Factory-Agent` is not
     the call's `agent_type`, or whose `Factory-Run` is not the run in the lock, is refused; `test-hooks.sh` shows both
     refusals and an allowed commit for each committing agent. `start-item.sh` writes its own commit, out of reach of
     the hook: what its `Factory-Agent` says is decided here.
AC9. (#0-212 AC2) CI fails a pull request from the bot's account with a commit that lacks either trailer.

**Decided (the owner, 2026-12-31, after `/autopilot:research 0-204`; ADR-0077).**
- **Where the trace is:** in the clone, `traces/<run id>.json` in git's own directory beside `state.json`, not in the pull
  request. The body is written before the run ends, so it would lack the shipper's own cost, and an agent would copy the
  numbers. So AC1 and AC4 read: the trace holds, per agent call, the agent, stage, round, model, tokens by kind, time and
  commits, and the run's totals. AC2 reads: the history entry carries the run id; the trace holds the calls, so no count
  is kept beside it.
- **AC8 and AC9 are struck, and #0-212 closes with this item:** the record is enough. A commit belongs to the call whose
  time holds it (125 of 125 commits of 27 past runs), and nothing reads the trailers.
- **A `Backlog:` trailer that names another item than the run's** (left to this item by #0-396) is not refused: the history
  entry links the run to its item whatever the trailer says.
- **`seed-scan.sh` stays here**, with the benchmark it serves; its header names `run-summary.sh`, the other reader of the same format.
- **The past runs:** the summaries of 43 of them are kept in the owner's archive on the Mac, outside the repository.

**Results.**
- **Part 1, done** (profitbuild/factory#72, pinned here): AC1, AC2, AC4, AC5 and AC7, with the plugin's tests
  (`test-run-trace.sh`, which also tests the record in `state.sh`, and `test-run-summary.sh`). AC3 was done by #0-396.
- **Part 2, done** (profitbuild/factory#75, pinned with factory#80): AC6. `audit-costs.sh` joins the history with the traces,
  `audit-data.sh` gives it to the analysts as `costs`, and `rules/audit.md` "Costs" says how to read it. "The previous
  audit's" became the period of the same length before the audited one, counted from the same traces, so no earlier
  audit's data has to be kept.
- **Not yet seen in a run:** an agent of a workflow with `CLAUDE_CODE_SESSION_ID`. The code expects it: the preflight,
  which such an agent runs, refuses the run without it (`plugin_hooks_live`, #0-353). Without it a trace says `no session id`.
  The owner closes the item on that (2026-12-31), without waiting for a run.

### 0-212. A factory commit does not say which run and which agent wrote it

**Type:** ci · **Priority:** Low · **Status:** Done, PR #873 (2027-01-01): not built, superseded by #0-204 (2026-12-27; since 2026-12-31 its trace answers the question and the trailers are not built, ADR-0077: closes with it; by #0-396 from 2026-12-13 until then); was Open (reopened for the interim path by ADR-0066, 2026-11-30: row 12 of `.ai/context/migration/interim.md`, done on the old path meanwhile; was carried out by migration stage 4, ADR-0055); Split from #0-203 (owner, 2026-11-03; split 2026-11-07, when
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

### 0-374. The review panel does not try to get past a new check, nor compare a moved rule with its source

**Track:** Factory – migracja kompromisowa
**Type:** ci · **Priority:** Medium · **Status:** Done, PR #873 (2027-01-01). From #0-348 step 4c.1 (2026-12-05): two rounds of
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

**Decided (the owner, 2026-12-31): two rules and a limit, not all of the draft** (profitbuild/factory#77). Judged after
#0-377's first uses, as planned: 33 challenges with 172 findings, 163 of them taken (counted 2026-12-31 from the
`challenge <id>, <N> findings, <M> taken` lines in the pull requests of both repositories). So the independent review
stays the one that runs a check, and the rules cover what the panel can read.
- AC1 and the fourth case: `FAC-A09` in `factory.md`, a check, or a parser that a gate decides on, is as tight as it says.
- AC2 and the third case: `FAC-A08`, a moved rule keeps its meaning and its readers; a pull request of `factory` holds the
  search for the old path in its description.
- AC3 dropped: the brief of `/autopilot:challenge` already asks for the search in other spellings, and its reviewer can
  run the check.
- AC4 dropped: the defective version of round 1 was never committed, so there is nothing to replay.
- AC5: `FAC-S01` names a subagent a skill starts in the owner's session, and the brief limits what it reads (ADR-0076,
  amended).
Not tested: that reviewers apply the two rules, which they read from this repository's `main` only after the pin.

### 0-426. `autopilot-backlog` skips a clone whose address differs in letter case, and prints a directory's name as it is

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Low · **Status:** Done, PR #873 (2027-01-01). From `/autopilot:review 1267` of #0-422's pin (2026-12-31, round 1:
security SEC-21, architecture ARC-02; the owner: to the backlog).
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** — · **Related:** #0-422 (the clones the view reads), #0-403, #0-425 (package 6b of the queue: one factory pull request and one pin for both)
**Touches:** factory (`profitbuild/factory`: `plugins/autopilot/bin/autopilot-backlog`, `plugins/autopilot/tests/test-autopilot-backlog.sh`; here: the pin and the pinned copy: owner-only)

**Problem.** Three small faults of how the view reads the clones beside it:
- `repository()` compares `<owner>/<name>` with its letter case, and GitHub does not: a clone whose origin is
  `github.com/Profitbuild/Factory` is skipped without a word, and its item reads "can start".
- The same script reads a GitHub address in two ways: the pin's `PLUGIN_SOURCE` by a pattern of its own (https only), a
  clone's origin by `repository()` (https with a credential, ssh). If they drift, one repository is known to one of them.
- A clone's directory name and a branch's are printed as they are, and could write terminal codes into the owner's
  output. A directory's name can hold any control character; only who can write beside the clone chooses it. In a
  branch's name git refuses the ASCII ones and lets others through, U+009B among them.

AC1. An origin that differs from this repository's or the plugin's only in letter case is the same repository.
AC2. The pin's address and a clone's origin are read by one function; a pin that names no GitHub repository still says
     that the plugin's pull requests are not read.
AC3. A directory's name and a branch's reach the output, in the notes and in the "Not read" line, as printable ASCII only,
     any other character as `?`. (Widened from a directory's control characters; the owner, 2026-12-31: git lets a branch's
     name hold U+009B, which some terminals take as the start of a code.)
AC4. `test-autopilot-backlog.sh` has a case for each, and the pin moves here.

### 0-167. No hook of the owner's session refuses git's writing options

**Track:** Factory – ulepszenia
**Type:** security · **Priority:** Medium · **Status:** Done, PR #881 (2027-01-01); was Open (unblocked by the owner, 2026-12-13: the plugin's path is the target since ADR-0070, as for #0-210); was Blocked — superseded by migration stage 6a, ADR-0055, 2026-11-13 — moved out of #0-165 (2026-10-25), whose round-1
review found the first version of the hook passable
**Autopilot:** human-only · **Risk:** high · **Complexity:** medium · **Depends on:** #0-165
**Touches:** factory (plugins/autopilot/hooks/ (a session-level Bash guard, `_lib.sh`), plugins/autopilot/hooks/readonly-bash.sh,
plugins/autopilot/hooks/guard-protected-bash.sh, plugins/autopilot/hooks/guard-factory-scripts.sh, scripts/factory/local-review.sh,
plugins/autopilot/hooks/test-hooks.sh, .claude/settings.json, .claude/settings.autopilot.json,
plugins/autopilot/checks/check-hook-entries.rb, plugins/autopilot/checks/test-hook-entries.sh),
.ai/rules/review/factory.md (owner, FAC-S03), .ai/decisions/, docs (README.md "Infrastructure Hardening",
.ai/context/security.md, docs/ai-factory.md)

**Problem.** `git diff`, `git show` and `git log` take `--output=<file>` (writes anywhere) and `--ext-diff`/
`--textconv` (run a program git's configuration names). In autopilot sessions too (#0-131, review round 3): `Bash(git log *)` and its
siblings are allowed there, and since #0-131 `guard-protected-bash.sh` refuses those options only in their plain
form, so a spliced form could still write `.ai/runs/LOCK`, the run's branch the push guard trusts. `/myship` pre-approved `git diff *` (and `/research`, with
`git log *` and `git show *`), both until #0-397: text the session read (a diff, a backlog item, a web page) could steer
it into such a command, which then ran without a prompt. Since #0-397 no skill pre-approves one, so Claude Code asks for
it (measured on 2.1.346, default mode); the owner's session still has no Bash hook that refuses it. #0-165 removed the
wildcards from `/review` and `/accept` only. `readonly-bash.sh` refuses the options for the reviewers by matching
the raw text, which quoting inside a word or a line continuation can split.

**What round 1 of #0-165 found in the first version** (a word split as bash splits it, then compared): an option
spliced with empty quotes or a backslash, a backslash-newline continuation, a quote spanning lines (a newline
reset the quote state), a word built at run time from variables set in the same command, and a hook that ignored
its check's exit status. Claude Code's own permission check refused brace expansion, `$( )` and `$'…'` but
pre-approved the variable case under `Bash(git log *)` (spike, 2026-10-25).

**Approach (to analyse).** Either a guard that reads a command as bash does (continuations, quotes, heredocs,
expansions; failing closed on what it cannot read) with mutation-tested cases for each shape above, or exact
`allowed-tools` in `/research` and `/myship` too (cheaper; `/research` then prompts for most git reads). The second is
done with #0-397, which replaced both skills; the check that keeps it so is left (AC1). Also decide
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
same, so the cost named in the approach above does not hold. `/myship` is gone too: `/autopilot:ship` pre-approves nothing. So
no skill does it now, by reading them; what is left is a check that keeps it so, or the hook.)
AC2. `readonly-bash.sh` refuses those options however the word is quoted or continued, shown by test cases.
AC3. README "Infrastructure Hardening" no longer lists this gap.

**Result (2027-01-01, profitbuild/factory#84 and its pin here; ADR-0078).**
- AC1: no skill pre-approves such a command, by reading the five that have `allowed-tools`; no hook was added to the
  owner's session, where the command meets the owner's permission mode. The check that keeps the skills so is #0-431 AC11,
  after the product (the plan's scope is frozen); until then a review of `plugins/` is what sees such an entry.
- AC2: done for both guards, which read the words bash passes; `test-hooks.sh` has the quoted, spliced and continued forms.
- AC3: the gap of the guards is gone from README; what is left there is the missing check, by #0-431's name.
- The "Also" points: `local-review.sh` reads its rules from the base since #0-348; the reviewers keep reading the base's
  current rules, not the `mergeBase`'s (dropped: a rule made stricter since should judge the branch); README and ADR-0042
  describe #0-165, and `docs/ai-factory.md` "What isolates what" now points to README; the list of files that steer the
  session is #0-366's; a rule that a control names an unambiguous ref is dropped: the reviews' commands use the full name
  (`refs/remotes/origin/HEAD`), and ADR-0042 says why.

### 0-211. Two lists of secret paths, and nothing keeps them equal

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Medium (raised 2026-12-15: since #0-330 the lists guard the app's hour token, `/run/factory-token`) · **Status:** Done, PR #881 (2027-01-01); was Open (unblocked by the owner, 2026-12-13: the plugin's path is the target since ADR-0070, as for #0-210); was Blocked — superseded by migration stage 6c, ADR-0055, 2026-11-13. From the security reviewer's rule gap in review round 1 of #0-207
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
     (`shell_words`): today `cat /run/fac""tory-token/token`, or `gh pr create --body-file` with such a path, pass it,
     and the shipper may run the second (`git commit -F`, named here too, is refused since #0-396; review round 1 of #0-330's third pull request, security, finding 1, and
     its rule gap), nor a glob (`cat /run/fac*/token`, round 3); `test-hooks.sh` has a refused case for a quoted and a
     globbed secret path.
     The plugin's README (item 10) then says what the guard stops, as the product's README does since #0-330.
AC4. The guard also refuses the commands that print a mounted token without naming its path: `gh auth token`,
     `gh auth status --show-token`, `git credential fill`, the app token's helper called directly. Today the session's
     settings keep them away (`Bash(gh auth *)` denied, `git credential` allowed to no agent), and nothing records that
     a wider allow rule would open them (the independent review of #0-330's third pull request, finding 3). Now in the plugin
     (`plugins/autopilot/settings/core.json` and `hooks/guard-protected-bash.sh`, in `profitbuild/factory`).
AC5. A secret file cannot be moved out from under its Read deny. Today `git mv docker dk` passes the guard, since it names
     no secret, and git moves the directory's ignored files with it (reproduced on git 2.54): `dk/.env` and `dk/secrets/`
     match neither `Read(./docker/.env)` nor `Read(./docker/secrets/**)`, and `.gitignore`'s `docker/secrets/*` no longer
     ignores the second, so a plain `git add .` would stage it. Either `git_path_unsafe` refuses a `git mv` of a directory
     that holds a secret path, or the denies and the ignore rules are patterns that hold wherever the file is;
     `test-hooks.sh` has the case. The gap is older than #0-236, whose pin's review named it (security, sec-3d6a).

**Result (2027-01-01, profitbuild/factory#84 and its pin here; ADR-0078).**
- AC1, AC2: the regex is no longer written by hand: `autopilot-settings` writes it from every `Read(...)` deny, and its
  `--check` in Factory guards fails when the two differ. The old regex's `application-local` is the `spring-boot` profile's
  deny now; its `.credentials` files other than Claude Code's are dropped.
- AC3: the words are matched after quote removal, and what an unquoted glob expands to; `--body-file` takes a file under
  `.ai/runs/` only. The plugin's README, item 10, says so.
- AC4: `gh auth` and `git credential` are refused in any spelling; the token's helper by its path is not, and no allow
  rule matches it.
- AC5: `git mv` of a directory that holds ignored files is refused, an empty destination included.

### 0-423. `guard-maven.sh` lets a plugin goal through when it is named by its coordinates

**Track:** Factory – ulepszenia
**Type:** security · **Priority:** Medium · **Status:** Done, PR #881 (2027-01-01). From the independent review of #0-396's third pull request
(`/autopilot:challenge`, factory#63, 2026-12-31; the owner: to the backlog).
**Autopilot:** human-only · **Risk:** high (an agent's commit can skip the pre-commit secret scan) · **Complexity:** low · **Depends on:** — · **Related:** #0-116 (`./mvnw *` runs the build's own code), #0-396 (AC13), #0-363
**Touches:** factory (`profitbuild/factory`: `plugins/autopilot/profiles/spring-boot/hooks/guard-maven.sh`, its cases in `plugins/autopilot/hooks/test-hooks.sh`; here: the pin and the pinned copy: owner-only), `.ai/decisions/0075-commits-are-scanned-for-secrets-before-the-push.md`

**Problem.** `guard-maven.sh` refuses a Maven goal that runs code no POM declared by its prefix (`exec:`, `antrun:`,
`groovy:`). The same goal given by its coordinates is let through:
`./mvnw -q org.codehaus.gmaven:groovy-maven-plugin:2.1.1:execute -Dsource="…"` passed every hook of the implementer and
matched `Bash(./mvnw *)`, and its script can run `git commit -n`, which skips the pre-commit scan unseen by
`guard-commit.sh`. `scm:checkin`, in either form, commits too (with the hooks on, outside the format). The push guard and
CI still scan what such a commit holds; `check-agent-commands.rb` rule 5 names `./mvnw *` as its one known exception
(ADR-0075's amendment of 2026-12-31).

**Decided (the owner, 2026-12-31, option B of the analysis).** One closed form of `./mvnw` is let through and the rest is
refused. The analysis found that the list itself was the cause: a goal in quotes, a plugin it did not name,
`-D skipTests` and `-sevil.xml` passed too. Not taken: adding the five plugins of the first AC1 to the list.
`factory`'s part is profitbuild/factory#78 and #85 (Maven's name in any case; the spellings of the plugin's scripts).

AC1. `guard-maven.sh` lets `./mvnw` through only in the form its refusal gives (a few options, `-pl`, `-Dtest`, the phases
     up to `verify`, `dependency:tree`): any goal by its coordinates, any other plugin's goal, and any program before
     `./mvnw` are refused.
AC2. `test-hooks.sh` has each refused form, coordinates with and without a version among them, Surefire's too
     (an agent has `test`), and every option and goal the refusal names passes the guard.
AC3. The guard's header and ADR-0075's amendment say what it now refuses; the pin moves here.

### 0-427. No rule says that moving the factory's state moves every reader and every switch in force

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Low · **Status:** Done, PR #881 (2027-01-01). From the review of profitbuild/factory#68 (#0-236, #0-353,
2026-12-31): three rule gaps the panel named and three of security's non-blocking points of round 2, left out of the pull
request so as not to start a third round.
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** —
**Touches:** factory (`profitbuild/factory`: `plugins/autopilot/rules/review/factory.md`, `plugins/autopilot/scripts/_config.sh`,
`plugins/autopilot/tests/test-preflight.sh`; here: the pin and the pinned copy: owner-only), docs (`README.md`)

**Problem.** Round 1 of factory#68 found a reader of the moved state that the change missed (`run-tests.sh`, arc-3b71),
its tests blind to it because two refusals shared their words; and the stop switch and the breaker's count would have
been passed over in silence at the switch-over (arc-9c24). No `FAC-A`/`FAC-S` rule asks a change that moves runtime
state to move every reader, nor to keep a stop or a count in force across the move: a miss can only be found as a
non-blocking point. `.gitignore` is not protected, so the `git add -f` refusal is one line against staging ignored
secrets, not the control; no rule says which holds. Security's round 2 also named: the preflight's check of the old
places uses `[ -e ]`, which a dangling symlink passes, and leaves out the old `SEED` and factory-ops marks (records of
a run in progress, which fail closed); only a linked worktree is tested, not `--separate-git-dir`.

**Acceptance criteria (draft).**
AC1. `factory.md` has a rule: a change that moves a piece of runtime state names every reader and writer it moved (a
     search the review can repeat) and keeps any stop, lock or count in force across the move (refused, migrated or
     named for the owner).
AC2. The owner decided whether `.gitignore` is a protected path, or the `git add -f` refusal's reason says it is not the
     control (it does since factory#68) and `factory.md` names what is.
AC3. The preflight's check of the old places also refuses a symlink (`[ -e ] || [ -L ]`), and a test covers a
     `--separate-git-dir` clone.
AC4. The pin moves here.

**Also (the challenge of factory#73, #0-373, after its merge, 2026-12-31: 888442337205, 6 findings; none holds its pin).**
AC5. FAC-S08 says what it does not see: `factory.md` is read only when the diff touches an Owner-only path, so a limit
     that a change only adds to an `agent-editable` block or to `.ai/context/` meets no reviewer of this rule (one moved
     out of an Owner-only file does). Not a wider trigger: every ordinary change of `.ai/context/` would load the file.
AC6. The validator refuses a `baseBranch` that ends in a line break, as the schema's and the workflow's patterns do (jq's
     `$` also matches before a final one), and `test-preflight.sh`'s comparison of the three has that name.
AC7. `test-preflight.sh` has a case with another `ciWorkflow` that reaches the preflight's second read of the CI runs:
     without its `--workflow`, or with `ci.yml` written in, every case still passes.
AC8. FAC-A07 names the jq its example is true of: `jq -e` on no input exits 0 in jq 1.6 and 4 in 1.7 and 1.8.2 (measured
     2026-12-31).

**Also (the third review round of factory#77, #0-374, architecture, non-blocking, 2026-12-31).**
AC9. FAC-A08's command for a factory pull request searches the old file name too, as the rule asks, not the old path alone.
AC10. The challenge's brief lets a named check read what it reads itself (`git show origin/main:…`), so that "no other
      branch" does not make the subagent skip it.
AC11. FAC-A09's "never one that lets a protected path through" excepts the check that passes the owner's own changes on
      purpose (`check-factory-guards.sh`).

**Decided (the owner, 2026-12-31, option B of the analysis).** profitbuild/factory#81 (merged 2027-01-01) does AC1 to AC3
and AC5 to AC11, with the differences below. The notes of factory#74's review, which came after the analysis, are #0-435
(the owner, 2027-01-01).
- AC1 is no new rule: FAC-A08 (#0-374) already asks for every reader of a moved file, so it takes in the state, its
  writers and what is in force. Its search asks for the name too (AC9): `run-tests.sh` read `$RUNS_DIR/LOCK`, which a
  search for `.ai/runs/LOCK` does not find.
- AC2: `.gitignore` is not protected. One deeper in the tree takes back what the root's hides, so the entry would not
  hold it, and an ordinary item that adds a line would leave the autopilot. FAC-S05 says what holds: the autopilot's
  clone with none of the owner's secrets, and the scan of every commit and push. Measured with made-up secrets and an
  emptied `.gitignore`: the scan stops `docker/.env` (strong and weak passwords) and an `application-local.yml` with
  `jwt.secret`, and passes `docker/secrets/platform-operator-api-key`, a file that holds a bare key. README
  "Infrastructure Hardening" names that gap with this item's pin.
- AC3, the symlink: not done. The code before #0-236 read the stop and the lock with `[ -f ]`, which a dangling link
  fails, so none was ever in force. The `--separate-git-dir` case is.
- AC6 is wider: the same line break passed in nearly every field the validator matches, and a NUL hid a label
  `human:agree` from the ban on the owner's labels (the challenge of factory#81, 87e11fdebde7: 4 findings, 4 taken), so
  the one function they share, and the schema, refuse every control character.
- AC10: not done. The brief already allows the output of the checks the subagent runs, and the challenge of factory#73
  skipped none for this.

**Not done, noted (review round 1 of factory#81, architecture, ARC-02, 2026-12-31).** The configuration's patterns are
written twice, in the validator (`_config.sh`) and in `autopilot.schema.json`; the tests compare `baseBranch`'s and
`verifierDomains`' only. No drift is known: on this product's configuration both now refuse a final line break in every
field with a pattern. A comparison of all of them is worth an item once one drifts.

### 0-428. On a resume the picker alone checks an item's status, type and dependencies

**Track:** Factory – ulepszenia
**Type:** security · **Priority:** Low · **Status:** Done, PR #881 (2027-01-01; AC1 as the owner decided on 2026-12-31: such an item is refused, not run as high risk, ADR-0051). From the reviews of factory#70 (2026-12-31: the independent
review's finding 1; security and architecture, rounds 1 and 2).
**Autopilot:** human-only · **Risk:** medium · **Complexity:** low · **Depends on:** — · **Follow-up of:** #0-226
**Touches:** factory (`profitbuild/factory`: `plugins/autopilot/scripts/` `resume-item.sh`, `_backlog.sh`, `next-item.sh`,
`start-item.sh`, `check-queue.sh`, `plugins/autopilot/bin/autopilot-backlog`, `plugins/autopilot/workflows/backlog-autopilot.js`,
their tests, `docs/security-findings.md`; here: the pin and the pinned copy, docs, README: owner-only)

**Problem.** On a fresh run code refuses an item that is not Open, is a design item, waits for another or names a
protected path in its Touches (`WHY_JQ` in `_backlog.sh`, used by `next-item.sh`). A resume does not run it: since #0-226
`resume-item.sh` reads the item from the base commit, but the workflow takes only `ready`, risk and complexity from it,
and the rest is the picker's word (SF-2026-05, "What stays open"). Measured in the independent review: for a base item of
type design, On hold, `human-only`, with an open dependency and `.github/workflows/ci.yml` in its Touches the script
answered `ok: true`, risk `low`. Low, because only the owner starts a resume, shadow mode denies the merge, and the path
gate stops a diff into a protected path.

The same reading (the configuration, the protected-path expression, `backlog_json`) stands in five places: the four
scripts above and `autopilot-backlog`.

**Approach (to decide at /research).** `resume-item.sh` runs `WHY_JQ` with no locks (the item's own draft PR and branch
are expected on a resume) and answers the reason; the workflow takes any reason as high risk, in place of its own
`ready` check. One function in `_backlog.sh` does the reading for the five.

**Acceptance criteria (draft).**
AC1. On a resume an item that `next-item.sh` would refuse for anything but a lock counts as high risk, with the reason in
     the record; the run goes on, as in #0-226.
AC2. The rule has one definition: the workflow holds no readiness check of its own.
AC3. The reading has one definition, and the tests of the five callers pass unchanged.
AC4. `rules/review/factory.md` says that a decision the workflow takes in code (risk, merge mode) rests on a value a script
     reads from the base commit, never on a model's answer alone (the `ruleGap` of factory#70's security review).
AC5. SF-2026-05 says that this is closed; the pin moves here, with README and `docs/ai-factory.md`.

### 0-312. Nothing watches Anthropic's Claude Code signing key

**Track:** Factory – migracja kompromisowa
**Type:** ci · **Priority:** Low · **Status:** Done, PR #885 (2027-01-02) (found by the review of #0-249, round 1, architecture, 2026-11-21).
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

### 0-365. The owner's Claude Code on the host updates itself away from the pin

**Track:** Factory – migracja kompromisowa
**Type:** ci · **Priority:** Medium · **Status:** Done, PR #885 (2027-01-02). From spike 4b.0 of #0-347 (2026-12-04, the owner's question).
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

### 0-425. Reviewers say the base has no `_calibration.md` when it has one

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Medium · **Status:** Done, PR #873 (2027-01-01; AC3 measured 2027-01-02). From the reviews of #0-396's third and fourth pull requests
(2026-12-31; the owner: to the backlog): in rounds 1 and 5 of factory#63 and in round 1 of the pin's change, the
general, security and architecture reviewers wrote that the base branch has no `.ai/rules/review/_calibration.md`, and
judged without it; `git show refs/remotes/origin/HEAD:.ai/rules/review/_calibration.md` reads it.
**Autopilot:** human-only · **Risk:** medium (a calibration the owner wrote is not applied, R-2026-12-08-02 among them) · **Complexity:** low · **Depends on:** — · **Related:** #0-394 (the core rules' calibration; its AC4 is here), #0-351 AC5
**Touches:** factory (`profitbuild/factory`: `plugins/autopilot/skills/review-procedure/SKILL.md`, the agents that preload it (`agents/review-*.md`), `agents/audit-reviewers.md`, `rules/review/_common.md`, `skills/review/SKILL.md`; here: the pin and the pinned copy: owner-only)

**Problem.** `review-procedure` step 1 reads "the product's `.ai/rules/review/_calibration.md` when the base has one".
The reviewers did not find it, so a claim the repository settles went to `unverified` (the calibration's
R-2026-12-08-02 says it must not), and the verifier, which cannot read the repository, returned it unverifiable. The
cause is not known yet: the path they tried, or how they listed the base.

**One more case, with its cause** (`/autopilot:review 1267` of #851, 2026-12-31, round 1; every call of the four reviewers
read from their transcripts): none of them ran a command that opens the file or lists its directory. Each read
`_common.md` and its dimension's file with `git show refs/remotes/origin/HEAD:<path>`, security and architecture
`factory.md` too, and went on to the diff. Security and architecture then wrote that the base has no `_calibration.md`,
which they had not checked; general and docs did not open it either, and did not say so. So in this round it was neither
a wrong path nor a failed read: "when the base has one" was answered without looking.

**The cause (AC1), measured 2026-12-31** on the transcripts of the 430 reviewer runs since the instruction came
(2026-12-13): 412 opened `_common.md`, 417 their dimension's file, 69 the calibration. Every read of it used the right
path and none failed, and about 70 reports said that the base has none without looking. So the instruction was skipped,
most likely for its "when the base has one"; `factory.md`, which the task names, was opened in 219 runs of 219.

**Approach (decided, the owner, 2026-12-31).** Plain text: the definitions and the procedure name the file and the
command, every time, with no condition. Two pull requests: profitbuild/factory#76, and #80 (from a second challenge of
#76), which has the definitions read it as the base has it, never the branch's copy, and `/autopilot:review` show what
each reviewer said of it. Not chosen: a new field in the verdict's JSON; a `SubagentStart` hook that hands the file to
the reviewer, kept for a measure that falls short (AC3).

AC1. The cause is found from the reviewers' transcripts of these reviews (which command, which path).
AC2. `review-procedure` names the one command that reads it (`git show refs/remotes/origin/HEAD:.ai/rules/review/_calibration.md`),
     and a reviewer runs it every time. A readable report, one with no finding too, has one line on it: read, the base
     has none (with git's answer), or the read failed, with git's error. A base that has none is no `unverified` entry
     (the noise R-2026-12-08-02 cut). The verdict's JSON does not say it.
AC3. After the pin of factory#80, the transcripts of at least 30 reviewer runs show the file opened in at least 95% of
     them; below that, the `SubagentStart` hook is the next step. (Instead of a case for the audit; the owner,
     2026-12-31.)
AC4. The pin moves here, to factory#80, which carries factory#76 (one pin; the owner, 2026-12-31).
AC5. (From #0-394's AC4; the owner, 2026-12-31.) The review agents' definitions ("Common rules") name the file beside
     `_common.md` (the independent review of #0-351 8b).

**AC3, measured 2027-01-02.** 89 of 89 reviewer runs in this product since the pin opened the file (the merge of PR #873,
2027-01-01 14:56, to 2027-01-02 15:04), so the `SubagentStart` hook is not needed. A run counts when its transcript holds
the `git show` of AC2 and, in git's answer, the calibration's text. In the same period 40 runs in clones still on the old
text opened it 7 times. None of the 89 reports says that the base has none.
- By reviewer: general 22, security 22, docs 21, architecture 19, k8s 5.
- **Not measured: `review-performance` and `review-migration` did not run once.** Their definitions hold the same text.
- Not measured either: the autopilot's own runs in the devcontainer (all 89 are of `/autopilot:review` on the owner's
  Mac, in 8 sessions), and whether a reviewer applies the calibration it opened.
- Measure it again after a bump of Claude Code or a change of a reviewer's model.

### 0-424. `/autopilot:challenge` cannot freeze a factory pull request that is already committed

**Track:** Factory – ulepszenia
**Type:** ci · **Priority:** Low · **Status:** Done, PR #887 (2027-01-02). From the challenge of factory#63 (2026-12-31): the skill freezes
`git diff HEAD` of the tree it runs in, and a factory pull request is commits in another repository; the owner allowed
a throwaway clone at the pull request's base, the change applied there uncommitted and its new files marked with
`git add -N` by the owner, and the brief went unchanged.
**Autopilot:** human-only · **Risk:** low · **Complexity:** low · **Depends on:** — · **Related:** #0-377 (the skill), #0-376
**Touches:** factory (here: `scripts/factory-admin/challenge-factory-pr.sh` and its test `.github/scripts/test-challenge-factory-pr.sh`, Factory guards' step for it, ADR-0076 amended, README "Infrastructure Hardening"; `profitbuild/factory`: `plugins/autopilot/skills/challenge/SKILL.md`, its `brief.md`,
`plugins/autopilot/skills/review/SKILL.md` (step 6), `CONTRIBUTING.md`; here: the pin and the pinned copy: owner-only)

**Problem.** The skill says it is for "every change of the factory", and its step 1 stops when the tree it runs in has
no change. A factory pull request is reviewed here as files (`/autopilot:review factory#<n>`), never checked out, so
the challenge had no patch to freeze, and its brief names a base the subagent's repository does not hold.
And the process the sessions follow leaves it out: factory's `CONTRIBUTING.md` goes from review to ready and merge, and
`/autopilot:review`'s step 6 for a `factory#<n>` names `gh pr ready` and the owner's merge as what follows a clean round.
On 2026-12-31 factory#63 went through it, by hand, and it found 7 findings five rounds of the panel had passed (#0-423
among them). The owner, 2026-12-31: every change of the factory's code gets the
challenge after a clean review; a change of text alone (a description, documentation) does not.

**Decided (the owner, 2026-12-31, its `/autopilot:research`).** An owner's script beside `fetch-factory-pr.sh`,
`scripts/factory-admin/challenge-factory-pr.sh <n> --head <sha>` (here, with its test in Factory guards), freezes the pull request:
open, from a branch of `profitbuild/factory` and not a fork, opened by the owner's `gh` login or the app, its head the reviewed one (review round 1 of factory#82, security: commit authors alone are what a pusher writes), into `main` (the challenge of factory#82: another branch's base is one no review read), fetched for its review with its CI green and against a base that gives the same change (the challenge of this item's pull request here), and, a second line, every commit's author and committer the owner or the factory's app (`profitbuild-factory-dev[bot]`, whose token
only the owner's devcontainer holds; the address the owner's `git var` gives is no proof there, since the app makes
every commit of a factory pull request), a clone of its own in the system's temporary directory (outside this tree, so
no tool of the session meets a nested repository), its patch from the merge base to the head. The skill takes its
`{repo, base, head, patch, hash}` in a `factory#<n>` mode, checks in its Step 4 that the head did not move, and names
the head in the description's line; the brief gains one value, `{repo}`, the repository its worktree is made in (this
one's root otherwise), and stays one text (profitbuild/factory, the skill, the brief, `/autopilot:review`'s step 6 and
`CONTRIBUTING.md`). Rejected: the skill cloning by itself (ten model-run steps no test holds, none of them pre-approved
anyway) and the manual way written down (the toil this item removes). Until its pin lands here, the mode is not yet in
this product's copy: a factory pull request's challenge stays factory#63's way, a session in a throwaway clone started
with `claude --plugin-dir ./plugins/autopilot` (the factory's repository registers no marketplace).

AC1. `/autopilot:challenge factory#<n>` freezes the pull request's change at its head (base and patch from
     `profitbuild/factory`, in a throwaway clone the skill names), and the brief's `{base}` is a commit of that clone.
AC2. The brief stays one text for both, read from the base branch; what differs is only the values the skill puts in.
AC3. The report line for the pull request's description names the challenged head.
AC4. The skill's "Use it on every change of the factory" says which: every change of the factory's code (scripts, hooks,
     checks, `bin/`, workflows, the steps of skills and agents), not one of text alone (the owner, 2026-12-31).
AC5. Factory's `CONTRIBUTING.md` has the step between the review and ready: a change of code is challenged after its
     clean round, and its findings, when taken, get a further round before ready.
AC6. `/autopilot:review`'s step 6, for a `factory#<n>` that changes code, names `/autopilot:challenge factory#<n>` as
     the next step instead of `gh pr ready`.
AC7. The pin moves here.
