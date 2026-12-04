package com.incidentplatform.notification.config;

import jakarta.validation.ConstraintViolation;
import jakarta.validation.Validation;
import jakarta.validation.Validator;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import java.time.Duration;
import java.util.Set;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

/**
 * Backlog #0-28 (ADR-0072): the queue's retentions are refused at startup when
 * they would undercut the duplicate guard (below 7 days) or keep UNDELIVERABLE
 * rows shorter than SENT/FAILED ones.
 */
@DisplayName("NotificationSchedulerProperties — the queue's retentions (backlog #0-28)")
class NotificationSchedulerPropertiesTest {

    private static final String QUEUE_RETENTION = "notification.scheduler.queue-retention";
    private static final String UNDELIVERABLE_RETENTION = "notification.scheduler.undeliverable-queue-retention";

    private final Validator validator = Validation.buildDefaultValidatorFactory().getValidator();

    private static NotificationSchedulerProperties props(Duration queueRetention,
                                                         Duration undeliverableRetention,
                                                         int purgeBatchSize) {
        return new NotificationSchedulerProperties(Duration.ofSeconds(30), Duration.ofDays(7),
                Duration.ofMinutes(10), Duration.ofMinutes(2), 200,
                queueRetention, undeliverableRetention, purgeBatchSize);
    }

    @Test
    @DisplayName("a retention below 7 days is refused on either property, named in the message; 7 days is accepted")
    void rejectsRetentionBelowSevenDays() {
        assertThatThrownBy(() -> props(Duration.ofDays(6), Duration.ofDays(90), 1000))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageStartingWith(QUEUE_RETENTION + " ")
                .hasMessageEndingWith("was " + Duration.ofDays(6));
        assertThatThrownBy(() -> props(Duration.ofDays(6), Duration.ofDays(6), 1000))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageStartingWith(QUEUE_RETENTION + " ");
        assertThatThrownBy(() -> props(Duration.ofDays(30), Duration.ofDays(6), 1000))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageStartingWith(UNDELIVERABLE_RETENTION + " ")
                .hasMessageEndingWith("was " + Duration.ofDays(6));
        // just below the floor
        assertThatThrownBy(() -> props(Duration.ofDays(7).minusSeconds(1), Duration.ofDays(90), 1000))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageStartingWith(QUEUE_RETENTION + " ");

        assertThatCode(() -> props(Duration.ofDays(7), Duration.ofDays(7), 1000)).doesNotThrowAnyException();
        assertThat(NotificationSchedulerProperties.MIN_QUEUE_RETENTION).isEqualTo(Duration.ofDays(7));
    }

    @Test
    @DisplayName("an UNDELIVERABLE retention shorter than the SENT/FAILED one is refused; an equal one is accepted")
    void rejectsUndeliverableShorterThanTerminal() {
        assertThatThrownBy(() -> props(Duration.ofDays(30), Duration.ofDays(29), 1000))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageStartingWith(UNDELIVERABLE_RETENTION + " must be at least " + QUEUE_RETENTION)
                .hasMessageEndingWith("was " + Duration.ofDays(29));

        assertThatCode(() -> props(Duration.ofDays(30), Duration.ofDays(30), 1000)).doesNotThrowAnyException();
        final NotificationSchedulerProperties accepted = props(Duration.ofDays(30), Duration.ofDays(90), 1000);
        assertThat(accepted.queueRetention()).isEqualTo(Duration.ofDays(30));
        assertThat(accepted.undeliverableQueueRetention()).isEqualTo(Duration.ofDays(90));
    }

    @Test
    @DisplayName("a missing retention is refused, named; a purge batch below 1 violates @Min")
    void rejectsNullRetentionAndNonPositiveBatch() {
        assertThatThrownBy(() -> props(null, Duration.ofDays(90), 1000))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessage(QUEUE_RETENTION + " must not be null");
        assertThatThrownBy(() -> props(Duration.ofDays(30), null, 1000))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessage(UNDELIVERABLE_RETENTION + " must not be null");

        final Set<ConstraintViolation<NotificationSchedulerProperties>> zero =
                validator.validate(props(Duration.ofDays(30), Duration.ofDays(90), 0));
        assertThat(zero).singleElement().satisfies(violation -> {
            assertThat(violation.getPropertyPath().toString()).isEqualTo("queuePurgeBatchSize");
            assertThat(violation.getMessage())
                    .isEqualTo("notification.scheduler.queue-purge-batch-size must be at least 1");
        });
        assertThat(validator.validate(props(Duration.ofDays(30), Duration.ofDays(90), 1))).isEmpty();
    }
}
