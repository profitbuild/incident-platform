# Proofs: 0-34

Each acceptance criterion and the evidence that shows it (`.ai/rules/acceptance.md`). No pasted logs and
no secrets: the full output is in `.ai/runs/<item>/` (gitignored), named here.

| Criterion | Evidence | Kind |
|---|---|---|
| AC1 | `ServiceTokenProviderTest.Metrics#registersEveryMeterUnderServiceTokenCache` finds `cache.gets{result=hit}`, `cache.gets{result=miss}`, `cache.puts`, `cache.evictions`, `cache.puts.skipped` and `cache.size`, each by name and `cache=service-token`, in a `SimpleMeterRegistry`; after two `getPurposeToken` calls every one is 0 | test |
| AC2 | `ServiceTokenProviderTest.Metrics#countsHitAndMissAndPut`: first call miss 1, puts 1, hit 0, size 1; second call hit 1, miss and puts still 1 | test |
| AC3 | `ServiceTokenProviderTest.Metrics#oneMissPerMintedTokenUnderContention`: one thread held inside `generateServiceToken` by a latch, 7 more polled until `Thread.State.BLOCKED` on the monitor (deadline, no sleep); after release miss +1, hit +7, `generateServiceToken` called twice in total, every thread got the fresh token | test |
| AC4 | `ServiceTokenProviderTest.Metrics#skippedPutWhenFullOfLiveEntries`: with `MAX_CACHED_TENANTS` live tokens a new key returns the token, `cache.size` stays at the max, `cache.puts.skipped` 1, `cache.puts` unchanged, `cache.evictions` 0, one WARN starting "Service token cache full" | test |
| AC5 | `ServiceTokenProviderTest.Metrics#expiredEntriesRemovedAreEvictions`: 10 live + 990 expired tokens, a new key adds exactly 990 to `cache.evictions`, `cache.size` drops to 11, `cache.puts` +1 | test |
| AC6 | `ServiceTokenProviderTest#setUp` and `TokenCaching#usesServiceExpirationMs` construct with a `SimpleMeterRegistry`; Spring wiring of all 7 services by the test gate's `./mvnw verify` | test + gate |

Test run: `./mvnw -q test -pl shared -am -Dtest=ServiceTokenProviderTest` — PASS, 21 tests (implementer's run).
Full run: the test gate's log under `.ai/runs/0-34/` (written by `scripts/factory/run-tests.sh`).
