# Handoff: 0-360

## Changed
- shared/src/main/java/com/incidentplatform/shared/security/ApiDocsGuard.java: new start-up guard (springdoc found by class name; both springdoc keys must have a non-blank value in any property source).
- shared/src/main/resources/META-INF/spring.factories: ApiDocsGuard registered as an ApplicationListener.
- shared/src/test/java/com/incidentplatform/shared/security/ApiDocsGuardTest.java: new.
- .ai/decisions/0074-...md, .ai/decisions/README.md, .ai/context/architecture.md, README.md: enforcement documented.

## How to verify
- `./mvnw -q test -pl shared -am -Dtest=ApiDocsGuardTest` - every branch of the guard, a real SpringApplication start, spring.factories registration.
- `./mvnw -q test -pl auth-service,ingestion-service,incident-service,notification-service,oncall-service,postmortem-service -am -Dtest=*ApiDocsDisabledByDefaultTest` - the six services still start with the guard active.

## Tests changed and why
- none

## Deliberately out of scope
- The six services' application.yml and *ApiDocsDisabledByDefaultTest (AC3).

## Noticed, not touched
- none

## Follow-up needed

## Disputed
