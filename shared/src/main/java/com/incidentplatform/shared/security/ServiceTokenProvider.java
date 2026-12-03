package com.incidentplatform.shared.security;

import io.micrometer.core.instrument.FunctionCounter;
import io.micrometer.core.instrument.MeterRegistry;
import io.micrometer.core.instrument.Tags;
import io.micrometer.core.instrument.binder.cache.CacheMeterBinder;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import java.time.Instant;
import java.util.Objects;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.LongAdder;

/**
 * Provides cached JWT service tokens for inter-service authentication,
 * one token per tenant.
 *
 * <h2>Fixed (backlog #0-11): tokens are per tenant and per target service</h2>
 * {@code getToken()} used to return one token for every call, with a
 * hard-coded {@code "system"} tenant, and {@link JwtAuthFilter} rejected
 * it anyway. The receiving service filters every query by the tenant in
 * the token, so a call made on behalf of tenant {@code acme} needs a token
 * whose signed {@code tenantId} claim is {@code acme}; and it is accepted
 * only by the service named in its {@code aud} claim (see
 * {@link ServiceNames}). {@link #getToken(String, String)} therefore mints
 * and caches one token per (tenant, audience); the no-argument method is
 * gone so that a caller cannot forget to say which tenant it acts for or
 * which service it calls (the compiler points at every call site).
 *
 * <h2>Thread safety</h2>
 * Tokens are cached in a {@link ConcurrentHashMap} holding immutable
 * {@link TokenHolder} records. The record makes the (token, expiresAt)
 * pair an atomic unit — a reader always sees either both old or both new
 * values, never a torn pair, which two separate {@code volatile} fields
 * could produce. The {@code synchronized} {@link #refreshAndGet} with an
 * internal double-check ensures one token is generated per tenant per
 * refresh cycle instead of one per thread that raced past the first check.
 *
 * <p>The fast path ({@link #getToken(String)} reading a non-expired
 * holder) is lock-free — only the infrequent refresh path takes the
 * monitor. Minting is a single HMAC signature, so serialising refreshes
 * across tenants costs nothing measurable.
 *
 * <h2>Bounded cache</h2>
 * The tenant id reaches this class from message payloads (Kafka
 * consumers), so the cache must not grow without limit if a bad producer
 * emits many distinct ids (the id is also validated, see
 * {@link JwtUtils#requireValidServiceTenantId}). At {@value #MAX_CACHED_TENANTS} entries expired
 * tokens are evicted first; if the cache is still full, the token is
 * returned <em>uncached</em> — correct, just re-minted on the next call.
 *
 * <h2>Metrics (backlog #0-34)</h2>
 * The tenant cache registers the standard Micrometer {@code cache.*} meters
 * on the {@link MeterRegistry} the constructor takes (actuator's, in every
 * service), under {@code cache="}{@value #CACHE_NAME}{@code "}, as
 * {@code AuthServiceTenantStatusProvider} and {@code CachingSlackWorkspaceClient}
 * do: {@code cache.gets{result=hit|miss}}, {@code cache.puts},
 * {@code cache.evictions} (expired tokens removed to make room),
 * {@code cache.size} and {@code cache.puts.skipped} (a token returned
 * uncached because the cache was full of live tokens). Without them a cache
 * stuck at {@value #MAX_CACHED_TENANTS}, re-minting on every call, showed
 * only as a WARN line.
 * <ul>
 *   <li>A miss is one minted token: it is counted in {@link #refreshAndGet}
 *       after the double check, right before {@code generateServiceToken}. A
 *       thread that waited on the monitor and then found the token another
 *       thread just minted is a hit, so N threads racing for one expired key
 *       count one miss and N-1 hits.</li>
 *   <li>Purpose tokens ({@link #getPurposeToken}) are left out: their map is
 *       keyed by constants, bounded by construction, and never evicts.</li>
 *   <li>No tenant or audience tag: the meters are platform-wide, and a tag
 *       per tenant would grow without bound.</li>
 * </ul>
 * A generic cache (backlog #0-33) is expected to keep these names.
 */
@Component
public class ServiceTokenProvider {

    private static final Logger log =
            LoggerFactory.getLogger(ServiceTokenProvider.class);

    private static final long REFRESH_BUFFER_SECONDS = 300L;

    /** Upper bound on cached tenants — see the class Javadoc. */
    static final int MAX_CACHED_TENANTS = 1_000;

