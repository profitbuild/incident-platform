package com.incidentplatform.shared.events;

import com.incidentplatform.shared.domain.Severity;

import java.time.Instant;
import java.util.UUID;

/**
 * An incident moved one level up its escalation chain; published by escalation-service onto
 * {@code incidents.lifecycle}.
 */
public record IncidentEscalatedEvent(
        UUID incidentId,
        String tenantId,
        UUID escalateTo,
        int escalationLevel,
        Severity severity,
        String title,
        Instant occurredAt,
        UUID teamId
) implements IncidentEvent {

    /**
     * The highest {@link #escalationLevel()} there is: escalation-service's chain has level 1 (SECONDARY) and
     * level 2 (MANAGER).
     *
     * <h2>One constant (backlog #0-117)</h2>
     * The bound used to be written three times. It was a {@code >= 2} in escalation-service's
     * {@code EscalationTask.isMaxLevel()}, and a private {@code MAX_ESCALATION_LEVEL} in each of the consumers
     * that refuse a level outside {@code 1..MAX_ESCALATION_LEVEL}:
     * <ul>
     *   <li>incident-service's {@code IncidentEscalationEventConsumer}, so that a malformed level does not
     *       overwrite the recorded one (backlog #0-7);</li>
     *   <li>notification-service's {@code IncidentEventConsumer}, where the level is part of the notification's
     *       idempotency key.</li>
     * </ul>
     * A third level raised in one place would have been dead-lettered by the others. All three now read
     * this constant.
     *
     * <h2>Raising it is not enough for a level 3</h2>
     * The constant bounds the level; it does not build the chain. A level 3 also needs:
     * <ul>
     *   <li>escalation-service's chain, which is written for two levels: {@code EscalationTask.createLevel1} and
     *       {@code createLevel2}, {@code EscalationService.scheduleLevel2Escalation} (level 2 literal),
     *       {@code EscalationScheduler} (the role is SECONDARY for level 1 and MANAGER for any other, the next
     *       step is always {@code scheduleLevel2Escalation}, the audit records level 2). With only the constant
     *       raised, the chain stops at level 2 without an error;</li>
     *   <li>a new escalation-service migration changing {@code chk_escalation_level}, the
     *       {@code CHECK (escalation_level IN (1, 2))} of {@code V2__add_escalation_level.sql} (V2 is on
     *       {@code main} and is not edited): SQL cannot read this constant;</li>
     *   <li>a deployment order: a {@code static final int} is compiled into each service's jar, so "one
     *       constant" holds in the source, not across a rolling deployment. incident-service and
     *       notification-service go out with the new value before escalation-service publishes a level 3, or
     *       they dead-letter it.</li>
     * </ul>
     * (Review of backlog #0-117, architecture.)
     */
    public static final int MAX_ESCALATION_LEVEL = 2;

    public IncidentEscalatedEvent {
        if (occurredAt == null) occurredAt = Instant.now();
    }
}
