package com.incidentplatform.shared.events;

import com.incidentplatform.shared.domain.Severity;

import java.time.Instant;
import java.util.UUID;

/**
 * An incident was resolved.
 *
 * <h2>Added (backlog #0-133): {@code openedAt}</h2>
 * {@code openedAt} is the incident's {@code createdAt}, to the instant, so a
 * consumer no longer has to count it back from {@code occurredAt} and the
 * whole-minute {@code durationMinutes}. It is the record's last component and
 * has no default: a record written before #0-133 (an outbox row, a topic
 * record, a dead-letter copy replayed later) carries none, so a consumer reads
 * it with {@code hasNonNull} and keeps its fallback (ADR-0067).
 */
public record IncidentResolvedEvent(
        UUID incidentId,
        String tenantId,
        UUID resolvedBy,
        String fingerprint,
        long durationMinutes,
        String resolution,
        String title,
        Severity severity,
        Instant occurredAt,
        UUID teamId,
        Instant openedAt
) implements IncidentEvent {
    public IncidentResolvedEvent {
        if (occurredAt == null) occurredAt = Instant.now();
    }
}
