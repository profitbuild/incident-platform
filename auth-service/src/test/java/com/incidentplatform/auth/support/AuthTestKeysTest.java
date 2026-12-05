package com.incidentplatform.auth.support;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.env.Environment;
import org.springframework.test.context.NestedTestConfiguration;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.context.junit.jupiter.SpringJUnitConfig;

import java.util.Base64;

import static org.assertj.core.api.Assertions.assertThat;

/**
 * {@link AuthTestKeys} reaches the context together with the class's own {@code jwt.*}, also in a
 * {@code @Nested} class under OVERRIDE, which inherits no outer configuration (backlog #0-361).
 * The assertions are on the property values, not only on a context that started.
 */
@SpringJUnitConfig(AuthTestKeysTest.EmptyConfig.class)
@AuthTestKeys
@TestPropertySource(properties = "jwt.secret=outer-test-secret-key-minimum-64-characters-long-for-hs256-algorithm")
@DisplayName("AuthTestKeys")
class AuthTestKeysTest {

    @Configuration
    static class EmptyConfig {
    }

    @Autowired
    private Environment env;

    @Test
    @DisplayName("gives both 32-byte keys, different from each other, next to the class's own jwt.secret")
    void keysAndOwnPropertiesApply() {
        assertKeys(env);
        assertThat(env.getProperty("jwt.secret"))
                .isEqualTo("outer-test-secret-key-minimum-64-characters-long-for-hs256-algorithm");
    }

    @Nested
    @NestedTestConfiguration(NestedTestConfiguration.EnclosingConfiguration.OVERRIDE)
    @SpringJUnitConfig(EmptyConfig.class)
    @AuthTestKeys
    @TestPropertySource(properties = "jwt.refresh-token-ttl=P30D")
    @DisplayName("under OVERRIDE")
    class Overridden {

        @Autowired
        private Environment nestedEnv;

        @Test
        @DisplayName("gives both keys and its own jwt.*, and nothing of the outer class's")
        void keysApplyUnderOverride() {
            assertKeys(nestedEnv);
            assertThat(nestedEnv.getProperty("jwt.refresh-token-ttl")).isEqualTo("P30D");
            assertThat(nestedEnv.getProperty("jwt.secret")).isNull();
        }
    }

    private static void assertKeys(Environment environment) {
        String mfa = environment.getProperty("mfa.encryption-key");
        String slack = environment.getProperty("slack.encryption-key");
        assertThat(mfa).isNotBlank();
        assertThat(slack).isNotBlank().isNotEqualTo(mfa);
        assertThat(Base64.getDecoder().decode(mfa)).hasSize(32);
        assertThat(Base64.getDecoder().decode(slack)).hasSize(32);
    }
}
