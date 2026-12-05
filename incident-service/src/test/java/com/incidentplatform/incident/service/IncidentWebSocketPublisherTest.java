package com.incidentplatform.incident.service;

import ch.qos.logback.classic.Level;
import ch.qos.logback.classic.Logger;
import ch.qos.logback.classic.spi.ILoggingEvent;
import ch.qos.logback.core.read.ListAppender;
import com.incidentplatform.incident.domain.Incident;
import com.incidentplatform.incident.dto.IncidentDto;
import com.incidentplatform.incident.service.IncidentWebSocketPublisher.WebSocketMessage;
import com.incidentplatform.shared.domain.Severity;
import com.incidentplatform.shared.events.SourceType;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.slf4j.LoggerFactory;
import org.springframework.messaging.MessageDeliveryException;
import org.springframework.messaging.simp.SimpMessagingTemplate;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.BDDMockito.then;
import static org.mockito.BDDMockito.willThrow;
import static org.mockito.Mockito.times;

/**
 * Unit tests for {@link IncidentWebSocketPublisher} (backlog #0-246, found
 * with the diff-cover/jacoco floors of #0-57).
 *
 * <p>Two things matter here. Each publish goes to the per-tenant destination
 * {@code /topic/incidents/<tenantId>}, built from the incident's own tenant,
 * never a shared topic. And a failed push is caught and logged, not rethrown:
 * the publishers are called inside the caller's transaction, so a broker
 * hiccup must not roll back an incident that was already saved.
 */
@ExtendWith(MockitoExtension.class)
@DisplayName("IncidentWebSocketPublisher")
class IncidentWebSocketPublisherTest {

    private static final String TENANT_ID = "acme-corp";

    @Mock
    private SimpMessagingTemplate messagingTemplate;

    private IncidentWebSocketPublisher publisher;
    private IncidentDto incident;
    private String expectedTopic;
    private ListAppender<ILoggingEvent> logs;

    @BeforeEach
    void setUp() {
        publisher = new IncidentWebSocketPublisher(messagingTemplate);
        incident = IncidentDto.from(new Incident(
                TENANT_ID,
                "High CPU usage on prod-server-1",
                "CPU exceeded 95%",
                Severity.HIGH,
                SourceType.OPS,
                "prometheus",
                "prometheus:highcpuusage:server-1",
                UUID.randomUUID(),
                Instant.now().minusSeconds(60)));
        expectedTopic = "/topic/incidents/" + incident.tenantId();

        logs = new ListAppender<>();
        logs.start();
        publisherLogger().addAppender(logs);
    }

    @AfterEach
    void tearDown() {
        publisherLogger().detachAppender(logs);
        logs.stop();
    }

    @Nested
    @DisplayName("publishCreated")
    class PublishCreated {

        @Test
        @DisplayName("sends INCIDENT_CREATED to the tenant topic, without metadata")
        void sendsCreatedToTenantTopic() {
            publisher.publishCreated(incident);

            final WebSocketMessage message = capturedMessage();
            assertThat(message.eventType()).isEqualTo("INCIDENT_CREATED");
            assertThat(message.incident()).isSameAs(incident);
            assertThat(message.metadata()).isNull();
        }

        @Test
        @DisplayName("swallows and logs a send failure")
        void swallowsAndLogsSendFailure() {
            failSend();

            assertThatCode(() -> publisher.publishCreated(incident))
                    .doesNotThrowAnyException();

            assertOneErrorWithException();
        }
    }

    @Nested
    @DisplayName("publishUpdate")
    class PublishUpdate {

        @Test
        @DisplayName("sends INCIDENT_UPDATED to the tenant topic, without metadata")
        void sendsUpdatedToTenantTopic() {
            publisher.publishUpdate(incident);

            final WebSocketMessage message = capturedMessage();
            assertThat(message.eventType()).isEqualTo("INCIDENT_UPDATED");
            assertThat(message.incident()).isSameAs(incident);
            assertThat(message.metadata()).isNull();
        }

        @Test
        @DisplayName("swallows and logs a send failure")
        void swallowsAndLogsSendFailure() {
            failSend();

            assertThatCode(() -> publisher.publishUpdate(incident))
                    .doesNotThrowAnyException();

            assertOneErrorWithException();
        }
    }

    @Nested
    @DisplayName("publishStatusChanged")
    class PublishStatusChanged {

        @Test
        @DisplayName("sends INCIDENT_STATUS_CHANGED with the previous status as metadata")
        void sendsStatusChangedWithPreviousStatus() {
            publisher.publishStatusChanged(incident, "OPEN");

            final WebSocketMessage message = capturedMessage();
            assertThat(message.eventType()).isEqualTo("INCIDENT_STATUS_CHANGED");
            assertThat(message.incident()).isSameAs(incident);
            assertThat(message.metadata()).isEqualTo("OPEN");
        }

        @Test
        @DisplayName("swallows and logs a send failure")
        void swallowsAndLogsSendFailure() {
            failSend();

            assertThatCode(() -> publisher.publishStatusChanged(incident, "OPEN"))
                    .doesNotThrowAnyException();

            assertOneErrorWithException();
        }
    }

    private WebSocketMessage capturedMessage() {
        final ArgumentCaptor<WebSocketMessage> captor =
                ArgumentCaptor.forClass(WebSocketMessage.class);
        then(messagingTemplate).should(times(1))
                .convertAndSend(eq(expectedTopic), captor.capture());
        then(messagingTemplate).shouldHaveNoMoreInteractions();
        return captor.getValue();
    }

    private void failSend() {
        willThrow(new MessageDeliveryException("broker down"))
                .given(messagingTemplate)
                .convertAndSend(anyString(), any(WebSocketMessage.class));
    }

    private void assertOneErrorWithException() {
        final List<ILoggingEvent> errors = logs.list.stream()
                .filter(e -> e.getLevel() == Level.ERROR)
                .toList();
        assertThat(errors).hasSize(1);
        assertThat(errors.get(0).getThrowableProxy()).isNotNull();
        assertThat(errors.get(0).getThrowableProxy().getMessage())
                .isEqualTo("broker down");
    }

    private static Logger publisherLogger() {
        return (Logger) LoggerFactory.getLogger(IncidentWebSocketPublisher.class);
    }
}
