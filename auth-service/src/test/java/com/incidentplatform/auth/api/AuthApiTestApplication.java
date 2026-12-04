package com.incidentplatform.auth.api;

import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.test.context.TestComponent;
import org.springframework.context.annotation.Import;

/**
 * Shared {@code @SpringBootApplication} for all {@code @WebMvcTest} classes
 * in the {@code auth.api} package.
 *
 * <h2>Why a shared class</h2>
 * Spring Boot's {@code @WebMvcTest} looks for a {@code @SpringBootConfiguration}
 * in the package hierarchy. Having one {@code TestApplication} per test class
 * causes {@code IllegalStateException: Found multiple @SpringBootConfiguration}
 * when tests run together — Spring finds all inner {@code TestApplication}
 * classes in the same package and cannot decide which to use.
 *
 * <p>A single top-level {@code TestApplication} in the package resolves the
 * conflict: every {@code @WebMvcTest} in this package shares the same
 * bootstrap configuration.
 *
 * <h2>scanBasePackages</h2>
 * Includes only the packages needed for the web and security layers —
 * excludes JPA, Flyway, and Kafka to keep the web slice fast.
 *
 * <h2>Fixed (backlog #0-86): {@code @TestComponent}</h2>
 * This class sits under {@code AuthServiceApplication}'s scan
 * ({@code com.incidentplatform.auth}). Boot's {@code TestTypeExcludeFilter} drops
 * {@code @TestComponent} and {@code @TestConfiguration} classes from a test's scan,
 * but not a plain {@code @SpringBootConfiguration}: without this annotation the
 * {@code @SpringBootTest} integration tests would still pick this class up and,
 * through its {@code @Import}, the slice's no-op and mock beans. The slices still
 * find it: {@code @WebMvcTest}'s search for a {@code @SpringBootConfiguration}
 * applies no exclude filter. It stays in this package, so no slice needs a
 * {@code @ContextConfiguration} (ADR-0073).
 */
@TestComponent
@Import(AuthWebMvcTestConfig.class)
@SpringBootApplication(scanBasePackages = {
        "com.incidentplatform.auth.api",
        "com.incidentplatform.auth.config",
        "com.incidentplatform.shared.security",
        "com.incidentplatform.shared.exception",
        "com.incidentplatform.shared.observability"
})
public class AuthApiTestApplication {
}
