# ADR-0079: The autopilot runs in a Lima VM of its own, the build VM's in a second role

- **Status:** Accepted (2027-01-01, by the owner: the option and the risk named in "Consequences")
- **Amends:** ADR-0057 (Anthropic's hosts in the allow-list of one role; Lima closes the Mac's loopback in both) and
  ADR-0062 point 5 as amended by #0-313 (the old path runs in a VM again, another one than the dispatcher's)
- **Backlog:** #0-116
- **Date:** 2027-01-01
- **Author:** human (the owner chose the option after `/autopilot:research`); written by an interactive session
- **Reversible:** yes — `delete.sh autopilot` and the devcontainer on the Mac, which this does not change

## Context

The test gate needs Docker (Testcontainers). In the devcontainer on the Mac that is Docker Desktop's daemon, root over the
devcontainer itself: code an agent runs as a test can drop the container's firewall, mount what Docker Desktop shares,
use the SSH agent's socket and reach what listens on the Mac's `127.0.0.1`. So the autopilot runs only under the owner's
watch (`docs/ai-factory.md` Setup 1).

ADR-0056 and ADR-0057 closed this for a VM, and #0-313 then gave that VM to the dispatcher alone: its filter lets
Anthropic's hosts to `dispatcher`'s uid only, and the autopilot, whose Claude Code runs as `factory`, went back to the
Mac. The dispatcher's path waits (ADR-0066); the autopilot is what runs.

## Decision

1. **A second instance, `autopilot`, from the same files.** `create.sh autopilot` gives Lima a copy of `provision.sh` whose
   line `ROLE=dispatcher` reads `ROLE=autopilot`. Rootless Docker, `FACTORY-EGRESS`, the resolver, the slice's limits and
   `create.sh`'s checks are one code for both roles. The role leaves out the user `dispatcher`, its sudo rule, proxy,
   clones and helper image. The role stands in the root-owned `/etc/factory-role.conf`, which the filter reads.
2. **Its allow-list adds Anthropic's hosts and the owner's ntfy host**, for everything `factory` sends.
   `check-allowlists.sh` holds the first equal to `init-firewall.sh`'s; the second comes from `FACTORY_NTFY_SERVER` when
   the VM is made, and is refused unless it is `https://<host>`.
3. **Lima closes the Mac's loopback in both roles** (`networkOpts.hostLoopback: false`, Lima 2.3 or newer, its value read
   back from the started VM's configuration, not probed): the filter is the VM's root's, so this is what holds should code become root there.
4. **The app's key stays on the Mac.** `push-token.sh`, beside `dev-token.mjs --watch`, sends the hour token and the ntfy
   topic by stdin and writes them as `factory` into the directory `devcontainer.json` mounts already; a file gone from
   the Mac, or a stop, removes them. Mode 0644 in `factory`'s home (0750): under rootless Docker the container's `dev`
   is another uid than the file's owner.
5. **Claude Code is logged in inside the VM**, by the owner, on the owner's subscription; the login is a Docker volume there.
6. **The VM is made anew** once a week and after any run that looks wrong.
7. **`.devcontainer/Dockerfile` uses nothing of BuildKit alone.** The VM's Docker builds with the classic builder.

## Measured (2027-01-01, Lima 2.3.0, the owner's Mac)

- From a container of `factory`'s daemon, `--privileged`, on the bridge and with `--network host`: ports the Mac answers on
  (8082, 5432, 5000) refused at its LAN address, at the gateway and at `host.lima.internal`; GitHub reached from the same
  containers; the VM's own login user, which the filter does not bind, reached the same LAN port.
- `iptables -F` from a privileged container with the VM's root mounted: permission denied, the VM's rules unchanged;
  `/etc/shadow` refused. A write to `/etc` lands in the rootless daemon's own tmpfs over it, not in the VM's.
- The devcontainer's firewall dropped through Docker, as a test could: `example.com` and the Mac stay refused.
- `./mvnw -q verify -pl oncall-service -am` in the devcontainer: passed, 9 test classes, the PostgreSQL ones among them.
- A renewed token read in the running container within seconds; none there after the stop (a dummy, not the app's).
- Lima's own closing of the Mac's loopback, without the filter: from the VM's login user, which the filter does not bind,
  a listener on the Mac's `127.0.0.1` refused at `host.lima.internal`; the same user reached `example.com`, and the Mac
  itself reached the listener.

## Alternatives considered

- **No Docker for the autopilot, or a filtering Docker API proxy** (#0-116's A and B): rejected in ADR-0057 for reasons
  that stand: failures of repositories, migrations and Kafka found only in CI; a security component of our own.
- **Docker Sandboxes:** a microVM with its own Docker, whose proxy keeps Claude's login on the host, which is more than
  this gives. Its documentation did not say how Testcontainers, a token renewed each hour or its licence fare (read
  2027-01-01). To be looked at again for the gap below.
- **The dispatcher's VM for both:** Anthropic open to `factory` there would undo #0-313's AC7.
- **The Mac's token directory mounted into the VM:** simpler than `push-token.sh`, but the VM would mount a directory of the
  Mac, which ADR-0056 rules out and `create.sh` refuses.
- **Tests under another user with a Docker of its own:** the direct answer to the gap below, and a change of the gate, the
  hooks and the clone's ownership; left for phase 3.

## Consequences

- **Open, accepted by the owner for as long as the owner merges every pull request:** code a test runs is `factory` in the
  VM, so it reads the hour token and Claude Code's login, and can send them out through what must stay open:
  GitHub, Anthropic's API (with a key of the sender's own), the owner's ntfy server (on a public one, any topic), the
  image registries (a push with the sender's own credentials) and DNS among others. So closing hosts does not close
  this: it is closed when code a test runs cannot read the token or the login.
  The token dies within the hour and reaches one repository's `factory/**`; the login does not. **No auto-merge (phase 3)
  before this is closed.**
- The same code reads the ntfy topic, which does not expire: on a public server whoever knows it reads the owner's
  notifications and can send false ones. As on the Mac; a new topic after a run that looks wrong.
- The autopilot works while the Mac is on, awake and holds the two scripts of point 4 running.
- The allow-list lets names with their subdomains through, so another tenant of an allowed host is reachable (ADR-0057).
- A change of `provision.sh` is a change of both VMs: a part of one role only stands inside a test of `ROLE`.
- The devcontainer on the Mac stays usable, with its rules, until a real item has gone through the VM (#0-116 AC5).
