#!/usr/bin/env bash
# ============================================================
# Owner-run (scripts/factory-admin/). Creates and starts the build VM from nothing (backlog #0-238, ADR-0056,
# criterion S1): Lima instance `factory-build` from factory-build.yaml, its contents from provision.sh, then the
# repository cloned inside it from GitHub (REPO_URL), owned by the VM's `factory` user (#0-202: a clone of its own, no mount of
# the owner's checkout, no gitignored file of the owner's).
#
#   create.sh            the instance must not exist (delete.sh first): an existing one is refused, not reused, so
#                        "created from nothing" stays true of every VM this script reports
#   create.sh autopilot  the owner's autopilot's VM (backlog #0-116, ADR-0079), instance `autopilot`, beside the
#                        dispatcher's: the same template and the same provision.sh, given to Lima as a copy whose ROLE
#                        line says so, with FACTORY_NTFY_SERVER's host in its allow-list when that is set here
#
# It checks what the ADR and README state as properties rather than trusting the template to give them (review
# round 1 of #0-238): Lima merges ~/.lima/_config/default.yaml and override.yaml into every instance, so a mount or
# SSH agent forwarding set there would reach this VM too. After the start it refuses, and deletes the VM, if Lima
# reports a mount, agent or X11 forwarding, a port forward, an extra network or proxy propagation, or the guest shows
# a host file system or an agent socket. Any failure from `limactl create` until the clone is done deletes the VM
# (review round 3): a half-made VM was never checked, and would only block the next run.
# And the boundary of ADR-0057 (#0-116, #0-240), the same way, on the started VM: no rootful Docker daemon, `factory`
# in no docker group, its daemon rootless, its egress chain in place, the VM's gateway (under Lima, the Mac's loopback
# services) rejected for it, a host outside the allow-list unreachable and one inside it reachable, and its DNS sent to
# the VM's resolver, which adds what it answers for the allow-list (#0-247), checked from a container; and `factory`'s
# user slice limited in memory and tasks, as provision.sh derives from the VM's memory (#0-315). Before the VM, the
# VM's copy of the devcontainer's allow-list must equal it both ways (check-allowlists.sh).
# The clone is owned by the subordinate uid the devcontainer's `dev` (uid 1000) maps to under rootless Docker, so
# `dev` can write its workspace.
#
# What it does not do: the logins. The bot's `gh` token and Claude Code's login are entered by the owner once, inside
# the devcontainer in the VM (docs/ai-factory.md "Build VM"). The clone is anonymous, which holds while the
# repository is public (ADR-0055 stage 9 makes it private: then the clone needs a credential, ADR-0056).
# Needs limactl (Lima 2.x, `brew install lima`) on the Mac; the image is downloaded by Lima and checked against the
# digest in factory-build.yaml.
# ============================================================
set -euo pipefail

case ${1-dispatcher} in
  dispatcher) ROLE=dispatcher NAME=factory-build ;;
  autopilot) ROLE=autopilot NAME=autopilot ;;
  *) echo "create.sh: usage: create.sh [autopilot]" >&2; exit 2 ;;
