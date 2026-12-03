# ADR-0067: A field added to an `incidents.lifecycle` event is nullable, last, and read with a fallback

- **Status:** Accepted (2026-12-03, by the owner, on merging #732, the PR that proposed it)
- **Backlog:** #0-133
- **Date:** 2026-12-03
- **Author:** architect agent (autopilot run 20261203-080509)
- **Reversible:** yes

## Context

postmortem-service needs when an incident opened, but `IncidentResolvedEvent` (`shared`,
`com.incidentplatform.shared.events`) carries only `durationMinutes` (whole minutes) and `occurredAt`, so
`IncidentEventConsumer` (postmortem) derives `openedAt = occurredAt - durationMinutes`, up to 59 s off
(#0-119). #0-133 adds `Instant openedAt` (the incident's `createdAt`, set in
`IncidentEventPublisher.publishResolved`). Three facts shape how:

- Every consumer of `incidents.lifecycle` (escalation, notification, postmortem) reads the payload as a
  `JsonNode` tree (SEC-22), never as the record; an unknown field is ignored, so an added field breaks no reader.
- Records written before the change stay readable after it: rows still PENDING in `incident_event_outbox`,
  records in the topic, and dead-letter copies replayed later. None of them has the field.
- Jackson's `JsonNode.has(name)` is true for an explicit JSON `null`; postmortem's existing branch
  `event.has("openedAt") ? parseInstant(...)` would dead-letter such an event (`Instant.parse("null")`).
  The precedent for a field added later is escalation-service's `teamId` (#0-12):
  `event.has("teamId") && !event.get("teamId").isNull()`.

## Decision

1. A field added to an `IncidentEvent` record is appended as the record's **last** component and may be
   `null` (no default in the compact constructor); the producer fills it.
2. A consumer reads it with `JsonNode.hasNonNull(name)` (absent and JSON `null` alike), and keeps a
   fallback for the record without it: for `openedAt`, `resolvedAt - durationMinutes`. A present, non-null,
   malformed value stays a poison pill (dead-letter, reason without the value), as #0-119 decided.
3. The fallback is not removed on a schedule: an old record can come back through a dead-letter replay at
   any time. Removing it needs a decision of its own.

## Alternatives considered

- **A new event type or version header (`IncidentResolvedEventV2`).** Consumers would route two types for
  one fact; the platform has no versioning scheme, and every reader already tolerates an extra field.
- **Make `openedAt` required in the consumer (dead-letter without it).** Every outbox row and topic
  record written before the deploy would be dead-lettered, losing their postmortems.
- **Default `openedAt` in the compact constructor (as `occurredAt` defaults to `Instant.now()`).** There is
  no correct default for when an incident opened; a made-up value would hide a producer that forgot it.
- **Keep `has(name)`.** An explicit `null` (a producer serializing an unset field) would be dead-lettered
  instead of falling back (AC4 of #0-133).

## Consequences

- `IncidentResolvedEvent` ends in `Instant openedAt`; positional constructor calls (`IncidentEventPublisher`,
  `shared`'s `TestDataFactory` and `IncidentEventTest`) gain the argument.
- A reviewer recognises a violation as: a new event component that is not last or that a consumer reads
  with `has(...)`/`get(...)` without a null check, or a consumer that dead-letters a record because an added
  field is absent.
- `occurredAt` staying the time the event was built, not the incident's `resolvedAt`, is left as it is
  (out of #0-133's scope).
