package com.incidentplatform.notification.domain;

import com.incidentplatform.notification.domain.SlackMessageTs.Key;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import java.util.HashMap;
import java.util.HashSet;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

/**
 * Backlog #0-379 (the rest of #0-378): {@code SlackMessageStore} looks a stored
 * Slack message timestamp up by (incident, channel), so Hibernate and every
 * hash-based collection depend on this composite key's {@code equals} and
 * {@code hashCode}. No test ran them before.
 *
 * <p>{@code equals} is called directly where AssertJ's {@code isEqualTo} would
 * short-circuit on the same reference or on null.
 */
@DisplayName("SlackMessageTs.Key")
class SlackMessageTsKeyTest {

    @Test
    @DisplayName("same incidentId and channel: equal both ways, reflexive, same hashCode")
    void sameValuesAreEqualWithSameHashCode() {
        final UUID id = UUID.randomUUID();
        final Key a = new Key(id, "C1");
        final Key b = new Key(id, "C1");

        assertThat(a.equals(a)).isTrue();
        assertThat(a.equals(b)).isTrue();
        assertThat(b.equals(a)).isTrue();
        assertThat(a.hashCode()).isEqualTo(b.hashCode());
    }

    @Test
    @DisplayName("a different incidentId or a different channel is not equal")
    void differentIncidentIdOrChannelIsNotEqual() {
        final UUID id = UUID.randomUUID();
        final Key base = new Key(id, "C1");
        final Key otherIncident = new Key(UUID.randomUUID(), "C1");
        final Key otherChannel = new Key(id, "C2");

        assertThat(base.equals(otherIncident)).isFalse();
        assertThat(otherIncident.equals(base)).isFalse();
        assertThat(base.equals(otherChannel)).isFalse();
        assertThat(otherChannel.equals(base)).isFalse();
    }

    @Test
    @DisplayName("not equal to null or to an object of another type")
    void notEqualToNullOrOtherType() {
        final UUID id = UUID.randomUUID();
        final Key key = new Key(id, "C1");

        assertThat(key.equals(null)).isFalse();
        assertThat(key.equals(id)).isFalse();
        assertThat(key.equals("C1")).isFalse();
    }

    @Test
    @DisplayName("a null channel or a null incidentId equals only the same null")
    void nullFieldsCompareNullSafely() {
        final UUID id = UUID.randomUUID();

        final Key nullChannel = new Key(id, null);
        assertThat(nullChannel.equals(new Key(id, null))).isTrue();
        assertThat(nullChannel.hashCode()).isEqualTo(new Key(id, null).hashCode());
        assertThat(nullChannel.equals(new Key(id, "C1"))).isFalse();
        assertThat(new Key(id, "C1").equals(nullChannel)).isFalse();

        final Key nullIncident = new Key(null, "C1");
        assertThat(nullIncident.equals(new Key(null, "C1"))).isTrue();
        assertThat(nullIncident.hashCode()).isEqualTo(new Key(null, "C1").hashCode());
        assertThat(nullIncident.equals(new Key(id, "C1"))).isFalse();
        assertThat(new Key(id, "C1").equals(nullIncident)).isFalse();
    }

    @Test
    @DisplayName("works as a HashSet element and a HashMap key")
    void worksAsHashSetAndHashMapKey() {
        final UUID id = UUID.randomUUID();

        final Set<Key> keys = new HashSet<>();
        keys.add(new Key(id, "C1"));
        keys.add(new Key(id, "C2"));
        assertThat(keys).hasSize(2);
        keys.add(new Key(id, "C1"));
        assertThat(keys).hasSize(2);

        final Map<Key, String> byKey = new HashMap<>();
        byKey.put(new Key(id, "C1"), "ts-1");
        assertThat(byKey.get(new Key(id, "C1"))).isEqualTo("ts-1");
        assertThat(byKey.get(new Key(id, "C2"))).isNull();
    }
}
