package com.incidentplatform.notification.scheduler;

import com.incidentplatform.notification.channel.SlackApiClient;
import com.incidentplatform.notification.channel.SlackNotificationChannel;
import com.incidentplatform.notification.config.NotificationSchedulerProperties;
import com.incidentplatform.notification.support.ApplicationYml;
import io.github.resilience4j.retry.RetryRegistry;
import io.github.resilience4j.springboot3.retry.autoconfigure.RetryAutoConfiguration;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.boot.autoconfigure.AutoConfigurations;
import org.springframework.boot.context.properties.bind.Binder;
import org.springframework.boot.test.context.runner.ApplicationContextRunner;

import java.time.Duration;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;

/**
 * The shipped {@code application.yml} starts: its processing budget fits its
 * ShedLock together with the worst case of a Slack send (review of backlog
 * #0-103). {@link NotificationScheduler} refuses to start otherwise, and the
 * values come from three places (the scheduler's budget, Slack's timeouts,
 * Resilience4j's {@code slack} retry), so a change to any one of them could
 * break startup without touching the scheduler. The retry is the one
 * Resilience4j's own auto-configuration builds from the file, not a copy of
 * its numbers (second review), and the Slack timeouts are read from the keys
 * the code binds, not left to its defaults.
 */
@DisplayName("NotificationScheduler — application.yml's defaults fit the lock (backlog #0-103)")
class NotificationSchedulerDefaultsTest {

    @Test
    @DisplayName("budget + 30 s margin + Slack's worst-case send (its calls with the real retry) fits the 4-minute lock")
    void shippedDefaultsFitTheLock() {
        new ApplicationContextRunner()
                .withInitializer(context -> ApplicationYml.only(context.getEnvironment()))
                .withConfiguration(AutoConfigurations.of(RetryAutoConfiguration.class))
                .run(context -> {
                    final Binder yml = Binder.get(context.getEnvironment());
                    final Duration connect = yml.bind(
                            "notification.channels.slack.connect-timeout", Duration.class).get();
                    final Duration read = yml.bind(
                            "notification.channels.slack.read-timeout", Duration.class).get();
                    final Duration budget = yml.bind(
                            "notification.scheduler.processing-budget", Duration.class).get();

                    assertThat(connect).isEqualTo(Duration.ofSeconds(3));
                    assertThat(read).isEqualTo(Duration.ofSeconds(5));

                    final Duration call = SlackApiClient.worstCaseCall(context.getBean(RetryRegistry.class)
                            .retry(SlackApiClient.RETRY_NAME).getRetryConfig(), connect, read);
                    // 3 x (3 s + 5 s) + 500 ms + 1 s: the retry really is application.yml's.
                    assertThat(call).isEqualTo(Duration.ofMillis(25_500));

                    final Duration send = call.multipliedBy(SlackNotificationChannel.MAX_CALLS_PER_SEND);
                    assertThatCode(() -> NotificationScheduler.validated(budget, send))
                            .doesNotThrowAnyException();
                });
    }

    /**
     * Backlog #0-28 (ADR-0072): the shipped retentions, batch and interval of the
     * queue purge, bound into the record itself, so its constructor's checks
     * (the 7-day floor, UNDELIVERABLE at least SENT/FAILED) run on them.
     */
    @Test
    @DisplayName("the queue purge's defaults: P30D, P90D, 1000 rows, hourly, and they pass the record's checks")
    void queueRetentionDefaults() {
        new ApplicationContextRunner()
                .withInitializer(context -> ApplicationYml.only(context.getEnvironment()))
                .run(context -> {
                    final Binder yml = Binder.get(context.getEnvironment());
                    final NotificationSchedulerProperties properties = yml.bind(
                            "notification.scheduler", NotificationSchedulerProperties.class).get();

                    assertThat(properties.queueRetention()).isEqualTo(Duration.ofDays(30));
                    assertThat(properties.undeliverableQueueRetention()).isEqualTo(Duration.ofDays(90));
                    assertThat(properties.queuePurgeBatchSize()).isEqualTo(1000);
                    assertThat(yml.bind("notification.scheduler.queue-purge-interval-ms", Long.class).get())
                            .isEqualTo(3_600_000L);
                });
    }
}
