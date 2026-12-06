package com.incidentplatform.postmortem.client;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.incidentplatform.postmortem.config.GeminiProperties;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.test.web.client.MockRestServiceServer;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.content;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.header;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.jsonPath;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.method;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.requestTo;
import static org.springframework.test.web.client.response.MockRestResponseCreators.withBadRequest;
import static org.springframework.test.web.client.response.MockRestResponseCreators.withServerError;
import static org.springframework.test.web.client.response.MockRestResponseCreators.withSuccess;

/**
 * Unit tests of {@link GeminiClientImpl} (backlog #0-378, the rest of #0-246).
 *
 * <p>The client is built by hand on a {@link RestClient} bound to a
 * {@link MockRestServiceServer}, with a real {@link ObjectMapper}. Without a
 * Spring proxy {@code @Retry} and {@code @CircuitBreaker} do not run, so each
 * {@code generate} call makes exactly one request; the resilience behaviour is
 * deliberately out of scope (the owner's answer to the Ready check (a)).
 * {@code buildRequestBody}'s catch stays uncovered on purpose (Ready check
 * (b)): with a real {@code ObjectMapper} it cannot be reached.
 *
 * <p>The API key is an obvious fake, not shaped like a Google key.
 */
class GeminiClientImplTest {

    private static final String BASE_URL = "http://gemini.test";
    private static final String API_KEY = "test-api-key";
    private static final String MODEL = "gemini-test";

    private MockRestServiceServer server;
    private GeminiClientImpl client;

    @BeforeEach
    void setUp() {
        final RestClient.Builder builder = RestClient.builder().baseUrl(BASE_URL);
        server = MockRestServiceServer.bindTo(builder).build();
        client = new GeminiClientImpl(
                builder.build(),
                new ObjectMapper(),
                new GeminiProperties(API_KEY, BASE_URL, MODEL, 30));
    }

    private static String candidates(String text) {
        return "{\"candidates\":[{\"content\":{\"parts\":[{\"text\":\""
                + text + "\"}]}}]}";
    }

    @Test
    void generatePostsToModelEndpointWithKeyHeaderAndReturnsText() {
        server.expect(requestTo(BASE_URL + "/v1beta/models/gemini-test:generateContent"))
                .andExpect(method(HttpMethod.POST))
                .andExpect(header("x-goog-api-key", API_KEY))
                .andExpect(content().contentType(MediaType.APPLICATION_JSON))
                .andExpect(jsonPath("$.system_instruction.parts[0].text").value("the system"))
                .andExpect(jsonPath("$.contents[0].parts[0].text").value("the user"))
                .andExpect(request -> {
                    assertThat(request.getURI().getRawQuery()).isNull();
                    assertThat(request.getURI().toString()).doesNotContain(API_KEY);
                })
                .andRespond(withSuccess(candidates("generated text"),
                        MediaType.APPLICATION_JSON));

        final String result = client.generate("the system", "the user");

        assertThat(result).isEqualTo("generated text");
        server.verify();
    }

    @Test
    void serverErrorThrowsGeminiExceptionWithRestClientCause() {
        server.expect(requestTo(BASE_URL + "/v1beta/models/gemini-test:generateContent"))
                .andRespond(withServerError());

        assertThatThrownBy(() -> client.generate("s", "u"))
                .isInstanceOf(GeminiException.class)
                .hasMessageStartingWith("Gemini API request failed")
                .cause().isInstanceOf(RestClientException.class);
        server.verify();
    }

    @Test
    void clientErrorThrowsGeminiExceptionWithRestClientCause() {
        server.expect(requestTo(BASE_URL + "/v1beta/models/gemini-test:generateContent"))
                .andRespond(withBadRequest());

        assertThatThrownBy(() -> client.generate("s", "u"))
                .isInstanceOf(GeminiException.class)
                .hasMessageStartingWith("Gemini API request failed")
                .cause().isInstanceOf(RestClientException.class);
        server.verify();
    }

    @Test
    void missingCandidatesThrowsMissingText() {
        server.expect(requestTo(BASE_URL + "/v1beta/models/gemini-test:generateContent"))
                .andRespond(withSuccess("{\"candidates\":[]}", MediaType.APPLICATION_JSON));

        assertThatThrownBy(() -> client.generate("s", "u"))
                .isInstanceOf(GeminiException.class)
                .hasMessageStartingWith("Gemini response missing text field");
        server.verify();
    }

    @Test
    void nullTextThrowsMissingText() {
        server.expect(requestTo(BASE_URL + "/v1beta/models/gemini-test:generateContent"))
                .andRespond(withSuccess(
                        "{\"candidates\":[{\"content\":{\"parts\":[{\"text\":null}]}}]}",
                        MediaType.APPLICATION_JSON));

        assertThatThrownBy(() -> client.generate("s", "u"))
                .isInstanceOf(GeminiException.class)
                .hasMessageStartingWith("Gemini response missing text field");
        server.verify();
    }

    @Test
    void longBodyIsTruncatedTo500InMessage() {
        // 500 characters of padding plus a distinct 501st one
        final String body = "{\"pad\":\"" + "x".repeat(600) + "\"}";
        final String marked = body.substring(0, 500) + "Z" + body.substring(501);
        server.expect(requestTo(BASE_URL + "/v1beta/models/gemini-test:generateContent"))
                .andRespond(withSuccess(marked, MediaType.APPLICATION_JSON));

        assertThatThrownBy(() -> client.generate("s", "u"))
                .isInstanceOf(GeminiException.class)
                .hasMessageStartingWith("Gemini response missing text field")
                .hasMessageContaining(marked.substring(0, 500) + "... [truncated]")
                .message().doesNotContain(marked.substring(0, 501));
        server.verify();
    }

    @Test
    void shortBodyAppearsWholeInMessage() {
        final String body = "{\"pad\":\"short\"}";
        server.expect(requestTo(BASE_URL + "/v1beta/models/gemini-test:generateContent"))
                .andRespond(withSuccess(body, MediaType.APPLICATION_JSON));

        assertThatThrownBy(() -> client.generate("s", "u"))
                .isInstanceOf(GeminiException.class)
                .hasMessageEndingWith(body)
                .message().doesNotContain("[truncated]");
        server.verify();
    }

    @Test
    void nonJsonBodyThrowsParseFailure() {
        server.expect(requestTo(BASE_URL + "/v1beta/models/gemini-test:generateContent"))
                .andRespond(withSuccess("not json", MediaType.APPLICATION_JSON));

        assertThatThrownBy(() -> client.generate("s", "u"))
                .isInstanceOf(GeminiException.class)
                .hasMessageStartingWith("Failed to parse Gemini response");
        server.verify();
    }

    @Test
    void emptyBodyThrowsGeminiException() {
        server.expect(requestTo(BASE_URL + "/v1beta/models/gemini-test:generateContent"))
                .andRespond(withSuccess("", MediaType.APPLICATION_JSON));

        assertThatThrownBy(() -> client.generate("s", "u"))
                .isInstanceOf(GeminiException.class)
                .hasMessageStartingWith("Failed to parse Gemini response");
        server.verify();
    }

    @Test
    void fallbackThrowsUnavailableWithCause() {
        final RuntimeException ex = new RuntimeException("boom");

        assertThatThrownBy(() -> client.generateFallback("s", "u", ex))
                .isInstanceOf(GeminiException.class)
                .hasMessage("Gemini API unavailable: boom")
                .hasCauseReference(ex);
    }
}
