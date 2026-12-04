# ADR-0072: Terminal `notification_queue` rows are purged after a retention that never undercuts the duplicate guard

- **Status:** Proposed
- **Backlog:** #0-28
- **Date:** 2026-12-04
- **Author:** architect agent (autopilot run 20261204-144638)
- **Reversible:** yes

## Context

`notification_queue` (notification-service, V3) is the work queue between `IncidentEventConsumer` and
`NotificationScheduler`. Nothing deletes its rows: SENT and FAILED were never purged, and since #0-18 UNDELIVERABLE
rows accumulate too. Only PENDING has an index (`idx_notification_queue_status_created ... WHERE status = 'PENDING'`).

The queue row is also the first duplicate guard: before it enqueues, the consumer calls
`existsByIncidentIdAndTenantIdAndEventTypeAndEscalationLevel` (ADR-0017). A purged row lets a redelivered
`incidents.lifecycle` record enqueue again; `notification_log` (never purged) is the second guard, per channel. The
compliance record is the audit events (`notification_audit_outbox` → `audit.events`, ADR-0014), not this table.

Precedents for retention jobs: `NotificationScheduler.cleanupOldSlackMessageTs` (same class, hourly, own ShedLock,
platform-wide DELETE), `AuthEmailScheduler.purgeTerminal` (terminal statuses only), and `AuditOutbox.purgeSentOlderThan`
(a `DELETE ... WHERE id IN (SELECT id ... LIMIT n)` so one statement is bounded).

## Decision

1. `NotificationScheduler.purgeTerminalQueueEntries` runs hourly (`notification.scheduler.queue-purge-interval-ms`,
   default 3 600 000) under its own lock, `notification-service:purgeNotificationQueue`, and deletes through
   `NotificationPersistenceService` (the scheduler writes no repository directly, backlog #42).
2. SENT and FAILED rows go once `processed_at` is older than `queue-retention` (default `P30D`); UNDELIVERABLE rows
   once it is older than `undeliverable-queue-retention` (default `P90D`, longer: an operator investigates them).
   PENDING rows are never deleted; a terminal row with `processed_at` NULL is never matched either.
3. One run is one native `DELETE ... WHERE id IN (SELECT id ... ORDER BY processed_at LIMIT :limit)` with
   `@Modifying(flushAutomatically = true, clearAutomatically = true)` (ADR-0010), at most `queue-purge-batch-size` rows
   (default 1000), the count logged at INFO. A backlog drains over later runs.
4. The DELETE is platform-wide, without a tenant predicate: housekeeping of terminal rows by age reads no tenant
   content and returns nothing, like `slack_message_ts`'s cleanup. It says so in its Javadoc.
5. `NotificationSchedulerProperties` refuses at startup a retention below 7 days (far above `incidents.lifecycle`'s 24 h
   retention, `KAFKA_LOG_RETENTION_HOURS`) and an UNDELIVERABLE retention shorter than the SENT/FAILED one.
6. No index for the purge's predicate: an hourly statement capped at 1000 rows over a table the purge itself keeps to
   about a month is not a hot path (`performance.md`, weight rule); adding one is a migration of its own.

## Alternatives considered

- **Purge by `created_at`** (`AuthEmailScheduler`'s shape): an entry that stayed PENDING for long (an on-call outage,
  #0-19; a paused tenant, #0-82) would be deleted soon after it closed; `processed_at` is when it became terminal.
- **One `deleteTerminalCreatedBefore`-style unbounded DELETE:** the first run on a table that grew since V3 would delete
  every old row in one transaction; AC5 asks for a bound, and `AuditOutbox` already bounds its purge the same way.
- **A JPQL DELETE:** JPQL has no `LIMIT` in a DELETE; a native statement matches `AuditOutbox` and
  `findPendingOlderThan`.
- **A loop of chunks per run** (`AuditOutbox.purgeSentOlderThan`): unnecessary for a table that grows by a few
  thousand rows a day; one capped statement per hour is enough and is what the item asks.
- **Partitioning or a TTL extension:** a migration and a superuser-only extension (ADR-0022) for a work queue.

## Consequences

- The queue's duplicate guard holds for the retention, never less than 7 days. A change that raises the
  `incidents.lifecycle` retention (or replays the topic further back) must keep the floor above it, or rely on
  `notification_log` alone.
- Queue rows are no evidence of a notification after their retention; the audit events and `notification_log` are.
- A reviewer recognises a violation as: a delete that can match PENDING, a retention floor lowered below the topic's
  retention, an unbounded DELETE, or a purge that takes its lock under another job's name.
- Left open: an index for browsing UNDELIVERABLE rows (the item's problem statement; no criterion asks for it).
