package com.incidentplatform.notification.repository;

import com.incidentplatform.notification.config.NotificationSchedulerProperties;
import com.incidentplatform.notification.domain.NotificationQueueEntry;
import com.incidentplatform.notification.scheduler.NotificationScheduler;
import com.incidentplatform.notification.service.NotificationPersistenceService;
import com.incidentplatform.notification.service.NotificationService;
import com.incidentplatform.notification.slack.SlackMessageStore;
import com.incidentplatform.shared.audit.AuditEventPublisher;
import com.incidentplatform.shared.domain.Severity;
import com.incidentplatform.shared.pause.TenantWorkGuard;
import io.micrometer.core.instrument.MeterRegistry;
import io.micrometer.core.instrument.simple.SimpleMeterRegistry;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.autoconfigure.domain.EntityScan;
import org.springframework.boot.test.autoconfigure.jdbc.AutoConfigureTestDatabase;
import org.springframework.boot.test.autoconfigure.orm.jpa.DataJpaTest;
import org.springframework.boot.testcontainers.service.connection.ServiceConnection;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Import;
import org.springframework.data.jpa.repository.config.EnableJpaRepositories;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ContextConfiguration;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;

import java.sql.Timestamp;
import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;

/**
 * Backlog #0-28 (ADR-0072) on a real Postgres: {@code NotificationScheduler.purgeTerminalQueueEntries}
 * deletes SENT and FAILED rows whose {@code processed_at} is past {@code queue-retention}, UNDELIVERABLE
 * rows past their own, longer {@code undeliverable-queue-retention}, never a PENDING row, at most a batch
 * per run (oldest first), for every tenant.
 *
 * <p>No test transaction: the purge commits as in production. Rows are backdated through JDBC days
 * away from each cutoff, and compared by id, never by an {@code Instant} read back (GEN-07).
 */
@DataJpaTest
@AutoConfigureTestDatabase(replace = AutoConfigureTestDatabase.Replace.NONE)
@ContextConfiguration(classes = NotificationQueuePurgeIntegrationTest.JpaSliceConfig.class)
@Testcontainers
@Transactional(propagation = Propagation.NOT_SUPPORTED)
@DisplayName("notification_queue purge by retention (Postgres, backlog #0-28)")
class NotificationQueuePurgeIntegrationTest {

    /** The shape of {@code NotificationQueueStaleWriteIntegrationTest}'s slice. */
    @Configuration
    @Import(NotificationPersistenceService.class)
    @EntityScan("com.incidentplatform.notification.domain")
    @EnableJpaRepositories("com.incidentplatform.notification.repository")
    static class JpaSliceConfig {

        @Bean
        MeterRegistry meterRegistry() {
            return new SimpleMeterRegistry();
        }
    }

    @Container
    @ServiceConnection
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>("postgres:16-alpine");

    private static final String TENANT_ID = "acme";
    private static final String OTHER_TENANT_ID = "globex";
    private static final Duration QUEUE_RETENTION = Duration.ofDays(30);
    private static final Duration UNDELIVERABLE_RETENTION = Duration.ofDays(90);

    @Autowired private NotificationQueueRepository queueRepository;
    @Autowired private NotificationPersistenceService persistenceService;
    @Autowired private JdbcTemplate jdbcTemplate;
    @MockitoBean private AuditEventPublisher auditEventPublisher;

    @BeforeEach
    void startEmpty() {
        jdbcTemplate.update("DELETE FROM notification_queue");
    }

    @AfterEach
    void removeCommittedRows() {
        jdbcTemplate.update("DELETE FROM notification_queue");
    }

    private NotificationScheduler scheduler(int purgeBatchSize) {
        return new NotificationScheduler(queueRepository, mock(NotificationService.class), persistenceService,
                mock(SlackMessageStore.class), mock(TenantWorkGuard.class),
                new NotificationSchedulerProperties(Duration.ofSeconds(30), Duration.ofDays(7),
                        Duration.ofMinutes(10), Duration.ofMinutes(1), 50,
                        QUEUE_RETENTION, UNDELIVERABLE_RETENTION, purgeBatchSize),
                List.of());
    }

    private static Timestamp ago(Duration age) {
        return Timestamp.from(Instant.now().minus(age));
    }

    /** A row of {@code tenantId} in {@code status}, processed {@code processedAgo} ago. */
    private UUID row(String tenantId, String status, Duration processedAgo) {
        final UUID id = queueRepository.saveAndFlush(NotificationQueueEntry.pending(
                UUID.randomUUID(), tenantId, "INCIDENT_OPENED", Severity.HIGH, "Disk full")).getId();
        assertThat(jdbcTemplate.update("UPDATE notification_queue SET status = ?, processed_at = ? WHERE id = ?",
                status, ago(processedAgo), id)).isEqualTo(1);
        return id;
    }

    private List<UUID> remaining() {
        return jdbcTemplate.queryForList("SELECT id FROM notification_queue", UUID.class);
    }