esac
[ $# -le 1 ] || { echo "create.sh: usage: create.sh [autopilot]" >&2; exit 2; }
CLONE=/home/factory/incident-platform
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# This product's repository, provision.sh's PRODUCT_REPO_URL (one source with the dispatcher's clone, backlog #0-277):
# the factory is to build other products too (ADR-0055), so when these scripts move to the `factory` repository the URL
# becomes the product adapter's setting.
REPO_URL=$(sed -n 's/^PRODUCT_REPO_URL=\(https:\/\/github\.com\/[A-Za-z0-9_.-]*\/[A-Za-z0-9_.-]*\.git\)$/\1/p' "$here/provision.sh")
[ -n "$REPO_URL" ] || { echo "create.sh: cannot read PRODUCT_REPO_URL from provision.sh" >&2; exit 1; }
# The dispatcher's clone and state, provision.sh's DISPATCHER_REPO and DISPATCHER_STATE (one source, FAC-A01).
D_REPO=$(sed -n 's|^DISPATCHER_REPO=\(/[A-Za-z0-9/_.-]*\)$|\1|p' "$here/provision.sh")
D_STATE=$(sed -n 's|^DISPATCHER_STATE=\(/[A-Za-z0-9/_.-]*\)$|\1|p' "$here/provision.sh")
[ -n "$D_REPO" ] && [ -n "$D_STATE" ] || { echo "create.sh: cannot read DISPATCHER_REPO or DISPATCHER_STATE from provision.sh" >&2; exit 1; }
root=$(cd "$here/../../.." && pwd)

fail() { echo "create.sh: $*" >&2; exit 1; }
command -v limactl >/dev/null || fail "limactl not found (brew install lima)"
command -v jq >/dev/null || fail "jq not found (it reads .factory/adapter.json's factoryVersion, backlog #0-278)"

# networkOpts.hostLoopback (factory-build.yaml) came with Lima 2.3, and the docs do not say what an older one does with a
# key it does not know; the started VM's value is checked too, below.
lima=$(limactl --version | sed -n 's/^limactl version v\{0,1\}\([0-9]*\.[0-9]*\).*$/\1/p')
[[ $lima =~ ^[0-9]+\.[0-9]+$ ]] || fail "cannot read Lima's version"
{ [ "${lima%.*}" -gt 2 ] || { [ "${lima%.*}" -eq 2 ] && [ "${lima#*.}" -ge 3 ]; }; } \
  || fail "Lima $lima is older than 2.3, which brought networkOpts.hostLoopback: brew upgrade lima"

# The list into a variable first: `limactl list | grep -q` under pipefail can fail when grep exits before limactl
# has written everything (SIGPIPE), and a failure here would read as "no such instance" (review round 1).
instances=$(limactl list --quiet)
if grep -qx "$NAME" <<<"$instances"; then
  fail "instance $NAME exists; run delete.sh $ROLE first (this script only creates from nothing)"
fi

# provision.sh cannot read .node-version (a cloud VM runs it before any clone), so its copy is checked here.
node_pin=$(sed -n 's/^NODE_VERSION=//p' "$here/provision.sh")
[ "$node_pin" = "$(tr -d '[:space:]' < "$root/.node-version")" ] \
  || fail "provision.sh pins Node $node_pin, .node-version says $(cat "$root/.node-version"): change both (and verify-pins.sh)"

# The VM's copy of the devcontainer's allow-list equal to it both ways (check-allowlists.sh, which Factory guards runs too).
"$here/check-allowlists.sh" "$root" || fail "the allow-lists do not fit: see above"

# The provision file's path is the Mac's, read by limactl at create time, so it is written into a copy of the template
# (a `--set` applies too late: "locator is empty"). A path holding a character special to sed or YAML is refused
# rather than escaped; the repository's own path holds none.
case "$here" in *[\"\\\|\&]*) fail "unsupported path: $here" ;; esac
template=$(mktemp -d)/factory-build.yaml
provision=$here/provision.sh
created=false ready=false
cleanup() {
  local rc=$?
  rm -rf "${template%/*}"
  if $created && ! $ready; then
    echo "create.sh: the VM is not ready (exit $rc); deleting $NAME" >&2
    limactl delete --force "$NAME" >&2 || echo "create.sh: could not delete $NAME: run delete.sh $ROLE" >&2
  fi
  exit "$rc"
}
trap cleanup EXIT
# The autopilot's role: provision.sh with its two lines ROLE and NTFY_SERVER replaced, in a copy Lima reads now and
# writes whole into the instance's own configuration, so nothing needs the copy after this script. provision.sh
# refuses a server that is not https://<host>; compared here first, by its own NTFY_HOST_RE, so that a wrong one costs
# no VM.
if [ "$ROLE" = autopilot ]; then
  ntfy=${FACTORY_NTFY_SERVER:-}
  ntfy_re=$(sed -n "s/^NTFY_HOST_RE='\(.*\)'\$/\1/p" "$here/provision.sh")
  [ -n "$ntfy_re" ] || fail "cannot read NTFY_HOST_RE from provision.sh"
  [ -z "$ntfy" ] || [[ $ntfy == https://* && ${ntfy#https://} =~ $ntfy_re ]] \
    || fail "FACTORY_NTFY_SERVER '$ntfy' is not https://<host>"
  [ -n "$ntfy" ] || echo "create.sh: WARNING: FACTORY_NTFY_SERVER is not set: this VM sends no phone notification" >&2
  provision=${template%/*}/provision.sh
  sed -e "s|^ROLE=dispatcher\$|ROLE=autopilot|" -e "s|^NTFY_SERVER=\$|NTFY_SERVER=$ntfy|" "$here/provision.sh" > "$provision"
  [ "$(grep -c '^ROLE=autopilot$' "$provision")" = 1 ] && [ "$(grep -cxF "NTFY_SERVER=$ntfy" "$provision")" = 1 ] \
    || fail "the role was not written into the copy of provision.sh"
fi
sed "s|@PROVISION_SH@|$provision|" "$here/factory-build.yaml" > "$template"
if grep -q '@PROVISION_SH@' "$template"; then fail "the template's placeholder was not filled"; fi
created=true
limactl create --tty=false --name="$NAME" "$template"
limactl start --tty=false "$NAME"

# The EXIT trap deletes the VM: every failure below leaves `ready` false.
isolation_fail() { echo "create.sh: $*" >&2; exit 1; }
# Each check fails closed: a command that cannot answer deletes the VM like a check that finds something (review
# round 2 of #0-238: a failed `limactl list` or `limactl shell` used to stop the script and leave the VM running).
mounts=$(limactl list "$NAME" --format '{{json .Config.Mounts}}') || isolation_fail "cannot read the VM's mounts"
[ "$mounts" = "[]" ] || [ "$mounts" = "null" ] \
  || isolation_fail "Lima mounts host directories into the VM ($mounts): check ~/.lima/_config/default.yaml and override.yaml"
agent=$(limactl list "$NAME" --format '{{.Config.SSH.ForwardAgent}}') || isolation_fail "cannot read the VM's agent forwarding"
[ "$agent" = "false" ] || isolation_fail "Lima forwards the SSH agent (forwardAgent=$agent)"
# Every port rule must be an `ignore` one: a rule merged in ahead of the template's (override.yaml) would forward.
forwarding=$(limactl list "$NAME" --format '{{range .Config.PortForwards}}{{if not .Ignore}}{{.GuestPortRange}} {{end}}{{end}}') \
  || isolation_fail "cannot read the VM's port forwards"
[ -z "$forwarding" ] || isolation_fail "Lima forwards VM ports to the Mac (guest ports $forwarding): check ~/.lima/_config/override.yaml"
# The other keys ~/.lima/_config/ could merge in that widen what the VM reaches or receives (review round 3):
# a network (vzNAT, bridged: the VM on the LAN), X11 forwarding, the Mac's proxy variables.
extra=$(limactl list "$NAME" --format 'networks={{json .Config.Networks}} x11={{.Config.SSH.ForwardX11}} proxy={{.Config.PropagateProxyEnv}}') \
  || isolation_fail "cannot read the VM's networks and forwarding"
case "$extra" in
  "networks=[] x11=false proxy=false" | "networks=null x11=false proxy=false") ;;
  *) isolation_fail "Lima adds a network, X11 forwarding or proxy variables ($extra): check ~/.lima/_config/" ;;
esac
# The Mac's loopback closed by Lima itself (backlog #0-116, ADR-0079), under FACTORY-EGRESS: what still holds should code
# become root in the VM, which could then remove the chain.
loopback=$(limactl list "$NAME" --format '{{json .Config.NetworkOpts.HostLoopback}}') || isolation_fail "cannot read the VM's hostLoopback"
[ "$loopback" = false ] || isolation_fail "the VM may reach the Mac's loopback (networkOpts.hostLoopback=$loopback): check ~/.lima/_config/"
# And what could copy files out of the VM onto the Mac (copyToHost), attach a disk, or run another script or probe
# than provision.sh (review round 4).
more=$(limactl list "$NAME" --format 'copy={{len .Config.CopyToHost}} disks={{len .Config.AdditionalDisks}} provision={{len .Config.Provision}} probes={{len .Config.Probes}}') \
  || isolation_fail "cannot read the VM's copies, disks, provisions and probes"
[ "$more" = "copy=0 disks=0 provision=1 probes=0" ] \
  || isolation_fail "Lima adds a copy to the Mac, a disk, a provision or a probe ($more): check ~/.lima/_config/"
# findmnt exits 1 when it finds nothing; any other status (the shell failed) is no answer.
rc=0
host_fs=$(limactl shell "$NAME" findmnt -rn -o TARGET,FSTYPE -t virtiofs,9p,fuse.sshfs,sshfs) || rc=$?
case $rc in
  0) isolation_fail "the guest has host file systems mounted: $host_fs" ;;
  1) ;;
  *) isolation_fail "cannot list the guest's file systems (exit $rc)" ;;
esac
# shellcheck disable=SC2016 # expanded in the guest, not here
sock=$(limactl shell "$NAME" sh -c 'echo "${SSH_AUTH_SOCK:-}"') || isolation_fail "cannot read the guest's environment"
[ -z "$sock" ] || isolation_fail "the guest has an SSH agent socket ($sock)"

# Lima reports the VM started once its provisions ran; check that this one did, rather than trusting the order.
limactl shell "$NAME" cat /etc/factory-build-provisioned

# The boundary of ADR-0057, each check failing closed as the ones above.
boundary_fail() { echo "create.sh: the build VM's boundary does not hold: $*" >&2; exit 1; }
vm() { limactl shell "$NAME" "$@"; }
# check_slice_limits <uid> <limits> <mem kB>: every key of the drop-in's [Slice] section that provision.sh's
# factory_slice_limits gave (<limits>), each as systemd reports it for user-<uid>.slice: a size in kB as bytes, anything
# else (MemoryHigh's infinity, TasksMax) as written. No key or value of its own here (review round 1, FAC-A01).
# `vm` is limactl shell, which is ssh: it reads stdin, so inside this loop it would drain the rest of <limits> and the
# loop would stop after the first key (review round 1 of #0-315's MemoryHigh fix). Each call gets /dev/null, and the
# keys checked are counted against the keys given, so a loop cut short for any reason fails rather than passes.
# A function of its own, at the top level and closed by a line that is `}`, so that test-factory-slice-limits.sh reads
# it from this file and runs it against a stub `vm` that reads its stdin, as ssh does (backlog #0-319).
check_slice_limits() {
  local uid=$1 limits=$2 mem=$3 given checked key value want got
  given=$(grep -c '^[A-Za-z][A-Za-z]*=' <<<"$limits")
  checked=0
  while IFS='=' read -r key value; do
    case $key in '[Slice]' | '') continue ;; esac
    case $value in *[0-9]K) want=$(( ${value%K} * 1024 )) ;; *) want=$value ;; esac
    got=$(vm systemctl show "user-$uid.slice" -p "$key" --value </dev/null) || boundary_fail "cannot read $key of user-$uid.slice"
    [ "$got" = "$want" ] || boundary_fail "user-$uid.slice has $key=$got, not $want as provision.sh derives from $mem kB"
    checked=$((checked + 1))
  done <<<"$limits"
  [ "$given" -gt 0 ] && [ "$checked" = "$given" ] \
    || boundary_fail "checked $checked of the $given limits of user-$uid.slice that provision.sh derives"
}
# check_boundary <when>: everything the boundary rests on, as the VM is now.
check_boundary() {
  uid=$(vm id -u factory) || boundary_fail "no user factory"
  [ "$uid" -ge 1000 ] || boundary_fail "factory's uid $uid is below 1000, outside the filtered range"
  # Commands as factory without its login shell (`sudo -iu` would run ~/.profile, which code a test can rewrite on a VM
  # agents have used, and make a check pass falsely: review round 4 of #0-116); curl -q skips ~/.curlrc, and DOCKER_HOST
  # names factory's daemon over any context in ~/.docker. By the daemon's own socket, not the /run/docker.sock link the
  # dispatcher uses (the rollback scripts did until #0-313), on purpose: these checks judge the daemon itself, and the link is checked
  # apart (the feature's mount of /var/run/docker.sock below, and the daemon dispatcher's docker reaches).
  as_factory=(sudo -u factory -H env "DOCKER_HOST=unix:///run/user/$uid/docker.sock")
  [ "$(vm systemctl is-enabled docker.service 2>/dev/null || true)" = masked ] || boundary_fail "the rootful docker.service is not masked"
  # Each read answers first, then is judged: a `limactl shell` or `sudo` that fails is no pass (review round 1 of #0-116).
  groups=$(vm id -nG factory) || boundary_fail "cannot read factory's groups"
  if [[ " $groups " == *" docker "* ]]; then boundary_fail "factory is in the docker group"; fi
  [ "$(vm sysctl -n net.ipv4.ip_forward)" = 0 ] || boundary_fail "the VM forwards IPv4: packets it forwards carry no owner the chain can match"
  # Nothing of the rootful daemon that ran once at install: its chains and docker0 (review round 3 of #0-116).
  leftovers=$(vm sh -c 'sudo iptables-save | grep -c -e DOCKER -e docker0; ip -o link show docker0 2>/dev/null | wc -l') \
    || boundary_fail "cannot read the VM's iptables and links"
  [ "$(tr -d ' \n' <<<"$leftovers")" = 00 ] || boundary_fail "the rootful Docker daemon left chains or docker0 behind ($leftovers)"
  # The loopback rule lets factory reach the VM's own address on the ephemeral ports, meant for Docker's published
  # ports: no other process may listen there (review round 3 of #0-116). Listeners on loopback addresses are outside
  # that rule; any other one in the range must be factory's.
  range=$(vm cat /proc/sys/net/ipv4/ip_local_port_range) || boundary_fail "cannot read the ephemeral port range"
  listeners=$(vm sudo ss -H -ltne) || boundary_fail "cannot list the VM's listeners"
  strangers=$(awk -v lo="${range%%[[:space:]]*}" -v hi="${range##*[[:space:]]}" -v u="uid:$uid" '
    { addr = $4; port = addr; sub(/.*:/, "", port); sub(/:[0-9]+$/, "", addr)
      if (addr ~ /^(127\.|\[::1\]|\[::ffff:127\.)/) next
      if (port + 0 < lo + 0 || port + 0 > hi + 0) next
      mine = 0; for (i = 5; i <= NF; i++) if ($i == u) mine = 1
      if (!mine) print $4 }' <<<"$listeners")
  [ -z "$strangers" ] || boundary_fail "a process other than factory listens on the ephemeral ports factory may reach: $strangers"
  sec=$(vm "${as_factory[@]}" docker info --format '{{.SecurityOptions}}') || boundary_fail "factory's Docker does not answer"
  [[ $sec == *name=rootless* ]] || boundary_fail "factory's Docker is not rootless ($sec)"
  gw=$(vm sh -c "ip -4 route show default | awk '{print \$3; exit}'") || boundary_fail "cannot read the VM's gateway"
  vm sudo iptables -C OUTPUT -m owner --uid-owner 1000-4294967294 -j FACTORY-EGRESS 2>/dev/null \
    || boundary_fail "the traffic of uids from 1000 up does not go through FACTORY-EGRESS"
  vm sudo ip6tables -C OUTPUT -m owner --uid-owner 1000-4294967294 -j REJECT 2>/dev/null \
    || boundary_fail "IPv6 is not rejected for uids from 1000 up"
  vm sudo iptables -C FACTORY-EGRESS -d "$gw" -j REJECT 2>/dev/null || boundary_fail "the gateway $gw is not rejected for factory"
  # Blocked means refused: the chain's REJECT answers at once, curl's exit 7. A timeout, a DNS failure or a failed shell
  # is no answer about the filter.
  # refused <what> <command…>: the command, run in the VM, must end in curl's exit 7.
  refused() {
    local what=$1 rc=0; shift
    vm "$@" || rc=$?
    case $rc in
      7) ;;
      0) boundary_fail "$what is reached" ;;
      *) boundary_fail "cannot tell whether $what is reached (curl or shell exit $rc)" ;;
    esac
  }
  refused "example.com, outside the allow-list, by factory" \
    "${as_factory[@]}" curl -q -s -m 10 -o /dev/null https://example.com
  # As a subordinate uid of factory's in the VM's own network namespace: reached example.com when only factory's own
  # uid was filtered (review round 2 of #0-116).
  refused "example.com by a subordinate uid of factory's" \
    "${as_factory[@]}" rootlesskit --net=host -- setpriv --reuid=1 --regid=1 --clear-groups curl -q -s -m 10 -o /dev/null https://example.com
  vm_ip=$(vm sh -c "ip -4 -o addr show \$(ip -4 route show default | awk '{print \$5; exit}') | awk '{print \$4; exit}' | cut -d/ -f1") \
    || boundary_fail "cannot read the VM's address"
  refused "the VM's sshd ($vm_ip:22) by factory" \
    "${as_factory[@]}" curl -q -s -m 10 -o /dev/null "http://$vm_ip:22/"
  vm "${as_factory[@]}" curl -q -s -m 10 -o /dev/null https://api.github.com/zen || boundary_fail "factory cannot reach api.github.com: the allow-list is not loaded"
  # The resolver (backlog #0-247): every DNS query of a filtered uid goes to it, and it adds what it answers for a
  # listed name to factory-dns. Checked where a test meets it, from a container: a static set failed the first
  # autopilot run's image pulls, which a check from the VM's own shell, right after the set was loaded, did not show.
  [ "$(vm systemctl is-active factory-dns.service 2>/dev/null || true)" = active ] || boundary_fail "factory's resolver (factory-dns.service) is not active"
  vm sudo iptables -t nat -C OUTPUT -m owner --uid-owner 1000-4294967294 -j FACTORY-DNS 2>/dev/null \
    || boundary_fail "the DNS of uids from 1000 up is not sent to the resolver (nat OUTPUT -> FACTORY-DNS)"
  vm sudo iptables -C FACTORY-EGRESS -m set --match-set factory-dns dst -j ACCEPT 2>/dev/null \
    || boundary_fail "FACTORY-EGRESS does not take the resolver's set factory-dns"
  # Every check pulls its image again: the pull is what goes through the registry and its CDN, which a cached image
  # never shows (backlog #0-247).
  vm "${as_factory[@]}" docker rmi -f alpine >/dev/null 2>&1 || true
  # shellcheck disable=SC2016 # the awk program runs in the container's shell, not here
  answered=$(vm "${as_factory[@]}" docker run --rm alpine sh -c 'nslookup -type=a registry-1.docker.io 2>/dev/null | awk "/^Address: /{print \$2}"' | grep -E '^[0-9.]+$' | head -1) \
    || boundary_fail "a container cannot resolve registry-1.docker.io through the resolver"
  vm sudo ipset test factory-dns "$answered" 2>/dev/null || boundary_fail "the resolver's answer $answered for registry-1.docker.io is not in factory-dns"
  # Outside the list: resolved (the resolver answers every name), never reached. slirp4netns does not pass the REJECT
  # back to the container, so the attempt ends by its own timeout, not curl's exit 7.
  if vm "${as_factory[@]}" docker run --rm alpine wget -q -T 8 -O /dev/null https://example.com 2>/dev/null; then
    boundary_fail "a container reaches example.com, outside the allow-list"
  fi
  # ... and its address does not enter the resolver's set; a query to an outside server (8.8.8.8) is answered by the
  # resolver all the same (its answer lands in the set); the resolver answers no one outside the VM, never runs as
  # root, and the private networks are rejected before either set (review round 1 of #0-247).
  # shellcheck disable=SC2016 # the awk programs run in the container's shell, not here
  outside=$(vm "${as_factory[@]}" docker run --rm alpine sh -c 'nslookup -type=a example.com 2>/dev/null | awk "/^Address: /{print \$2}"' | grep -E '^[0-9.]+$' | head -1) \
    || boundary_fail "a container cannot resolve example.com through the resolver (it answers every name)"
  if vm sudo ipset test factory-dns "$outside" 2>/dev/null; then boundary_fail "example.com's address $outside is in factory-dns"; fi
  # shellcheck disable=SC2016 # as above
  via=$(vm "${as_factory[@]}" docker run --rm alpine sh -c 'nslookup -type=a registry-1.docker.io 8.8.8.8 2>/dev/null | awk "/^Address: /{print \$2}"' | grep -E '^[0-9.]+$' | head -1) \
    || boundary_fail "a container's query to 8.8.8.8 is not answered: it is not sent to the resolver"
  vm sudo ipset test factory-dns "$via" 2>/dev/null || boundary_fail "the answer $via to a query to 8.8.8.8 is not in factory-dns: it did not come from the resolver"
  for p in udp tcp; do
    vm sudo iptables -C INPUT ! -i lo -p "$p" --dport 5300 -j DROP 2>/dev/null || boundary_fail "the resolver answers $p queries from outside the VM"
  done
  # shellcheck disable=SC2016 # expanded in the VM's shell, not here
  [ "$(vm sh -c 'ps -o user= -p "$(systemctl show -p MainPID --value factory-dns.service)"' | tr -d ' ')" = dnsmasq ] \
    || boundary_fail "the resolver does not run as the user dnsmasq"
  for n in 0.0.0.0/8 10.0.0.0/8 100.64.0.0/10 127.0.0.0/8 172.16.0.0/12 192.168.0.0/16 198.18.0.0/15 224.0.0.0/4 240.0.0.0/4; do
    vm sudo iptables -C FACTORY-EGRESS -d "$n" -j REJECT 2>/dev/null || boundary_fail "the network $n is not rejected for factory"
  done
  # And the resolver's own refusals, read from the configuration it runs with (review round 2 of #0-247).
  conf=$(vm cat /run/factory-dns/dnsmasq.conf) || boundary_fail "cannot read the resolver's configuration"
  grep -qx stop-dns-rebind <<<"$conf" || boundary_fail "the resolver does not refuse private answers (stop-dns-rebind)"
  grep -qx 'max-cache-ttl=300' <<<"$conf" || boundary_fail "the resolver caches answers longer than 300 s (max-cache-ttl)"
  # The devcontainer's docker-outside-of-docker feature mounts /var/run/docker.sock: the rootless daemon must see it,
  # in its own mount namespace, which it builds when it starts (a link made later is missing to it).
  vm "${as_factory[@]}" docker run --rm -v /var/run/docker.sock:/s alpine test -S /s \
    || boundary_fail "factory's Docker cannot mount /var/run/docker.sock"
  # A container on the host's network: the VM's in name only under rootless Docker, and the way around the
  # devcontainer's own firewall that #0-116 is about. The reached host first, from the same place, so that a probe that
  # cannot run is no pass.
  # shellcheck disable=SC2016 # the loop runs in the container's shell, not here
  hostnet=$(vm "${as_factory[@]}" docker run --rm --network host alpine sh -c 'for u in https://api.github.com/zen https://example.com; do
      if wget -T 8 -S -O /dev/null "$u" 2>&1 | grep -q "HTTP/"; then echo "$u reached"; else echo "$u refused"; fi; done' </dev/null) \
    || boundary_fail "cannot run a --network host container on factory's daemon"
  grep -qx 'https://api.github.com/zen reached' <<<"$hostnet" \
    || boundary_fail "a --network host container does not reach api.github.com: its probe of example.com would prove nothing"
  grep -qx 'https://example.com refused' <<<"$hostnet" || boundary_fail "a --network host container reaches example.com"
  # Read whole, then judged: `| head -1` under pipefail could fail on SIGPIPE (#0-390) and delete a good VM.
  role_conf=$(vm cat /etc/factory-role.conf </dev/null) || boundary_fail "cannot read /etc/factory-role.conf"
  [ "${role_conf%%$'\n'*}" = "ROLE=$ROLE" ] || boundary_fail "the VM's role is not $ROLE"
  # The filter picks its lists by that file, so it is root's alone; factory's home keeps the VM's other users from the
  # hour token in it (push-token.sh).
  rolef=$(vm sudo stat -c '%U:%G %a %F' /etc/factory-role.conf </dev/null) || boundary_fail "no /etc/factory-role.conf"
  [ "$rolef" = "root:root 644 regular file" ] || boundary_fail "/etc/factory-role.conf is $rolef, not root:root 644 regular file"
  home=$(vm sudo stat -c '%U:%G %a %F' /home/factory </dev/null) || boundary_fail "no /home/factory"
  [ "$home" = "factory:factory 750 directory" ] || boundary_fail "/home/factory is $home, not factory:factory 750 directory"
  if [ "$ROLE" = dispatcher ]; then
  # The dispatcher's side of ADR-0062 (backlog #0-277 AC2), checked as the boundary is: from the started VM, each
  # read answered first and judged after (a command that fails gives empty output, which must never read as a pass:
  # review round 1 of #0-277's VM part, as round 3 of #0-272's second pull request).
  as_dispatcher=(sudo -u dispatcher -H)
  # What sudo grants, as root reads it: dispatcher exactly the two programs as factory, factory nothing. sudo -l lists
  # the rules of every file it reads, so a drop-in giving either user anything more (as root included) shows here.
  granted=$(vm sudo sudo -l -U dispatcher) || boundary_fail "cannot list dispatcher's sudo rules"
  grants=$(sed -n '/may run the following commands/,$p' <<<"$granted" | sed '1d; s/^[[:space:]]*//; /^$/d')
  [ "$grants" = "(factory) NOPASSWD: /usr/bin/docker, /usr/local/bin/devcontainer" ] \
    || boundary_fail "dispatcher's sudo rules are not exactly docker and devcontainer as factory: $grants"
  denied=$(vm sudo sudo -l -U factory) || boundary_fail "cannot list factory's sudo rules"
  grep -q 'is not allowed to run sudo' <<<"$denied" || boundary_fail "factory may run something through sudo: $denied"
  rule=$(vm sudo stat -c '%U:%G %a' /etc/sudoers.d/factory-dispatcher) || boundary_fail "no /etc/sudoers.d/factory-dispatcher"
  [ "$rule" = "root:root 440" ] || boundary_fail "/etc/sudoers.d/factory-dispatcher is $rule, not root:root 440"
  envf=$(vm sudo stat -c '%U:%G %a' /etc/factory-dispatcher.env) || boundary_fail "no /etc/factory-dispatcher.env"
  [ "$envf" = "root:root 644" ] || boundary_fail "/etc/factory-dispatcher.env is $envf, not root:root 644"
  # The rule at work: both programs run through it, with root's DOCKER_HOST and from /, and it refuses another program,
  # a caller's variable and another working directory.
  vm "${as_dispatcher[@]}" sudo -n -u factory /usr/bin/docker run --rm alpine true \
    || boundary_fail "dispatcher cannot run a container through factory's daemon by its sudo rule"
  dc=$(vm "${as_dispatcher[@]}" sudo -n -u factory /usr/local/bin/devcontainer --version) \
    || boundary_fail "dispatcher cannot run the devcontainer CLI by its sudo rule"
  [ -n "$dc" ] || boundary_fail "the devcontainer CLI run by dispatcher's sudo rule printed no version"
  host=$(vm "${as_dispatcher[@]}" sudo -n -u factory /usr/bin/docker context inspect --format '{{.Endpoints.docker.Host}}') \
    || boundary_fail "cannot read the daemon dispatcher's docker reaches"
  [ "$host" = "unix:///run/docker.sock" ] || boundary_fail "dispatcher's docker reaches $host, not unix:///run/docker.sock"
  if vm "${as_dispatcher[@]}" sudo -n -u factory /usr/bin/id >/dev/null 2>&1; then
    boundary_fail "dispatcher's sudo rule allows a program other than docker and devcontainer"
  fi
  if vm "${as_dispatcher[@]}" sudo -n --preserve-env=PATH -u factory /usr/bin/docker version >/dev/null 2>&1; then
    boundary_fail "dispatcher's sudo rule keeps a variable of its caller (--preserve-env was not refused)"
  fi
  if vm "${as_dispatcher[@]}" sudo -n -D /tmp -u factory /usr/bin/docker version >/dev/null 2>&1; then
    boundary_fail "dispatcher's sudo rule lets the caller choose the working directory (-D was not refused)"
  fi
  if vm sudo -u factory -H sh -c 'ls /home/dispatcher' >/dev/null 2>&1; then boundary_fail "factory reads dispatcher's home"; fi
  # The factory checkout: root's, at the pin, clean, and written by no one else (links aside: a link's own mode is
  # always 0777, and what it points to is judged as its own path).
  pin=$(sed -n 's/^FACTORY_COMMIT=\([0-9a-f]\{40\}\).*$/\1/p' "$here/provision.sh")
  [ "${#pin}" -eq 40 ] || boundary_fail "cannot read FACTORY_COMMIT from provision.sh"
  co=$(vm sudo stat -c '%U:%G %a' /opt/factory-checkout) || boundary_fail "no /opt/factory-checkout"
  [ "$co" = "root:root 755" ] || boundary_fail "/opt/factory-checkout is $co, not root:root 755"
  # Owners and modes first: root's git below reads the checkout's config, so it runs only on a tree nobody else wrote.
  writable=$(vm sudo find /opt/factory-checkout ! -type l \( -perm -g+w -o -perm -o+w -o ! -user root \) -print -quit) \
    || boundary_fail "cannot read /opt/factory-checkout's modes"
  [ -z "$writable" ] || boundary_fail "a file of /opt/factory-checkout is not root's or is writable by others: $writable"
  linked=$(vm sudo find /opt/factory-checkout -type l ! -user root -print -quit) || boundary_fail "cannot read /opt/factory-checkout's links"
  [ -z "$linked" ] || boundary_fail "a link of /opt/factory-checkout is not root's: $linked"
  head_now=$(vm sudo git -C /opt/factory-checkout rev-parse HEAD) || boundary_fail "cannot read the HEAD of /opt/factory-checkout"
  [ "$head_now" = "$pin" ] || boundary_fail "/opt/factory-checkout is at $head_now, not at FACTORY_COMMIT $pin"
  # The adapter's factoryVersion names the same commit (backlog #0-278 AC10): the tag the product says it runs is at the
  # pin the VM runs, read from the checkout's own tags (root's clone, made after the tag; a tag moved or deleted later is
  # refused by factory's ruleset `tags`). Two pins of one version, held equal here and by verify-pins.sh, until M3.6
  # (#0-307) makes the adapter's the one source.
  ver=$(jq -er '.factoryVersion | select(test("\\Av[0-9]+\\.[0-9]+\\.[0-9]+\\z"))' "$root/.factory/adapter.json") \
    || boundary_fail "cannot read factoryVersion from .factory/adapter.json"
  tagged=$(vm sudo git -C /opt/factory-checkout rev-parse --verify --quiet "refs/tags/$ver^{commit}") \
    || boundary_fail "factory's tag $ver is not in /opt/factory-checkout: create the tag on FACTORY_COMMIT first"
  [ "$tagged" = "$pin" ] || boundary_fail "factory's tag $ver is at $tagged, not at FACTORY_COMMIT $pin"
  tree_now=$(vm sudo git -C /opt/factory-checkout status --porcelain --ignored) \
    || boundary_fail "cannot read the status of /opt/factory-checkout"
  [ -z "$tree_now" ] || boundary_fail "/opt/factory-checkout is not clean: $tree_now"
  vm "${as_factory[@]}" docker run --rm -v /opt/factory-checkout:/opt/factory:ro alpine \
    sh -c 'test -f /opt/factory/dispatcher/bin/check-app.mjs && ! touch /opt/factory/.w 2>/dev/null' \
    || boundary_fail "factory's daemon cannot mount /opt/factory-checkout, or mounts it writable"
  # The dispatcher's clone of the product (FACTORY_REPO_DIR): dispatcher's, a bare clone of REPO_URL, with main.
  repo=$(vm sudo stat -c '%U %F' "$D_REPO") || boundary_fail "no $D_REPO"
  [ "$repo" = "dispatcher directory" ] || boundary_fail "$D_REPO is $repo, not dispatcher's directory"
  bare=$(vm "${as_dispatcher[@]}" /usr/bin/git --git-dir="$D_REPO" config --get core.bare) || boundary_fail "cannot read $D_REPO's core.bare"
  origin=$(vm "${as_dispatcher[@]}" /usr/bin/git --git-dir="$D_REPO" config --get remote.origin.url) || boundary_fail "cannot read $D_REPO's origin"
  [ "$bare" = true ] && [ "$origin" = "$REPO_URL" ] || boundary_fail "$D_REPO is not a bare clone of $REPO_URL ($bare, $origin)"
  vm "${as_dispatcher[@]}" /usr/bin/git --git-dir="$D_REPO" rev-parse --verify --quiet 'refs/heads/main^{commit}' >/dev/null \
    || boundary_fail "$D_REPO has no refs/heads/main"
  # The directories of ADR-0062 points 2 and 3, the helper image at its pin, the lock's flock.
  for want in "factory 700 /home/factory/tasks" "dispatcher 700 $D_STATE" \
              "dispatcher 700 /home/dispatcher/.config" "dispatcher 700 /home/dispatcher/.config/factory"; do
    got=$(vm sudo stat -c '%U %a %F' "${want##* }") || boundary_fail "no ${want##* }"
    [ "$got" = "${want% *} directory" ] || boundary_fail "${want##* } is $got, not ${want% *} directory"
  done
  helper=$(sed -n 's/^HELPER_IMAGE=\(.*\)$/\1/p' "$here/provision.sh")
  [ -n "$helper" ] || boundary_fail "cannot read HELPER_IMAGE from provision.sh"
  vm "${as_factory[@]}" docker image inspect "$helper" >/dev/null 2>&1 || boundary_fail "the helper image $helper is not on factory's daemon"
  vm test -x /usr/bin/flock || boundary_fail "/usr/bin/flock is missing"
  fi  # ROLE = dispatcher
  # What factory may use (backlog #0-315): the limits of its slice in effect, equal to what provision.sh derives from
  # this VM's memory (its factory_slice_limits, read from the file, so the two cannot disagree), from a drop-in root
  # owns, and the daemon inside that slice. Read from systemd, not from the drop-in: a later drop-in would override it.
  limits_fn=$(sed -n '/^factory_slice_limits() {/,/^}$/p' "$here/provision.sh")
  # Read as test-factory-slice-limits.sh reads it: defined once, its range ending at its closing line (review round 1).
  [ "$(grep -c '^factory_slice_limits() {' "$here/provision.sh")" = 1 ] && [ "$(tail -n 1 <<<"$limits_fn")" = "}" ] \
    || boundary_fail "cannot read factory_slice_limits from provision.sh (not defined once, or no closing line)"
  eval "$limits_fn"
  # shellcheck disable=SC2016 # the awk program runs in the VM
  mem=$(vm awk '$1 == "MemTotal:" { print $2 }' /proc/meminfo) || boundary_fail "cannot read the VM's MemTotal"
  limits=$(factory_slice_limits "$mem") || boundary_fail "provision.sh's limits refuse this VM's memory ($mem kB)"
  # The two values the closing message names; check_slice_limits compares every key with systemd's.
  max_kb=$(sed -n 's/^MemoryMax=\([0-9][0-9]*\)K$/\1/p' <<<"$limits")
  want_tasks=$(sed -n 's/^TasksMax=\([0-9][0-9]*\)$/\1/p' <<<"$limits")
  [ -n "$max_kb" ] && [ -n "$want_tasks" ] || boundary_fail "provision.sh's limits name no MemoryMax or TasksMax"
  check_slice_limits "$uid" "$limits" "$mem"
  for want in "root:root 755 /etc/systemd/system/user-$uid.slice.d" \
              "root:root 644 /etc/systemd/system/user-$uid.slice.d/50-factory-limits.conf"; do
    got=$(vm sudo stat -c '%U:%G %a' "${want##* }") || boundary_fail "no ${want##* }"
    [ "$got" = "${want% *}" ] || boundary_fail "${want##* } is $got, not ${want% *}"
  done
  cg=$(vm sudo systemctl --user -M factory@ show docker.service -p ControlGroup --value) \
    || boundary_fail "cannot read the cgroup of factory's docker.service"
  [[ $cg == "/user.slice/user-$uid.slice/"* ]] || boundary_fail "factory's daemon runs in $cg, outside user-$uid.slice and its limits"
  if [ "$ROLE" = autopilot ]; then
    # The autopilot's VM (backlog #0-116, ADR-0079): none of the dispatcher's parts, and Anthropic reached from a
    # container of factory's, where the owner's Claude Code runs (any HTTP status is reached, as below).
    if vm id dispatcher >/dev/null 2>&1 </dev/null; then boundary_fail "the autopilot's VM has a user dispatcher"; fi
    denied=$(vm sudo sudo -l -U factory </dev/null) || boundary_fail "cannot list factory's sudo rules"
    grep -q 'is not allowed to run sudo' <<<"$denied" || boundary_fail "factory may run something through sudo: $denied"
    vm "${as_factory[@]}" docker run --rm alpine sh -c \
      'wget -T 8 -S -O /dev/null https://api.anthropic.com/v1/messages 2>&1 | grep -q "HTTP/"' </dev/null \
      || boundary_fail "a container of factory's daemon does not reach api.anthropic.com: Claude Code could not run"
    echo "$NAME: boundary holds $1 (rootless Docker for factory, egress filtered, gateway $gw and the Mac's loopback closed; factory's slice limited to $(( max_kb / 1024 )) MiB and $want_tasks tasks; Anthropic open to factory's containers)"
    return 0
  fi
  # The dispatcher's proxy (backlog #0-313; ADR-0062 point 5 as amended): its configuration root's and as provision.sh
  # writes it, its dummy interface holding the address alone with no route leaving by it, the port closed to the VM's
  # network (AC5) and open to factory's containers on that address only; Anthropic's API reached by `dispatcher` and
  # by nothing of `factory`, from the VM or from a container (AC7).
  # The same form check-allowlists.sh reads them in: digits, dots and commas, a trailing `# comment` allowed.
  p_addr=$(sed -n 's/^PROXY_ADDR=\([0-9.,]*\)\( *#.*\)\{0,1\}$/\1/p' "$here/provision.sh" | head -1)
  p_ports=$(sed -n 's/^PROXY_PORTS=\([0-9.,]*\)\( *#.*\)\{0,1\}$/\1/p' "$here/provision.sh" | head -1)
  [ -n "$p_addr" ] && [ -n "$p_ports" ] || boundary_fail "cannot read PROXY_ADDR or PROXY_PORTS from provision.sh"
  conf=$(vm sudo stat -c '%U:%G %a %F' /etc/factory-proxy.conf) || boundary_fail "no /etc/factory-proxy.conf"
  [ "$conf" = "root:root 644 regular file" ] || boundary_fail "/etc/factory-proxy.conf is $conf, not root:root 644 regular file"
  [ "$(vm cat /etc/factory-proxy.conf)" = "$(printf 'ADDR=%s\nPORTS=%s' "$p_addr" "$p_ports")" ] \
    || boundary_fail "/etc/factory-proxy.conf does not hold ADDR=$p_addr and PORTS=$p_ports alone"
  addrs=$(vm ip -4 -o addr show dev factory-proxy0 </dev/null | awk '{print $4}') || boundary_fail "no interface factory-proxy0"
  [ "$addrs" = "$p_addr/32" ] || boundary_fail "factory-proxy0 holds ${addrs:-no address}, not $p_addr/32 alone"
  if vm ip -4 route show default </dev/null | grep -qw factory-proxy0; then boundary_fail "a default route leaves by factory-proxy0"; fi
  for port in ${p_ports//,/ }; do
    vm sudo iptables -C INPUT ! -i lo -p tcp --dport "$port" -j DROP 2>/dev/null </dev/null \
      || boundary_fail "the proxy's port $port is not closed to the VM's network (INPUT)"
    vm sudo iptables -C FACTORY-EGRESS -o lo -d "$p_addr/32" -p tcp --dport "$port" -j ACCEPT 2>/dev/null </dev/null \
      || boundary_fail "FACTORY-EGRESS does not let factory reach the proxy at $p_addr:$port"
  done
  d_uid=$(vm id -u dispatcher </dev/null) || boundary_fail "no user dispatcher"
  for dset in factory-dispatcher factory-dispatcher-dns; do
    vm sudo iptables -C FACTORY-EGRESS -m owner --uid-owner "$d_uid" -p tcp --dport 443 -m set --match-set "$dset" dst -j ACCEPT 2>/dev/null </dev/null \
      || boundary_fail "FACTORY-EGRESS does not let dispatcher alone reach its Anthropic set $dset"
  done
  # Reached: any HTTP status (405 to a GET on /v1/messages, measurement 2) means the connection was made.
  code=$(vm sudo -u dispatcher -H curl -q -s -o /dev/null -w '%{http_code}' --max-time 15 https://api.anthropic.com/v1/messages </dev/null || true)
  [[ $code =~ ^[1-5][0-9][0-9]$ ]] || boundary_fail "dispatcher does not reach api.anthropic.com (got '${code:-nothing}')"
  # Each negative probe after a positive one from the same place, api.github.com (allowed to every filtered uid): a
  # probe that cannot run at all (no curl, no network, a failed container) then fails here instead of passing as
  # "not reached" (review round 2, security).
  vm sudo -u factory -H curl -q -s -o /dev/null --max-time 10 https://api.github.com/zen </dev/null 2>/dev/null \
    || boundary_fail "factory does not reach api.github.com from the VM: its Anthropic probe would prove nothing"
  if vm sudo -u factory -H curl -q -s -o /dev/null --max-time 10 https://api.anthropic.com/v1/messages </dev/null 2>/dev/null; then
    boundary_fail "factory reaches api.anthropic.com from the VM"
  fi
  # From a container of factory's daemon, both probes in one container. Reached is any HTTP status, as for dispatcher
  # above: busybox wget exits non-zero on the 405 a GET on /v1/messages gets, so its exit code cannot tell a refused
  # connection from a reached API (review round 1, security); -S prints the status line only when an answer came.
  # shellcheck disable=SC2016 # the loop runs in the container's shell, not here
  probe=$(vm "${as_factory[@]}" docker run --rm alpine sh -c 'for u in https://api.github.com/zen https://api.anthropic.com/v1/messages; do
      if wget -T 8 -S -O /dev/null "$u" 2>&1 | grep -q "HTTP/"; then echo "$u reached"; else echo "$u refused"; fi; done' </dev/null) \
    || boundary_fail "cannot run the probe container on factory's daemon"
  grep -qx 'https://api.github.com/zen reached' <<<"$probe" \
    || boundary_fail "a container of factory's daemon does not reach api.github.com: its Anthropic probe would prove nothing"
  grep -qx 'https://api.anthropic.com/v1/messages refused' <<<"$probe" \
    || boundary_fail "a container of factory's daemon reaches api.anthropic.com"
  echo "factory-build: boundary holds $1 (rootless Docker for factory, egress filtered, gateway $gw rejected; dispatcher's sudo rule, checkout and directories as ADR-0062 says; factory's slice limited to $(( max_kb / 1024 )) MiB and $want_tasks tasks; the proxy at $p_addr:$p_ports, Anthropic for dispatcher alone)"
}
check_boundary "after creation"
# Once more after a reboot: provision.sh runs again, late in the boot, after factory's session and its daemon have
# started; what holds only on a fresh VM fails here (the socket link did, in review round 1 of #0-116).
limactl stop "$NAME" >/dev/null
limactl start --tty=false "$NAME" >/dev/null
marker=$(vm cat /etc/factory-build-provisioned) || boundary_fail "no provisioning marker after a reboot"
boot=$(vm cat /proc/sys/kernel/random/boot_id) || boundary_fail "cannot read the VM's boot id"
[[ $marker == *"boot $boot"* ]] || boundary_fail "provision.sh did not finish in the boot after the reboot"
check_boundary "after a reboot"

limactl shell "$NAME" sudo -u factory -H git clone --quiet "$REPO_URL" "$CLONE"
cloned=$(limactl shell "$NAME" sudo -u factory -H git -C "$CLONE" rev-parse HEAD)
echo "$NAME: cloned $cloned"
# The devcontainer's dev (uid and gid 1000, .devcontainer/Dockerfile) is start + 999 of factory's subordinate ranges,
# /etc/subuid for the uid and /etc/subgid for the gid.
dev_uid=$(vm sh -c "awk -F: '\$1==\"factory\" {print \$2 + 999}' /etc/subuid") || boundary_fail "cannot read factory's subordinate uids"
dev_gid=$(vm sh -c "awk -F: '\$1==\"factory\" {print \$2 + 999}' /etc/subgid") || boundary_fail "cannot read factory's subordinate gids"
[[ $dev_uid =~ ^[0-9]+$ && $dev_gid =~ ^[0-9]+$ ]] || boundary_fail "no subordinate range for factory"
# -h: a symbolic link in the clone is changed itself, never its target (the default of -R, said outright).
vm sudo chown -R -h "$dev_uid:$dev_gid" "$CLONE"
if [ "$ROLE" = dispatcher ]; then
# The fresh-VM marker (backlog #0-313 AC6, until #0-285): a VM made anew, provisioned and checked, has run nothing. The
# first dispatcher run that holds a token consumes it (in its own state, never removing the file) and every later run
# stops, so a skipped rebuild cannot expose a task's token to what an earlier task left. Written here and never by
# provision.sh (which runs again at every boot), as root, one line of 32 lowercase hex, root:root 0644; refused if
# a VM made anew already holds one.
vm sudo sh -c 'umask 022; [ ! -e /etc/factory-fresh-vm ] && od -An -tx1 -N16 /dev/urandom | tr -d " \n" > /etc/factory-fresh-vm.new && echo >> /etc/factory-fresh-vm.new && chown root:root /etc/factory-fresh-vm.new && chmod 0644 /etc/factory-fresh-vm.new && mv /etc/factory-fresh-vm.new /etc/factory-fresh-vm' </dev/null \
  || boundary_fail "cannot write /etc/factory-fresh-vm (or a VM made anew already holds one)"
fresh=$(vm sudo stat -c '%U:%G %a' /etc/factory-fresh-vm </dev/null) || boundary_fail "no /etc/factory-fresh-vm"
[ "$fresh" = "root:root 644" ] || boundary_fail "/etc/factory-fresh-vm is $fresh, not root:root 644"
[[ $(vm cat /etc/factory-fresh-vm </dev/null) =~ ^[0-9a-f]{32}$ ]] || boundary_fail "/etc/factory-fresh-vm is not one line of 32 lowercase hex"
echo "factory-build: fresh-VM marker written (the first run that holds a token consumes it)"
fi  # ROLE = dispatcher
ready=true
# The VM's contents come from this checkout's provision.sh, its code from the default branch of REPO_URL: the two match
# only when this runs from an up-to-date main (review round 4). Not a failure: the VM is fine, the owner decides.
local_head=$(git -C "$root" rev-parse HEAD)
if [ -n "$(git -C "$root" status --porcelain -- scripts/factory-admin/build-vm .node-version)" ]; then
  echo "create.sh: WARNING: provisioned from uncommitted build-vm files of this checkout, cloned $cloned:" \
       "recreate from an up-to-date main once they are merged" >&2
elif [ "$local_head" != "$cloned" ]; then
  echo "create.sh: WARNING: provisioned from this checkout at $local_head, cloned $cloned:" \
       "recreate from an up-to-date main if provision.sh differs between them" >&2
fi
if [ "$ROLE" = autopilot ]; then
  echo "$NAME: ready; next, push-token.sh on the Mac and the logins, docs/ai-factory.md \"The autopilot's VM\""
else
  echo "factory-build: ready; next, the manual steps in docs/ai-factory.md \"Build VM\""
fi
