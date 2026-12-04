package com.incidentplatform.notification.api;

import com.incidentplatform.notification.config.NotificationChannelProperties;
import com.incidentplatform.notification.config.SecurityConfig;
import com.incidentplatform.notification.slack.SlackActionService;
import com.incidentplatform.notification.slack.SlackSignatureVerifier;
import com.incidentplatform.shared.security.JwtUtils;
import com.incidentplatform.shared.security.ServiceTokenProvider;
import com.incidentplatform.shared.security.SharedSecurityAutoConfiguration;
import com.incidentplatform.shared.security.TenantStatusProvider;
import com.incidentplatform.shared.security.UnauthorizedEntryPoint;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.springdoc.core.configuration.SpringDocConfiguration;
import org.springdoc.core.properties.SpringDocConfigProperties;
import org.springdoc.core.properties.SwaggerUiConfigProperties;
import org.springdoc.core.properties.SwaggerUiOAuthProperties;
import org.springdoc.webmvc.core.configuration.SpringDocWebMvcConfiguration;
import org.springdoc.webmvc.ui.SwaggerConfig;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.autoconfigure.ImportAutoConfiguration;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.boot.test.context.TestComponent;
import org.springframework.context.annotation.Import;
import org.springframework.core.env.ConfigurableEnvironment;
import org.springframework.core.env.PropertySource;
import org.springframework.test.context.ContextConfiguration;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.endsWith;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * notification-service serves neither its OpenAPI document nor Swagger UI under
 * the configuration it ships with (backlog #0-73, ADR-0074): its
 * {@code application.yml} sets {@code springdoc.api-docs.enabled} and
 * {@code springdoc.swagger-ui.enabled} to {@code false}, and only compose, the
 * k8s dev overlay or a developer's {@code application-local.yml} turn them on.
 *
 * <h2>404, not 401</h2>
 * {@code SharedSecurityAutoConfiguration.PUBLIC_PATHS} still permits
 * {@code /v3/api-docs/**}, {@code /swagger-ui/**} and {@code /swagger-ui.html}
 * (the owner's choice on #0-73), so an anonymous request reaches the
 * dispatcher, which has no handler for them: 404. The chain is the real one,
 * {@link SecurityConfig} with the shared auto-configuration and a real
 * {@link JwtUtils}, as in {@link NotificationDenyByDefaultTest}; the web slice
 * filters out {@link SlackSignatureVerifier} and does not bind
 * {@link NotificationChannelProperties}, so both are added by hand there too.
 *
 * <h2>springdoc is loaded, and no test property sets it</h2>
 * {@code @WebMvcTest} loads none of springdoc's auto-configuration, so a plain
 * slice answers 404 whatever {@code application.yml} says. The api-docs and
 * swagger-ui configurations are imported explicitly, and {@link WhenEnabled}
 * shows that the same context serves both once the two keys are {@code true}:
 * the 404s come from the keys. {@link #bothKeysAreFalseInApplicationYml()} reads
 * the keys from {@code application.yml} itself; the swagger-ui key needs its own
 * assertion because {@link SwaggerConfig} also backs off when the api-docs key
 * alone is off, so the 404s would not show it missing.
 *
 * <p>Its own {@link TestApplication}, named with {@code @ContextConfiguration}:
 * this package holds several {@code @SpringBootConfiguration}s, and a search
 * would fail with "Found multiple @SpringBootConfiguration".
 */
@WebMvcTest
@ContextConfiguration(classes = NotificationApiDocsDisabledByDefaultTest.TestApplication.class)
@Import({SecurityConfig.class, UnauthorizedEntryPoint.class, JwtUtils.class, SlackSignatureVerifier.class})
@ImportAutoConfiguration({
        SharedSecurityAutoConfiguration.class,
        SpringDocConfiguration.class,
        SpringDocConfigProperties.class,
        SpringDocWebMvcConfiguration.class,
        SwaggerConfig.class,
        SwaggerUiConfigProperties.class,
        SwaggerUiOAuthProperties.class
})
@TestPropertySource(properties = {
        "security.cors.allowed-origins=http://localhost:4200",
        "jwt.secret=test-secret-key-minimum-64-characters-long-for-hs256-algorithm-padding",
        "jwt.access-token-ttl=PT15M",
        "jwt.service-token-ttl=PT1H",
        "jwt.refresh-token-ttl=P30D",
        "spring.application.name=notification-service",
        // An obviously fake signing secret, the one SlackSignatureVerifierTest uses.
        "notification.channels.slack.signing-secret=test-signing-secret-32chars-long"
})
@DisplayName("notification-service — no OpenAPI document or Swagger UI by default")
class NotificationApiDocsDisabledByDefaultTest {

    private static final String API_DOCS_KEY = "springdoc.api-docs.enabled";
    private static final String SWAGGER_UI_KEY = "springdoc.swagger-ui.enabled";

    /** The service's root package and the shared beans the chain needs (ADR-0073: a test-only root). */
    @TestComponent
    @SpringBootApplication(scanBasePackages = {
            "com.incidentplatform.notification",
            "com.incidentplatform.shared.security",
            "com.incidentplatform.shared.exception",
            "com.incidentplatform.shared.observability"
    })
    @EnableConfigurationProperties(NotificationChannelProperties.class)
    static class TestApplication {
    }

    @Autowired private MockMvc mockMvc;
    @Autowired private ConfigurableEnvironment environment;

    // The controller's collaborator: no request here reaches it.
    @MockitoBean private SlackActionService slackActionService;
    @MockitoBean private ServiceTokenProvider serviceTokenProvider;
    // Replaces AuthServiceTenantStatusProvider (application.yml sets auth-service.base-url).
    @MockitoBean private TenantStatusProvider tenantStatusProvider;

    @Test
    @DisplayName("GET /v3/api-docs without a token: 404")
    void apiDocsAnswer404() throws Exception {
        mockMvc.perform(get("/v3/api-docs")).andExpect(status().isNotFound());
    }

    @Test
    @DisplayName("GET /swagger-ui/index.html and /swagger-ui.html without a token: 404")
    void swaggerUiAnswers404() throws Exception {
        mockMvc.perform(get("/swagger-ui/index.html")).andExpect(status().isNotFound());
        mockMvc.perform(get("/swagger-ui.html")).andExpect(status().isNotFound());
    }

    @Test
    @DisplayName("application.yml sets both springdoc keys to false")
    void bothKeysAreFalseInApplicationYml() {
        assertThat(applicationYml(environment).getProperty(API_DOCS_KEY))
                .as(API_DOCS_KEY + " in application.yml").hasToString("false");
        assertThat(applicationYml(environment).getProperty(SWAGGER_UI_KEY))
                .as(SWAGGER_UI_KEY + " in application.yml").hasToString("false");
        assertThat(environment.getProperty(API_DOCS_KEY, Boolean.class)).as(API_DOCS_KEY).isFalse();
        assertThat(environment.getProperty(SWAGGER_UI_KEY, Boolean.class)).as(SWAGGER_UI_KEY).isFalse();
    }

    /**
     * The positive control: the same context with both keys on, as compose and
     * the dev overlay set them, serves the document and the UI.
     */
    @Nested
    @TestPropertySource(properties = {
            API_DOCS_KEY + "=true",
            SWAGGER_UI_KEY + "=true"
    })
    @DisplayName("with both springdoc keys set to true")
    class WhenEnabled {

        @Autowired private MockMvc enabledMockMvc;

        @Test
        @DisplayName("the document describes the Slack endpoint and Swagger UI is served")
        void docsAreServed() throws Exception {
            enabledMockMvc.perform(get("/v3/api-docs"))
                    .andExpect(status().isOk())
                    .andExpect(jsonPath("$.paths['/api/v1/slack/actions']").exists());
            enabledMockMvc.perform(get("/swagger-ui/index.html"))
                    .andExpect(status().isOk());
            enabledMockMvc.perform(get("/swagger-ui.html"))
                    .andExpect(status().is3xxRedirection())
                    .andExpect(header().string("Location", endsWith("/swagger-ui/index.html")));
        }
    }

    /** The property source Spring Boot loaded from the service's {@code application.yml}. */
    private static PropertySource<?> applicationYml(ConfigurableEnvironment environment) {
        return environment.getPropertySources().stream()
                .filter(source -> source.getName().contains("[application.yml]"))
                .findFirst()
                .orElseThrow(() -> new AssertionError("no property source from application.yml"));
    }
}
