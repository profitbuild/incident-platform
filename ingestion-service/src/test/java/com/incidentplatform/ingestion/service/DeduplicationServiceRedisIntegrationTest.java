package com.incidentplatform.ingestion.service;

import com.incidentplatform.ingestion.config.DeduplicationProperties;
import com.incidentplatform.shared.domain.Severity;
import com.incidentplatform.shared.dto.UnifiedAlertDto;
import com.incidentplatform.shared.events.SourceType;
import io.micrometer.core.instrument.simple.SimpleMeterRegistry;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.data.redis.connection.RedisConnection;
import org.springframework.data.redis.connection.RedisStandaloneConfiguration;
import org.springframework.data.redis.connection.lettuce.LettuceConnectionFactory;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.testcontainers.containers.GenericContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;

import java.time.Duration;
import java.time.Instant;
import java.util.Map;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.awaitility.Awaitility.await;

/**
 * {@link DeduplicationService} against a real Redis of docker-compose's image
 * ({@code redis:8-alpine}), backlog #0-229.
 *
 * <p>{@link DeduplicationServiceTest} mocks {@link StringRedisTemplate}, so it
 * cannot show that {@code setIfAbsent} with a TTL ({@code SET NX EX}) on Redis 8
 * marks an alert once per tenant and fingerprint, that the mark really expires
 * after the configured TTL, and that {@code releaseDedupKey}'s {@code DEL}
 * removes it.
 *
 * <p>What these tests do not claim: the fail-open paths through the
 * {@code @CircuitBreaker} proxy ({@code isDuplicateFallback},
 * {@code releaseDedupKeyFallback}). They call the methods directly, without
 * Spring; the fallbacks stay covered by {@link DeduplicationServiceTest}.
 *
 * <p>Only the expiry test uses the 1 s TTL. The others use a long one, so a
 * mark cannot expire between two calls and pass a check for the wrong reason.
 */
@Testcontainers
@DisplayName("DeduplicationService on a real Redis (backlog #0-229)")
class DeduplicationServiceRedisIntegrationTest {

    private static final Duration SHORT_TTL = Duration.ofSeconds(1);
    private static final Duration LONG_TTL = Duration.ofMinutes(5);

    @Container
    private static final GenericContainer<?> REDIS =
            new GenericContainer<>("redis:8-alpine").withExposedPorts(6379);

    private static LettuceConnectionFactory connectionFactory;
    private static StringRedisTemplate template;

    private SimpleMeterRegistry meters;

    @BeforeAll
    static void connect() {
        connectionFactory = new LettuceConnectionFactory(
                new RedisStandaloneConfiguration(REDIS.getHost(), REDIS.getMappedPort(6379)));
        connectionFactory.afterPropertiesSet();
        // Outside an application context nothing calls start() (Spring Data Redis 3.2+).
        connectionFactory.start();
        template = new StringRedisTemplate(connectionFactory);
    }

    @AfterAll
    static void close() {
        connectionFactory.destroy();
    }

    /** Every test starts with no dedup key in Redis, so none depends on another's marks. */
    @BeforeEach
    void setUp() {
        try (RedisConnection connection = connectionFactory.getConnection()) {
            connection.serverCommands().flushAll();
        }
        meters = new SimpleMeterRegistry();
    }

    @Test
    @DisplayName("a new alert is not a duplicate; the same tenant and fingerprint within the TTL is")
    void newAlertThenDuplicateWithinTtl() {
        final DeduplicationService service = service(LONG_TTL);
        final String tenant = "tenant-" + UUID.randomUUID();

        assertThat(service.isDuplicate(alert(tenant, "fp-1"))).as("first").isFalse();
        // Another alert id: the key is the tenant and the fingerprint, not the alert.
        assertThat(service.isDuplicate(alert(tenant, "fp-1"))).as("second").isTrue();
        assertThat(meters.get("dedup.duplicates.rejected").counter().count()).isEqualTo(1.0);
    }

    @Test
    @DisplayName("once the TTL has expired the same alert is new again")
    void notDuplicateOnceTtlExpired() {
        final DeduplicationService service = service(SHORT_TTL);
        final UnifiedAlertDto alert = alert("tenant-" + UUID.randomUUID(), "fp-ttl");

        assertThat(service.isDuplicate(alert)).as("first").isFalse();
        assertThat(service.isDuplicate(alert)).as("within the TTL").isTrue();

        await().atMost(Duration.ofSeconds(5)).pollInterval(Duration.ofMillis(100))
                .until(() -> !service.isDuplicate(alert));
    }

    @Test
    @DisplayName("the same fingerprint under another tenant is not a duplicate")
    void sameFingerprintOtherTenantIsNotDuplicate() {
        final DeduplicationService service = service(LONG_TTL);
        final String first = "tenant-" + UUID.randomUUID();
        final String second = "tenant-" + UUID.randomUUID();

        assertThat(service.isDuplicate(alert(first, "shared-fp"))).as("first tenant").isFalse();
        assertThat(service.isDuplicate(alert(second, "shared-fp"))).as("second tenant").isFalse();
        assertThat(service.isDuplicate(alert(first, "shared-fp"))).as("first tenant again").isTrue();
        assertThat(meters.get("dedup.duplicates.rejected").counter().count()).isEqualTo(1.0);
    }

    @Test
    @DisplayName("releaseDedupKey makes the next check of that alert new")
    void releaseDedupKeyMakesNextCheckNew() {
        final DeduplicationService service = service(LONG_TTL);
        final UnifiedAlertDto alert = alert("tenant-" + UUID.randomUUID(), "fp-release");

        assertThat(service.isDuplicate(alert)).as("first").isFalse();
        assertThat(service.isDuplicate(alert)).as("marked").isTrue();

        service.releaseDedupKey(alert);

        assertThat(service.isDuplicate(alert)).as("after release").isFalse();
    }

    private DeduplicationService service(Duration ttl) {
        return new DeduplicationService(template, meters, new DeduplicationProperties(ttl));
    }

    private static UnifiedAlertDto alert(String tenantId, String fingerprint) {
        return new UnifiedAlertDto(
                UUID.randomUUID(),
                tenantId,
                "prometheus",
                SourceType.OPS,
                Severity.HIGH,
                "High CPU usage",
                "CPU exceeded 95%",
                Instant.now(),
                fingerprint,
                Map.of(),
                null
        );
    }
}
