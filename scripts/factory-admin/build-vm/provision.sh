#!/bin/bash
# ============================================================
# The build VM's contents (backlog #0-238, ADR-0056; #0-116 and #0-240, ADR-0057): what the VM holds beyond Ubuntu's
# cloud image, in one file.
#
# One script, two readers, nothing in it that knows which one runs it (criterion S2):
#   - Lima runs it as a `mode: system` provision (factory-build.yaml), as root, on every boot;
#   - a cloud VM (stage C of ADR-0055) takes the same file as its cloud-init user-data: a user-data that starts with
#     `#!` is run as a script, once, as root.
# So it is idempotent (Lima's every-boot run must change nothing the second time), every step guarded by what it
# installs, and uses nothing of either tool: no Lima variable, no cloud metadata, no file of the repository (a cloud
# VM runs it before any clone exists, so the pins are here, not read from elsewhere).
#
# The boundary (ADR-0057). Code an agent runs (a test) reaches Docker, and Docker is root over whatever its daemon
# runs as. So the daemon is rootless: it runs as the user `factory`, and root in any container is `factory` in the VM,
# which cannot change the VM's firewall, read root's files or write the VM's /etc. Everything `factory` sends - its
# daemon, slirp4netns and so every container, the devcontainer included - goes through one chain of root's,
# FACTORY-EGRESS (factory-egress.sh below): DNS to the VM's own resolver, an allow-list, nothing on a private network,
# the VM's own or the gateway (the Mac's loopback services through Lima's host.lima.internal, #0-240; a cloud VM's
# metadata at 169.254.169.254), and nothing else. The chain is in place before `factory`'s session starts, and rejects everything until its allow-list
# is loaded: it fails closed. Not covered: what `factory` itself holds, the devcontainer's volumes with the bot's
# token and Claude Code's login (stage 4 of ADR-0055, a task container without a token); and DNS as a channel.
#
# Where each comes from, and what checks it:
#   - Ubuntu's packages: its archive, signed, checked by apt.
#   - Docker CE and its rootless extras: Docker's apt repository, signed by the key pinned below by fingerprint
#     (DOCKER_KEY_FPR), refused if the key served has another; Ubuntu's docker.io ships no rootless scripts.
#   - Node: nodejs.org's tarball, checked against the sha256 pinned below. Not Ubuntu's `nodejs`: noble ships 18,
#     and the devcontainer CLI needs 20 or later (its `engines`; npm only warns). The version is .node-version's,
#     the one CI runs (ADR-0043); create.sh refuses a mismatch.
#   - The devcontainer CLI: npm's tarball, checked against the sha512 pinned below (npm's `dist.integrity` of that
#     version, in hex) and installed from the file, so npm fetches nothing: the package has no dependencies.
#   - The helper image of the dispatcher's task work directories (ADR-0062 points 2 and 8): Docker Hub's
#     buildpack-deps:noble-scm (a Docker official image: git, coreutils), pulled by its pinned index digest as
#     `factory`, so its daemon checks the content against the digest.
#   - The dispatcher's code: profitbuild/factory at FACTORY_COMMIT, cloned by root into /opt/factory-checkout.
# Two roles, one file (backlog #0-116, ADR-0079): ROLE below is `dispatcher`, the paused dispatcher's VM, as it is in the
# repository; `create.sh autopilot` gives Lima a copy with ROLE=autopilot, the VM of the owner's autopilot. The boundary
# (rootless Docker, FACTORY-EGRESS, the resolver, the slice's limits) is the same code in both. The autopilot's has no
# user `dispatcher` and nothing of its: no sudo rule, proxy, checkout of factory, clone or helper image; and its
# allow-list holds Anthropic's hosts and the owner's ntfy host as well, since Claude Code and notify.sh run in a
# container of `factory`'s there. Each part of one role alone stands in an `if` on ROLE.
# The pins are checked against their publishers by verify-pins.sh, run with every change of a pin. A change here takes
# effect on a new VM: delete.sh, then create.sh.
# ============================================================
set -euxo pipefail
export DEBIAN_FRONTEND=noninteractive