    /** The {@code cache} tag of the tenant cache's meters — see the class Javadoc. */
    static final String CACHE_NAME = "service-token";

    /** One cached token is valid for one tenant and one target service. */
    private record CacheKey(String tenantId, String audience) { }

    /**
     * Immutable holder for a token and its expiry.
     * Stored as a single atomic unit to prevent torn reads between
     * the token string and its associated expiry timestamp.
     */
    private record TokenHolder(String token, Instant expiresAt) {

        boolean isValid() {
            return Instant.now()
                    .isBefore(expiresAt.minusSeconds(REFRESH_BUFFER_SECONDS));
        }
    }

    private final JwtUtils jwtUtils;
    private final String serviceName;

    private final ConcurrentHashMap<CacheKey, TokenHolder> tokensByTenant =
            new ConcurrentHashMap<>();

    /** One purpose token per (purpose, audience) — see {@link #getPurposeToken}. */
    private record PurposeKey(String purpose, String audience) { }

    /**
     * Purpose tokens, keyed by a fixed set of constants
     * ({@link TokenPurposes} x {@link ServiceNames}), so this map is bounded by
     * construction and needs none of the eviction logic of the tenant map.
     */
    private final ConcurrentHashMap<PurposeKey, TokenHolder> tokensByPurpose =
            new ConcurrentHashMap<>();

    /** Counters of {@link #tokensByTenant} only — see the class Javadoc, "Metrics". */
    private final LongAdder hits = new LongAdder();
    private final LongAdder misses = new LongAdder();
    private final LongAdder puts = new LongAdder();
    private final LongAdder evictions = new LongAdder();
    private final LongAdder skippedPuts = new LongAdder();

    /**
     * @param meterRegistry where the tenant cache's {@code cache.*} meters are
     *                      registered (backlog #0-34); actuator's registry in
     *                      every service, so no bean definition is needed
     */
    public ServiceTokenProvider(
            JwtUtils jwtUtils,
            @Value("${spring.application.name:unknown-service}") String serviceName,
            MeterRegistry meterRegistry) {
        this.jwtUtils    = jwtUtils;
        this.serviceName = serviceName;
        new Metrics(this).bindTo(Objects.requireNonNull(meterRegistry, "meterRegistry"));
    }

    /**
     * Returns a valid service JWT for the given tenant and target service,
     * refreshing it if necessary.
     *
     * <p>Fast path (token valid): lock-free read from the cache.
     * Slow path (missing or expiring token): delegates to
     * {@link #refreshAndGet} which is {@code synchronized} to prevent
     * concurrent token generation.
     *
     * @param tenantId tenant the call acts for; becomes the signed
     *                 {@code tenantId} claim of the token
     * @param audience the service being called, one of {@link ServiceNames};
     *                 becomes the {@code aud} claim
     * @throws IllegalArgumentException if either is blank, or if
     *         {@code tenantId} has whitespace/control characters or is too long
     */
    public String getToken(String tenantId, String audience) {
        JwtUtils.requireValidServiceTenantId(tenantId);
        if (audience == null || audience.isBlank()) {
            throw new IllegalArgumentException(
                    "audience must not be blank — a service token is valid " +
                            "for one target service");
        }

        final CacheKey key = new CacheKey(tenantId, audience);
        final TokenHolder current = tokensByTenant.get(key);
        if (current != null && current.isValid()) {
            hits.increment();
            return current.token();
        }
        return refreshAndGet(key);
    }

    /**
     * Returns a valid purpose-scoped token (backlog #0-16) for one operation on
     * one target service, acting for no tenant — see
     * {@link JwtUtils#generatePurposeToken}. Cached and refreshed like
     * {@link #getToken(String, String)}.
     *
     * @param purpose  one of {@link TokenPurposes}
     * @param audience the service being called, one of {@link ServiceNames}
     * @throws IllegalArgumentException if either is blank
     */
    public String getPurposeToken(String purpose, String audience) {
        if (purpose == null || purpose.isBlank()) {
            throw new IllegalArgumentException("purpose must not be blank");
        }
        if (audience == null || audience.isBlank()) {
            throw new IllegalArgumentException(
                    "audience must not be blank — a purpose token is valid " +
                            "for one target service");
        }
        final PurposeKey key = new PurposeKey(purpose, audience);
        final TokenHolder current = tokensByPurpose.get(key);
        if (current != null && current.isValid()) {
            return current.token();
        }
        return refreshPurposeToken(key);
    }

