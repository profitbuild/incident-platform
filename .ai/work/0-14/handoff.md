# Handoff: 0-14

## Changed
- oncall-service `SecurityConfig`: matcher `/api/v1/oncall/by-slack/*` with `hasAnyRole(SERVICE, ADMIN)` before the catch-all; class Javadoc gets a Layer 1 entry and loses the Layer 2 "authenticated only" line.
- oncall-service `OncallScheduleController`: Javadoc of `findBySlackUserId` (restricted at URL level), its `@Operation` text and a 403 `@ApiResponse`; `getCurrentByUserId` Javadoc no longer says `/by-slack` falls through.
- `OncallScheduleControllerSecurityTest`: role matrix row, new nested `BySlackEndpoint` (SERVICE 200 with the principal's tenant, ADMIN 204, RESPONDER/INGESTOR/no-role 403 with the service never called, 401).
- `OncallServiceTokenAuthenticationTest`: three real-token by-slack cases.
- README "Infrastructure Hardening": Service identity bullet names `/by-slack/*` (#0-14); "Not done yet" > Application records the catch-all gap, #0-352.

## How to verify
- `./mvnw -q test -pl oncall-service -am -Dtest=OncallScheduleControllerSecurityTest+OncallServiceTokenAuthenticationTest+OncallDenyByDefaultTest+OncallScheduleControllerTest -Dsurefire.failIfNoSpecifiedTests=false` — passed.

## Tests changed and why
- `OncallScheduleControllerSecurityTest.ServiceRole#findBySlackUserId_returns204ForService`: only its @DisplayName text (dropped "authenticated-only"); assertion unchanged (AC3). The nested class's DisplayName changed the same way.

## Deliberately out of scope
- Platform-wide ServicePrincipal default for catch-all routes: backlog #0-352.

## Noticed, not touched
- none

## Follow-up needed

## Disputed
