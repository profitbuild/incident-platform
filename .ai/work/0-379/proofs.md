# Proofs: #0-379

| Criterion | Evidence | Kind |
|---|---|---|
| AC1 | `SlackMessageTsKeyTest#sameValuesAreEqualWithSameHashCode` asserts reflexive, symmetric equality and equal hashCode | test |
| AC2 | `SlackMessageTsKeyTest#differentIncidentIdOrChannelIsNotEqual` asserts inequality when only one field differs, both directions | test |
| AC3 | `SlackMessageTsKeyTest#notEqualToNullOrOtherType` asserts equals is false for null, a UUID and a String | test |
| AC4 | `SlackMessageTsKeyTest#nullFieldsCompareNullSafely` asserts null channel and null incidentId equal only the same null | test |
| AC5 | `SlackMessageTsKeyTest#worksAsHashSetAndHashMapKey` asserts set size 2 and a map lookup by a rebuilt key | test |
| AC6 | `./mvnw -q verify -pl notification-service -am`; the diff lists only notification-service/src/test and .ai/work/0-379 | test gate |

Test run: `./mvnw -q verify -pl notification-service -am` — passed (exit 0, no failure reported); the autopilot's own gate writes `.ai/runs/0-379/tests-r0.log`.
