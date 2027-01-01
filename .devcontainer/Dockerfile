# ============================================================
# Devcontainer for the AI factory: the autopilot runs here, not on the host account.
# What it isolates: the host's files (only the repository is mounted), the host's credentials (SSH keys,
# browser sessions, other projects), and outbound network (init-firewall.sh: default deny, allow-list).
# What it does not isolate: the host's Docker is reachable (devcontainer feature docker-outside-of-docker)
# so Testcontainers can start Postgres/Kafka on it — whoever controls it can start a container that mounts any directory Docker Desktop
# shares. Restrict Docker Desktop's file sharing to what the containers mount, never the home directory, ~/.ssh or
# ~/.config (docs/ai-factory.md, Setup 1, which says what stays in reach until #0-116).
# Arch: builds natively on arm64 (Apple silicon) and amd64.
# It also builds the dispatcher's task container (task.json beside it, backlog #0-282, ADR-0062): a change here, or in
# init-firewall.sh, changes every task too.
# ============================================================
FROM eclipse-temurin:21-jdk-noble

ARG USERNAME=dev
ARG USER_UID=1000
ARG USER_GID=1000

# unzip for ./mvnw (backlog #0-238): without it the wrapper downloads Maven's .tar.gz instead of the .zip
# (mvnw, "select .zip or .tar.gz") and checks it against distributionSha256Sum, the .zip's hash, so every
# fresh environment (a new VM, a new .m2 volume) failed the check; a Mac whose volume already held Maven never saw it.
RUN apt-get update && apt-get install -y --no-install-recommends \
        git jq curl ca-certificates gnupg sudo less vim-tiny unzip \
        iptables ipset iproute2 dnsutils \
    && rm -rf /var/lib/apt/lists/*

# GitHub CLI from GitHub's apt repository (signed).
RUN curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg -o /usr/share/keyrings/githubcli-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" > /etc/apt/sources.list.d/github-cli.list \
    && apt-get update && apt-get install -y --no-install-recommends gh && rm -rf /var/lib/apt/lists/*

# betterleaks at betterleaks.pin's version, the one CI's Secret Scan runs (backlog #0-156, ADR-0075): the pre-commit and
# pre-push hooks, on in this container (below), scan every commit and push with it, and the autopilot's test gate and
# push guard the branch's commits. The asset of the image's architecture, checked against the pin's SHA-256 before it
# is read; root's and read-only to `dev` in /usr/local/bin, as Claude Code below. A pin that is not a tag and 64 hex
# characters, or an architecture with no pin, fails the build. The download and check are written here and not through
# .github/scripts/install-pinned-tool.sh, the CI tools' one copy of them, because the image's build context is
# .devcontainer/, which cannot reach .github/ (review round 1 of #0-156): a second pinned tool here should share one
# script in .devcontainer/ rather than copy these lines.
COPY betterleaks.pin /usr/local/share/betterleaks/betterleaks.pin
RUN set -eu; \
    pin=/usr/local/share/betterleaks/betterleaks.pin; \
    case "$(dpkg --print-architecture)" in \
        amd64) arch=X64; asset=x64 ;; \
        arm64) arch=ARM64; asset=arm64 ;; \
        *) echo "no betterleaks pin for $(dpkg --print-architecture)" >&2; exit 1 ;; \
    esac; \
    version=$(sed -n "s/^BETTERLEAKS_LINUX_${arch}_VERSION: *//p" "$pin"); \
    sha=$(sed -n "s/^BETTERLEAKS_LINUX_${arch}_SHA256: *//p" "$pin"); \
    printf '%s\n' "$version" | grep -Eqx 'v[0-9]+\.[0-9]+\.[0-9]+' || { echo "betterleaks.pin: no version for $arch" >&2; exit 1; }; \
    printf '%s\n' "$sha" | grep -Eqx '[0-9a-f]{64}' || { echo "betterleaks.pin: no SHA-256 for $arch" >&2; exit 1; }; \
    tmp=$(mktemp -d); \
    curl -fsSL -o "$tmp/betterleaks.tar.gz" \
        "https://github.com/betterleaks/betterleaks/releases/download/${version}/betterleaks_${version#v}_linux_${asset}.tar.gz"; \
    echo "${sha}  $tmp/betterleaks.tar.gz" | sha256sum -c --quiet -; \
    tar -xzf "$tmp/betterleaks.tar.gz" -C "$tmp" betterleaks; \
    install -o root -g root -m 0755 "$tmp/betterleaks" /usr/local/bin/betterleaks; \
    rm -rf "$tmp"; \
    test "v$(/usr/local/bin/betterleaks version)" = "$version"