    /** Same double-checked refresh as {@link #refreshAndGet}. */
    private synchronized String refreshPurposeToken(PurposeKey key) {
        final TokenHolder current = tokensByPurpose.get(key);
        if (current != null && current.isValid()) {
            return current.token();
        }
        final String token = jwtUtils.generatePurposeToken(
                serviceName, key.purpose(), key.audience());
        final Instant expiresAt = Instant.now().plus(jwtUtils.getServiceTokenTtl());
        tokensByPurpose.put(key, new TokenHolder(token, expiresAt));

        log.debug("Purpose token refreshed: service={}, purpose={}, audience={}, " +
                "expiresAt={}", serviceName, key.purpose(), key.audience(), expiresAt);
        return token;
    }

    /**
     * Refreshes the token under a monitor lock.
     *
     * <p>Double-checks validity after acquiring the lock so that only the
     * first thread actually generates a new token — subsequent threads that
     * were waiting at the monitor entry will find a valid token and return
     * immediately.
     *
     * <p>Such a waiting thread counts as a hit; the miss is counted only once
     * the double check has failed, so one miss is one minted token (backlog
     * #0-34). The counters are only incremented here, under the monitor.
     */
    private synchronized String refreshAndGet(CacheKey key) {
        final TokenHolder current = tokensByTenant.get(key);
        if (current != null && current.isValid()) {
            hits.increment();
            return current.token();
        }

        misses.increment();
        final String token = jwtUtils.generateServiceToken(
                serviceName, key.tenantId(), key.audience());
        final Instant expiresAt = Instant.now()
                .plus(jwtUtils.getServiceTokenTtl());

        if (tokensByTenant.size() >= MAX_CACHED_TENANTS
                && !tokensByTenant.containsKey(key)) {
            final int before = tokensByTenant.size();
            tokensByTenant.values().removeIf(holder -> !holder.isValid());
            evictions.add(Math.max(0, before - tokensByTenant.size()));
        }

        if (tokensByTenant.size() < MAX_CACHED_TENANTS
                || tokensByTenant.containsKey(key)) {
            tokensByTenant.put(key, new TokenHolder(token, expiresAt));
            puts.increment();
        } else {
            skippedPuts.increment();
            log.warn("Service token cache full ({} entries) — returning an " +
                            "uncached token: service={}, audience={}, tenantId={}",
                    MAX_CACHED_TENANTS, serviceName, key.audience(), key.tenantId());
        }

        log.debug("Service token refreshed: service={}, audience={}, " +
                        "tenantId={}, expiresAt={}",
                serviceName, key.audience(), key.tenantId(), expiresAt);

        return token;
    }

    /**
     * The standard {@code cache.*} meters of {@link #tokensByTenant}, as
     * {@code AuthServiceTenantStatusProvider} registers them (backlog #0-34).
     */
    private static final class Metrics extends CacheMeterBinder<ServiceTokenProvider> {

        Metrics(ServiceTokenProvider cache) {
            super(cache, CACHE_NAME, Tags.empty());
        }

        @Override
        protected Long size() {
            final ServiceTokenProvider cache = getCache();
            return cache == null ? null : (long) cache.tokensByTenant.size();
        }

        @Override
        protected long hitCount() {
            final ServiceTokenProvider cache = getCache();
            return cache == null ? 0 : cache.hits.sum();
        }

        @Override
        protected Long missCount() {
            final ServiceTokenProvider cache = getCache();
            return cache == null ? null : cache.misses.sum();
        }

        @Override
        protected Long evictionCount() {
            final ServiceTokenProvider cache = getCache();
            return cache == null ? null : cache.evictions.sum();
        }

        @Override
        protected long putCount() {
            final ServiceTokenProvider cache = getCache();
            return cache == null ? 0 : cache.puts.sum();
        }

        @Override
        protected void bindImplementationSpecificMetrics(MeterRegistry registry) {
            FunctionCounter.builder("cache.puts.skipped", getCache(), cache -> cache.skippedPuts.sum())
                    .tags(getTagsWithCacheName())
                    .description("Service tokens returned uncached because the cache was full of live tokens")
                    .register(registry);
        }
    }
}
