# Proofs: 0-133

Each acceptance criterion and the evidence that shows it (`.ai/rules/acceptance.md`). No pasted logs and
no secrets: the full output is in `.ai/runs/<item>/` (gitignored), named here.

| Criterion | Evidence | Kind |
|---|---|---|
| AC1 | `IncidentEventTest#resolvedEventCarriesOpenedAt` (shared) builds the event with `openedAt` `2026-10-01T09:12:34.567Z` as the last argument and asserts `openedAt()` equals it; a null `openedAt` stays null | test |
| AC2 | `IncidentEventPublisherTest#publishResolvedCarriesOpenedAtToTheInstant` sets `createdAt` to `2026-10-01T09:12:34.567Z`, reads the staged outbox payload back into `IncidentResolvedEvent` with the same mapper and asserts `openedAt` `isEqualTo(createdAt)` (no truncation) | test |
| AC3 | postmortem `IncidentEventConsumerTest.DurationValidation#usesOpenedAtFromEvent` (present: passed to `createGeneratingRecord` unchanged) and `#recordsValidDurationAndOpenedAtFromResolution` (absent: `RESOLVED_AT - minutes`) | test |
| AC4 | postmortem `IncidentEventConsumerTest.DurationValidation#takesFallbackForExplicitNullOpenedAt`: `"openedAt": null` gives `createGeneratingRecord(..., RESOLVED_AT - 45 min, RESOLVED_AT, 45)`, `acknowledge()`, and no interaction with `deadLetterPublisher` | test |
| AC5 | the autopilot's test gate (`scripts/factory/run-tests.sh`, `./mvnw verify` over all modules); the implementer ran only the three classes above, each passing | test gate |
| AC6 | `postmortem-service/.../kafka/IncidentEventConsumer.java`: class Javadoc section "Changed (backlog #0-133)" and the comment above `hasNonNull("openedAt")` in `handleResolved`; `git grep -e "carries no" -e "has none, backlog" -e "sends no openedAt"` over shared, incident-service and postmortem-service finds no remaining claim about `openedAt` | docs |

Test run: the implementer ran `./mvnw -q test -pl <module> -am -Dtest=<Class>` for `IncidentEventTest` (7 tests),
`IncidentEventPublisherTest` (7 tests) and `IncidentEventConsumerTest`, all passing; the full run is the test gate's,
log `.ai/runs/0-133/`.