# Non-root user; sudo only for the firewall script, and only without arguments: `""` is sudoers' "no arguments"
# (backlog #0-283). The script used to add every argument to its allow-list, so `sudo init-firewall.sh <host>` let code
# in the container open any host (FAC-S02); the one host the owner's container needs comes from the image now (the
# ntfy server, below), never from the caller. The base image's uid 1000 is `ubuntu`, in the group `sudo` among others,
# and renaming it to `dev` kept them: `%sudo ALL=(ALL:ALL) ALL` needs a password, which `dev` does not have (locked),
# but one set later, or a NOPASSWD rule for the group, would give `dev` every command. So `dev` leaves `sudo`, and
# `admin`, the other group /etc/sudoers grants every command to, should a base image put it there (found by #0-283's
# trial, 2026-11-21). `adm`, which reads logs and grants no command, stays. The container's main process still runs as root
# ("containerUser" in devcontainer.json, for the Docker socket proxy): see the comment there and #0-116.
RUN (getent group ${USER_GID} || groupadd --gid ${USER_GID} ${USERNAME}) \
    && (id -u ${USER_UID} >/dev/null 2>&1 && usermod -l ${USERNAME} -d /home/${USERNAME} -m $(id -nu ${USER_UID}) || useradd --uid ${USER_UID} --gid ${USER_GID} -m -s /bin/bash ${USERNAME}) \
    && for g in sudo admin; do if id -nG ${USERNAME} | tr ' ' '\n' | grep -qx "$g"; then gpasswd -d ${USERNAME} "$g"; fi; done \
    && echo "${USERNAME} ALL=(root) NOPASSWD: /usr/local/bin/init-firewall.sh \"\"" > /etc/sudoers.d/${USERNAME} \
    && chmod 0440 /etc/sudoers.d/${USERNAME} \
    && visudo -cf /etc/sudoers.d/${USERNAME}

# Claude Code at claude-code.pin's version, from the manifest Anthropic signed, root's and read-only to `dev` in
# /usr/local/bin (backlog #0-249, #0-283, ADR-0065). It was `curl -fsSL https://claude.ai/install.sh | bash` as `dev`:
# whatever version was newest the day the image was built (two images, two versions: #0-248), into `dev`'s ~/.local,
# where code an agent ran could replace the binary of the next call (ADR-0064's residual). Before the firewall
# script's layer, so a change there does not download the binary again.
COPY claude-code.pin install-claude-code.sh /usr/local/share/claude-code/
COPY keys/ /usr/local/share/claude-code/keys/
RUN /usr/local/share/claude-code/install-claude-code.sh --pin /usr/local/share/claude-code/claude-code.pin \
        --keys /usr/local/share/claude-code/keys --into /usr/local/bin

COPY init-firewall.sh /usr/local/bin/
RUN chmod 0755 /usr/local/bin/init-firewall.sh

# The dispatcher's credential proxy on the build VM (backlog #0-313), the one address and port a task container may reach
# besides the list: copied from .devcontainer/factory-proxy, which check-allowlists.sh holds equal to provision.sh's
# PROXY_ADDR and first PROXY_PORTS. A file of the image and not a build argument of task.json: the dispatcher's closed
# table of task.json's keys (ADR-0062 point 4) carries `build.dockerfile` and `build.context` only. So the owner's
# container gets the file too; on the Mac nothing listens there, and the rule it gives opens one address and port.
COPY factory-proxy /etc/factory-firewall/proxy
# Anthropic's hosts, the owner's container's only (backlog #0-313 AC7): a build argument devcontainer.json passes and
# task.json, holding no `build.args`, cannot. With it unset, as in every task container, the image holds no choice and
# the firewall opens no Anthropic host: a task's model calls go through the proxy alone. "1" or nothing; anything else
# fails the build rather than guess.
ARG FACTORY_ANTHROPIC=""
# The one extra host the firewall opens, from the image and never from the caller (backlog #0-283): the ntfy server
# of the owner's container, a build argument devcontainer.json takes from the host's FACTORY_NTFY_SERVER. Empty (the
# task container, as task.json passes none): no file, no extra host. A host, not a URL, is written: the scheme, any port and any path are cut, and anything but
# letters, digits, dots and hyphens, or one starting with a hyphen (it would reach `dig` as an option) or holding an empty label (`..`), fails the build. A server changed on the host takes a rebuild; until then
# notifications fail and the firewall still comes up (a host given as an argument and held by sudo would have failed
# the firewall itself on such a change, leaving the network open).
ARG FACTORY_NTFY_SERVER=""
RUN mkdir -p /etc/factory-firewall \
    && case "${FACTORY_ANTHROPIC}" in \
        1) printf 'yes\n' > /etc/factory-firewall/anthropic ;; \
        '') ;; \
        *) echo "FACTORY_ANTHROPIC '${FACTORY_ANTHROPIC}' is neither 1 nor empty" >&2; exit 1 ;; \
    esac \
    && if [ -n "${FACTORY_NTFY_SERVER}" ]; then \
        host=$(printf '%s' "${FACTORY_NTFY_SERVER}" | sed -E 's#^https?://##; s#[/:].*##') \
        && case "$host" in *[!A-Za-z0-9.-]*|-*|''|*..*) echo "FACTORY_NTFY_SERVER '${FACTORY_NTFY_SERVER}' has no valid host" >&2; exit 1 ;; esac \
        && printf '%s\n' "$host" > /etc/factory-firewall/extra-hosts; \
    fi \
    && chown -R root:root /etc/factory-firewall \
    && chmod -R go-w /etc/factory-firewall

