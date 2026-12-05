package com.incidentplatform.shared.security;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.boot.DefaultBootstrapContext;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.WebApplicationType;
import org.springframework.boot.builder.SpringApplicationBuilder;
import org.springframework.boot.context.event.ApplicationEnvironmentPreparedEvent;
import org.springframework.boot.context.properties.source.ConfigurationPropertySources;
import org.springframework.context.ApplicationListener;
import org.springframework.context.ConfigurableApplicationContext;
import org.springframework.core.env.ConfigurableEnvironment;
import org.springframework.core.env.MapPropertySource;
import org.springframework.core.env.StandardEnvironment;
import org.springframework.core.env.SystemEnvironmentPropertySource;
import org.springframework.core.io.support.SpringFactoriesLoader;

import java.util.HashMap;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

/**
 * Every branch of {@link ApiDocsGuard} (backlog #0-360, ADR-0074): a key
 * missing, blank, both set, the environment-variable spelling, no springdoc,
 * and a real {@code SpringApplication} start.
 */
@DisplayName("ApiDocsGuard — a service with springdoc must set both switches (backlog #0-360)")
class ApiDocsGuardTest {

    private static final String API = ApiDocsGuard.API_DOCS_KEY;
    private static final String UI = ApiDocsGuard.SWAGGER_UI_KEY;

    @Test
    @DisplayName("one key missing alone is named, with ADR-0074 and the backlog item; the other is not")
    void eachKeyMissingAloneIsNamed() {
        assertThatThrownBy(() -> check(Map.of(UI, "false")))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining(API).hasMessageContaining("ADR-0074").hasMessageContaining("#0-360")
                .message().doesNotContain(UI);
        assertThatThrownBy(() -> check(Map.of(API, "false")))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining(UI).hasMessageContaining("ADR-0074")
                .message().doesNotContain(API);
    }

    @Test
    @DisplayName("neither key set names both")
    void bothKeysMissingAreNamed() {
        assertThatThrownBy(() -> check(Map.of()))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining(API).hasMessageContaining(UI);
    }

    @Test
    @DisplayName("an explicit value passes, true included")
    void explicitValuesPass() {
        assertThatCode(() -> check(Map.of(API, "false", UI, "false"))).doesNotThrowAnyException();
        assertThatCode(() -> check(Map.of(API, "true", UI, "true"))).doesNotThrowAnyException();
        assertThatCode(() -> check(Map.of(API, "true", UI, "false"))).doesNotThrowAnyException();
    }

    @Test
    @DisplayName("a blank value is missing: springdoc reads a blank as enabled")
    void blankCountsAsMissing() {
        assertThatThrownBy(() -> check(Map.of(API, "", UI, "false")))
                .isInstanceOf(IllegalStateException.class).hasMessageContaining(API);
        assertThatThrownBy(() -> check(Map.of(API, "false", UI, "  ")))
                .isInstanceOf(IllegalStateException.class).hasMessageContaining(UI);
    }

    @Test
    @DisplayName("the environment variables of compose and the dev overlay satisfy the guard")
    void environmentVariableSpellingPasses() {
        final StandardEnvironment environment = new StandardEnvironment();
        environment.getPropertySources().replace(StandardEnvironment.SYSTEM_ENVIRONMENT_PROPERTY_SOURCE_NAME,
                new SystemEnvironmentPropertySource(StandardEnvironment.SYSTEM_ENVIRONMENT_PROPERTY_SOURCE_NAME,
                        Map.of("SPRINGDOC_API_DOCS_ENABLED", "true", "SPRINGDOC_SWAGGER_UI_ENABLED", "true")));
        ConfigurationPropertySources.attach(environment);
        assertThat(ApiDocsGuard.missingKeys(environment)).isEmpty();
        assertThatCode(() -> new ApiDocsGuard(name -> true).onApplicationEvent(prepared(environment)))
                .doesNotThrowAnyException();
    }

    @Test
    @DisplayName("a configured value is not quoted in the refusal: it comes from outside")
    void valueNotQuoted() {
        assertThatThrownBy(() -> check(Map.of("springdoc.other", "x\r\nINFO forged", UI, "false")))
                .isInstanceOf(IllegalStateException.class)
                .message().doesNotContain("forged").doesNotContain("\n");
        assertThatThrownBy(() -> check(Map.of(API, " \r\n ", UI, "false")))
                .isInstanceOf(IllegalStateException.class)
                .message().doesNotContain("\r");
    }

    @Test
    @DisplayName("without springdoc on the class path nothing is checked")
    void noSpringdocNoCheck() {
        assertThatCode(() -> new ApiDocsGuard(name -> false).onApplicationEvent(prepared(environment(Map.of()))))
                .doesNotThrowAnyException();
    }

    @Test
    @DisplayName("springdoc is found by the name of a class: absent from shared, and a present class is found")
    void markerLookupOnSharedClasspath() {
        assertThat(ApiDocsGuard.present(ApiDocsGuard.SPRINGDOC_MARKER_CLASS)).isFalse();
        assertThat(ApiDocsGuard.present(ApiDocsGuard.class.getName())).isTrue();
        assertThatCode(() -> new ApiDocsGuard().onApplicationEvent(prepared(environment(Map.of()))))
                .doesNotThrowAnyException();
    }

    @Test
    @DisplayName("a real start with a key missing fails, naming it")
    void realStartFailsWithAKeyMissing() {
        assertThatThrownBy(() -> start("--" + API + "=false"))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining(UI);
    }

    @Test
    @DisplayName("a real start with both keys set starts")
    void realStartWithBothKeysStarts() {
        try (ConfigurableApplicationContext context = start("--" + API + "=false", "--" + UI + "=false")) {
            assertThat(context.isActive()).isTrue();
        }
    }

    @Test
    @DisplayName("the guard is registered in spring.factories")
    void registeredInSpringFactories() {
        assertThat(SpringFactoriesLoader.forDefaultResourceLocation(getClass().getClassLoader())
                .load(ApplicationListener.class))
                .anyMatch(listener -> listener instanceof ApiDocsGuard);
    }

    private static ConfigurableApplicationContext start(String... args) {
        return new SpringApplicationBuilder(Config.class)
                .web(WebApplicationType.NONE)
                .listeners(new ApiDocsGuard(name -> true))
                .run(args);
    }

    @org.springframework.context.annotation.Configuration
    static class Config {
    }

    private static void check(Map<String, String> properties) {
        new ApiDocsGuard(name -> true).onApplicationEvent(prepared(environment(properties)));
    }

    private static ApplicationEnvironmentPreparedEvent prepared(ConfigurableEnvironment environment) {
        return new ApplicationEnvironmentPreparedEvent(new DefaultBootstrapContext(),
                new SpringApplication(), new String[0], environment);
    }

    private static ConfigurableEnvironment environment(Map<String, String> properties) {
        final StandardEnvironment environment = new StandardEnvironment();
        environment.getPropertySources().addFirst(new MapPropertySource("test", new HashMap<>(properties)));
        return environment;
    }
}
