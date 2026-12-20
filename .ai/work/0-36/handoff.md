# Handoff: 0-36

Facts only. No reasoning about why the change is good: reviewers judge it themselves. Updated by the
implementer after every round.

## Changed
- notification-service/src/test/java/com/incidentplatform/notification/repository/NotificationIndexSchemaIntegrationTest.java: new; reads the @Index names of NotificationLog and NotificationQueueEntry by reflection, asserts exactly 3, asserts each is in pg_indexes after the real migrations on postgres:16-alpine; negative control with the index V5 dropped.
- notification-service/src/main/java/com/incidentplatform/notification/domain/NotificationLog.java: class Javadoc only; names the new test in place of "nothing enforces it yet".

## How to verify
- `./mvnw -q test -pl notification-service -am -Dtest=NotificationIndexSchemaIntegrationTest` - the two tests.
- `./mvnw -q verify -pl notification-service -am` - the module gate.

## Tests changed and why
- none

## Deliberately out of scope
- Other services' @Index checks and a shared helper: backlog #0-410.

## Noticed, not touched
- none

## Follow-up needed

## Disputed
- none
