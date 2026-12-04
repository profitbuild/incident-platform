package com.incidentplatform.auth.domain;

import com.incidentplatform.shared.security.ApiScopes;

import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.Set;

import static com.incidentplatform.shared.security.SecurityRoles.ROLE_ADMIN;
import static com.incidentplatform.shared.security.SecurityRoles.ROLE_INGESTOR;
import static com.incidentplatform.shared.security.SecurityRoles.ROLE_RESPONDER;

/**
 * Granular permissions that can be granted to an {@link ApiKey}.
 *
 * <h2>Design principles</h2>
 * <ul>
 *   <li>Scopes follow the {@code resource:action} convention (GitHub model).</li>
 *   <li>Read scopes are distinct from write scopes — a monitoring dashboard
 *       needs {@code INCIDENTS_READ} but never {@code INCIDENTS_WRITE}.</li>
 *   <li>Personal API keys carry no scope beyond what the owner's roles
 *       permit — a {@code ROLE_RESPONDER} owner cannot hold
 *       {@code TEAMS_WRITE} or {@code ALERTS_INGEST}.</li>
 * </ul>
 *
 * <h2>Which roles may hold a scope (backlog #0-46, ADR-0071)</h2>
 * Each constant lists, in its constructor, the roles ({@code SecurityRoles.ROLE_*},
 * the full form, as {@code UserPrincipal} and {@code User} carry them) whose
 * owner may hold it on a personal key. The table is kept by hand to match the
 * role rule of the endpoint each scope opens ({@code alerts:ingest}: ingestion-service's
 * {@code AlertIngestionController}, {@code hasRole('INGESTOR') or hasRole('ADMIN')};
 * {@code teams:write}: the ADMIN-only team routes); nothing checks the alignment,
 * so a change to an endpoint's role rule changes this table with it. A role a
 * constant does not list ({@code ROLE_SERVICE}, {@code ROLE_API_KEY_INTROSPECTION},
 * an unknown one) gets that scope never. Before #0-46 every scope but
 * {@code teams:write} went to ADMIN and RESPONDER through a switch default, so a
 * RESPONDER could create a key with {@code alerts:ingest} and an INGESTOR got no
 * scope at all.
 *
 * <p>The table is checked twice, through {@link #allowedForAnyRole} and
 * {@link #allowedScopeNames} only: when a personal key is created
 * ({@code ApiKeyService.createApiKey} refuses the whole request) and every time
 * one is used ({@code ApiKeyLookupServiceImpl} leaves out the stored scopes its
 * owner's current roles no longer allow). Tenant keys are not bounded by it.
 *
 * <h2>Adding a new scope</h2>
 * <ol>
 *   <li>Add the enum value here.</li>
 *   <li>List the roles that may hold it, those of the endpoint it opens: a
 *       constant with no role is granted to no personal key.</li>
 *   <li>Enforce it where the route is declared: in auth-service, list the
 *       route for keys in {@code SecurityConfig} with
 *       {@code ApiKeyAccess.scopeOrElse} (backlog #0-89; every route not
 *       listed refuses keys); in another service, a {@code hasScope()} check
 *       like ingestion-service's.</li>
 *   <li>If another service needs to check this scope by name (like
 *       ingestion-service does for {@link #ALERTS_INGEST}), add a constant
 *       to {@link ApiScopes} in the shared module and construct the enum
 *       value from it — see {@link #ALERTS_INGEST} for the pattern — rather
 *       than letting a second, independent string literal exist anywhere.</li>
 * </ol>
 *
 * <h2>Stored as</h2>
 * Scope names ({@link #scopeName}) are stored in the {@code api_keys.scopes}
 * PostgreSQL TEXT ARRAY. The {@code @} operator checks containment.
 */
public enum ApiKeyScope {

    // ── Incidents ─────────────────────────────────────────────────────────

    /** Read incidents, list, filter, get by id. ADMIN or RESPONDER. */
    INCIDENTS_READ("incidents:read", ROLE_ADMIN, ROLE_RESPONDER),

    /** Create, update, resolve incidents. ADMIN or RESPONDER. */
    INCIDENTS_WRITE("incidents:write", ROLE_ADMIN, ROLE_RESPONDER),

    // ── Alerts ────────────────────────────────────────────────────────────

