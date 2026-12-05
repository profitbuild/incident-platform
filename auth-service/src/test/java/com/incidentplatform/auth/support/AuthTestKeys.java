package com.incidentplatform.auth.support;

import org.springframework.test.context.TestPropertySource;

import java.lang.annotation.Documented;
import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;

/**
 * The two dev-only encryption keys every auth-service test that starts a Spring context needs
 * ({@code mfa.encryption-key} and {@code slack.encryption-key}), written once (backlog #0-361).
 *
 * <p>Sixteen test classes used to carry their own copy. Each copy had to carry its own
 * secret-scan allow marker, and a copy without one broke the scan (backlog #0-197, PR #590,
 * and backlog #0-73, PR #755); the scan also runs before every commit (ADR-0075). Here the values
 * sit on one line with one marker, and {@code AuthTestKeysOnlySourceTest} refuses a literal key
 * anywhere else under {@code src/test/java}.
 *
 * <p>The values are the base64 of {@code test-key-32-bytes-for-dev-only!!} and
 * {@code slack-key-32-bytes-for-dev-only!}: 32 bytes each, as {@code AesEncryptionService}
 * requires, and no secret.
 *
 * <p>A class may keep its own {@code @TestPropertySource} for {@code jwt.*}: Spring merges it with
 * this one, and its entries win on a conflicting key. A {@code @Nested} class with
 * {@code @NestedTestConfiguration(OVERRIDE)} inherits no outer configuration, so it must carry
 * {@code @AuthTestKeys} itself.
 */
@Target(ElementType.TYPE)
@Retention(RetentionPolicy.RUNTIME)
@Documented
@TestPropertySource(properties = {"mfa.encryption-key=dGVzdC1rZXktMzItYnl0ZXMtZm9yLWRldi1vbmx5ISE=", "slack.encryption-key=c2xhY2sta2V5LTMyLWJ5dGVzLWZvci1kZXYtb25seSE="}) // gitleaks:allow: dev-only test keys, no secret
public @interface AuthTestKeys {
}
