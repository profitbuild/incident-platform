# Proofs: 0-246

| Criterion | Evidence | Kind |
|---|---|---|
| AC1 | `IncidentWebSocketPublisherTest$PublishCreated#sendsCreatedToTenantTopic`, `$PublishUpdate#sendsUpdatedToTenantTopic`, `$PublishStatusChanged#sendsStatusChangedWithPreviousStatus` | test |
| AC2 | `IncidentWebSocketPublisherTest$PublishCreated#swallowsAndLogsSendFailure`, `$PublishUpdate#swallowsAndLogsSendFailure`, `$PublishStatusChanged#swallowsAndLogsSendFailure` | test |
| AC3 | `IncidentEventOutboxPersistenceServiceTest$MarkPublished#marksFoundEntryPublished` | test |
| AC4 | `IncidentEventOutboxPersistenceServiceTest$MarkFailed#recordsFailureOnFoundEntry`, `$MarkPublished#unknownIdChangesNothing`, `$MarkFailed#unknownIdChangesNothing` | test |
| AC5 | `./mvnw -q verify -pl incident-service -am` passed; `git status` shows only two new files under src/test | command |

Test run: `./mvnw -q verify -pl incident-service -am` — PASS (no log file kept by the implementer; the gate writes `.ai/runs/0-246/`).
