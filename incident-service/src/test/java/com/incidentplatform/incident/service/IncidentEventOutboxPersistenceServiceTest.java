package com.incidentplatform.incident.service;

import com.incidentplatform.incident.domain.IncidentEventOutbox;
import com.incidentplatform.incident.domain.IncidentEventOutboxStatus;
import com.incidentplatform.incident.repository.IncidentEventOutboxRepository;
import com.incidentplatform.shared.events.IncidentEventTypes;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.mockito.BDDMockito.given;
import static org.mockito.BDDMockito.then;

/**
 * Unit tests for {@link IncidentEventOutboxPersistenceService} (backlog
 * #0-246, found with the coverage floors of #0-57): the status updates the
 * outbox scheduler makes after each Kafka call. A real entry sits under a
 * mocked repository, so the entity's own state is what is asserted; an
 * entry deleted concurrently must change nothing and must not throw.
 */
@ExtendWith(MockitoExtension.class)
@DisplayName("IncidentEventOutboxPersistenceService")
class IncidentEventOutboxPersistenceServiceTest {

    @Mock
    private IncidentEventOutboxRepository outboxRepository;

    private IncidentEventOutboxPersistenceService service;
    private IncidentEventOutbox entry;

    @BeforeEach
    void setUp() {
        service = new IncidentEventOutboxPersistenceService(outboxRepository);
        entry = IncidentEventOutbox.pending(UUID.randomUUID(), "acme-corp",
                IncidentEventTypes.INCIDENT_OPENED, "{}");
    }

    @Nested
    @DisplayName("markPublished")
    class MarkPublished {

        @Test
        @DisplayName("marks a found entry PUBLISHED and clears the error")
        void marksFoundEntryPublished() {
            entry.markFailed("x");
            final int retriesBefore = entry.getRetryCount();
            given(outboxRepository.findById(entry.getId()))
                    .willReturn(Optional.of(entry));

            service.markPublished(entry.getId());

            assertThat(entry.getStatus()).isEqualTo(IncidentEventOutboxStatus.PUBLISHED);
            assertThat(entry.getPublishedAt()).isNotNull();
            assertThat(entry.getErrorMessage()).isNull();
            assertThat(entry.getRetryCount()).isEqualTo(retriesBefore);
        }

        @Test
        @DisplayName("an unknown id changes nothing and does not throw")
        void unknownIdChangesNothing() {
            final UUID id = UUID.randomUUID();
            given(outboxRepository.findById(id)).willReturn(Optional.empty());

            assertThatCode(() -> service.markPublished(id))
                    .doesNotThrowAnyException();

            then(outboxRepository).should().findById(id);
            then(outboxRepository).shouldHaveNoMoreInteractions();
        }
    }

    @Nested
    @DisplayName("markFailed")
    class MarkFailed {

        @Test
        @DisplayName("records the failure on a found entry and keeps it PENDING")
        void recordsFailureOnFoundEntry() {
            final int retriesBefore = entry.getRetryCount();
            given(outboxRepository.findById(entry.getId()))
                    .willReturn(Optional.of(entry));

            service.markFailed(entry.getId(), "kafka timeout");

            assertThat(entry.getRetryCount()).isEqualTo(retriesBefore + 1);
            assertThat(entry.getErrorMessage()).isEqualTo("kafka timeout");
            assertThat(entry.getStatus()).isEqualTo(IncidentEventOutboxStatus.PENDING);
        }

        @Test
        @DisplayName("an unknown id changes nothing and does not throw")
        void unknownIdChangesNothing() {
            final UUID id = UUID.randomUUID();
            given(outboxRepository.findById(id)).willReturn(Optional.empty());

            assertThatCode(() -> service.markFailed(id, "kafka timeout"))
                    .doesNotThrowAnyException();

            then(outboxRepository).should().findById(id);
            then(outboxRepository).shouldHaveNoMoreInteractions();
        }
    }
}