# The workspace is the host's directory, mounted, and Docker Desktop can report it under another owner
# than `dev`: git then refuses every command there ("detected dubious ownership"), and gh, which asks git
# which repository it is in, fails after it (labels "missing", CI status unreadable: seen at the first
# preflight, 2026-10-09). One repository, one user in this container: trust it system-wide, so a rebuild
# keeps it (a --global setting lives in the container's home and is lost).
RUN git config --system --add safe.directory /workspace
# The secret-scan hooks, on for every commit and push made in this container, the owner's and the autopilot's (backlog
# #0-156, ADR-0075): /workspace's .githooks/pre-commit and pre-push scan with betterleaks (installed above) before
# anything is committed or published. core.hooksPath is an absolute, root-owned directory holding only those two
# names, each running /workspace's own hook there and nothing in any other repository (githooks/pre-commit says why):
# a relative `.githooks` would run any hook a checked-out tree holds, post-checkout included (review round 1, sec-a7d2).
# In the system config, as safe.directory, so a rebuild keeps it.
COPY githooks/ /usr/local/share/githooks/
RUN chown -R root:root /usr/local/share/githooks \
    && chmod 0755 /usr/local/share/githooks /usr/local/share/githooks/pre-commit /usr/local/share/githooks/pre-push \
    && git config --system core.hooksPath /usr/local/share/githooks
# git and gh use the hour token of the app `profitbuild-autopilot` (backlog #0-330, ADR-0034 amended), which the host
# writes to the directory devcontainer.json mounts read-only at /run/factory-token: no login is stored here. gh through
# the wrapper /usr/local/bin/gh, ahead of /usr/bin/gh on PATH; git through the helper, set in the system config so a
# rebuild keeps it. The empty entry clears any helper configured before it; the helper answers `quit=1` without a
# token, so none configured after it (an IDE's, in ~/.gitconfig) is asked either. Both read the file at every call, so a
# token the host renews is the next call's. They hold no secret. The dispatcher's task container is built from this
# image too and mounts no token: there gh and git reach GitHub with nothing, as before (task.json).
# Fixed (backlog #0-116): these two were `COPY --chmod`, which needs BuildKit. The VMs' Docker has no buildx and builds
# with the classic builder, so the image failed there, unseen while nothing built it on a VM: nothing of BuildKit alone
# (--chmod, --mount, --link, heredocs) belongs in this file.
COPY gh-app-token.sh /usr/local/bin/gh
COPY git-credential-app-token.sh /usr/local/bin/git-credential-app-token
RUN chmod 0755 /usr/local/bin/gh /usr/local/bin/git-credential-app-token
RUN git config --system --add credential.https://github.com.helper '' \
    && git config --system --add credential.https://github.com.helper /usr/local/bin/git-credential-app-token

USER ${USERNAME}
WORKDIR /home/${USERNAME}

# The mount points of the named volumes (devcontainer.json), created here as `dev`: Docker gives a new
# volume the owner of the directory it is mounted over, and one the image does not have is root's. Without
# this, ~/.m2 was root-owned and Maven could not write its cache. ~/.config/gh is no volume since backlog #0-330 (no gh
# login is kept), and gh makes it on its first call.
RUN mkdir -p /home/${USERNAME}/.m2 /home/${USERNAME}/.claude

# Claude Code updates nothing in the container: DISABLE_AUTOUPDATER stops the background check only, and
# `claude update` or `claude install` would still lay a newer version out under ~/.local; DISABLE_UPDATES blocks every
# path (Claude Code's setup documentation). ~/.local/bin is no longer put first on PATH: the installed binary is
# /usr/local/bin/claude (above), and a `claude` an agent left in ~/.local/bin must not shadow it. A bump is a change to
# claude-code.pin (docs/ai-factory.md "Pinned versions").
ENV DISABLE_AUTOUPDATER=1 \
    DISABLE_UPDATES=1