    @Test
    @DisplayName("AC1: SENT and FAILED rows processed more than 30 days ago are deleted, younger ones kept")
    void deletesSentAndFailedOlderThanRetentionKeepsYounger() {
        final UUID oldSent = row(TENANT_ID, "SENT", Duration.ofDays(31));
        final UUID oldFailed = row(TENANT_ID, "FAILED", Duration.ofDays(31));
        final UUID youngSent = row(TENANT_ID, "SENT", Duration.ofDays(29));
        final UUID youngFailed = row(TENANT_ID, "FAILED", Duration.ofDays(29));

        scheduler(1000).purgeTerminalQueueEntries();

        assertThat(remaining()).containsExactlyInAnyOrder(youngSent, youngFailed)
                .doesNotContain(oldSent, oldFailed);
    }

    @Test
    @DisplayName("AC2: an UNDELIVERABLE row between the two retentions is kept, one past 90 days deleted")
    void undeliverableHasItsOwnLongerRetention() {
        final UUID between = row(TENANT_ID, "UNDELIVERABLE", Duration.ofDays(60));
        final UUID old = row(TENANT_ID, "UNDELIVERABLE", Duration.ofDays(91));
        final UUID sentAsOld = row(TENANT_ID, "SENT", Duration.ofDays(60));

        scheduler(1000).purgeTerminalQueueEntries();

        assertThat(remaining()).containsExactly(between).doesNotContain(old, sentAsOld);
    }

    @Test
    @DisplayName("AC3: a PENDING row is never deleted, however old its created_at, processed_at or first failure")
    void pendingIsNeverDeleted() {
        final UUID pending = queueRepository.saveAndFlush(NotificationQueueEntry.pending(
                UUID.randomUUID(), TENANT_ID, "INCIDENT_OPENED", Severity.HIGH, "Disk full")).getId();
        final UUID pendingWithFailure = queueRepository.saveAndFlush(NotificationQueueEntry.pending(
                UUID.randomUUID(), TENANT_ID, "INCIDENT_RESOLVED", Severity.HIGH, "Disk full")).getId();
        final Timestamp longAgo = ago(Duration.ofDays(400));
        assertThat(jdbcTemplate.update("UPDATE notification_queue SET created_at = ?, processed_at = ? WHERE id = ?",
                longAgo, longAgo, pending)).isEqualTo(1);
        assertThat(jdbcTemplate.update("UPDATE notification_queue SET created_at = ?, processed_at = ?, "
                + "first_lookup_failure_at = ? WHERE id = ?", longAgo, longAgo, longAgo, pendingWithFailure))
                .isEqualTo(1);
        final UUID oldSent = row(TENANT_ID, "SENT", Duration.ofDays(400));

        scheduler(1000).purgeTerminalQueueEntries();

        assertThat(remaining()).containsExactlyInAnyOrder(pending, pendingWithFailure).doesNotContain(oldSent);
        assertThat(jdbcTemplate.queryForList("SELECT status FROM notification_queue", String.class))
                .containsOnly("PENDING");
    }

    @Test
    @DisplayName("AC5: one run deletes at most the batch, oldest processed_at first; the next run the rest")
    void oneRunDeletesAtMostTheBatchOldestFirst() {
        final UUID sent40 = row(TENANT_ID, "SENT", Duration.ofDays(40));
        final UUID failed39 = row(TENANT_ID, "FAILED", Duration.ofDays(39));
        final UUID undeliverable120 = row(TENANT_ID, "UNDELIVERABLE", Duration.ofDays(120));
        final UUID sent35 = row(TENANT_ID, "SENT", Duration.ofDays(35));
        final UUID failed34 = row(TENANT_ID, "FAILED", Duration.ofDays(34));
        final NotificationScheduler scheduler = scheduler(3);

        scheduler.purgeTerminalQueueEntries();

        // the three oldest by processed_at, whatever the order they were inserted in
        assertThat(remaining()).as("after the first run").containsExactlyInAnyOrder(sent35, failed34)
                .doesNotContain(undeliverable120, sent40, failed39);

        scheduler.purgeTerminalQueueEntries();

        assertThat(remaining()).as("after the second run").isEmpty();
    }

    @Test
    @DisplayName("AC6: the purge is platform-wide: eligible rows of both tenants go, a young row of each stays")
    void deletesAcrossTenants() {
        final UUID oldOfAcme = row(TENANT_ID, "SENT", Duration.ofDays(31));
        final UUID oldOfGlobex = row(OTHER_TENANT_ID, "UNDELIVERABLE", Duration.ofDays(91));
        final UUID youngOfAcme = row(TENANT_ID, "FAILED", Duration.ofDays(1));
        final UUID youngOfGlobex = row(OTHER_TENANT_ID, "SENT", Duration.ofDays(1));

        scheduler(1000).purgeTerminalQueueEntries();

        assertThat(remaining()).containsExactlyInAnyOrder(youngOfAcme, youngOfGlobex)
                .doesNotContain(oldOfAcme, oldOfGlobex);
    }
}