# The VM's role, and the ntfy server the autopilot's VM opens (`https://<host>`, empty for none; the topic is never
# here). create.sh replaces these two lines in the copy it gives Lima, and reads them back from it: keep each a line of
# its own, as they stand.
ROLE=dispatcher
NTFY_SERVER=
case $ROLE in dispatcher | autopilot) ;; *) echo "provision.sh: unknown ROLE '$ROLE'" >&2; exit 1 ;; esac
ntfy_host=${NTFY_SERVER#https://}
# One form, as it becomes a name of the allow-list: lower-case labels, no port, no path; the
# last label starts with a letter, so no IP address, whose network the chain below may reject. create.sh reads this line, so
# that it refuses the same servers before it makes a VM: keep it on one line, in single quotes.
NTFY_HOST_RE='^([a-z0-9]([a-z0-9-]*[a-z0-9])?\.)+[a-z]([a-z0-9-]*[a-z0-9])?$'
if [ -n "$NTFY_SERVER" ] && ! [[ $NTFY_SERVER == https://* && $ntfy_host =~ $NTFY_HOST_RE ]]; then
  echo "provision.sh: NTFY_SERVER '$NTFY_SERVER' is not https://<host>" >&2; exit 1
fi
if [ "$ROLE" = dispatcher ] && [ -n "$NTFY_SERVER" ]; then
  echo "provision.sh: NTFY_SERVER is the autopilot's VM's alone: a task sends no notification" >&2; exit 1
fi

APT_PACKAGES=(git ca-certificates curl xz-utils gnupg uidmap dbus-user-session slirp4netns iptables ipset jq dnsmasq-base)
# Docker CE by exact version, as Node and the CLI are pinned: VMs made on different days hold the same Docker (review
# round 3 of #0-116). The versions are the ones of Docker's noble repository for arm64 and amd64, which
# verify-pins.sh checks; apt checks each package against the repository's signed index.
DOCKER_VERSION=5:29.9.3-1~ubuntu.24.04~noble
CONTAINERD_VERSION=2.4.2-4~ubuntu.24.04~noble
DOCKER_PACKAGES=(docker-ce="$DOCKER_VERSION" docker-ce-cli="$DOCKER_VERSION" docker-ce-rootless-extras="$DOCKER_VERSION"
  containerd.io="$CONTAINERD_VERSION")
# Docker's release key for its deb repositories; confirmed 2026-11-14 on download.docker.com (the key it serves),
# keyserver.ubuntu.com and Docker's install documentation (ADR-0033's three places).
DOCKER_KEY_FPR=9DC858229FC7DD38854AE2D88D81803C0EBFCD88  # gitleaks:allow: a public key fingerprint (Docker's apt key), no secret
NODE_VERSION=24.22.1
NODE_SHA256_ARM64=dbabf7a1cbf947e6059ffad2c27b80041db97dea1e553b62afdee7f13fca336e
NODE_SHA256_X64=6c172a9ab6718f7b801fb5a7bd486af2ee5e32758086a04b84fcce2aa77095e6
DEVCONTAINER_CLI_VERSION=0.89.0
DEVCONTAINER_CLI_SHA512=2f36a8386290fd9aa5e8fb226788552185596a0cd6903eb9686ff5a2ee7f2a5cb96353ed8cb835ca7eeabbe2d90b3568025e83659fe96f3f2a38ee112cd96a32
FACTORY_USER=factory
# The dispatcher (backlog #0-272, ADR-0060 D3): the one user that holds builder-app's key, never `factory`, whose
# rootless Docker a container escape lands in. Its code is profitbuild/factory at the commit pinned here, which
# verify-pins.sh checks is on factory's main and is the commit of the tag .factory/adapter.json names (factoryVersion;
# create.sh checks it too, backlog #0-278; the adapter becomes the one source at M3.6, #0-307); a change of the pin takes effect on a new VM (delete.sh, then
# create.sh), as every change here: Lima reads this file when it creates the VM.
DISPATCHER_USER=dispatcher
FACTORY_REPO_URL=https://github.com/profitbuild/factory.git
FACTORY_COMMIT=5f37792b32941da1e2011df8ba78d4ce915dc32b  # gitleaks:allow: a public commit id of profitbuild/factory, no secret
# The one checkout of factory on the VM (ADR-0062 point 3): root's, outside every user's home, so `factory`'s daemon can
# mount it read-only into a task container and neither `factory` nor `dispatcher` can write it; the dispatcher runs
# from it too (backlog #0-277).
FACTORY_CHECKOUT=/opt/factory-checkout
# The dispatcher's state (#0-275's FACTORY_STATE_DIR): its own, mode 700, which the dispatcher refuses otherwise.
DISPATCHER_STATE=/home/dispatcher/state
# The product: its repository, cloned by create.sh (for the rollback's devcontainer, withdrawn by #0-313; kept for
# work by hand on the VM) and here for the dispatcher, whose
# FACTORY_REPO_DIR is a bare clone of its own in its home (backlog #0-277: the dispatcher's alone, #0-278 AC7's way;
# its git reads refs/heads/main there). One source: create.sh and install-builder-app.sh read both, and
# DISPATCHER_STATE, from this file.
PRODUCT_REPO_URL=https://github.com/profitbuild/incident-platform.git
DISPATCHER_REPO=/home/dispatcher/repo
# The rootless daemon's socket, through ADR-0057's link: the address every docker call that must not be misled sets as
# DOCKER_HOST (the dispatcher's sudo rule's env_file, the helper image's pull below; review round 5 of #0-277's VM part).
DOCKER_SOCK=unix:///run/docker.sock
# The parent of every task's work directory (ADR-0062 point 2): `factory`'s, mode 700, made and filled only by one-shot
# containers of its daemon.
FACTORY_TASKS=/home/factory/tasks
# The helper image of those one-shot containers (ADR-0062 point 8): buildpack-deps:noble-scm, the index digest for
# linux/amd64 and linux/arm64 (git 2.43.0 and coreutils' timeout, probed 2026-11-20), checked by verify-pins.sh.
HELPER_IMAGE=buildpack-deps:noble-scm@sha256:c4e7382cc1abefe0bbaaf99324fad5122f9def4d3840fbfad17d3c2fd77b9dc9
# The dispatcher's credential proxy (backlog #0-313; measurement 2, 2026-11-23, ADR-0062 point 5 as amended): it listens
# on an address of its own, on a dummy interface made here, never on the VM's address (which a cloud puts on a network
# outside the VM) nor on the daemon's host-gateway. A task's container reaches it through one FACTORY-EGRESS ACCEPT for
# that address and port; an INPUT rule keeps the port closed to everything outside the VM. The dispatcher reads both
# from /etc/factory-proxy.conf, written below; .devcontainer/factory-proxy, which the task's image copies for its own
# firewall, holds PROXY_ADDR and the first port too (check-allowlists.sh compares them). 10.203.0.0/16 is the
# measurement's, inside 10.0.0.0/8, which FACTORY-EGRESS rejects for everything but that one rule. Ports: comma-separated,
# 1024-65535 and outside the kernel's ephemeral range (the dispatcher refuses others); M5's second slot adds one.
PROXY_ADDR=10.203.0.1
PROXY_PORTS=8770

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# Every package checked, not one stand-in for all: a package added to the list reaches a VM that already has the rest.
if ! dpkg -s "${APT_PACKAGES[@]}" >/dev/null 2>&1; then
  apt-get update
  apt-get install -y --no-install-recommends "${APT_PACKAGES[@]}"
fi

# --- The user, and the egress chain, before anything of `factory` runs ------------------------------------------
if ! id -u "$FACTORY_USER" >/dev/null 2>&1; then
  useradd --create-home --shell /bin/bash "$FACTORY_USER"
fi
# Closed to the VM's other users: the autopilot's hour token lies in it with mode 0644 (push-token.sh, backlog #0-116).
# Set here and not left to useradd's default; /home is root's, so the path is no link of factory's.
chmod 0750 "/home/$FACTORY_USER"
factory_uid=$(id -u "$FACTORY_USER")
# Rootless Docker maps a container's users onto factory's subordinate range; useradd gives one, check it is there.
if ! grep -q "^$FACTORY_USER:" /etc/subuid || ! grep -q "^$FACTORY_USER:" /etc/subgid; then
  echo "provision.sh: no subordinate uid/gid range for $FACTORY_USER" >&2; exit 1
fi
# Every subordinate range of factory's must lie above every account's uid and inside what the egress chain below
# filters (uids 1000 to 4294967294): a subordinate uid under 1000 would send unfiltered (review round 4 of #0-116), and
# one at or under UID_MAX could be a real account's - a cloud image's `ubuntu` is uid 1000 - whose files a container
# would then own (review round 5). useradd starts them at SUB_UID_MIN, 100000 by default, above UID_MAX (60000).
uid_max=$(awk '$1 == "UID_MAX" { print $2 }' /etc/login.defs)
uid_max=${uid_max:-60000}
bad=$(awk -F: -v u="$FACTORY_USER" -v max="$uid_max" '
  $1 == u && ($2 !~ /^[0-9]+$/ || $3 !~ /^[0-9]+$/ || $2 + 0 <= max + 0 || $2 + $3 - 1 > 4294967294) { print FILENAME ": " $0 }
' /etc/subuid /etc/subgid)
if [ -n "$bad" ]; then
  echo "provision.sh: a subordinate range of $FACTORY_USER is not above UID_MAX ($uid_max) and inside the filtered uids: $bad" >&2
  exit 1
fi
# No group gives `factory` a root daemon: the docker group of a rootful install, if one was ever there, is left.
gpasswd -d "$FACTORY_USER" docker >/dev/null 2>&1 || true

if [ "$ROLE" = dispatcher ]; then
# `dispatcher` (backlog #0-272): an ordinary uid, so the egress chain below, which takes every uid of FILTERED, takes its
# traffic too (H2 of #0-272's analysis; a system uid, under 1000, would reach any host). No subordinate range (it runs no
# rootless Docker: a range would only be more uids that send), no login shell (its commands are run with `sudo -u`), no
# group but its own. Its home and .config/factory are its own, mode 700, so `factory` reads neither (#0-272 AC7); the
# key and the env file in .config/factory are written by install-builder-app.sh, never here.
if ! id -u "$DISPATCHER_USER" >/dev/null 2>&1; then
  useradd --create-home --shell /usr/sbin/nologin -K SUB_UID_COUNT=0 -K SUB_GID_COUNT=0 "$DISPATCHER_USER"
fi
dispatcher_uid=$(id -u "$DISPATCHER_USER")
if ! { [ "$dispatcher_uid" -ge 1000 ] && [ "$dispatcher_uid" -le "$uid_max" ]; }; then
  echo "provision.sh: $DISPATCHER_USER has uid $dispatcher_uid, outside 1000..$uid_max: the egress chain would not take it" >&2
  exit 1
fi
if grep -q "^$DISPATCHER_USER:" /etc/subuid /etc/subgid; then
  echo "provision.sh: $DISPATCHER_USER has a subordinate uid/gid range, which it must not" >&2; exit 1
fi
if [ "$(id -Gn "$DISPATCHER_USER")" != "$DISPATCHER_USER" ]; then
  echo "provision.sh: $DISPATCHER_USER is in a group other than its own: $(id -Gn "$DISPATCHER_USER")" >&2; exit 1
fi
dispatcher_home=/home/$DISPATCHER_USER
# The home by root (its parent, /home, is root's, so dispatcher cannot put a link in its place); what lies inside it
# made as dispatcher, each refused when it is a link or not a directory, so root never follows a link dispatcher
# planted: GNU install -d, run as root on a link to a directory, gives the link's target to the owner it names (probed
# on Ubuntu 24.04's coreutils 9.4, review round 1 of #0-277's VM part); as daemon.json and the tasks directory are
# made as factory below. Kept in this order, so a parent is checked before what is made in it.
install -d -m 0700 -o "$DISPATCHER_USER" -g "$DISPATCHER_USER" "$dispatcher_home"
# shellcheck disable=SC2016 # expanded by the shell runuser starts, with the arguments after `_`
runuser -u "$DISPATCHER_USER" -- sh -c '
  for d; do
    if [ -L "$d" ] || { [ -e "$d" ] && [ ! -d "$d" ]; }; then echo "$d is a link or not a directory" >&2; exit 3; fi
    mkdir -p -m 700 -- "$d" && chmod 700 -- "$d" || exit 1
  done' _ "$dispatcher_home/.config" "$dispatcher_home/.config/factory" "$DISPATCHER_STATE" \
  || { echo "provision.sh: cannot make $DISPATCHER_USER's directories as $DISPATCHER_USER" >&2; exit 1; }
# #0-275's lock runs util-linux's flock by its full path; the base image ships it, checked rather than assumed.
[ -x /usr/bin/flock ] || { echo "provision.sh: /usr/bin/flock is missing (util-linux)" >&2; exit 1; }
fi  # ROLE = dispatcher

# The VM forwards nothing: a forwarded packet carries no socket owner, so the egress chain below, matched on uids, would
# not see it. Ubuntu's default, set here so the boundary does not rest on a default (review round 3 of #0-116).
printf 'net.ipv4.ip_forward = 0\nnet.ipv6.conf.all.forwarding = 0\n' > /etc/sysctl.d/90-factory-build.conf
sysctl -q -p /etc/sysctl.d/90-factory-build.conf

# The role, for the egress chain below, which is written once for both: root's, 0644, two lines.
printf 'ROLE=%s\nNTFY_HOST=%s\n' "$ROLE" "$ntfy_host" > /etc/factory-role.conf.new
chown root:root /etc/factory-role.conf.new
chmod 0644 /etc/factory-role.conf.new
mv -f /etc/factory-role.conf.new /etc/factory-role.conf

if [ "$ROLE" = dispatcher ]; then
# The proxy's address and ports, for the dispatcher (factory's proxy/conf.mjs) and the egress chain below: root's, 0644,
# exactly two lines; the dispatcher refuses the file when it is not root's, is writable by others or is a link.
printf 'ADDR=%s\nPORTS=%s\n' "$PROXY_ADDR" "$PROXY_PORTS" > /etc/factory-proxy.conf.new
chown root:root /etc/factory-proxy.conf.new
chmod 0644 /etc/factory-proxy.conf.new
mv -f /etc/factory-proxy.conf.new /etc/factory-proxy.conf
# Its dummy interface, factory-proxy0, made at every boot by a unit of its own (a cloud VM runs this file once), the address alone on
# it, before the dispatcher can start; no route leaves by it, so the dispatcher's check that ADDR is no default route's
# interface holds.
install -m 0755 /dev/stdin /usr/local/sbin/factory-proxy-net.sh <<'PROXYNET'
#!/bin/bash
# The dispatcher's proxy's dummy interface (backlog #0-313), written by provision.sh: its address from
# /etc/factory-proxy.conf, the only address on it.
set -euo pipefail
addr=$(sed -n 's/^ADDR=\([0-9.]*\)$/\1/p' /etc/factory-proxy.conf)
[ -n "$addr" ] || { echo "factory-proxy-net: no ADDR in /etc/factory-proxy.conf" >&2; exit 1; }
ip link show factory-proxy0 >/dev/null 2>&1 || ip link add factory-proxy0 type dummy
ip -4 addr flush dev factory-proxy0
ip addr add "$addr/32" dev factory-proxy0
ip link set factory-proxy0 up
PROXYNET
cat > /etc/systemd/system/factory-proxy-net.service <<UNIT
[Unit]
Description=The dummy interface of the dispatcher's proxy (backlog #0-313)
Before=network-online.target
[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/usr/local/sbin/factory-proxy-net.sh
[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
systemctl enable factory-proxy-net.service
systemctl restart factory-proxy-net.service
fi  # ROLE = dispatcher

install -m 0755 /dev/stdin /usr/local/sbin/factory-egress.sh <<'EGRESS'
#!/bin/bash
# The build VM's egress filter (backlog #0-116, #0-240, ADR-0057), written by provision.sh.
#   factory-egress.sh          (boot, factory-egress.service) the chains, rejecting all, then the allow-list, and the
#                              resolver's configuration (factory-dns.service runs it)
#   factory-egress.sh refresh  (factory-egress.timer) the static allow-list only, resolved again
# The allow-list is of names, kept by the resolver (backlog #0-247): every DNS query of a filtered uid is sent to the
# VM's own dnsmasq, whatever server it asked, and dnsmasq adds each address it answers for a listed name to the set
# factory-dns, before its answer reaches the asker. An address resolved once and stored (the static set) does not
# hold for a CDN: CloudFront answered production.cloudfront.docker.com with other addresses within minutes, and the
# first autopilot run in the VM failed its image pulls on one the 30-minute refresh had not seen (run 20261114-155647).
# The chain is root's and takes every socket of a uid from 1000 up: `factory`, whose rootless Docker's packets all
# carry its uid (slirp4netns runs as factory), and every uid factory could become, its subordinate range among them
# (100000 up: `rootlesskit -- setpriv --reuid=1 curl` reached example.com when only factory's own uid was matched,
# review round 2 of #0-116), and any user added later. System accounts (below 1000: root, systemd-resolve, _apt, and
# Lima's user, who takes the Mac's uid) are not filtered; factory can become none of them. It fails closed: built
# before its allow-list, swapped in whole, never flushed in place.
set -euo pipefail
FILTERED=1000-4294967294
# The devcontainer's own allow-list, copied: .devcontainer/init-firewall.sh's ALLOWED_DOMAINS and OPTIONAL_DOMAINS,
# entry for entry (check-allowlists.sh holds the copies equal both ways, in create.sh and Factory guards). Here each
# name is allowed with its subdomains (dnsmasq's `ipset=/name/` matches both), resolved when it is asked for; it is also
# resolved once at boot and every 30 minutes into the static set, as before.
DOMAINS=(
  repo.maven.apache.org repo1.maven.org
  api.osv.dev osv.dev tomcat.apache.org spring.io
)
OPTIONAL_DOMAINS=()
# Anthropic, to `dispatcher`'s uid alone and only on 443 (backlog #0-313 AC7): its proxy needs the API, and nothing of
# `factory` may reach Anthropic around it. A task holds `factory`'s daemon socket and can start a sibling container,
# which the task's own firewall does not filter, so the task's allow-list without Anthropic (init-firewall.sh) closes
# only the traffic from inside its container; this closes the rest. Kept in sets of their own (static and resolved),
# never in factory-allowed or factory-dns. check-allowlists.sh holds every name here among init-firewall.sh's
# ANTHROPIC_DOMAINS and none of those in the lists above.
DISPATCHER_DOMAINS=(api.anthropic.com)
# Anthropic, to everything of `factory`, on the autopilot's VM alone (backlog #0-116, ADR-0079): the owner's Claude Code
# runs in a container of `factory`'s daemon there, signed in with the owner's subscription, and no rule of this chain
# can tell it from a test's container. init-firewall.sh's ANTHROPIC_DOMAINS and ANTHROPIC_OPTIONAL_DOMAINS, entry for
# entry (check-allowlists.sh). What that leaves open is named in the ADR.
AUTOPILOT_DOMAINS=(api.anthropic.com claude.ai platform.claude.com console.anthropic.com)
AUTOPILOT_OPTIONAL_DOMAINS=(statsig.anthropic.com)
# What only the VM needs, as its rootless Docker builds the devcontainer's image and pulls images: none of these may
# be in the devcontainer's list (check-allowlists.sh).
VM_ONLY_DOMAINS=(
  registry-1.docker.io auth.docker.io production.cloudflare.docker.com production.cloudfront.docker.com  # Docker Hub
  download.docker.com  # the docker-outside-of-docker feature's Docker CLI
  ghcr.io pkg-containers.githubusercontent.com  # the devcontainer's features
  ports.ubuntu.com archive.ubuntu.com security.ubuntu.com cli.github.com  # the image build's apt
  downloads.claude.ai  # the image build's Claude Code install
)

# The role decides which of the lists above are in force; a file that does not say stops the script (fail closed).
role=$(sed -n 's/^ROLE=\([a-z]*\)$/\1/p' /etc/factory-role.conf)
ntfy_host=$(sed -n 's/^NTFY_HOST=\([a-z0-9.-]*\)$/\1/p' /etc/factory-role.conf)
case $role in
  dispatcher) ;;
  autopilot)
    DISPATCHER_DOMAINS=()
    DOMAINS+=("${AUTOPILOT_DOMAINS[@]}")
    OPTIONAL_DOMAINS+=("${AUTOPILOT_OPTIONAL_DOMAINS[@]}")
    [ -z "$ntfy_host" ] || DOMAINS+=("$ntfy_host") ;;
  *) echo "factory-egress: no known ROLE in /etc/factory-role.conf" >&2; exit 1 ;;
esac

load_allowed() {
  ipset create factory-allowed hash:net -exist
  ipset create factory-allowed-new hash:net -exist
  ipset flush factory-allowed-new
  local meta cidr d ip
  meta=$(curl -fsS --max-time 15 https://api.github.com/meta)
  # The same keys as init-firewall.sh's (web, api, git): ghcr.io and its content host are VM_ONLY_DOMAINS by name.
  for cidr in $(jq -r '(.web + .api + .git)[] | select(test(":") | not)' <<<"$meta"); do
    ipset add factory-allowed-new "$cidr" -exist
  done
  for d in "${DOMAINS[@]}" "${VM_ONLY_DOMAINS[@]}"; do
    ip=$(getent ahostsv4 "$d" | awk '{print $1}' | sort -u)
    [ -n "$ip" ] || { echo "factory-egress: $d does not resolve" >&2; exit 1; }
    for i in $ip; do ipset add factory-allowed-new "$i" -exist; done
  done
  for d in "${OPTIONAL_DOMAINS[@]}"; do
    for i in $(getent ahostsv4 "$d" | awk '{print $1}' | sort -u); do ipset add factory-allowed-new "$i" -exist; done
  done
  ipset swap factory-allowed-new factory-allowed
  ipset destroy factory-allowed-new
  if [ "$role" != dispatcher ]; then
    echo "factory-egress: $(ipset list factory-allowed | grep -c '^[0-9]') allowed networks"
    return 0
  fi
  ipset create factory-dispatcher hash:net -exist
  ipset create factory-dispatcher-new hash:net -exist
  ipset flush factory-dispatcher-new
  for d in "${DISPATCHER_DOMAINS[@]}"; do
    ip=$(getent ahostsv4 "$d" | awk '{print $1}' | sort -u)
    [ -n "$ip" ] || { echo "factory-egress: $d does not resolve" >&2; exit 1; }
    for i in $ip; do ipset add factory-dispatcher-new "$i" -exist; done
  done
  ipset swap factory-dispatcher-new factory-dispatcher
  ipset destroy factory-dispatcher-new
  echo "factory-egress: $(ipset list factory-allowed | grep -c '^[0-9]') allowed networks, $(ipset list factory-dispatcher | grep -c '^[0-9]') for the dispatcher"
}

if [ "${1:-}" = refresh ]; then load_allowed; exit 0; fi

ipset create factory-allowed hash:net -exist
# The resolver's set: an address dnsmasq answered for a listed name, for an hour (a connection opened in it stays
# ESTABLISHED after; a name asked again is added again). Not swapped or flushed by a refresh.
ipset create factory-dns hash:ip timeout 3600 -exist
proxy_ports=''
if [ "$role" = dispatcher ]; then
ipset create factory-dispatcher hash:net -exist
# The dispatcher's resolved set, as factory-dns: what the resolver answered for DISPATCHER_DOMAINS.
ipset create factory-dispatcher-dns hash:ip timeout 3600 -exist
# The proxy (backlog #0-313): its address and ports, written by provision.sh, read here at every boot; the
# dispatcher's uid, the one that may reach Anthropic.
proxy_addr=$(sed -n 's/^ADDR=\([0-9.]*\)$/\1/p' /etc/factory-proxy.conf)
proxy_ports=$(sed -n 's/^PORTS=\([0-9,]*\)$/\1/p' /etc/factory-proxy.conf)
[ -n "$proxy_addr" ] && [ -n "$proxy_ports" ] || { echo "factory-egress: no ADDR or PORTS in /etc/factory-proxy.conf" >&2; exit 1; }
dispatcher_uid=$(id -u dispatcher) || { echo "factory-egress: no user dispatcher" >&2; exit 1; }
fi  # role = dispatcher; on the autopilot's VM proxy_ports stays empty, so the loops over it below add no rule
gw=$(ip -4 route show default | awk '{print $3; exit}')
dev=$(ip -4 route show default | awk '{print $5; exit}')
net=$(ip -4 -o addr show "$dev" | awk '{print $4; exit}')
vm_ip=${net%/*}
dns=$(awk '/^nameserver/ {print $2}' /run/systemd/resolve/resolv.conf 2>/dev/null | grep -E '^[0-9.]+$' || true)
read -r eph_lo eph_hi < /proc/sys/net/ipv4/ip_local_port_range
# The resolver (factory-dns.service) listens on the VM's own address, not loopback: a container's query leaves
# slirp4netns with the VM's address as its source, and the kernel drops a packet from it rewritten to 127.0.0.1
# (route_localnet). Port 5300: 5353 is systemd-resolved's mDNS (0.0.0.0:5353), which took the queries in the spike.
DNS_PORT=5300
[ -n "$vm_ip" ] || { echo "factory-egress: no address on the default route's device" >&2; exit 1; }
[ -n "$dns" ] || { echo "factory-egress: no upstream resolver in /run/systemd/resolve/resolv.conf" >&2; exit 1; }
install -d -m 0755 /run/factory-dns
{
  echo "port=$DNS_PORT"
  echo "listen-address=$vm_ip"
  echo "bind-interfaces"
  echo "no-resolv"
  echo "no-hosts"
  echo "cache-size=1000"
  # An answer served from the cache is not added to the set again (a cloud resolver's TTLs run to hours; Lima's are 0,
  # never cached): no answer is cached longer than its set entry lives (3600 s), so an address answered from the cache
  # is one added in the last 5 minutes (review round 1 of #0-247).
  echo "max-cache-ttl=300"
  # A listed name's subdomain is chosen by whoever asks, a test among them: a private, loopback or link-local address in
  # its answer is refused here, and FACTORY-EGRESS rejects those networks anyway (review round 1 of #0-247).
  echo "stop-dns-rebind"
  for r in $(printf '%s\n' $dns | sort -u); do echo "server=$r"; done
  echo "ipset=/$(printf '%s/' "${DOMAINS[@]}" "${OPTIONAL_DOMAINS[@]}" "${VM_ONLY_DOMAINS[@]}")factory-dns"
  if [ "$role" = dispatcher ]; then echo "ipset=/$(printf '%s/' "${DISPATCHER_DOMAINS[@]}")factory-dispatcher-dns"; fi
} > /run/factory-dns/dnsmasq.conf.new
mv /run/factory-dns/dnsmasq.conf.new /run/factory-dns/dnsmasq.conf
# Every DNS query of a filtered uid goes to it, whatever server the asker named (an in-container resolver, 8.8.8.8):
# DNAT, as no REDIRECT reaches the VM's own address for a container's query (above). Built in its own chain and
# swapped in whole, as the filter below.
iptables -t nat -N FACTORY-DNS-NEW 2>/dev/null || iptables -t nat -F FACTORY-DNS-NEW
iptables -t nat -A FACTORY-DNS-NEW -p udp --dport 53 -j DNAT --to-destination "$vm_ip:$DNS_PORT"
iptables -t nat -A FACTORY-DNS-NEW -p tcp --dport 53 -j DNAT --to-destination "$vm_ip:$DNS_PORT"
iptables -t nat -I OUTPUT 1 -m owner --uid-owner "$FILTERED" -j FACTORY-DNS-NEW
while iptables -t nat -D OUTPUT -m owner --uid-owner "$FILTERED" -j FACTORY-DNS 2>/dev/null; do :; done
if iptables -t nat -L FACTORY-DNS -n >/dev/null 2>&1; then iptables -t nat -F FACTORY-DNS; iptables -t nat -X FACTORY-DNS; fi
iptables -t nat -E FACTORY-DNS-NEW FACTORY-DNS
# The resolver answers the VM itself only: a query from the VM's network (under Lima, the gateway) is dropped.
for p in udp tcp; do
  iptables -C INPUT ! -i lo -p "$p" --dport "$DNS_PORT" -j DROP 2>/dev/null \
    || iptables -I INPUT 1 ! -i lo -p "$p" --dport "$DNS_PORT" -j DROP
done
# The proxy's ports, the same way (backlog #0-313 AC5): a neighbour on the VM's network could otherwise send to the
# dummy address through the VM's MAC (review of measurement 2, security).
for port in ${proxy_ports//,/ }; do
  iptables -C INPUT ! -i lo -p tcp --dport "$port" -j DROP 2>/dev/null \
    || iptables -I INPUT 1 ! -i lo -p tcp --dport "$port" -j DROP
done
iptables -N FACTORY-EGRESS-NEW 2>/dev/null || iptables -F FACTORY-EGRESS-NEW
# DNS: the resolver only, on any output device (a container's query, rewritten from the gateway's resolver, still
# leaves by the default route's device). No other DNS server is reached by a filtered uid: the DNAT above sent every
# query here.
iptables -A FACTORY-EGRESS-NEW -d "$vm_ip" -p udp --dport "$DNS_PORT" -j ACCEPT
iptables -A FACTORY-EGRESS-NEW -d "$vm_ip" -p tcp --dport "$DNS_PORT" -j ACCEPT
# Loopback: the VM's own address on the ports Docker publishes a container's on (the kernel's ephemeral range:
# Testcontainers' mapped ports, through host.docker.internal). Nothing else of the VM's own listeners, sshd among them,
# nor one a later change adds (review round 2 of #0-116).
iptables -A FACTORY-EGRESS-NEW -o lo -d "$vm_ip" -p tcp --dport "$eph_lo:$eph_hi" -j ACCEPT
# The dispatcher's proxy, on its dummy address (backlog #0-313; measurement 2): the one way a task's container reaches
# it, a local address and so out by lo. Before lo's REJECT and the private networks' (10.0.0.0/8 holds the address).
for port in ${proxy_ports//,/ }; do
  iptables -A FACTORY-EGRESS-NEW -o lo -d "$proxy_addr" -p tcp --dport "$port" -j ACCEPT
done
iptables -A FACTORY-EGRESS-NEW -o lo -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A FACTORY-EGRESS-NEW -o lo -j REJECT
# The gateway and the VM's network: under Lima the Mac (its loopback services, #0-240), in a cloud the provider's
# network; and link-local, a cloud VM's metadata service.
[ -z "$gw" ] || iptables -A FACTORY-EGRESS-NEW -d "$gw" -j REJECT
[ -z "$net" ] || iptables -A FACTORY-EGRESS-NEW -d "$net" -j REJECT
iptables -A FACTORY-EGRESS-NEW -d 169.254.0.0/16 -j REJECT
# And every other private, shared or loopback network, before either set is accepted: a listed name's subdomain (the
# resolver's set holds whatever it answered for one) that resolves into one would open it, under Lima the Mac's LAN
# behind its NAT. Held here, not only by the resolver's stop-dns-rebind (review round 1 of #0-247).
# 198.18/15 is what a fake-IP proxy on the Mac answers, 224/4 and 240/4 are multicast and reserved (review round 2).
for n in 0.0.0.0/8 10.0.0.0/8 100.64.0.0/10 127.0.0.0/8 172.16.0.0/12 192.168.0.0/16 198.18.0.0/15 224.0.0.0/4 240.0.0.0/4; do
  iptables -A FACTORY-EGRESS-NEW -d "$n" -j REJECT
done
iptables -A FACTORY-EGRESS-NEW -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A FACTORY-EGRESS-NEW -m set --match-set factory-allowed dst -j ACCEPT
iptables -A FACTORY-EGRESS-NEW -m set --match-set factory-dns dst -j ACCEPT
# Anthropic's API for the dispatcher's uid only (backlog #0-313 AC7), on 443: its proxy's upstream.
if [ "$role" = dispatcher ]; then
  for dset in factory-dispatcher factory-dispatcher-dns; do
    iptables -A FACTORY-EGRESS-NEW -m owner --uid-owner "$dispatcher_uid" -p tcp --dport 443 -m set --match-set "$dset" dst -j ACCEPT
  done
fi
iptables -A FACTORY-EGRESS-NEW -j REJECT
# Swap in whole: the new chain takes the traffic before the old one goes.
iptables -I OUTPUT 1 -m owner --uid-owner "$FILTERED" -j FACTORY-EGRESS-NEW
while iptables -D OUTPUT -m owner --uid-owner "$FILTERED" -j FACTORY-EGRESS 2>/dev/null; do :; done
if iptables -L FACTORY-EGRESS -n >/dev/null 2>&1; then iptables -F FACTORY-EGRESS; iptables -X FACTORY-EGRESS; fi
iptables -E FACTORY-EGRESS-NEW FACTORY-EGRESS
# IPv6 not at all, loopback included: ::1 reaches the listeners on [::] (sshd) that the IPv4 rules above keep out.
ip6tables -C OUTPUT -m owner --uid-owner "$FILTERED" -j REJECT 2>/dev/null \
  || ip6tables -I OUTPUT 1 -m owner --uid-owner "$FILTERED" -j REJECT
load_allowed
EGRESS

cat > /etc/systemd/system/factory-egress.service <<UNIT
[Unit]
Description=Egress filter of the user $FACTORY_USER (backlog #0-116, #0-240)
Wants=network-online.target
After=network-online.target
Before=user@$factory_uid.service
[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/usr/local/sbin/factory-egress.sh
[Install]
WantedBy=multi-user.target
UNIT
# The resolver of every filtered uid (backlog #0-247): dnsmasq as its own user (dnsmasq, a system uid, so its own
# queries upstream are not filtered), from the configuration factory-egress.sh wrote; restarted when that unit is. It
# parses what a test sends it and what an upstream answers for a name a test chose, and it holds CAP_NET_ADMIN (the
# set): it never runs as root (User=, the one capability ambient), and the unit leaves it nothing else (review round 1
# of #0-247; ADR-0057 names what is left: a flaw in dnsmasq gives CAP_NET_ADMIN, which can change the chain).
cat > /etc/systemd/system/factory-dns.service <<UNIT
[Unit]
Description=Resolver of $FACTORY_USER's egress, adding what it answers for the allow-list (backlog #0-247)
Requires=factory-egress.service
After=factory-egress.service
PartOf=factory-egress.service
Before=user@$factory_uid.service
[Service]
User=dnsmasq
Group=nogroup
AmbientCapabilities=CAP_NET_ADMIN
CapabilityBoundingSet=CAP_NET_ADMIN
NoNewPrivileges=yes
ProtectSystem=strict
ProtectHome=yes
PrivateTmp=yes
PrivateDevices=yes
ProtectKernelTunables=yes
ProtectKernelModules=yes
ProtectKernelLogs=yes
ProtectControlGroups=yes
ProtectClock=yes
ProtectHostname=yes
RestrictAddressFamilies=AF_INET AF_INET6 AF_NETLINK AF_UNIX
RestrictNamespaces=yes
RestrictRealtime=yes
RestrictSUIDSGID=yes
LockPersonality=yes
MemoryDenyWriteExecute=yes
SystemCallArchitectures=native
SystemCallFilter=@system-service
ProtectProc=invisible
ProcSubset=pid
ExecStart=/usr/sbin/dnsmasq --keep-in-foreground --conf-file=/run/factory-dns/dnsmasq.conf --pid-file=
Restart=on-failure
[Install]
WantedBy=multi-user.target
UNIT
cat > /etc/systemd/system/factory-egress-refresh.service <<UNIT
[Unit]
Description=Resolve the allow-list of $FACTORY_USER's egress again
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/factory-egress.sh refresh
UNIT
# The timer names its service: without Unit= a timer starts the service of its own name, factory-egress.service, a
# oneshot already active, so nothing ran (review round 1 of #0-116, seen with systemctl show factory-egress.timer).
cat > /etc/systemd/system/factory-egress.timer <<UNIT
[Unit]
Description=Resolve the allow-list of $FACTORY_USER's egress every 30 minutes
[Timer]
Unit=factory-egress-refresh.service
OnBootSec=30min
OnUnitActiveSec=30min
[Install]
WantedBy=timers.target
UNIT
# factory's session (its lingering rootless Docker) requires the filter, not only follows it: if factory-egress.sh fails
# before its OUTPUT rule is in, the session does not start, rather than start unfiltered (fail closed at boot, review
# round 1 of #0-116). And the resolver: without it no name resolves, which closes too, but its session would start
# into a VM where nothing can be pulled.
install -d "/etc/systemd/system/user@$factory_uid.service.d"
cat > "/etc/systemd/system/user@$factory_uid.service.d/factory-egress.conf" <<UNIT
[Unit]
Requires=factory-egress.service factory-dns.service
After=factory-egress.service factory-dns.service
UNIT

# --- What `factory` may use (backlog #0-315) ------------------------------------------------------------------------
# Nothing else limits it: factory's containers run with no memory, CPU or PID limit (factory's host-config.mjs requires
# the zeros until #0-285), and a task's Testcontainers are siblings on the same daemon, which a container's own limit
# would not cover anyway. One Maven build, or a fork bomb in a test, would take the VM's memory, and with it the
# dispatcher (another user's process on this VM) and the resolver the egress chain needs: the VM has no swap, so the
# whole VM stalls in reclaim before the kernel's OOM killer acts. So root limits factory's user slice,
# user-<uid>.slice, which holds factory's user manager and with it the rootless daemon (app.slice/docker.service) and
# every container (user.slice/docker-<id>.scope, systemd's cgroup driver): measured on the VM on 2026-11-22 (m2.md).
# `sudo -u factory`, the way the dispatcher runs docker and the devcontainer CLI, stays in its caller's session (sudo's
# PAM has no pam_systemd), outside the slice: those are clients, the containers they start are the daemon's.
# The values come from the VM's memory, so a bigger VM (M5's two slots) needs no change here:
#   - MemoryMax: MemTotal less a reserve of max(1.5 GiB, 12 %) for the system, the resolver and the dispatcher (an idle
#     VM used 570 MB, 222 MB of it factory's);
#   - MemoryHigh: infinity, written out so that no other drop-in brings one back. Reversed after #0-315's AC2 trial
#     (2026-11-22, m2.md), which first ran with MemoryHigh at 95 % of MemoryMax: with no swap, a container allocating
#     past it was throttled at 10049 MiB, never reached MemoryMax and so never met the OOM killer, for 15 minutes until
#     it was killed by hand; and since the daemon is in the same slice, `docker` did not answer meanwhile. With
#     MemoryMax alone the same container was OOM-killed in 5 s (exit 137, OOMKilled), the daemon and a process of the
#     dispatcher's user untouched. A full gate's peak was 5974 MiB with no throttling, so it never needed a soft limit;
#   - TasksMax: 16384, below logind's default of 33 % (31318 on a 12 GiB VM), far above a full gate's 313.
# An OOM kill inside the slice takes its largest process (all of factory's run at oom_score_adj 200), measured as the
# allocating container's, not the daemon (dockerd's RSS 87 MB in the first probe, m2.md; its unit has
# OOMPolicy=continue). Limits per task container come with #0-285's model. A drop-in under /etc, root's, so factory
# cannot raise it: its own `systemctl --user set-property` acts below the slice and can only narrow.
# create.sh and .github/scripts/test-factory-slice-limits.sh read factory_slice_limits from this file to check the same
# values, so it stays a function of its argument alone, its body ending at the first line that is `}`.
factory_slice_limits() {  # <MemTotal in kB>: the drop-in's [Slice] section; fails on a VM too small for the gate
  local total=$1 reserve max
  case $total in '' | *[!0-9]*) echo "provision.sh: MemTotal '$total' is not a number of kB" >&2; return 1 ;; esac
  reserve=$(( total * 12 / 100 ))
  [ "$reserve" -ge 1572864 ] || reserve=1572864
  max=$(( total - reserve ))
  if [ "$max" -lt 4194304 ]; then
    echo "provision.sh: a VM of $total kB leaves factory $max kB, below the 4 GiB a gate needs" >&2; return 1
  fi
  printf '[Slice]\nMemoryHigh=infinity\nMemoryMax=%sK\nTasksMax=16384\n' "$max"
}
limits=$(factory_slice_limits "$(awk '$1 == "MemTotal:" { print $2 }' /proc/meminfo)") || exit 1
install -d -m 0755 -o root -g root "/etc/systemd/system/user-$factory_uid.slice.d"
printf '# Written by provision.sh from the VM'"'"'s memory at every boot (backlog #0-315).\n%s\n' "$limits" \
  > "/etc/systemd/system/user-$factory_uid.slice.d/50-factory-limits.conf"
chown root:root "/etc/systemd/system/user-$factory_uid.slice.d/50-factory-limits.conf"
chmod 0644 "/etc/systemd/system/user-$factory_uid.slice.d/50-factory-limits.conf"
# The reload below applies it: on the first boot before factory's session starts, on a later one to the running slice.
systemctl daemon-reload
systemctl enable factory-egress.service factory-dns.service factory-egress.timer
systemctl start factory-egress.service factory-dns.service factory-egress.timer

# --- Docker CE, rootless for `factory`, no rootful daemon --------------------------------------------------------
docker_installed() {  # every package of DOCKER_PACKAGES at its pinned version
  local p
  for p in "${DOCKER_PACKAGES[@]}"; do
    [ "$(dpkg-query -W -f '${Version}' "${p%%=*}" 2>/dev/null)" = "${p#*=}" ] || return 1
  done
}
if ! docker_installed; then
  curl -fsSL -o "$work/docker.asc" https://download.docker.com/linux/ubuntu/gpg
  # Exactly one primary key, the pinned one: the whole file becomes the repository's signed-by keyring, so a second
  # key appended to it would be trusted too (review round 1 of #0-116).
  keys=$(gpg --show-keys --with-colons "$work/docker.asc" 2>/dev/null | grep -c '^pub:' || true)
  fpr=$(gpg --show-keys --with-colons "$work/docker.asc" 2>/dev/null | awk -F: '/^fpr/ {print $10; exit}')
  [ "$keys" = 1 ] && [ "$fpr" = "$DOCKER_KEY_FPR" ] \
    || { echo "provision.sh: Docker's apt key file holds $keys key(s), first $fpr, not only $DOCKER_KEY_FPR" >&2; exit 1; }
  install -m 0755 -d /etc/apt/keyrings
  install -m 0644 "$work/docker.asc" /etc/apt/keyrings/docker.asc
  . /etc/os-release
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $VERSION_CODENAME stable" \
    > /etc/apt/sources.list.d/docker.list
  apt-get remove -y docker.io >/dev/null 2>&1 || true
  apt-get update
  apt-get install -y --no-install-recommends --allow-downgrades "${DOCKER_PACKAGES[@]}"
fi
systemctl mask --now docker.service docker.socket containerd.service
# Again after it: installing Docker CE starts its rootful daemon once, before the mask, and that daemon turns IPv4
# forwarding on (found by create.sh's check on a fresh VM, review round 3 of #0-116).
sysctl -q -p /etc/sysctl.d/90-factory-build.conf
# And what else that daemon left until the next boot: its iptables chains and rules (DOCKER*, docker0's) and the
# docker0 bridge, none of which the rootless daemon uses. Each table restored without them, whole, so the egress chain
# is never without its rules.
for table in filter nat; do
  if iptables-save -t "$table" | grep -q -e DOCKER -e docker0; then
    iptables-save -t "$table" | grep -v -e DOCKER -e docker0 | iptables-restore -T "$table"
  fi
done
if ip link show docker0 >/dev/null 2>&1; then ip link delete docker0; fi

# Ubuntu 24.04 confines unprivileged user namespaces; rootlesskit needs one.
cat > /etc/apparmor.d/usr.bin.rootlesskit <<'PROFILE'
abi <abi/4.0>,
include <tunables/global>
/usr/bin/rootlesskit flags=(unconfined) {
  userns,
  include if exists <local/usr.bin.rootlesskit>
}
PROFILE
apparmor_parser -r /etc/apparmor.d/usr.bin.rootlesskit

# The default socket path is the rootless daemon's, so the devcontainer's docker-outside-of-docker feature mounts it
# unchanged, and `docker` reaches it with no DOCKER_HOST as long as factory's ~/.docker names no other context: that
# file is the agent side's, so whoever must not be misled sets DOCKER_HOST (the dispatcher's sudo rule, create.sh's
# checks, and the rollback scripts until #0-313 withdrew them; backlog #0-277). Made by systemd-tmpfiles early at every boot,
# before factory's session: the rootless daemon sees /run as it was when it started, and a link made later (by this
# script, which Lima runs late in the boot) was missing to it after a reboot, so the feature's mount failed.
# Root's own `docker`, if anything ran one, would reach factory's daemon through it: an untrusted one, as code a test
# runs controls it; nothing in this VM runs `docker` as root.
echo "L+ /run/docker.sock - - - - /run/user/$factory_uid/docker.sock" > /etc/tmpfiles.d/factory-docker-sock.conf
systemd-tmpfiles --create /etc/tmpfiles.d/factory-docker-sock.conf

loginctl enable-linger "$FACTORY_USER"
rundir=/run/user/$factory_uid
for _ in $(seq 60); do [ -S "$rundir/bus" ] && break; sleep 1; done
[ -S "$rundir/bus" ] || { echo "provision.sh: no user session for $FACTORY_USER" >&2; exit 1; }
as_factory() { runuser -u "$FACTORY_USER" -- env XDG_RUNTIME_DIR="$rundir" DBUS_SESSION_BUS_ADDRESS="unix:path=$rundir/bus" "$@"; }

# host.docker.internal is the VM's address, where rootlesskit publishes a container's ports: the bridge's gateway
# does not reach them (Testcontainers' Ryuk failed so in the spike). Written every boot, as the address may change.
vm_ip=$(ip -4 -o addr show "$(ip -4 route show default | awk '{print $5; exit}')" | awk '{print $4; exit}' | cut -d/ -f1)
# Written as factory, never as root: factory's home is factory's, and so is any path a rootless container a test starts
# can bind-mount there. Root writing or chowning through it would follow a link factory planted (daemon.json -> a
# root file), and give factory that file, then root: checked in the VM, a root-owned file under /etc became factory's
# after a reboot (review round 1 of #0-116). As factory, a link only redirects factory's own write, and the rename below
# replaces it.
daemon_json=/home/$FACTORY_USER/.config/docker/daemon.json
want="{ \"host-gateway-ip\": \"$vm_ip\" }"
rc=0
# shellcheck disable=SC2016 # expanded by the shell runuser starts, with the arguments after `_`
# Unchanged only when it is a regular file holding $want; otherwise a new file is renamed over it, which replaces a
# planted link itself instead of writing through it (a write through a link to a root file is refused to factory, and
# in the round 1 re-test that stopped the daemon's start after a reboot).
as_factory sh -c 'd=${1%/*}; mkdir -p -- "$d" || exit 4
  if [ -f "$1" ] && [ ! -L "$1" ] && [ "$(cat -- "$1")" = "$2" ]; then exit 3; fi
  t=$(mktemp -- "$d/.daemon.json.XXXXXX") || exit 4
  printf "%s\n" "$2" > "$t" && mv -f -- "$t" "$1"' \
  _ "$daemon_json" "$want" || rc=$?
case $rc in
  0) changed=yes ;;
  3) changed=no ;;
  *) echo "provision.sh: cannot write $daemon_json as $FACTORY_USER (exit $rc)" >&2; exit 1 ;;
esac
if ! as_factory test -f "/home/$FACTORY_USER/.config/systemd/user/docker.service"; then
  as_factory dockerd-rootless-setuptool.sh install
elif [ "$changed" = yes ]; then
  as_factory systemctl --user restart docker
fi
as_factory systemctl --user is-active --quiet docker

if [ "$ROLE" = dispatcher ]; then
# The tasks' parent directory, made as factory (as daemon.json above: a link factory planted only redirects its own
# write), mode 700; then the helper image, pulled by digest when it is not there yet.
# shellcheck disable=SC2016 # expanded by the shell runuser starts, with the argument after `_`
as_factory sh -c '
  if [ -L "$1" ] || { [ -e "$1" ] && [ ! -d "$1" ]; }; then echo "$1 is a link or not a directory" >&2; exit 3; fi
  mkdir -p -m 700 -- "$1" && chmod 700 -- "$1"' _ "$FACTORY_TASKS" \
  || { echo "provision.sh: cannot make $FACTORY_TASKS as $FACTORY_USER" >&2; exit 1; }
# Both by DOCKER_HOST, as every docker call that must not be misled: factory's ~/.docker is the agent side's, and a
# context planted there would send the pull to another daemon (review round 4 of #0-277's VM part).
as_factory_docker() { as_factory env DOCKER_HOST="$DOCKER_SOCK" docker "$@"; }
if ! as_factory_docker image inspect "$HELPER_IMAGE" >/dev/null 2>&1; then
  as_factory_docker pull --quiet "$HELPER_IMAGE" >/dev/null
fi
fi  # ROLE = dispatcher

if [ "$(/usr/local/bin/node --version 2>/dev/null)" != "v$NODE_VERSION" ]; then
  case "$(dpkg --print-architecture)" in
    arm64) node_arch=arm64 node_sha=$NODE_SHA256_ARM64 ;;
    amd64) node_arch=x64 node_sha=$NODE_SHA256_X64 ;;
    *) echo "provision.sh: no Node pin for $(dpkg --print-architecture)" >&2; exit 1 ;;
  esac
  node_tar=node-v${NODE_VERSION}-linux-${node_arch}.tar.xz
  curl -fsSL -o "$work/$node_tar" "https://nodejs.org/dist/v${NODE_VERSION}/${node_tar}"
  echo "$node_sha  $work/$node_tar" | sha256sum -c -
  tar -xJf "$work/$node_tar" -C /usr/local --strip-components=1 --no-same-owner \
    --exclude=CHANGELOG.md --exclude=LICENSE --exclude=README.md
fi

if [ "$(devcontainer --version 2>/dev/null)" != "$DEVCONTAINER_CLI_VERSION" ]; then
  cli_tgz=$work/devcontainers-cli-${DEVCONTAINER_CLI_VERSION}.tgz
  curl -fsSL -o "$cli_tgz" "https://registry.npmjs.org/@devcontainers/cli/-/cli-${DEVCONTAINER_CLI_VERSION}.tgz"
  echo "$DEVCONTAINER_CLI_SHA512  $cli_tgz" | sha512sum -c -
  # --ignore-scripts: no lifecycle script runs as root (0.89.0 has none; a later version cannot add one unseen).
  /usr/local/bin/npm install -g --no-fund --no-audit --ignore-scripts "$cli_tgz"
fi

if [ "$ROLE" = dispatcher ]; then
# --- The dispatcher's code: profitbuild/factory at FACTORY_COMMIT, root's, in /opt/factory-checkout -----------------
# Cloned and fetched by root (ADR-0062 point 3), so the checkout is root's and no user writes it or the config git reads
# in it: `factory`'s daemon mounts it read-only into each task container, and `dispatcher` runs it. Root's traffic is not
# the egress chain's (it takes uids from 1000 up); the fetch reaches GitHub alone, and what is checked out is the pinned
# commit, verify-pins.sh's. Detached at the pin and refused unless HEAD is the pin and the tree is clean, ignored files
# included (a node_modules would be code no review read): what runs with the key is the reviewed commit (backlog #0-272).
# It replaces the clone in dispatcher's home of #0-272 (ADR-0062: one copy of the factory on the VM).
if [ ! -d "$FACTORY_CHECKOUT/.git" ]; then
  git clone --quiet --no-checkout "$FACTORY_REPO_URL" "$FACTORY_CHECKOUT"
fi
# The pin fetched only when the clone lacks it; the checkout every time (idempotent): a clone made --no-checkout has
# HEAD at main and no files, so HEAD alone cannot say the tree is there (a VM whose pin was main's tip failed so,
# 2026-11-20).
if ! git -C "$FACTORY_CHECKOUT" cat-file -e "$FACTORY_COMMIT^{commit}" 2>/dev/null; then
  git -C "$FACTORY_CHECKOUT" fetch --quiet origin main
fi
git -C "$FACTORY_CHECKOUT" checkout --quiet --detach "$FACTORY_COMMIT"
chown -R -h root:root "$FACTORY_CHECKOUT"
chmod -R go-w "$FACTORY_CHECKOUT"
chmod 0755 "$FACTORY_CHECKOUT"
# Each answer read first, then judged: inside a test, a git that fails would give empty output, read as "clean" (review
# round 3 of #0-272's second pull request).
head_now=$(git -C "$FACTORY_CHECKOUT" rev-parse HEAD) \
  || { echo "provision.sh: cannot read the HEAD of $FACTORY_CHECKOUT" >&2; exit 1; }
tree_now=$(git -C "$FACTORY_CHECKOUT" status --porcelain --ignored) \
  || { echo "provision.sh: cannot read the status of $FACTORY_CHECKOUT" >&2; exit 1; }
if [ "$head_now" != "$FACTORY_COMMIT" ] || [ -n "$tree_now" ]; then
  echo "provision.sh: $FACTORY_CHECKOUT is not a clean checkout of $FACTORY_COMMIT" >&2; exit 1
fi

# --- The dispatcher's clone of the product: FACTORY_REPO_DIR, bare, dispatcher's own ------------------------------------
# Made once, as dispatcher (its fetch goes through the egress chain, as any uid's from 1000 up), refused when a link or
# something else is there; bringing it up to main before a run is the dispatcher's code (steps 4.3d and 4.4), never
# this script's. A clone in its home of mode 700: nothing of factory's reads or writes it, so the objects it feeds every
# push with (#0-276's alternates) are the dispatcher's alone. Unlike the checkout of factory above (code, pinned,
# root's), this is data the dispatcher must update, so a root-owned clone would need a wider sudo rule.
# shellcheck disable=SC2016 # expanded by the shell runuser starts, with the arguments after `_`
runuser -u "$DISPATCHER_USER" -- env HOME="$dispatcher_home" sh -c '
  if [ -L "$1" ] || { [ -e "$1" ] && [ ! -d "$1" ]; }; then echo "$1 is a link or not a directory" >&2; exit 3; fi
  [ -d "$1" ] || /usr/bin/git clone --quiet --bare -- "$2" "$1" || exit 1
  # What is there must be this product'"'"'s bare clone with main, or the objects it feeds every push with are not the
  # product'"'"'s (review round 1 of the FACTORY_COMMIT move): each answer read, then judged.
  bare=$(/usr/bin/git --git-dir="$1" config --get core.bare) || bare=
  origin=$(/usr/bin/git --git-dir="$1" config --get remote.origin.url) || origin=
  [ "$bare" = true ] && [ "$origin" = "$2" ] || { echo "$1 is not a bare clone of $2" >&2; exit 1; }
  /usr/bin/git --git-dir="$1" rev-parse --verify --quiet "refs/heads/main^{commit}" >/dev/null \
    || { echo "$1 has no refs/heads/main" >&2; exit 1; }' _ "$DISPATCHER_REPO" "$PRODUCT_REPO_URL" \
  || { echo "provision.sh: cannot make $DISPATCHER_REPO as $DISPATCHER_USER, or what is there is not the product's clone: recreate the VM (delete.sh, create.sh)" >&2; exit 1; }

# --- dispatcher drives factory's Docker as factory: one sudo rule, two programs (ADR-0062 point 1) ---------------------
# `dispatcher` may run, as `factory` and with no prompt, exactly docker and the pinned devcontainer CLI, with sudo's reset
# environment; nothing else, and `factory` has no rule at all. The rule holds its whole environment itself, so nothing of
# the caller's or of the distribution's defaults decides it (review round 1 of #0-277's VM part, probed with Ubuntu
# 24.04's sudo 1.9.15p5):
#   - secure_path: the PATH the programs get, root's directories only; the devcontainer CLI is `#!/usr/bin/env node`;
#   - runcwd=/: the program starts in /, not in dispatcher's working directory (which /proc/<pid>/cwd would show to
#     other processes of `factory`), and `sudo -D` is refused;
#   - env_file: DOCKER_HOST set by root to the rootless daemon's socket (ADR-0057's /run/docker.sock link). Under
#     env_reset the docker CLI would otherwise follow the current context of /home/factory/.docker, which the agent side
#     writes, and could be pointed at a daemon that answers the dispatcher's sweep and checks falsely; the devcontainer
#     CLI takes no --host. A DOCKER_HOST of the caller's does not pass (probed: the file's value wins), and !setenv
#     refuses `VAR=value`, -E and --preserve-env.
# The file's name holds no `.` (sudo's #includedir skips such a file silently); written to a temporary file, checked by
# visudo, then moved into place, so a bad rule never lands.
dispatcher_env=/etc/factory-dispatcher.env
printf 'DOCKER_HOST=%s\n' "$DOCKER_SOCK" > "$dispatcher_env.tmp"
chown root:root "$dispatcher_env.tmp"; chmod 0644 "$dispatcher_env.tmp"; mv -f "$dispatcher_env.tmp" "$dispatcher_env"
sudoers=/etc/sudoers.d/factory-dispatcher
rule="Defaults:$DISPATCHER_USER env_reset, !setenv, secure_path=\"/usr/local/bin:/usr/bin:/bin\", runcwd=\"/\", env_file=$dispatcher_env
$DISPATCHER_USER ALL=($FACTORY_USER) NOPASSWD: /usr/bin/docker, /usr/local/bin/devcontainer"
if [ ! -f "$sudoers" ] || [ "$(cat "$sudoers")" != "$rule" ]; then
  tmp=$(mktemp /etc/sudoers.d/.factory-dispatcher.XXXXXX)
  printf '%s\n' "$rule" > "$tmp"
  chmod 0440 "$tmp"
  visudo -cqf "$tmp" || { rm -f "$tmp"; echo "provision.sh: the sudo rule for $DISPATCHER_USER does not parse" >&2; exit 1; }
  mv -f "$tmp" "$sudoers"
fi
chown root:root "$sudoers"
chmod 0440 "$sudoers"
visudo -cq || { echo "provision.sh: sudo's configuration does not parse with $sudoers" >&2; exit 1; }
fi  # ROLE = dispatcher

if [ "$ROLE" = autopilot ]; then
  # devcontainer.json takes FACTORY_NTFY_SERVER from the environment of whoever runs `devcontainer up`: here factory's
  # login shell, which reads it from this file of root's. The name of a server, no secret; the topic comes with the
  # token (push-token.sh), never through the environment (backlog #0-336).
  printf 'export FACTORY_NTFY_SERVER=%s\n' "$NTFY_SERVER" > /etc/profile.d/factory-ntfy.sh
  chown root:root /etc/profile.d/factory-ntfy.sh
  chmod 0644 /etc/profile.d/factory-ntfy.sh
fi

# The boot it finished in, so create.sh can tell this boot's run from an earlier one. The dispatcher's part keeps its
# wording and place: install-builder-app.sh compares it with this checkout.
held=''
if [ "$ROLE" = dispatcher ]; then
  held=" $DISPATCHER_USER at factory $FACTORY_COMMIT in $FACTORY_CHECKOUT; helper $HELPER_IMAGE; repo $DISPATCHER_REPO; state $DISPATCHER_STATE;"
fi
echo "factory-build provisioned: $(docker --version), rootless for $FACTORY_USER; node $(/usr/local/bin/node --version); devcontainer $(devcontainer --version);$held role $ROLE; boot $(cat /proc/sys/kernel/random/boot_id)" \
  > /etc/factory-build-provisioned
