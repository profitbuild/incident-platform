package com.incidentplatform.auth.support;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.regex.Pattern;
import java.util.stream.Stream;

import static org.assertj.core.api.Assertions.assertThat;

/**
 * No test source but {@link AuthTestKeys} sets {@code mfa.encryption-key} or
 * {@code slack.encryption-key} to a literal (backlog #0-361): a second copy is how the secret scan
 * broke twice (#0-197, #0-73). A {@code ${...}} placeholder is not a literal.
 *
 * <p>Surefire runs with the module's basedir as working directory, so {@code src/test/java} is the
 * test sources. The walk asserts it read files, so an empty or misplaced directory does not pass.
 */
@DisplayName("AuthTestKeys is the only place that sets a literal encryption key")
class AuthTestKeysOnlySourceTest {

    private static final Path TEST_SOURCES = Path.of("src/test/java");
    private static final int MIN_TEST_CLASSES = 60;
    private static final Pattern KEY_LITERAL =
            Pattern.compile("(mfa|slack)\\.encryption-key\\s*[=:]\\s*(?!\\$\\{)\\S");

    @Test
    @DisplayName("no test source sets a literal key outside AuthTestKeys")
    void noTestSourceSetsALiteralKey() throws IOException {
        assertThat(TEST_SOURCES).isDirectory();
        List<String> findings = new ArrayList<>();
        int testClasses = 0;
        List<Path> files;
        try (Stream<Path> walk = Files.walk(TEST_SOURCES)) {
            files = walk.filter(p -> p.toString().endsWith(".java")).toList();
        }
        for (Path file : files) {
            if (file.getFileName().toString().equals("AuthTestKeys.java")) {
                continue;
            }
            if (file.getFileName().toString().endsWith("Test.java")) {
                testClasses++;
            }
            List<String> lines = Files.readAllLines(file);
            for (int i = 0; i < lines.size(); i++) {
                if (setsLiteralKey(lines.get(i))) {
                    findings.add(file + ":" + (i + 1));
                }
            }
        }
        assertThat(testClasses).as("*Test.java files read").isGreaterThanOrEqualTo(MIN_TEST_CLASSES);
        assertThat(findings).as("literal encryption keys outside AuthTestKeys").isEmpty();
    }

    @Test
    @DisplayName("the detector flags a literal and ignores a placeholder and unrelated lines")
    void detectorFlagsALiteralAndIgnoresAPlaceholder() {
        String mfa = "mfa" + ".encryption-key";
        String slack = "slack" + ".encryption-key";
        assertThat(setsLiteralKey("        \"" + mfa + "=not-a-real-value\",")).isTrue();
        assertThat(setsLiteralKey("        \"" + slack + "=not-a-real-value\"")).isTrue();
        assertThat(setsLiteralKey("mfa" + ".encryption-key: not-a-real-value")).isTrue();
        assertThat(setsLiteralKey("        \"" + mfa + "=${MFA_KEY}\"")).isFalse();
        assertThat(setsLiteralKey("        \"jwt.secret=not-a-real-value\"")).isFalse();
        assertThat(setsLiteralKey("// the " + slack + " is set by AuthTestKeys")).isFalse();
    }

    private static boolean setsLiteralKey(String line) {
        return KEY_LITERAL.matcher(line).find();
    }
}
