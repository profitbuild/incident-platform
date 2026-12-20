package com.incidentplatform.notification.repository;

import com.incidentplatform.notification.domain.NotificationLog;
import com.incidentplatform.notification.domain.NotificationQueueEntry;
import jakarta.persistence.Index;
import jakarta.persistence.Table;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.autoconfigure.domain.EntityScan;
import org.springframework.boot.test.autoconfigure.jdbc.AutoConfigureTestDatabase;
import org.springframework.boot.test.autoconfigure.orm.jpa.DataJpaTest;
import org.springframework.boot.testcontainers.service.connection.ServiceConnection;
import org.springframework.context.annotation.Configuration;
import org.springframework.data.jpa.repository.config.EnableJpaRepositories;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ContextConfiguration;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;

import java.util.Arrays;
import java.util.Collection;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

import static org.assertj.core.api.Assertions.assertThat;

/**
 * Checks the {@code @Index} names the entities declare against the schema the
 * real Flyway migrations build (backlog #0-36).
 *
 * <p>{@code ddl-auto: validate} does not look at indexes, so an {@code @Index}
 * list can drift from the migrations without any test failing; that happened
 * twice to {@link NotificationLog} (found by backlog #0-9). The names come from
 * the entities' {@code @Table(indexes = ...)} by reflection, so this class holds
 * no copy of them to keep in step.
 *
 * <p>Names only, not columns: JPA cannot express the partial index behind
 * {@link NotificationQueueEntry}'s {@code (status, created_at)}, so a column
 * comparison would report a false difference there.
 */
@DataJpaTest
@AutoConfigureTestDatabase(replace = AutoConfigureTestDatabase.Replace.NONE)
@ContextConfiguration(classes =
        NotificationIndexSchemaIntegrationTest.JpaSliceConfig.class)
@Testcontainers
@DisplayName("entity @Index names exist in the migrated schema — real Postgres")
class NotificationIndexSchemaIntegrationTest {

    /** Same minimal slice as the sibling integration tests of this package. */
    @Configuration
    @EntityScan("com.incidentplatform.notification.domain")
    @EnableJpaRepositories("com.incidentplatform.notification.repository")
    static class JpaSliceConfig {
    }

    @Container
    @ServiceConnection
    static PostgreSQLContainer<?> postgres =
            new PostgreSQLContainer<>("postgres:16-alpine").withReuse(true);

    @Autowired
    private JdbcTemplate jdbcTemplate;

    private static List<String> declaredIndexNames(final Class<?>... entities) {
        return Arrays.stream(entities)
                .flatMap(entity -> {
                    final Table table = entity.getAnnotation(Table.class);
                    if (table == null) {
                        throw new AssertionError(entity.getName()
                                + " has no @Table annotation to read @Index names from");
                    }
                    return Arrays.stream(table.indexes());
                })
                .map(Index::name)
                .toList();
    }

    /**
     * The given names that no index of the migrated schema carries, in the
     * given order. The service sets no schema of its own, so Flyway built
     * everything in {@code current_schema()}.
     */
    private List<String> missingFrom(final Collection<String> names) {
        final Set<String> existing = new HashSet<>(jdbcTemplate.queryForList(
                "SELECT indexname FROM pg_indexes WHERE schemaname = current_schema()",
                String.class));
        return names.stream().filter(name -> !existing.contains(name)).toList();
    }

    @Test
    @DisplayName("every @Index name of NotificationLog and NotificationQueueEntry exists after V1-V10")
    void everyEntityIndexExistsAfterMigrations() {
        final List<String> declared = declaredIndexNames(
                NotificationLog.class, NotificationQueueEntry.class);

        assertThat(declared)
                .as("the @Index names read from the two entities")
                .hasSize(3)
                .containsExactlyInAnyOrder(
                        "idx_notification_log_incident_tenant_sent",
                        "idx_notification_log_incident_tenant_type_level_channel",
                        "idx_notification_queue_status_created");
        assertThat(missingFrom(declared))
                .as("@Index names with no index in the migrated schema:"
                        + " fix the entity's @Index or the migration")
                .isEmpty();
    }

    @Test
    @DisplayName("an index a migration dropped is reported missing, one that exists is not")
    void reportsAnIndexTheMigrationsDropped() {
        // V2 created idx_notification_log_incident_type_channel, V5 dropped it.
        assertThat(missingFrom(List.of(
                "idx_notification_log_incident_tenant_sent",
                "idx_notification_log_incident_type_channel")))
                .containsExactly("idx_notification_log_incident_type_channel");
    }
}
