package com.incidentplatform.ingestion.ratelimit;

import com.incidentplatform.ingestion.ratelimit.RateLimitingProperties.Ip;
import com.incidentplatform.ingestion.ratelimit.RateLimitingProperties.Tenant;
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
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.awaitility.Awaitility.await;

/**
 * {@link RateLimitingService} against a real Redis of docker-compose's image
 * ({@code redis:8-alpine}), backlog #0-229.
 *
 * <p>{@link RateLimitingServiceTest} mocks the {@link ProxyManager}, so it
 * cannot show that bucket4j's Lua scripts, run by {@code LettuceBasedProxyManager}
 * on Redis 8, keep a bucket per tenant and per IP, refuse call N+1 and refill.
 * The {@code ProxyManager} here is built by {@link RedisRateLimitConfig}'s own
 * three bean methods, not by a copy of its builder, so the production
 * expiration strategy and codec are the ones under test.
 *
 * <p>What these tests do not claim: the fail-open path through the
 * {@code @CircuitBreaker} proxy ({@code tryConsumeFallback}). They call
 * {@link RateLimitingService#tryConsume} directly, without Spring; the fallback
 * stays covered by {@link RateLimitingServiceTest}.
 *
 * <p>The buckets hold 3 tokens and refill 1 every 2 s (greedy), so no token
 * comes back between the first three calls and the fourth, and the refill
 * test waits a bounded 5 s for it.
 */
@Testcontainers
@DisplayName("RateLimitingService on a real Redis (backlog #0-229)")
class RateLimitingServiceRedisIntegrationTest {

    private static final long CAPACITY = 3;
    private static final long REFILL_TOKENS = 1;
    private static final long REFILL_PERIOD_SECONDS = 2;

    @Container
    private static final GenericContainer<?> REDIS =
            new GenericContainer<>("redis:8-alpine").withExposedPorts(6379);

    private static RedisClient client;
    private static StatefulRedisConnection<String, byte[]> connection;
    private static ProxyManager<String> proxyManager;

    private SimpleMeterRegistry meters;
    private RateLimitingService service;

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

    /** Every test starts with no bucket in Redis, so none depends on another's tokens. */
    @BeforeEach
    void setUp() {
        try (StatefulRedisConnection<String, String> admin = client.connect()) {
            admin.sync().flushall();
        }
        meters = new SimpleMeterRegistry();
        final RateLimitingProperties properties = new RateLimitingProperties(true,
                new Tenant(CAPACITY, REFILL_TOKENS, REFILL_PERIOD_SECONDS),
                new Ip(CAPACITY, REFILL_TOKENS, REFILL_PERIOD_SECONDS));
        service = new RateLimitingService(new RateLimitingConfig(properties), proxyManager, meters);
    }

    @Test
    @DisplayName("a tenant's first 3 calls are permitted, the 4th is refused for the tenant")
    void tenantBucketRefusesPastCapacity() {
        final String tenant = "tenant-" + UUID.randomUUID();

        // A fresh IP per call: only the tenant's bucket can run out.
        for (int i = 0; i < CAPACITY; i++) {
            assertThat(service.tryConsume(tenant, "10.0.0." + i).allowed()).as("call %d", i).isTrue();
        }
        final RateLimitResult fourth = service.tryConsume(tenant, "10.0.0.99");

        assertThat(fourth.allowed()).isFalse();
        assertThat(fourth).isEqualTo(RateLimitResult.tenantLimited(tenant));
        assertThat(counter("rate_limit.tenant.rejected")).isEqualTo(1.0);
        assertThat(counter("rate_limit.ip.rejected")).isZero();
    }

    @Test
    @DisplayName("an IP's first 3 calls are permitted, the 4th is refused for the IP")
    void ipBucketRefusesPastCapacity() {
        final String ip = "192.0.2.10";

        // A fresh tenant per call: only the IP's bucket can run out.
        for (int i = 0; i < CAPACITY; i++) {
            assertThat(service.tryConsume("tenant-" + UUID.randomUUID(), ip).allowed())
                    .as("call %d", i).isTrue();
        }
        final RateLimitResult fourth = service.tryConsume("tenant-" + UUID.randomUUID(), ip);

        assertThat(fourth.allowed()).isFalse();
        assertThat(fourth).isEqualTo(RateLimitResult.ipLimited(ip));
        assertThat(counter("rate_limit.ip.rejected")).isEqualTo(1.0);
        assertThat(counter("rate_limit.tenant.rejected")).isZero();
    }

    @Test
    @DisplayName("an exhausted tenant bucket permits a call again after the refill period")
    void tenantBucketRefills() {
        final String tenant = "tenant-" + UUID.randomUUID();
        for (int i = 0; i < CAPACITY; i++) {
            assertThat(service.tryConsume(tenant, "10.0.1." + i).allowed()).as("call %d", i).isTrue();
        }
        assertThat(service.tryConsume(tenant, "10.0.1.99").allowed()).as("exhausted").isFalse();

        // An IP that has never called, so only the tenant's refill decides.
        await().atMost(Duration.ofSeconds(5)).pollInterval(Duration.ofMillis(100))
                .until(() -> service.tryConsume(tenant, "10.0.1.200").allowed());
    }

    @Test
    @DisplayName("one tenant's exhausted bucket does not limit another tenant")
    void otherTenantUnaffected() {
        final String exhausted = "tenant-" + UUID.randomUUID();
        for (int i = 0; i < CAPACITY; i++) {
            service.tryConsume(exhausted, "10.0.2." + i);
        }
        assertThat(service.tryConsume(exhausted, "10.0.2.99").allowed()).as("first tenant exhausted").isFalse();

        final RateLimitResult other = service.tryConsume("tenant-" + UUID.randomUUID(), "10.0.2.100");

        assertThat(other).isEqualTo(RateLimitResult.permit());
        assertThat(counter("rate_limit.tenant.rejected")).isEqualTo(1.0);
    }

    private double counter(String name) {
        return meters.get(name).counter().count();
    }
}
