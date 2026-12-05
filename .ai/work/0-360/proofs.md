# Proofs: 0-360

| Criterion | Evidence | Kind |
|---|---|---|
| AC1 | `ApiDocsGuardTest#registeredInSpringFactories`, `#eachKeyMissingAloneIsNamed`, `#bothKeysMissingAreNamed`, `#markerLookupOnSharedClasspath` | test |
| AC2 | `ApiDocsGuardTest#realStartFailsWithAKeyMissing`, `#realStartWithBothKeysStarts`, `#explicitValuesPass`, `#environmentVariableSpellingPasses`, `#noSpringdocNoCheck` | test |
| AC3 | the six `*ApiDocsDisabledByDefaultTest` unchanged and run green with the guard active | test |
| AC4 | ADR-0074 section "Enforcement (backlog #0-360)" | docs |
| AC5 | README "API docs off by default" bullet, last sentence | docs |

Test run: `./mvnw -q test -pl shared -am -Dtest=ApiDocsGuardTest` and the six services' `*ApiDocsDisabledByDefaultTest` - PASS; the full `verify` is the gate's run.
