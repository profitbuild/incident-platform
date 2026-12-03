package com.incidentplatform.ingestion.ratelimit;

import io.github.bucket4j.distributed.proxy.ProxyManager;
import io.lettuce.core.RedisClient;
import io.lettuce.core.api.StatefulRedisConnection;
import io.micrometer.core.instrument.simple.SimpleMeterRegistry;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.boot.autoconfigure.data.redis.RedisProperties;
import org.testcontainers.containers.GenericContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;

import java.time.Duration;

import static org.assertj.core.api.Assertions.assertThat;
import static org.awaitility.Awaitility.await;

/**
 * {@link AuthFailureRateLimiter} against a real Redis of docker-compose's image
 * ({@code redis:8-alpine}), backlog #0-229.
 *
 * <p>{@link AuthFailureRateLimiterTest} mocks the {@link ProxyManager}, so it
 * cannot show that bucket4j's Lua scripts, run by {@code LettuceBasedProxyManager}
 * on Redis 8, count failures per IP, that {@code getAvailableTokens} (what
 * {@link AuthFailureRateLimiter#isBlocked} reads) consumes nothing, and that the
 * bucket refills. The {@code ProxyManager} here is built by
 * {@link RedisRateLimitConfig}'s own three bean methods, not by a copy of its
 * builder, so the production expiration strategy and codec are the ones under test.
 *
 * <p>What these tests do not claim: the fail-open paths through the
 * {@code @CircuitBreaker} proxy ({@code isBlockedFallback},
 * {@code recordFailureFallback}). They call the methods directly, without
 * Spring; the fallbacks stay covered by {@link AuthFailureRateLimiterTest}.
 *
 * <p>The bucket holds 3 failures and refills 1 every 2 s (greedy), so nothing
 * comes back during the three failures, and the refill test waits a bounded 5 s.
 */
@Testcontainers
@DisplayName("AuthFailureRateLimiter on a real Redis (backlog #0-229)")
class AuthFailureRateLimiterRedisIntegrationTest {

    private static final long CAPACITY = 3;
    private static final String BLOCKED_COUNTER = "rate_limit.auth_failure.ip.rejected";

    @Container
    private static final GenericContainer<?> REDIS =
            new GenericContainer<>("redis:8-alpine").withExposedPorts(6379);

    private static RedisClient client;
    private static StatefulRedisConnection<String, byte[]> connection;
    private static ProxyManager<String> proxyManager;

    private SimpleMeterRegistry meters;
    private AuthFailureRateLimiter limiter;

    @BeforeAll
    static void connect() {
        final RedisProperties properties = new RedisProperties();
        properties.setHost(REDIS.getHost());
        properties.setPort(REDIS.getMappedPort(6379));

        final RedisRateLimitConfig config = new RedisRateLimitConfig();
        client = config.rateLimitRedisClient(properties);
        connection = config.rateLimitRedisConnection(client);
        proxyManager = config.rateLimitProxyManager(connection);
    }

    @AfterAll
    static void close() {
        connection.close();
        client.shutdown();
    }

    /** Every test starts with no bucket in Redis, so none depends on another's failures. */
    @BeforeEach
    void setUp() {
        try (StatefulRedisConnection<String, String> admin = client.connect()) {
            admin.sync().flushall();
        }
        meters = new SimpleMeterRegistry();
        limiter = new AuthFailureRateLimiter(proxyManager,
                new AuthFailureRateLimitProperties(CAPACITY, 1, 2), meters);
    }

    @Test
    @DisplayName("an IP is not blocked until it has failed 3 times, and is blocked after")
    void blockedAfterCapacityFailures() {
        final String ip = "198.51.100.1";

        for (int i = 0; i < CAPACITY; i++) {
            assertThat(limiter.isBlocked(ip)).as("before failure %d", i + 1).isFalse();
            limiter.recordFailure(ip);
        }

        assertThat(counter()).isZero();
        assertThat(limiter.isBlocked(ip)).as("after %d failures", CAPACITY).isTrue();
        assertThat(counter()).isEqualTo(1.0);
    }

    @Test
    @DisplayName("checking alone never blocks: isBlocked consumes nothing")
    void isBlockedConsumesNothing() {
        final String ip = "198.51.100.2";

        for (int i = 0; i < 10; i++) {
            assertThat(limiter.isBlocked(ip)).as("check %d", i).isFalse();
        }
        // The bucket is still full: it takes all 3 failures to block.
        limiter.recordFailure(ip);
        limiter.recordFailure(ip);
        assertThat(limiter.isBlocked(ip)).as("after 2 failures").isFalse();
        limiter.recordFailure(ip);
        assertThat(limiter.isBlocked(ip)).as("after 3 failures").isTrue();
    }

    @Test
    @DisplayName("a blocked IP is unblocked after the refill period")
    void unblockedAfterRefill() {
        final String ip = "198.51.100.3";
        for (int i = 0; i < CAPACITY; i++) {
            limiter.recordFailure(ip);
        }
        assertThat(limiter.isBlocked(ip)).as("blocked").isTrue();

        await().atMost(Duration.ofSeconds(5)).pollInterval(Duration.ofMillis(100))
                .until(() -> !limiter.isBlocked(ip));
    }

    @Test
    @DisplayName("one IP's failures do not block another IP")
    void otherIpNotBlocked() {
        final String blocked = "198.51.100.4";
        for (int i = 0; i < CAPACITY; i++) {
            limiter.recordFailure(blocked);
        }
        assertThat(limiter.isBlocked(blocked)).as("first IP blocked").isTrue();

        assertThat(limiter.isBlocked("198.51.100.5")).as("second IP").isFalse();
        assertThat(counter()).isEqualTo(1.0);
    }

    private double counter() {
        return meters.get(BLOCKED_COUNTER).counter().count();
    }
}
