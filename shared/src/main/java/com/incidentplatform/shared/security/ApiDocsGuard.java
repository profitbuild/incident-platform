package com.incidentplatform.shared.security;

import org.springframework.boot.context.event.ApplicationEnvironmentPreparedEvent;
import org.springframework.boot.context.logging.LoggingApplicationListener;
import org.springframework.context.ApplicationListener;
import org.springframework.core.Ordered;
import org.springframework.core.env.ConfigurableEnvironment;
import org.springframework.util.ClassUtils;

import java.util.ArrayList;
import java.util.List;
import java.util.function.Predicate;

/**
 * Refuses to start a service that has springdoc on its class path and does not
 * say, for both of its switches, whether the API docs are on (backlog #0-360,
 * ADR-0074).
 *
 * <h2>Why</h2>
 * {@code SharedSecurityAutoConfiguration.PUBLIC_PATHS} permits {@code
 * /v3/api-docs/**} and {@code /swagger-ui/**} in every chain, and springdoc's
 * own default is enabled. ADR-0074 turned the docs off by two literals in each
 * service's {@code application.yml}, but a seventh service that adds springdoc
 * and forgets them would serve its whole API description to any caller, and
 * only a reviewer remembering the ADR would catch it.
 *
 * <h2>Why this and not the alternatives</h2>
 * Changing springdoc's default for every service from {@code shared} (A) would
 * reverse ADR-0074 decision 1, which put the literal in each service. A test
 * per service (B) does not see a seventh service, and a test in {@code shared}
 * that reads its sibling modules depends on paths outside its module. This
 * guard (C) checks the two keys where every service already passes, and fails
 * closed the way {@link com.incidentplatform.shared.logging.StructuredLoggingGuard}
 * does: it reads the environment as Spring Boot will use it, whatever set it.
 *
 * <h2>What it checks</h2>
 * Springdoc is detected by the name of its configuration class, with no
 * dependency of {@code shared} on it; without it (escalation-service) the guard
 * does nothing. Each of {@value #API_DOCS_KEY} and {@value #SWAGGER_UI_KEY}
 * must have a value in some property source, an environment variable spelling
 * included. {@code true} passes (compose, the dev overlay and a developer's
 * {@code application-local.yml} set it); a blank value counts as missing,
 * because springdoc reads a blank as enabled. A configured value is never
 * quoted: it comes from outside.
 *
 * <p>It runs right after {@link LoggingApplicationListener}, so its refusal is
 * logged in ECS before the application stops.
 */
public class ApiDocsGuard implements ApplicationListener<ApplicationEnvironmentPreparedEvent>, Ordered {

    /** Springdoc's switch for the OpenAPI document. */
    public static final String API_DOCS_KEY = "springdoc.api-docs.enabled";

    /** Springdoc's switch for Swagger UI. */
    public static final String SWAGGER_UI_KEY = "springdoc.swagger-ui.enabled";

    /** A class of springdoc-openapi-starter-common, named as a string: shared has no springdoc dependency. */
    public static final String SPRINGDOC_MARKER_CLASS = "org.springdoc.core.configuration.SpringDocConfiguration";

    private final Predicate<String> classPresent;

    /** The listener as Spring Boot instantiates it from {@code spring.factories}. */
    public ApiDocsGuard() {
        this.classPresent = ApiDocsGuard::present;
    }

    static boolean present(String className) {
        return ClassUtils.isPresent(className, ApiDocsGuard.class.getClassLoader());
    }

    /** For tests: the class-path lookup is injected. */
    ApiDocsGuard(Predicate<String> classPresent) {
        this.classPresent = classPresent;
    }

    @Override
    public void onApplicationEvent(ApplicationEnvironmentPreparedEvent event) {
        if (!classPresent.test(SPRINGDOC_MARKER_CLASS)) {
            return;
        }
        final List<String> missing = missingKeys(event.getEnvironment());
        if (!missing.isEmpty()) {
            throw new IllegalStateException("springdoc is on the class path but " + String.join(" and ", missing)
                    + " is not set (ADR-0074, backlog #0-360): its default is enabled, and the docs paths are public. "
                    + "Set both keys to false in the service's application.yml; true only through the environment "
                    + "(SPRINGDOC_API_DOCS_ENABLED, SPRINGDOC_SWAGGER_UI_ENABLED) or application-local.yml.");
        }
    }

    /**
     * The keys with no value, or a blank one, in any property source. Only the
     * key names are returned, never a value.
     */
    static List<String> missingKeys(ConfigurableEnvironment environment) {
        final List<String> missing = new ArrayList<>();
        for (final String key : List.of(API_DOCS_KEY, SWAGGER_UI_KEY)) {
            final String value = environment.getProperty(key);
            if (value == null || value.isBlank()) {
                missing.add(key);
            }
        }
        return missing;
    }

    @Override
    public int getOrder() {
        return LoggingApplicationListener.DEFAULT_ORDER + 2;
    }
}
