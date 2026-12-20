# Proofs: 0-36

| Criterion | Evidence | Kind |
|---|---|---|
| AC1 | `NotificationIndexSchemaIntegrationTest#everyEntityIndexExistsAfterMigrations` asserts missingFrom(declared) is empty | test |
| AC2 | same test: names read from `@Table.indexes()`, `hasSize(3)` | test |
| AC3 | `NotificationIndexSchemaIntegrationTest#reportsAnIndexTheMigrationsDropped` | test |
| AC4 | diff of notification-service/src/main is NotificationLog's Javadoc only | diff |
| AC5 | `./mvnw -q verify -pl notification-service -am` | test gate |

Test run: `./mvnw -q verify -pl notification-service -am` - PASS; the gate's own log is under `.ai/runs/0-36/`.
