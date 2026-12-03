# Handoff: 0-133

Facts only. No reasoning about why the change is good: reviewers judge it themselves. Updated by the
implementer after every round.

## Changed
- `shared/.../events/IncidentResolvedEvent.java`: new last component `Instant openedAt` (nullable, no default in the compact constructor); class Javadoc added (backlog #0-133, ADR-0067).
- `incident-service/.../service/IncidentEventPublisher.java`: `publishResolved` passes `incident.getCreatedAt()` as `openedAt`. `occurredAt` unchanged (`Instant.now()`).
- `postmortem-service/.../kafka/IncidentEventConsumer.java`: `handleResolved` reads `openedAt` with `event.hasNonNull("openedAt")` instead of `event.has("openedAt")`; class Javadoc paragraph on the opening and the inline comment above the branch rewritten. `occurredAt`'s `has(...)` unchanged.
- Topic `incidents.lifecycle`: `INCIDENT_RESOLVED` payload gains the field `openedAt` (ISO-8601 instant). No migration, no config key, no endpoint.

## How to verify
- `./mvnw -q test -pl shared -am -Dtest=IncidentEventTest` — `resolvedEventCarriesOpenedAt`: the record returns the given `openedAt`, and null stays null.
- `./mvnw -q test -pl incident-service -am -Dtest=IncidentEventPublisherTest` — `publishResolvedCarriesOpenedAtToTheInstant`: the staged payload, read back with the test's mapper, has `openedAt` equal to `createdAt` `2026-10-01T09:12:34.567Z`.
- `./mvnw -q test -pl postmortem-service -am -Dtest=IncidentEventConsumerTest` — `DurationValidation#usesOpenedAtFromEvent` (present), `#recordsValidDurationAndOpenedAtFromResolution` (absent), `#takesFallbackForExplicitNullOpenedAt` (explicit null: fallback, acknowledged, no dead letter), `#deadLettersMalformedTimestamp` (malformed: still dead-lettered).

## Tests changed and why
- `IncidentEventTest#resolvedEventShouldContainDuration`, `#patternMatchingShouldBeExhaustive` and `TestDataFactory.anIncidentResolvedEvent()`: positional constructor calls gain the `openedAt` argument (AC1: the record has a new component). No assertion changed.
- `IncidentEventConsumerTest.producerShapedResolvedEvent` (postmortem): Javadoc only; it said `IncidentResolvedEvent` has no `openedAt`, now it describes an event written before #0-133 (AC6). The helper's payload is unchanged.

## Deliberately out of scope
- `occurredAt` of `IncidentResolvedEvent` is still the time the event was built, not the incident's `resolvedAt`; postmortem's `has("occurredAt")` unchanged (item text, ADR-0067 Consequences).

## Noticed, not touched
- none

## Follow-up needed

## Disputed
- none