    /**
     * Ingest alerts via POST /api/v1/alerts (ingestion-service). ADMIN or
     * INGESTOR, the rule of {@code AlertIngestionController}'s
     * {@code @PreAuthorize} (backlog #0-46).
     *
     * <p>Constructed from {@link ApiScopes#ALERTS_INGEST} rather than a
     * separate string literal — this is the one scope another service
     * (ingestion-service, via a {@code @PreAuthorize} SpEL expression)
     * checks by name outside auth-service. See {@link ApiScopes}'s Javadoc
     * for the full rationale.
     */
    ALERTS_INGEST(ApiScopes.ALERTS_INGEST, ROLE_ADMIN, ROLE_INGESTOR),

    // ── Postmortems ───────────────────────────────────────────────────────

    /** Read postmortems. ADMIN or RESPONDER. */
    POSTMORTEMS_READ("postmortems:read", ROLE_ADMIN, ROLE_RESPONDER),

    /** Create and update postmortems. ADMIN or RESPONDER. */
    POSTMORTEMS_WRITE("postmortems:write", ROLE_ADMIN, ROLE_RESPONDER),

    // ── On-call ───────────────────────────────────────────────────────────

    /** Read on-call schedules and current on-call user. ADMIN or RESPONDER. */
    ONCALL_READ("oncall:read", ROLE_ADMIN, ROLE_RESPONDER),

    // ── Teams ─────────────────────────────────────────────────────────────

    /** Read team membership. ADMIN or RESPONDER. */
    TEAMS_READ("teams:read", ROLE_ADMIN, ROLE_RESPONDER),

    /** Manage teams and membership. ADMIN only. */
    TEAMS_WRITE("teams:write", ROLE_ADMIN);

    private final String scopeName;

    /** The roles whose owner may hold this scope on a personal key (backlog #0-46). */
    private final Set<String> allowedRoles;

    ApiKeyScope(String scopeName, String... allowedRoles) {
        this.scopeName = scopeName;
        this.allowedRoles = Set.of(allowedRoles);
    }

    public String getScopeName() {
        return scopeName;
    }

    /** The roles ({@code ROLE_*}, full form) that may hold this scope on a personal key; unmodifiable. */
    public Set<String> getAllowedRoles() {
        return allowedRoles;
    }

    /**
     * Returns the scope from its string name (e.g. {@code "incidents:read"}).
     *
     * @throws IllegalArgumentException if no matching scope exists
     */
    public static ApiKeyScope fromScopeName(String scopeName) {
        return byScopeName(scopeName).orElseThrow(() -> new IllegalArgumentException(
                "Unknown API key scope: '" + scopeName + "'. " +
                        "Valid scopes: incidents:read, incidents:write, alerts:ingest, " +
                        "postmortems:read, postmortems:write, oncall:read, teams:read, teams:write"));
    }

    /**
     * Returns true if this scope can be held by a user with the given role
     * ({@code ROLE_*}, full form), as this constant's role list says. A
     * {@code null} role or one the list does not name is refused: there is no
     * default (backlog #0-46: the old switch default gave {@link #ALERTS_INGEST}
     * to RESPONDER).
     */
    public boolean allowedForRole(String role) {
        return role != null && allowedRoles.contains(role);
    }

    /**
     * Returns true if any of the given roles may hold this scope: an owner's
     * roles add up. {@code null} or empty roles hold nothing.
     */
    public boolean allowedForAnyRole(Collection<String> roles) {
        return roles != null && roles.stream().anyMatch(this::allowedForRole);
    }

    /**
     * The stored scope names of a personal key that its owner's roles allow,
     * in their stored order (backlog #0-46, ADR-0071): a name whose scope none
     * of {@code ownerRoles} allows is left out, and so is a name no constant
     * has (fail closed, without throwing, as this runs on every key request).
     *
     * @return an unmodifiable list, empty when {@code storedScopeNames} is {@code null}
     */
    public static List<String> allowedScopeNames(List<String> storedScopeNames,
                                                 Collection<String> ownerRoles) {
        if (storedScopeNames == null) {
            return List.of();
        }
        return storedScopeNames.stream()
                .filter(name -> byScopeName(name)
                        .map(scope -> scope.allowedForAnyRole(ownerRoles))
                        .orElse(false))
                .toList();
    }

    private static Optional<ApiKeyScope> byScopeName(String scopeName) {
        for (final ApiKeyScope scope : values()) {
            if (scope.scopeName.equals(scopeName)) {
                return Optional.of(scope);
            }
        }
        return Optional.empty();
    }

    @Override
    public String toString() {
        return scopeName;
    }
}