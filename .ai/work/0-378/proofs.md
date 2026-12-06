# Proofs: 0-378

| Criterion | Evidence | Kind |
|---|---|---|
| AC1 | `GeminiClientImplTest#generatePostsToModelEndpointWithKeyHeaderAndReturnsText` asserts URL, header, content type, body fields, returned text, no key in the URI | test |
| AC2 | `GeminiClientImplTest#serverErrorThrowsGeminiExceptionWithRestClientCause`, `#clientErrorThrowsGeminiExceptionWithRestClientCause` | test |
| AC3 | `GeminiClientImplTest#missingCandidatesThrowsMissingText`, `#nullTextThrowsMissingText` | test |
| AC4 | `GeminiClientImplTest#longBodyIsTruncatedTo500InMessage`, `#shortBodyAppearsWholeInMessage` | test |
| AC5 | `GeminiClientImplTest#nonJsonBodyThrowsParseFailure`, `#emptyBodyThrowsGeminiException` (the empty body does throw "Failed to parse Gemini response") | test |
| AC6 | `GeminiClientImplTest#fallbackThrowsUnavailableWithCause` | test |
| AC7 | `./mvnw -q verify -pl postmortem-service -am` passes; the diff holds only the new test file and `.ai/work/0-378` | command |

Test run: `./mvnw -q verify -pl postmortem-service -am` — PASS, GeminiClientImplTest 10 tests.
