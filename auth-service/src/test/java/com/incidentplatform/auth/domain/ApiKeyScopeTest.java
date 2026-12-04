package com.incidentplatform.auth.domain;

import com.incidentplatform.shared.security.SecurityRoles;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.junit.jupiter.params.provider.EnumSource;

import java.util.Arrays;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.function.Function;
import java.util.stream.Collectors;

import static com.incidentplatform.shared.security.SecurityRoles.ROLE_ADMIN;
import static com.incidentplatform.shared.security.SecurityRoles.ROLE_INGESTOR;
import static com.incidentplatform.shared.security.SecurityRoles.ROLE_RESPONDER;
import static org.assertj.core.api.Assertions.assertThat;

/** Which roles may hold which scope on a personal key (backlog #0-46, ADR-0071). */
@DisplayName("ApiKeyScope")
class ApiKeyScopeTest {

    @ParameterizedTest(name = "{1} holds {0}: {2}")
    @CsvSource({
            "INCIDENTS_READ,    ROLE_ADMIN,     true",
            "INCIDENTS_READ,    ROLE_RESPONDER, true",
            "INCIDENTS_READ,    ROLE_INGESTOR,  false",
            "INCIDENTS_WRITE,   ROLE_ADMIN,     true",
            "INCIDENTS_WRITE,   ROLE_RESPONDER, true",
            "INCIDENTS_WRITE,   ROLE_INGESTOR,  false",
            "ALERTS_INGEST,     ROLE_ADMIN,     true",
            "ALERTS_INGEST,     ROLE_RESPONDER, false",
            "ALERTS_INGEST,     ROLE_INGESTOR,  true",
            "POSTMORTEMS_READ,  ROLE_ADMIN,     true",
            "POSTMORTEMS_READ,  ROLE_RESPONDER, true",
            "POSTMORTEMS_READ,  ROLE_INGESTOR,  false",
            "POSTMORTEMS_WRITE, ROLE_ADMIN,     true",
            "POSTMORTEMS_WRITE, ROLE_RESPONDER, true",
            "POSTMORTEMS_WRITE, ROLE_INGESTOR,  false",
            "ONCALL_READ,       ROLE_ADMIN,     true",
            "ONCALL_READ,       ROLE_RESPONDER, true",
            "ONCALL_READ,       ROLE_INGESTOR,  false",
            "TEAMS_READ,        ROLE_ADMIN,     true",
            "TEAMS_READ,        ROLE_RESPONDER, true",
            "TEAMS_READ,        ROLE_INGESTOR,  false",
            "TEAMS_WRITE,       ROLE_ADMIN,     true",
            "TEAMS_WRITE,       ROLE_RESPONDER, false",
            "TEAMS_WRITE,       ROLE_INGESTOR,  false",
    })
    @DisplayName("each role and scope has its pinned outcome")
    void allowedForRole(ApiKeyScope scope, String role, boolean allowed) {
        assertThat(scope.allowedForRole(role)).isEqualTo(allowed);
    }

    @Test
    @DisplayName("the table lists every scope, so a new constant without its row fails here")
    void tableCoversEveryScope() {
        final Map<ApiKeyScope, Set<String>> expected = Map.of(
                ApiKeyScope.INCIDENTS_READ,    Set.of(ROLE_ADMIN, ROLE_RESPONDER),
                ApiKeyScope.INCIDENTS_WRITE,   Set.of(ROLE_ADMIN, ROLE_RESPONDER),
                ApiKeyScope.ALERTS_INGEST,     Set.of(ROLE_ADMIN, ROLE_INGESTOR),
                ApiKeyScope.POSTMORTEMS_READ,  Set.of(ROLE_ADMIN, ROLE_RESPONDER),
                ApiKeyScope.POSTMORTEMS_WRITE, Set.of(ROLE_ADMIN, ROLE_RESPONDER),
                ApiKeyScope.ONCALL_READ,       Set.of(ROLE_ADMIN, ROLE_RESPONDER),
                ApiKeyScope.TEAMS_READ,        Set.of(ROLE_ADMIN, ROLE_RESPONDER),
                ApiKeyScope.TEAMS_WRITE,       Set.of(ROLE_ADMIN));

        final Map<ApiKeyScope, Set<String>> actual = Arrays.stream(ApiKeyScope.values())
                .collect(Collectors.toMap(Function.identity(), ApiKeyScope::getAllowedRoles));

        assertThat(actual).isEqualTo(expected);
    }

    @ParameterizedTest
    @EnumSource(ApiKeyScope.class)
    @DisplayName("a role the table does not know, or none, gets no scope")
    void unknownRoleGetsNoScope(ApiKeyScope scope) {
        assertThat(scope.allowedForRole(SecurityRoles.ROLE_SERVICE)).isFalse();
        assertThat(scope.allowedForRole(SecurityRoles.ROLE_API_KEY_INTROSPECTION)).isFalse();
        assertThat(scope.allowedForRole("ROLE_UNKNOWN")).isFalse();
        assertThat(scope.allowedForRole(null)).isFalse();
        // The short form is not the form a principal carries (SEC-11).
        assertThat(scope.allowedForRole(SecurityRoles.ADMIN)).isFalse();
    }

    @Test
    @DisplayName("an owner's roles add up; no roles hold nothing")
    void allowedForAnyRole() {
        final List<String> responderAndIngestor = List.of(ROLE_RESPONDER, ROLE_INGESTOR);
        assertThat(ApiKeyScope.ALERTS_INGEST.allowedForAnyRole(responderAndIngestor)).isTrue();
        assertThat(ApiKeyScope.INCIDENTS_READ.allowedForAnyRole(responderAndIngestor)).isTrue();
        assertThat(ApiKeyScope.TEAMS_WRITE.allowedForAnyRole(responderAndIngestor)).isFalse();

        assertThat(ApiKeyScope.ALERTS_INGEST.allowedForAnyRole(List.of(ROLE_RESPONDER))).isFalse();
        assertThat(ApiKeyScope.INCIDENTS_READ.allowedForAnyRole(List.of())).isFalse();
        assertThat(ApiKeyScope.INCIDENTS_READ.allowedForAnyRole(null)).isFalse();
    }

    @Test
    @DisplayName("allowedScopeNames keeps the allowed names in stored order, drops refused and unknown ones")
    void allowedScopeNames() {
        final List<String> stored = Arrays.asList(
                "teams:read", "alerts:ingest", "no-such:scope", null, "incidents:read", "teams:write");

        assertThat(ApiKeyScope.allowedScopeNames(stored, List.of(ROLE_RESPONDER)))
                .containsExactly("teams:read", "incidents:read");
        assertThat(ApiKeyScope.allowedScopeNames(stored, List.of(ROLE_INGESTOR)))
                .containsExactly("alerts:ingest");
        assertThat(ApiKeyScope.allowedScopeNames(stored, List.of(ROLE_ADMIN)))
                .containsExactly("teams:read", "alerts:ingest", "incidents:read", "teams:write");
        assertThat(ApiKeyScope.allowedScopeNames(stored, List.of())).isEmpty();
        assertThat(ApiKeyScope.allowedScopeNames(null, List.of(ROLE_ADMIN))).isEmpty();
    }
}
