# AI factory: runbook

How the autopilot works through `BACKLOG.md` unattended, what the owner does, and how to set it up.
The map of files and who may write them is in `.ai/README.md`; this document is the operating manual.

## In one picture

```
next-item.sh (code: ready follow-up → ready High bug → approved queue .ai/plan/queue.md, strictly in order, passing over the owner's human-only rows → priority) → picker
  (checks the item, names the branch's slug; its prefix is the item's Type, from next-item.sh)
  → start-item.sh (code: the branch from the base commit, .ai/work/<item> from the template, the status, one commit)
    (on resume: resume-item.sh switches to the owner's branch before the picker, which only reads)
  → architect (plan, predicted modules, the rules the implementer must have in front of it)
  → implementer (Opus; implementer-light on Sonnet for Complexity: low)
  → self-check: rule files the diff calls for, from which the plan listed no rule → implementer reads and checks them
  → path gate (plugins/autopilot/scripts/changed-paths.sh), before every build (#0-362)     human-owned path, applied migration, POM supply chain,
                                                                                 build config, deleted/disabled tests, ready flag,
                                                                                 CLAUDE.md outside its blocks → BLOCKED
  → test gate (plugins/autopilot/scripts/run-tests.sh: ./mvnw verify of HEAD, clean tree)  fixable → implementer (≤2) → path gate again · env failure → BLOCKED
       pass → artifact .ai/runs/<item>/gate-r<round>-<attempt>.json (HEAD, tests and JaCoCo per module, dependency:tree)
       for the reviewers and the acceptance reviewer; an unreadable report → BLOCKED (#0-160)
  → review panel, in parallel: general · architecture · security · performance · docs (+ migration, k8s when touched)
       invalid verdict → BLOCKED (fail closed) · NEEDS_HUMAN → BLOCKED · upheld dispute → BLOCKED
       every verdict holds all its lists and its round, or the reviewer is asked to correct it (#0-385)
       blocking → implementer → path gate → test gate → the reviewers that blocked + security + general, on the delta;
       migration or k8s, when a fix brings it in, joins once and judges the whole change (#0-362)
       (≤3 rounds) · same findings again → BLOCKED
  → verifier (when the panel approves and left claims unverified; #0-160, ADR-0037)
       gets only the claims, the commit and the gate's artifact, never the diff · reads only the gate's files ·
       WebFetch only https under OSV, GitHub advisories, Maven Central, Tomcat/Spring security pages, no query
       refuted → a blocking finding, back to the implementer (last round → BLOCKED) · unverifiable → the run goes
       on and ships a ready PR labelled `needs-decision`, the claims on top, never auto-merged (#0-367) ·
       no claim answered at all → BLOCKED, the verifier is broken (#0-370) · every verdict in the PR
  → claim-settling round (once per item, when the verifier left claims unsettled; outside the ≤3 rounds; #0-415)
       implementer (settle-claims) adds only a test per claim, or a reason → path gate → test gate → the dimensions
       that raised the claims + security + general, shown the claims, on the delta, round-3 rules → verifier
       settled only with a test named for its id and every raising dimension dropping it, none adding a claim ·
       anything else (a non-test path, red gate, blocking finding, no answer) → the branch is taken back
       (rewind-branch.sh, next gate --clean), claims ship as before · refuted → BLOCKED · owner's path → needs-human
  → acceptance-reviewer        REJECT → one fix → path gate → tests → one delta round → acceptance again · NEEDS_HUMAN → BLOCKED (risk-high: shipped labelled `needs-decision`, the question on top, #0-227)
  → shipper (outside the loop) PR with the full review record · item moved to BACKLOG-DONE.md · auto-merge only outside shadow mode
  → CI + Factory guards + CODEOWNERS on the PR · Main guard: red main → autopilot-stop issue
```

Every arrow is code in `plugins/autopilot/workflows/backlog-autopilot.js`; agents do the work, the script decides.
That code is tested without a model (backlog #0-163): `plugins/autopilot/tests/test-autopilot-workflow.mjs`, in
`profitbuild/factory`'s CI (backlog #0-393), runs its helpers and whole runs against a fake `agent()` that answers each agent and factory script as a
scenario says, so a branch that stops fail-closed today cannot start letting an item through unnoticed.
An exception of that code itself (a field read off an answer, a helper's error) ends the run as a stop does
(backlog #0-213), by what the run holds:
- **the lock:** BLOCKED, notified as `blocked`. The item is recorded with its stage, with a draft PR once its branch is
  recorded; with no item, the lock is released and the tree goes back to `main`.
- **no lock** (before the preflight took it, or after the item's end was recorded): nothing is released, since the
  lock may be another run's; the run ends FAILED, notified as `stopped error`.

`/autopilot:audit` and `/autopilot:docs-audit` end FAILED with the reason, and an outcome names in `noAnswer` each agent that ended
without its answer, with why.
A BLOCKED item becomes a draft PR labelled `blocked`, which is also the lock that keeps the picker away
from it.

## Phases

| Phase | What | Done when |
|---|---|---|
| 0 | Prepare items: `/autopilot:ready #0-N` per item (the decided approach, numbered acceptance criteria, risk, complexity, `ready`) | ~10 items `ready` on `main` |
| 1 | Use the panel by hand: `/autopilot:review` (same agents and rules as the autopilot; it runs the same test gate on the working tree first) | you trust its findings on your own changes |
| 1b | Plan the order: `/autopilot:plan-backlog` proposes `.ai/plan/queue.md` (order, Touches, why); you edit and merge it | a queue you agree with is on `main` |
| 2 | **Shadow mode** (default): `/autopilot:backlog-autopilot` opens PRs, never merges; you merge, and label the bot's PRs from your own account (#0-126) (`human:agree`, `human:fp-<dim>`, `human:missed-<dim>`; optionally `human:introduced-<stage>`) | ~10 PRs, and you agreed with the merge decision in ≥ 9 |
| 3 | Auto-merge, after #0-116 (code an agent runs must not be able to drop the devcontainer's firewall) and the decision on which paths need the owner's review (#0-153: `.dockerignore`, `.ai/context/`, `.ai/decisions/`); #0-113's rulesets and the autopilot's app (#0-330) are in place: set `allow_auto_merge` to `true` in `.github/repository-settings/repository.json`, set `required_approving_review_count` to 0 in `rulesets/main.json`, and remove the shadow-mode `*` line of `.github/CODEOWNERS` (#0-153 decides which paths stay owned; a PR touching none then merges on green checks), and `apply` them (Setup step 3), after checking that the autopilot's app still holds no Workflows permission (`.github/repository-settings/apps/profitbuild-autopilot.json`, which `repository-settings.rb check` compares with GitHub: with it, the app could push a workflow whose token reports a required check, ADR-0034), in the plugin's `plugins/autopilot/settings/core.json` remove `Bash(gh pr merge *)` from `deny` (keep the `--admin` deny) and add `Bash(gh pr merge * --merge --auto)` to `allow` (a merge commit, never a squash, which would drop each commit's `Why:` and trailers: backlog #0-396), then run `plugins/autopilot/bin/autopilot-settings`; run with `{"shadow": false}` | — |
| 4 | Audits every 10 items (the preflight stops with "audit due"): `/autopilot:audit` runs both targets — `reviewers` (one analyst per dimension) and `pipeline` (backlog #0-121: every case traced from the stage that introduced it to the one that detected it, with why each stage between let it through) — one report each | acceptance of recommendations stays in 40–80% |
| 5 | Later: cloud runs; a stage of the pipeline audit gets its own analyst only when the data shows it produces most of the cases. Never: two items at once (#0-114, decided against) | — |

**Migration (ADR-0055, 2026-11-13).** Phase 3 as written above, auto-merge from today's devcontainer, is not taken:
the factory moves stage by stage to three zones (the owner's Mac, a build VM where only the dispatcher holds a
credential, a review VM), a GitHub Issues queue and a merge by the ruleset alone, with the owner's approval left on the
high-risk lane and a sample after merge. Each stage gets its backlog item when its turn comes; until then this runbook
describes the factory as it runs. Hook hardening that a stage removes is frozen (stage 0: the items marked
`Blocked — superseded by migration stage N`). Which open items belong to which stage, and the work of a stage that
has no item yet: `.ai/context/migration.md`.

## Setup (once)

1. **Devcontainer** (`.devcontainer/`). Docker Desktop: give the VM 16–20 GB (the build VM below runs with 12 GiB, a
   choice ADR-0056 explains). The container can reach the host's Docker (Testcontainers needs it), and whoever
   controls Docker has, on Docker Desktop, about what Docker on your Mac has: every directory Docker Desktop shares, every
   named volume (the Claude Code logins, `factory`'s clone), every image and running container, and the Mac's SSH agent
   (`/run/host-services/ssh-auth.sock`, which file sharing does not limit). Only the VM of #0-116 takes that away; until
   then, narrow it and run the autopilot under your eye: one run you start and watch, never a continuous one left
   alone.
   - **File sharing** is one list for every container: in *Settings → Resources → File sharing*, remove every entry,
     the defaults `/Users`, `/Volumes`, `/private`, `/tmp` and `/var/folders` too, and add only the autopilot's clone,
     the two directories of the clone you work in that `make dev-up`'s compose mounts files from,
     `<clone>/docker` and `<clone>/k8s/base/infrastructure` (run `make dev-up` from that clone, not a worktree of it),
     `~/.local/state/profitbuild-autopilot` (the token, step 2) and `~/.local/state/profitbuild-factory-dev`
     (`factory`'s container's token), plus any other directory a container you started yourself mounts:
     `docker ps -q | xargs docker inspect --format '{{.Name}} {{range .Mounts}}{{if eq .Type "bind"}}{{.Source}} {{end}}{{end}}'`
     lists them (run it before the autopilot starts; skip `/var/run/docker.sock`, Docker Desktop's own, and read
     `/host_mnt/<path>` as `<path>`). Never your home directory, `~/.ssh`, `~/.config` (the apps' keys) or the clone
     of `factory` that runs `dev-token.mjs`. Applying the list restarts Docker, so not while another container is in
     use; check it with `make dev-up`, `devcontainer up` and the `docker inspect` above. Should Docker refuse a mount
     under the two directories, do not share the clone you work in whole (its `.git` would come into reach, and your
     next `git` there would run what was planted in it): wait for #0-116 instead.
   - **Before it:** from the root of the clone you work in,
     `find docker k8s/base/infrastructure -type f -print0 | sort -z | xargs -0 shasum -a 256 > ~/autopilot-before.txt`:
     every file of the two shared directories, hidden and ignored ones too (`git status` shows neither `docker/.env`
     nor a `.git` planted below `docker/`); the record goes outside the shared directories.
   - **While the autopilot runs:** the SSH agent empty (`ssh-add -D`; drop `AddKeysToAgent` from `~/.ssh/config`),
     `factory`'s `dev-token.mjs --watch` stopped (Ctrl-C revokes its token and deletes the file) and its container
     stopped, and no other product's autopilot running: each reaches what is shared for the others.
   - **After it, before anything of yours runs what it could have changed:**
     - the autopilot's clone is thrown away, not checked: the container writes it, and `git` there (even
       `git status`, through a `core.fsmonitor` planted in `.git/config`) or `devcontainer up` (its
       `.devcontainer/`) would run what was planted, on your Mac with your login. Stop its container, then from the
       parent directory, without entering it (a shell prompt that shows git's state runs `git` there), copy out
       `.ai/runs/` if you keep its logs, empty it and clone into the same directory, which stays:
       `find incident-platform-autopilot -mindepth 1 -delete && git clone https://github.com/profitbuild/incident-platform.git incident-platform-autopilot`
       (the clone's name as yours; `git clone` takes an empty directory). Never delete the directory itself: Docker
       Desktop's share stays on the deleted one, and the next container's `/workspace` is empty until Docker restarts
       (the first run on the app's token, 2026-12-20, #0-330). Its work is on GitHub, Claude Code's login in a volume;
     - in the clone you work in, from its root and before you enter either shared directory, open it in an IDE or
       run `make dev-up`: the same command as before the run, piped to `diff - ~/autopilot-before.txt` instead of
       written; it prints nothing when nothing changed, and a planted `docker/.git` would run at the first `git`
       inside `docker/`;
     - what lives in Docker itself (images, stopped containers, the named volumes: `factory`'s clone, the Claude Code
       logins, the Maven cache) none of this resets: only Docker Desktop's *Troubleshoot → Clean / Purge data* does, at
       the cost of those logins and the development database. Until #0-116, purge after a run, or accept that a
       later container of yours may start from something the run changed.

   Build the container from a clone of its own (e.g.
   `incident-platform-autopilot` next to your working one), never from the
   checkout you work in: the container mounts the folder it was built from, the autopilot switches branches there, and
   its preflight refuses a tree that is dirty or not on `main`, so a session of yours in the same folder would stop
   it, or be overwritten by it (2026-12-03, `.ai/context/migration/interim.md` phase 0). Claude Code's login lives in
   a named volume, so it follows the container from clone to clone; stop the old clone's container first, as both
   would share it.
   Without an IDE: `npm i -g @devcontainers/cli`, then `devcontainer up --workspace-folder .` and
   `devcontainer exec --workspace-folder . bash` (`.devcontainer/devcontainer-lock.json` pins the
   docker-outside-of-docker feature by digest). `devcontainer up` prints the container's environment; no
   secret is in it since backlog #0-336 (the ntfy topic is a file, step 5). Always enter with `devcontainer exec`: the container's
   main process runs as root, so a plain `docker exec` without `-u dev` lands as root; and an IDE's terminal there
   carries a way to the host's own git login (VS Code's askpass and IPC handle: `remoteEnv` blanks them, but VS Code's
   git extension may set them again in its terminals, #0-330), so start the autopilot's session from `devcontainer exec`, never from it. The firewall starts with the container and tests
   itself; `example.com` must be unreachable, and the start log ends with `Firewall up: … IPv6 closed`
   (or `not present`). If its setup fails, it blocks all traffic and says `FIREWALL SETUP FAILED`.
2. **Logins** (backlog #0-330, ADR-0034 amended): inside the container only `claude` (your subscription), kept in a
   named volume, so a rebuild keeps it. GitHub is reached with the hour token of the app `profitbuild-autopilot`
   (installed on this repository alone; `.github/repository-settings/apps/profitbuild-autopilot.json`), minted on the
   host and never stored in the container: keep its private key in `~/.config/profitbuild-autopilot/app.pem` (mode
   600), and from a clone of `profitbuild/factory` outside the shared directories (step 1) run
   `node dispatcher/bin/dev-token.mjs --app autopilot --watch` before the container starts and while it runs. It writes
   `~/.local/state/profitbuild-autopilot/token` (it refuses a directory that holds the key), checks every token's
   repository and permissions, and mints a new one 10 minutes before the last expires, looking at the clock at least
   every minute, so a Mac that slept renews within a minute of waking. `devcontainer.json` mounts that directory
   read-only at `/run/factory-token`, and git (a credential helper) and `gh` (a wrapper ahead of GitHub's) read the file
   at every call: nothing to log in to, nothing kept (`gh auth login` would be refused by the preflight, as is a
   personal token). When the host stops renewing, git and `gh` fail within the hour: a run stops at its next push or
   GitHub call (the item `blocked … ship`, or `ship-error` once its PR exists; the continuous session's wait
   `stopped wait-error`), never going on under another identity. A renewal revokes the token it replaces: a push that
   read the old one a moment before fails the same way (rare: once an hour, for a second). The app's bot, `profitbuild-autopilot[bot]`, is the commits' author and the PRs' opener; the commit
   identity, its credential helper and git's trust of `/workspace` come from `devcontainer.json` and the image:
   nothing to set by hand. git reads no `~/.gitconfig` in the container (`GIT_CONFIG_GLOBAL=/dev/null`), so a credential
   helper an IDE writes there never sees the token. At the switch from the bot's PAT, delete its old volume, which the
   container no longer mounts but code with Docker could (#0-116): `docker volume rm incident-platform-gh`; the PAT
   itself is revoked and the bot's Write removed since 2026-12-31 (#0-330 AC5). The app may push only branches under `factory/` (the ruleset `factory`), so every item's
   branch is `factory/<item>-<slug>` (`.factory/autopilot.json` `branchPrefixes`), and a branch of yours cannot be
   pushed from this container: ship your own work from the host. You work in the same container as the app's bot: a commit
   you make there is that bot's too. `.claude/settings.local.json` is personal: its allow rules would merge into the
   autopilot's `dontAsk` session, so the preflight refuses to start while it exists in the workspace (the
   container mounts the same directory). It is gitignored and never committed; keep it out of the workspace
   (rules you want on the host belong in `~/.claude/settings.json` there, which the container does not
   see).
3. **GitHub** (#0-113, ADR-0034): the app `profitbuild-autopilot` installed on this repository alone, with the
   permissions of its file in `.github/repository-settings/apps/` (#0-330; `check-factory-copies.rb` holds them equal
   to what `factory`'s `dev-token.mjs` asks for); one issue labelled `autopilot-stop`, opened and closed once: the
   preflight refuses while it sees none in any state, since an empty list could also mean a token that may not read
   issues (#0-330 AC4). The labels listed in
   #0-113 (created 2026-10-09), and `needs-decision` since #0-227 (`gh label create needs-decision --color D93F0B
   --description "autopilot: acceptance left a question"`: the preflight refuses until it exists). The rest is files in `.github/repository-settings/`, never set in the UI:
   the ruleset `main` (a PR with your approval of its last push: `.github/CODEOWNERS` names you for every path
   until phase 3, every CI job and
   "Factory guards" as required checks, no force-push or deletion), the repository settings
   (`delete_branch_on_merge` on, `allow_auto_merge` off until phase 3) and the admins (you alone). The
   ruleset's one bypass is the admin role, at merge only: you merge your own PRs, or a PR whose CI is red for
   an outside reason, with `! gh pr merge <n> --merge --admin --match-head-commit <sha>`, typed by you, with
   the head commit you read (the bypass also skips the review of the last push: without the SHA a commit the
   bot pushed onto your branch afterwards, #0-131, would merge unread). Claude Code sessions are denied the
   bypass, every write to the ruleset and `gh pr review` (an approval of theirs would be yours), since they use your login. To change a setting: edit its file in a
   PR, then with your own (admin) token run `! ruby .github/scripts/repository-settings.rb plan` and `apply` from that branch just before
   merging it; the PR's Lint Workflows checks GitHub against its files and is red until then, and other open
   PRs, checked against main's files, are red from the `apply` to the merge (re-run them after). A setting
   changed in the UI turns every PR's Lint Workflows red. CI's token sees neither the bypass actors, nor the
   repository settings, nor the admins: `ruby .github/scripts/repository-settings.rb check`, run with your
   token, compares those too. The scans' secrets (`SNYK_TOKEN`, `NVD_API_KEY`) live in the environment
   `scans`, which only `main` may use (ADR-0035), never as repository secrets: `apply` creates the environment
   and its branch policy but writes no secret, so you set their values in Settings → Environments → `scans`
   and delete any repository-level copy (Settings → Secrets and variables → Actions); until then `check`
   lists what is left, and a token you replace goes there, not to the repository.
4. **Before the first run**, in an autopilot session, run `/workflow-authoring` and check two things in
   `plugins/autopilot/workflows/backlog-autopilot.js` (and the same constant in `audit.js`, `docs-audit.js`,
   `seed-bugs.js`, `factory-unlock.js`): `AGENT_TYPE_OPTION`, the `agent()` option that selects a custom agent (not in the
   public docs we checked), and the call shape of `parallel()` in `runAll()`. The preflight's isolation
   check stops the run if the first is wrong: it reads the agent type Claude Code gave review-general's probe
   command (backlog #0-252).
5. For phone notifications, on the host: export `FACTORY_NTFY_SERVER` (e.g. `https://ntfy.sh`) before building the
   container, and write the topic, a long random name, to the file `ntfy-topic` beside the app's token (step 2). In a
   terminal of your own, never in a session, whose transcript would keep what it prints (the last line prints the topic,
   the name to subscribe to in the phone's ntfy app):

   ```bash
   (umask 077 && mkdir -p ~/.local/state/profitbuild-autopilot && openssl rand -hex 16 > ~/.local/state/profitbuild-autopilot/ntfy-topic)
   cat ~/.local/state/profitbuild-autopilot/ntfy-topic
   ```

   The container sees the file at `/run/factory-token/ntfy-topic`, and a new topic needs no rebuild. The topic is the
   channel's only secret, so it is never a variable (backlog #0-336): `devcontainer up` and `docker inspect` print the
   container's environment, and `check-autopilot-config.sh` refuses `FACTORY_NTFY_TOPIC` in `devcontainer.json`.
   Notifications are required on the interim path, where the owner works the
   factory from the phone (ADR-0066, "From the phone" below), optional otherwise. Check it inside the container with
   `plugins/autopilot/scripts/notify.sh test 0`. The server's
   host is written into the image at build time (`build.args`, `/etc/factory-firewall/extra-hosts`), the one host the
   firewall adds to its list. It has no default since backlog #0-283: without `FACTORY_NTFY_SERVER` no host is opened
   and `notify.sh` answers that it cannot send. A server changed later takes a rebuild ("Rebuild Container"), and
   until then notifications fail while the firewall still comes up. Only event names and item/PR numbers are sent.

## Build VM

Stage 2 of ADR-0055 (#0-238, ADR-0056): a Lima VM on the Mac, where the dispatcher runs each task in a container of
its own (the old path's devcontainer ran here until #0-313, step 3), so the Docker a test reaches is the VM's and the repository is a clone of its own, not your checkout. The files are in
`scripts/factory-admin/build-vm/`; the Mac needs Lima (`brew install lima`) and, for `verify-pins.sh`, Docker.
AC5 of #0-238 is met (stage 2 done, 2026-11-17); the devcontainer on the Mac (Setup above) stays the way back (the
owner's decision, `.ai/context/migration/stage-2.md`). Since #0-313 it is the only place the old path runs: the VM holds the dispatcher's
path alone (step 3).
The VM's Docker is rootless (ADR-0057, #0-116, #0-240): its daemon runs as `factory`, so root in any container,
the devcontainer's included, is `factory` in the VM, and root's chain `FACTORY-EGRESS` filters everything any uid
from 1000 up sends, `factory` and its subordinate range among them (a copy of the devcontainer's allow-list without
Anthropic's hosts, which are `dispatcher`'s alone on 443 for its proxy, ADR-0057 as amended, plus the VM's own: image registries, Ubuntu's archive; nothing on the Mac, none of the VM's own listeners but the ports Docker
publishes, no IPv6). Every DNS query of those uids goes to the VM's own resolver (dnsmasq,
`factory-dns.service`), which adds the addresses it answers for a listed name, or a subdomain of one, to the filter's
set before the asker gets them: a set resolved every 30 minutes failed the first autopilot run's image pulls on
CloudFront's changing addresses (#0-247). A domain added to or removed from the devcontainer's `init-firewall.sh`
changes the copy in `factory-egress.sh` in `provision.sh` too: Factory guards and `create.sh` refuse the two apart.

Steps 4 to 6 below describe a VM made from this checkout's `provision.sh` (ADR-0062, with the `FACTORY_COMMIT`
that carries the dispatcher's code: its sweep, `cli.mjs sweep`, and #0-313's proxy). A VM made from
an earlier one (before #0-277, or from PR #672's, whose pin and marker differ) is refused by `install-builder-app.sh`,
which compares the VM's provisioning marker with this checkout: recreate it.

1. **Create:** `scripts/factory-admin/build-vm/create.sh`. It refuses an instance that exists (`delete.sh` first),
   downloads Ubuntu's image once (Lima checks the pinned sha256), runs `provision.sh` (Docker CE rootless for user
   `factory`, its egress filter, git, Node at `.node-version`, the devcontainer CLI; the user `dispatcher`, the sudo
   rule by which it runs `docker` and the devcontainer CLI as `factory`, root's checkout of `factory` in
   `/opt/factory-checkout`, `/home/dispatcher/state`, the dispatcher's bare clone of the product `/home/dispatcher/repo`,
   `/home/factory/tasks` and the pinned helper image), checks the
   boundary (the rootful
   daemon masked, `factory`'s rootless and filtered, the Mac rejected, `example.com` unreachable, GitHub reachable),
   restarts the VM once and checks it again (what holds only on a fresh VM fails there), and clones
   `github.com/profitbuild/incident-platform` (anonymously, while it is public) into
   `/home/factory/incident-platform`, owned by the uid the devcontainer's `dev` maps to under rootless Docker.
   Nothing of the Mac is mounted and no VM port is forwarded to it: `create.sh` checks the started VM and deletes it if
   Lima added a mount, SSH agent or X11 forwarding, a port forward, a network or the Mac's proxy variables (from
   `~/.lima/_config/default.yaml` or `override.yaml`, which Lima merges into every instance: keep both free of those
   keys), or if a check cannot answer; a failure anywhere before the clone is done deletes the VM too. It also refuses a
   copy to the Mac, an extra disk, provision or probe. Run it from an up-to-date `main`: the VM's contents come from
   your checkout's `provision.sh`, its clone from GitHub's `main`, and `create.sh` warns when the two differ. Measured
   2026-11-14: about 65 s from Lima's cache, the reboot included.
2. **Enter**, always as `factory`, the user of the rootless daemon (the default socket is its; on a VM that has run a
   dispatcher task, all of `factory`'s home is what a task's code could write, its shell's startup files included, so
   that shell is the task's: use the scripts, which run no login shell, or a VM made anew): `limactl shell factory-build sudo -iu factory`, then
   `cd incident-platform`. Never `docker` as
   root in the VM (`sudo docker`): `/run/docker.sock` leads to `factory`'s daemon, which code a test runs can replace
   through `factory`'s own systemd unit, so root's client would talk to that code (ADR-0057).
3. **No devcontainer on the VM any more** (backlog #0-313, ADR-0062 point 5 as amended, 2026-11-23): `factory-build` gives
   Anthropic's hosts to `dispatcher`'s uid alone, so a devcontainer of `factory`'s daemon can neither log Claude Code
   in nor call the model. `rollback-start.sh` and `rollback-exec.sh` refuse, saying so. The old path
   (`/autopilot:backlog-autopilot`) runs in your devcontainer on the Mac (Setup above), the factory's target since ADR-0070 (it
   becomes the `autopilot` plugin, `.ai/context/migration/plugin.md`); so does `/autopilot:seed-bugs`'
   baseline for M4. The clone `create.sh` makes in `/home/factory/incident-platform` stays, for work by hand as
   `factory` (step 2).
4. **Claude's key for the dispatcher's proxy** (#0-313; once per VM, and at each rotation): the Console workspace of the
   factory, with its monthly spend limit, gives a key that only `dispatcher` reads, never `factory`. Put it in
   `dispatcher`'s `~/.config/factory/claude.key`, mode 600, from stdin, so it is in no argument:
   `limactl shell factory-build sudo -u dispatcher -H sh -c 'umask 077; cat > ~/.config/factory/claude.key' < <key file>`,
   then delete the file on the Mac. The dispatcher refuses a key that is not one `sk-ant-` line of its own, mode 600.
   If the Console allows it per workspace, turn the workspace's server-side tools (web search, web fetch, the MCP
   connector) off: a second layer behind the proxy's own refusal of them (ADR-0064 point 5 as amended).
5. **A VM made anew before every run that holds a token** (until #0-285, #0-313 AC6): `create.sh` writes
   `/etc/factory-fresh-vm`, root's; the first dispatcher run consumes it, and every later run on that VM stops in stage
   `fresh-vm`. So each such run is `delete.sh`, `create.sh`, then steps 4 and 6 again.
6. **builder-app's key** (#0-272; once per VM, and at each rotation): the VM holds a user `dispatcher` (an ordinary
   uid, under the same egress filter, its home mode 700, its state in `/home/dispatcher/state`), the one checkout of
   `factory` at `FACTORY_COMMIT` in `/opt/factory-checkout` (root's, mode 755, written by no user: the dispatcher runs
   from it and its task containers mount it read-only, ADR-0062 point 3), and a sudo rule by which `dispatcher` runs
   `docker` and the devcontainer CLI as `factory`, nothing else (`/etc/sudoers.d/factory-dispatcher`, ADR-0062 point 1). Generate a
   private key in the settings of the GitHub App `profitbuild-builder`, then, on the Mac,
   `scripts/factory-admin/build-vm/install-builder-app.sh <app id> <installation id> <the downloaded .pem>`, run in your
   own terminal, with the file's path given by dragging it from Finder into the terminal window (a file a browser
   downloads carries `com.apple.macl`: macOS lets only the apps you pointed it to read it, whatever the folder's
   permission; neither Claude Code's `!` nor a typed path could, 2026-11-20). It sends
   the key on stdin into `/home/dispatcher/.config/factory/`, writes the env file (the app's two ids and the
   dispatcher's settings, each from its source: `provision.sh`'s paths and helper image, the three limits of
   `.claude/settings.autopilot.json`; it refuses a VM made from another `provision.sh`), checks it and the modes, runs
   `factory`'s `check-app --adapter-from-repo` as `dispatcher` (the repository from `.factory/adapter.json` on the
   clone's `main`, which must be there first, #0-278) and deletes the download once
   that passed. The VM also holds the dispatcher's own bare clone of the product, `/home/dispatcher/repo`
   (`FACTORY_REPO_DIR`), made by `provision.sh` as `dispatcher`. The three limits are a snapshot taken at this run:
   after you change them (in `.factory/settings.extra.json`'s `env`, or the plugin's core, then `plugins/autopilot/bin/autopilot-settings`), run the script again for the dispatcher to follow. On a rotation delete the old key in the app's settings
   afterwards; after `delete.sh`, delete the old VM's key there.
7. **The local model** ("Local model" below) is not reached from the VM: the VM's filter rejects the Mac (ADR-0057).

**Changing the VM:** its contents only in `provision.sh`, its size or image only in `factory-build.yaml`, then
`delete.sh` and `create.sh`: a VM is recreated, never patched by hand. Every pin is bumped by hand (Renovate does not
read these files) and `verify-pins.sh` must print eight `verified:` lines in the same PR:
- the image: the two `images:` lines (Ubuntu's dated directory under `cloud-images.ubuntu.com/releases/noble/` and
  the file's sha256 from its `SHA256SUMS`);
- Node: `NODE_VERSION` and its two sha256 (`linux-arm64`, `linux-x64`, from nodejs.org's `SHASUMS256.txt`), with
  `.node-version` in the same change (`create.sh` refuses the two apart);
- the devcontainer CLI: `DEVCONTAINER_CLI_VERSION` and its sha512 (npm's `dist.integrity`, in hex);
- Docker's apt key: `DOCKER_KEY_FPR`, which changes only when Docker rotates its key, confirmed in three places first;
- Docker CE: `DOCKER_VERSION` and `CONTAINERD_VERSION`, versions of Docker's noble repository
  (`apt-cache madison docker-ce` in the VM lists them);
- the dispatcher's code: `FACTORY_COMMIT`, a commit on `profitbuild/factory`'s `main` (#0-272), and the tag
  `.factory/adapter.json`'s `factoryVersion` names, which must be at that commit (#0-278: create the tag first, the
  admin's; CI, `verify-pins.sh` and `create.sh` check it), until M3's single pin (`.ai/context/migration/m3.md`, M3.6);
- the helper image of the tasks' work directories: `HELPER_IMAGE` (`buildpack-deps:noble-scm` by its index digest,
  #0-277), an index Docker Hub serves with an amd64 and an arm64 image.
**Stopping it** (12 GiB of RAM while it runs): `limactl stop factory-build`; `limactl start factory-build` brings it
back with the clone and `dispatcher`'s keys (a run that holds a token still needs a VM made anew, step 5).

## The autopilot's VM

The place the autopilot moves to (backlog #0-116, ADR-0079): a second Lima VM, instance `autopilot`, made by the scripts
of "Build VM" in another role. The Docker a test reaches is the VM's, rootless and behind the VM's own filter, so code
an agent runs reaches neither your files, your SSH agent and Docker Desktop's volumes nor anything that listens on the
Mac. Until an item has gone through it whole (AC5 of #0-116), the devcontainer on the Mac ("Setup" above) stays the
place described for a run, with its rules. Do not run both at once: one app, one Claude Code login each, one stop switch.

1. **Create**, from an up-to-date `main`, with `FACTORY_NTFY_SERVER` exported as in Setup 5 (the form
   `https://<host>`; its host enters the VM's allow-list): `scripts/factory-admin/build-vm/create.sh autopilot`. It needs
   Lima 2.3 or newer, checks the boundary twice (after creation and after a restart) and deletes the VM if anything of it
   does not hold. The VM takes up to 12 GiB of memory: stop `factory-build` and, if memory is short, `make dev-down`.
2. **The token**, two terminals on the Mac, before the container starts and as long as the autopilot runs:
   - in the clone of `profitbuild/factory`: `node dispatcher/bin/dev-token.mjs --app autopilot --watch` (Setup 2);
   - here: `scripts/factory-admin/build-vm/push-token.sh`. It sends each new token, and the ntfy topic, into the VM within
     5 seconds, and removes both when it is stopped. The key stays on the Mac.
3. **Enter and start:** `limactl shell --workdir / autopilot sudo -iu factory`, then
   `cd incident-platform && devcontainer up --workspace-folder . && devcontainer exec --workspace-folder . bash`.
4. **Log in** once per VM: `claude`, open the address it prints on the Mac, paste the code back. The login is yours, to
   the unmodified Claude Code, and lives in a volume on the VM's disk.
5. **Run** it as "Running it" below says. The Mac must stay awake (`caffeinate -i` in a terminal).
6. **Make it anew** once a week, and after any run that looks wrong: `scripts/factory-admin/build-vm/delete.sh autopilot`,
   then from step 1. Nothing a test planted outlives that (an image, a volume, the clone, the Maven cache). After a run
   that looks wrong, also sign that Claude Code session out in your Claude account: a copy of the login would work on;
   and choose a new ntfy topic (Setup 5): the old one does not expire.

**What it does not stop** (accepted by the owner on 2027-01-01 for as long as the owner merges every pull request): code a
test runs in the VM can read the hour token and Claude Code's login, and send them out through what must stay open
(GitHub, Anthropic's API, the ntfy server, the image registries and DNS among others). Your merge keeps bad code out of `main`; it does not keep that login in. Closing it comes before phase 3.
It can read the ntfy topic too: on a public server whoever knows it reads your notifications and can send you false ones.

The local model ("Local model" below) is not reached from the VM.

## Running it

The autopilot reads what it knows of this product from `.factory/autopilot.json` (ADR-0070, backlog #0-344): the
plugin's profile, the modules and areas a **Touches:** line may name, each Type's branch prefix, the labels, the CI
workflow the preflight reads, the base branch, the verifier's domains, and the queue, protected list and gate contract
it shares with the paused dispatcher's `adapter.json`. Each run reads it from its base commit and does not start
without a valid one; Factory guards' "The autopilot's configuration holds" checks it against its schema
(`plugins/autopilot/schemas/autopilot.schema.json`), against `adapter.json` and against the verifier's hook. What the
product's stack means (how the gate builds and reads its reports, which changes call the migration or k8s reviewer, which
ones only the owner may approve, what the machine needs) is its profile's, `plugins/autopilot/profiles/<profile>/`
(backlog #0-345; `spring-boot` here): the core runs the profile's scripts, read beside it, never the branch's copy.

The guards are the autopilot plugin's (`plugins/autopilot/hooks/hooks.json`, backlog #0-346): `.claude/settings.json`
registers its marketplace, `incident-platform`, and enables it, so every session of this repository loads them; the ones
of the autopilot's own session return in yours. The session that installs the plugin (a new clone, a new container) may
run without its hooks: it did in `claude -p` (spike 4a.0), not in the devcontainer's first interactive session (the
live test of #0-346 step 4a.2a, 2026-12-04, had them from the first call). Either way nothing runs unguarded: the
preflight, `/autopilot:review`, `/autopilot:accept`, `/autopilot:ready`, `/autopilot:plan-backlog`, `/autopilot:audit`, `/autopilot:docs-audit` and `/autopilot:seed-bugs` each run
`plugins/autopilot/scripts/plugin-live.sh` first and stop there when the hooks are not live (then start a second
session) or the session's Claude Code is not the pinned version (#0-365). Moving or renaming a hook takes effect at the next session too: until then the running session's
`hooks.json` names a file that is gone, and every call it matches is refused (`onFailure: "block"`). Claude Code may ask once to trust the marketplace. The marketplace's name is your user's, not the
repository's: a second clone on the same machine (one for `ci-local.sh`, say) registering it too makes the hooks of one
clone refuse every call in the other (`plugin_root_checked`): give that clone its own Claude Code configuration, or run
`/plugin marketplace update incident-platform` in the clone you work in. A `git worktree` is no such clone: Claude Code
resolves the project settings' `./plugins` to the main clone's directory, even under a configuration of its own
(`CLAUDE_CONFIG_DIR`), so a session in a worktree loads the main clone's plugin and `plugin-probe.sh` refuses its first
call (the 4b.1 worktree, 2026-12-05). Work in a second clone instead; its own configuration keeps both sessions guarded
at once, where `/plugin marketplace update` would move the one registration away from the other clone's session. That
configuration has its own login and marketplace registration; `~/.claude` keeps the first clone's:

```bash
git clone https://github.com/profitbuild/incident-platform.git <dir> && cd <dir>
CLAUDE_CONFIG_DIR=~/.claude-<name> claude
```

```bash
# inside the devcontainer, on a clean main
claude --settings .claude/settings.autopilot.json
> /autopilot:backlog-autopilot                                   # next ready item, shadow mode
> /autopilot:backlog-autopilot #0-25                             # a specific item
> /autopilot:backlog-autopilot #0-25 refactor/0-25-…             # resume after you resolved a BLOCKED item
> /autopilot:backlog-autopilot after 718                         # the next item, after you merged PR 718 (#0-326)
```

Claude Code hands a workflow the words typed after its command as one string; each workflow reads them in a fixed
order and checks them as it checks the object's fields (backlog #0-175, as `/autopilot:seed-bugs` since #0-174). A count it
cannot read starts nothing, with the usage. `/autopilot:backlog-autopilot` takes no word, `#0-N`, `#0-N <branch>`, or `after
<pr>` (backlog #0-326: after the preflight, `cleanup-merged.sh` removes the merged PR's local item branch, only a
MERGED PR's, only when the PR holds its commits, and checks GitHub removed it from origin; a branch left there is
reported, not deleted; then one `merged <pr> (next-0-N)` push before the item starts; a refused cleanup stops the run
at the pick; not with a branch);
`shadow`, `maxRounds`, `localReview` and `acceptUnverifiable` are object fields only: a word that follows the
command is never one of them, so ask the session in a plain message to run the workflow with the object
(`{"item": "#0-25", "branch": "refactor/0-25-…", "acceptUnverifiable": ["ver-1a2b3c4d"]}`), which it passes to the
Workflow tool as its `args`. `/autopilot:audit <since> <date> [target]
[dimension…]` (target `all`, the default, `reviewers` or `pipeline`; each dimension one of the panel's) and
`/autopilot:docs-audit <date>` take dates as `YYYY-MM-DD`.

One item per run. The session settings make it `dontAsk`: everything not allowed is refused, nobody is
asked. `/workflows` shows progress; `p` pauses, `x` stops.

**A continuous session** (backlog #0-326, ADR-0066 point 2): `/autopilot:autopilot-continuous [max items] [after <pr>]`
(default 5, at most 25; `after <pr>` when the last merged PR's branch is still to clean up, as after a session that
stopped at its limit) runs `/autopilot:backlog-autopilot`; after each shipped PR it starts `plugins/autopilot/scripts/wait-merge.sh <pr>` in a background
shell and ends its turn, so the hours until your merge cost no agent call and no model turn; on the merge it runs
`/autopilot:backlog-autopilot after <pr>` (the merged branch removed, a `merged … (next-0-N)` push, the next item). It stops,
with a push, on anything else: BLOCKED or a stop that needs you (`needs-human` on a draft), `NOTHING_TO_DO`, a refused preflight (the breaker, an audit
due, the merge limit), a PR closed without a merge (`stopped pr-closed`), no merge within `FACTORY_WAIT_HOURS` (12;
`stopped wait-timeout`), `gh` failing or the wait killed (`stopped wait-error`), or the item limit reached (`stopped
item-limit`, after the last merge: its branch is cleaned up by the next session's `after <pr>`). A risk-high PR
labelled `needs-decision` (#0-227, pushed as `needs-human`) is waited for like any PR: merging it is your answer. The
item limit is counted by the session; the preflight's daily merge limit (`FACTORY_MAX_MERGES_PER_DAY`) bounds it in
code. Only the main session runs the wait (guard-factory-scripts.sh refuses it to every agent). It never merges. To stop it after the current item, open an issue labelled `autopilot-stop` (from
GitHub Mobile): the next preflight refuses and pushes `stopped preflight`. The loop between the steps is the
session's (the skill's instructions); every step is code: the workflow, the wait script, the preflight.

The preflight refuses a run started any other way, before the first agent (backlog #0-194, ADR-0052), and names
what it missed:
- **not in the devcontainer**: `FACTORY_DEVCONTAINER` (its `containerEnv`) is not `1`;
- **not the bot**: `GIT_AUTHOR_NAME`, `GIT_COMMITTER_NAME` or `gh`'s login is not `FACTORY_BOT_LOGIN`, or
  `GIT_AUTHOR_EMAIL` or `GIT_COMMITTER_EMAIL` is not its noreply address (`<id>+<login>@users.noreply.github.com`);
- **no firewall**: `example.com` is not refused: only curl's "could not resolve", "connection refused" and
  "timed out" pass;
- **not this session's settings**: the session's `FACTORY_SETTINGS_SHA256` is unset (started without
  `--settings .claude/settings.autopilot.json`) or is not the hash of `main`'s `settings.autopilot.json` and
  `settings.json`. A session reads its settings once, when it starts: after a change to either reaches `main`, even
  through the preflight's own fast-forward, start a new session. The three limits (`FACTORY_MAX_BLOCKED`, `FACTORY_AUDIT_EVERY`, `FACTORY_MAX_MERGES_PER_DAY`) have no
  default either.
- **a short Bash timeout**: `BASH_DEFAULT_TIMEOUT_MS` or `BASH_MAX_TIMEOUT_MS` is unset or below 30 minutes
  (`1800000`). Claude Code moves a foreground command that reaches its timeout to the background, and factory-ops,
  with one call per task, would lose the test gate's answer (backlog #0-250). The ceiling is set too because the docs
  do not say whether it bounds the default. Both apply to every agent of the autopilot: a command that hangs holds
  its agent up to 30 minutes.

`settings.autopilot.json` is generated (backlog #0-349 step 5a): never edit it by hand. Change its inputs, the plugin's
`plugins/autopilot/settings/core.json`, the profile's `settings.json`, `.ai/rules/protected-paths.md`, `.factory/autopilot.json`
(`baseBranch`, `verifierDomains`) or this product's `.factory/settings.extra.json`, then run
`plugins/autopilot/bin/autopilot-settings`, which writes the file and its `env.FACTORY_SETTINGS_SHA256` (the hash of it and
`settings.json`); run it after changing `settings.json` too. Factory guards ("Autopilot settings are generated") fails the PR,
with the diff, until you do.
After changing the devcontainer's `containerEnv`, rebuild the container.

A BLOCKED item is resumed with `branch` (and `acceptUnverifiable` for the claims you read), as a new run from a
clean `main`, never with `resumeFromRunId`: the settings allow `Workflow(autopilot:backlog-autopilot)` by name only, not a
run's saved `scriptPath`, and a run's journal belongs to the session that started it. The new run skips pick, plan
and implement and runs the gate, the panel, the verifier and the shipper again (PR #576, backlog #0-194). The
switch to the branch is code, before the picker (`plugins/autopilot/scripts/resume-item.sh`, backlog #0-215): a branch named as an
item's (`<type>/0-<n>-<slug>`) that exists locally and holds that item's `.ai/work/0-<n>/progress.md`, from a clean
`main` at the base commit. The item is the one the branch names; an `item` that names another is refused before
anything moves.
The script also reads the item from the base commit, never from the branch: its Touches for the scope, and its risk
and complexity (backlog #0-226), which are low only when the picker says so too, as on a fresh run.
It refuses, before the switch, an item that is not fit to start, by the rule `next-item.sh` asks on a fresh run
(`WHY_JQ`, backlog #0-428): not `ready`, not Open, a design item, an open dependency, a protected path in its Touches, or
held by another local branch or open PR (the resumed branch and its own PR do not hold it). Put it right, then resume.
Such a run ends `NOTHING_TO_DO`, or `NOT_STARTED` when the locks cannot be read (GitHub), and does not count toward the
breaker; an item that cannot be read on the base commit ends BLOCKED, which does. Not asked on a resume: `check-queue.sh`,
and whether the branch's prefix fits the item's type. A Touches that is missing or cannot be read costs only the scope.

**Which item.** Code decides, not an agent: `plugins/autopilot/scripts/next-item.sh` reads `BACKLOG.md`,
`BACKLOG-DONE.md` and `.ai/plan/queue.md` on the run's base commit and the open PRs, and takes, in order:

1. a `ready` **follow-up** whose parent is done — work an item showed was needed runs right after it;
2. a `ready` **bug of Priority `High`**, the first in the table's order that can start — a bug you found while
   testing goes before the queue: `/autopilot:ready` it with Priority `High` and merge that, and the next run takes it
   (ADR-0066 point 3, backlog #0-329). Only a bug and only High: anything else waits for its queue row;
3. the **approved queue**, strictly in order: its first row that is neither done nor `human-only`, if it can start
   (ready, its status Open, dependencies done, no open PR or branch). If it cannot, nothing starts — in shadow mode the
   autopilot waits for your merge of the previous item, so every item is built on code you have reviewed. The queue is
   also your own: a `human-only` row is your work, which the autopilot passes over (named in its log) and never starts;
   only a `**Depends on:**` holds it back until such an item is done, not the order of the rows (backlog #0-402);
4. without a queue file, `ready` items by **priority**.

**What can start now.** `! plugins/autopilot/bin/autopilot-backlog [n]` shows the next `n` open groups of the queue
(default 1) on `origin/main`, with the progress: each row done, in progress (a branch whose name holds `/0-N-`, an open
pull request's head or a local branch; a pull request of profitbuild/factory whose title names `backlog #0-N`; or a
clone in a directory beside this one, of either repository and off its base branch), can start (a `ready` row by
`next-item.sh`'s own rule; a `human-only` row when Open with its dependencies done) or waits, with why. A clone's branch
names its items right after the prefix, all of them (`fix/0-226-0-228-scope-record`); only when it names none does the
directory's name count (`factory-0-226`), since a directory is reused for the next item. Of another clone only the
branch and the origin's address are read, so nothing its configuration names runs, and the autopilot's own choice of an
item does not look there (backlog #0-422). When GitHub does not answer, rows read "unknown", never "can start"; when
`check-queue.sh` refuses the queue, it prints that refusal, as the autopilot then starts nothing; two rows that would
write one file of their Touches are a warning, a reason to look and not a ban. It does not see work whose branch and
directory name no item, or work not pushed from another machine or from a directory elsewhere; and a clone left on the
branch of an item still open shows it in progress until it is back on its base branch (backlog #0-403, #0-422). A
branch's or a directory's name is printed as printable ASCII, any other character as `?`: someone else chooses it, and
it could hold a terminal's codes (#0-426).

A High bug does not wait for that merge: a `/autopilot:backlog-autopilot` started while a queue row's PR is open takes a ready
High bug next to it, and two High bugs can be open at once. Each starts from `main`, so each is built on reviewed
code, but their PRs can conflict. A continuous session (`/autopilot:autopilot-continuous`) waits for every merge anyway. A High
bug that cannot start (a dependency open, a branch or PR holding it) is passed over and named: in the run's log, or
in the reason of a run that starts nothing.

An item whose `**Touches:**` names a path of `.ai/rules/protected-paths.md` (the one list of what no
agent writes) never starts, whatever its Risk, and `check-queue.sh` refuses to queue it unless it is `human-only`: it
could only end BLOCKED at the implementer, as #0-42 did (backlog #0-122). Make it `human-only` or split it
(`plugins/autopilot/rules/ready.md` point 3). A bare `ci` in Touches counts as protected: name the path in the
parentheses. The autopilot's deny rules, its shell-write hook and CODEOWNERS keep literal copies of that
list; the "Factory guards" check fails when one stops covering it.

`/autopilot:backlog-autopilot #0-25` (or `{"item": "#0-25"}`) overrides the choice (the item still has to be ready, unblocked and unlocked). When
nothing can start, the run ends with `NOTHING_TO_DO` and names the row and why.

**Which rules the implementer reads.** The panel judges every change against `plugins/autopilot/rules/review/_common.md`
and the full files of the product's `.ai/rules/review/` (but `plugins/autopilot/rules/review/factory.md`, the rules for the factory itself: security and architecture read it only
when a diff touches an Owner-only path of `protected-paths.md`, which no autopilot item does — in practice the
owner's `/autopilot:review`, backlog #0-161). The implementer reads `general.md`, `architecture.md` and `security.md` in full for
every item; from `performance.md`, `migration.md`, `k8s.md` and `docs.md` it reads the rules the architect
listed in the plan, each with why it applies. After implementing, `changed-paths.sh` maps the diff onto
rule files (a migration → `migration.md`, a Kafka listener or a repository → `performance.md`, an endpoint
or a `.md` → `docs.md`, a manifest or POM → `k8s.md`); a file from which the plan listed no rule sends
the implementer back to read it in full and check its change (`self-check`) before the panel sees it.
This runs once, after implementing; later fix rounds are judged by the panel. A
missed rule then costs a self-check, not a review round; the PR records which rules were planned and
which self-check ran, and the audit counts selection misses (`plugins/autopilot/rules/audit.md`).

**Which implementer.** `Complexity: low` items go to `implementer-light` (the same definition, on
Sonnet), the rest to `implementer` (Opus) — the implementer is the most expensive agent of a run. A
light implementer that finds the item is not small stops it, so you can re-rate it.

### From the phone

The interim path (ADR-0066, `.ai/context/migration/interim.md`) runs while the owner is away, on the owner's
subscription. Three apps on the phone, each with one job:

- **ntfy, the factory's one channel** (`plugins/autopilot/scripts/notify.sh`, Setup 5, backlog #0-328). Each push carries only
  identifiers: the event, the item or PR, the stage, a link, never a reason's text (anyone who knows the topic reads it;
  the reason is in the PR). A tap opens the PR (in GitHub Mobile), a link kept only to a pull request of this
  repository. By priority:

  | Priority | Event | What to do |
  |---|---|---|
  | 5 | `needs-human <item> <stage>` | decide: a reviewer's or acceptance's `NEEDS_HUMAN`, an upheld dispute, the path gate (`<stage>` `settle`: the claim-settling round's, #0-415); the draft says what. `needs-human <pr> -`: a PR labelled `needs-decision` (a risk-high item's acceptance left a question, or the verifier could not settle a claim of the panel and the claim-settling round did not settle it by a test, #0-367, #0-227, #0-415; the body says per claim which test settled it or why not): read its top section, then merge to accept it as is, or push a change to its branch yourself (no autopilot resume of a shipped PR yet, #0-334) |
  | 4 | `pr-ready <pr>` | review and merge it (GitHub Mobile) |
  | 4 | `blocked <item> <stage>` | read the draft: fix, split or resume later (`blocked run <stage>`: no item had started, the reason is in the session) |
  | 4 | `ship-error <pr>` | the PR exists but its shipping step failed: finish it by hand |
  | 3 | `stopped <category>` | the session ended: `nothing-to-do` (the queue is done: `/autopilot:plan-backlog`); `pick` (next-item refused, or an item or branch given was refused: retype it; or the cleanup after `after <pr>` was refused, #0-326: its reason is in the session); `preflight` (STOP, the breaker, a dirty tree: its reasons are in the session); `isolation`; `error` (the workflow's own code failed with no lock held: read the session); a continuous session's (#0-326, each with the PR's link): `pr-closed` (closed without a merge), `wait-timeout` (no merge within 12 hours), `wait-error` (`gh` failing, or the wait killed), `item-limit` (its last item merged); `lock-lost` (the run's heartbeat found its lock gone or another run's, #0-251: it stopped without releasing or recording anything) |
  | 2 | `pr-auto-merge`, `follow-up-proposed`, `merged <pr> (next-0-N)` | for information (`merged`: a run started with `after <pr>` cleaned up and names the next item, `nothing`, or `no-pick` when the pick was then refused; `-branch-left` when GitHub left the branch on origin: delete it) |

  Let priority 5 break through "do not disturb" in the phone's ntfy settings if decisions should reach you at once.
- **GitHub Mobile, signed in with your own account**, for the merge and the `human:*` labels: both must be yours (the
  session holds the app's token and never merges). Its own review request on a `pr-ready` PR comes too; turn it off in
  GitHub Mobile's settings if one push per PR is enough.
- **The Claude app, Code tab**, for answers: start the session with `claude --settings .claude/settings.autopilot.json
  --remote-control` (or `/remote-control` in it); from the phone, resume a BLOCKED item (`/autopilot:backlog-autopilot #0-N
  <branch>`) or start the next one. `/autopilot:autopilot-continuous` starts the next item on its own once you merge
  (#0-326, "Running it"); by hand, after you merged a PR, `/autopilot:backlog-autopilot after <pr>` cleans up its branch and
  takes the next item. Remote Control needs the session to keep running, so keep the Mac awake
  (`caffeinate -dis` in a terminal, or the energy settings) while the factory works.
- **A run that died** (the Mac asleep, the session gone, a workflow stopped with `x`) leaves its lock (`.git/autopilot/LOCK`), and every
  start refuses "another run holds the lock" (backlog #0-251). A live run refreshes its lock at every stage, the window
  (`FACTORY_LOCK_HOURS`, 3) counts from its last one, so a dead run's lock turns stale on its own then. Sooner, from
  the session: `/autopilot:factory-unlock` shows the run id, its branch and the minutes since its last heartbeat; if
  `/workflows` shows no autopilot run, `/autopilot:factory-unlock <run id>` releases it (only that run's lock: a run started
  since keeps its own). A stage can take long with no heartbeat (the implementer, the test gate), so the minutes alone
  do not prove the run is dead; a live run released by mistake stops at its next heartbeat (`stopped lock-lost`),
  releasing nothing, and can be resumed.

## Planning the order

**Items you can check.** `/autopilot:ready` writes each item for you as well as for the implementer (backlog #0-327,
`plugins/autopilot/rules/ready.md` points 9–11): an `**Owner's check.**` paragraph (what you try by hand once it is merged; the
autopilot's PR has it under `## Owner's check`, after `## Decision needed` if any and before `## Summary`), for a bug
(or a security defect) a `**Reproduction.**` paragraph (steps, expected, evidence with no tenant data, and for a
security defect no exploit steps: the repository is public) and a regression test as `AC1.`, and the impact (backend,
frontend, API, migration). A React frontend item is drafted the same way but stays `not-ready` until the factory has a
frontend gate and review rules (#0-333).

`/autopilot:plan-backlog` (interactive, in your normal session) asks the `planner` agent for a queue: the items in
order, a `**Touches:**` line per item (modules and packages it will change, found in the code), the
reasoning per item, and what was left out and why. `plugins/autopilot/scripts/check-queue.sh` rejects an
inconsistent proposal (a dependency queued after its dependant; a design item, a protected path or an unknown module
in a row the autopilot may take; a table the scripts would read otherwise than GitHub shows it: a second header, an
escaped pipe, a cell count off, an Item cell that is not the id alone); `human-only` rows, your own work, may be
queued, and an optional `Group` column keeps a plan of yours whole until its last row is done (backlog #0-402); the
skill shows you the table, applies your
changes, and commits it on a `plan/<date>` branch. **Your merge is the approval**; the queue is
human-owned like `.ai/rules/` (CODEOWNERS, denied to the autopilot), and CI re-checks it on every PR.
Rules: `plugins/autopilot/rules/planning.md`.

**Scope that grows.** An implementer that finds more work than the item planned finishes the item and
describes the rest under "Follow-up needed" in its handoff; the shipper adds each as a backlog item with
`**Autopilot:** proposed` and `**Follow-up of:**` in the same PR, and you get a notification. `/autopilot:ready` it
and merge: once its parent is merged too, it runs next. Work without which the item itself cannot pass
stops the item (BLOCKED) instead.

**Scope, measured three times.** Each PR shows "Scope": the item's Touches (predicted at `/autopilot:ready`), the
architect's modules (predicted just before implementing) and the areas the diff reached, with a
category — `consistent`, `backlog-estimate-off`, `plan-off`, `implementation-drift`, `unclear-item`
(`plugins/autopilot/rules/audit.md` explains each). A prediction holds when the diff stays within it; which one failed
says which stage was off. Nothing is blocked on it.
A resumed run has no plan to compare (`skipped` in its PR) and is measured against Touches alone: `within-touches` or
`diff-outside-touches` (backlog #0-226). A BLOCKED draft shows the scope of the last commit a test gate passed, or
`not-measured` before one. When no `Scope:` line names a known category, the audit gets `scope:unreadable`
(backlog #0-228).
Touches is an experiment with
an exit criterion (`plugins/autopilot/rules/planning.md`): if it never teaches anything, it goes.

**Stopping it**: create the stop switch, `.git/autopilot/STOP` in the clone (`touch "$(git rev-parse --git-path autopilot)/STOP"`; `.ai/STOP` was its place before backlog #0-236, and the preflight refuses a run while one is there), or open an issue labelled `autopilot-stop` (works from a
phone). The preflight also refuses to start when: main's CI is red (the latest run of a push to main; a
fork pull request's run from a branch named `main` does not count, backlog #0-148), the working tree is
dirty, 2 items in a row were BLOCKED, an audit is due, the daily merge limit (5) is reached, another run
holds the lock, or the running Claude Code is not the version
`.devcontainer/claude-code.pin` names (rebuild the container from `main`; the pin itself is no lower than 2.1.295, the
hooks' `onFailure: "block"`: backlog #0-162, #0-249, ADR-0039, ADR-0065).

The breaker and the audit counter are reset only by the owner, outside the autopilot session (which may
not run `scripts/factory-admin/`): after resolving the BLOCKED items, delete the stop switch (`rm "$(git rev-parse --git-path autopilot)/STOP"`) and run
`scripts/factory-admin/state-reset.sh blocked`; after an audit, `/autopilot:apply-audit` runs
`scripts/factory-admin/state-reset.sh audit`. The run state lives in git's directory, `.git/autopilot/` (backlog
#0-236; in `.ai/runs/` before, where an agent's git commands reached it): `LOCK`
holds the run id, the base commit every gate compares against and the run's branch, the only one the
autopilot may push (#0-131), `state.json` the counters and the
history (for a BLOCKED item also its draft PR and the phase that stopped it, which the audit reads).

## The owner's routine

| When | What | Time |
|---|---|---|
| before an item or a change whose design is open | `/autopilot:research <topic>`, in your own session: five steps on current sources, ending in your decisions; it changes no file (#0-397) | — |
| per new item | `/autopilot:ready #0-N`: confirm the approach, criteria, risk, complexity, Touches, your check by hand, a bug's reproduction (no tenant data); merge the backlog change | 5 min |
| from the phone, when ntfy pushes | `pr-ready`: review and merge in GitHub Mobile, label it `human:*` (a continuous session takes the next item on its own); `needs-human` or `blocked`: read the draft, answer or resume through Remote Control ("From the phone" above); `stopped …`: start `/autopilot:autopilot-continuous` again once the cause is gone | 2–10 min |
| per follow-up | a PR created `proposed` items: `/autopilot:ready` the ones you want next, delete or re-plan the others | 5 min |
| when the queue is done, or every ~10 items | `/autopilot:plan-backlog`, edit, merge | 15–20 min |
| daily, in shadow mode | review and merge the autopilot's PRs; **label each one** `human:*` from your own account (see below) | 10–20 min |
| when it happens | BLOCKED draft PRs: decide, fix or split, then resume with `branch` | 5–20 min |
| every 10 items | `/autopilot:audit <since> <date>`, tick decisions in the report, `/autopilot:apply-audit <report>`, merge its PR | 20–30 min |
| every 10–15 items | `/autopilot:docs-audit <date>`; look at the architecture as a whole (what no single review sees) | ~1 h |
| sometimes | do an item yourself, in one session and one clone from `/autopilot:research` to `/autopilot:ship` (`CLAUDE.md` "Working style", "The owner's workflow") — the knowledge should end up in you, not only in the repository | — |
| per change of the factory, and any change that adds a check or moves a rule | after a clean `/autopilot:review`, `/autopilot:challenge`: a subagent reviews the frozen patch from a fixed brief with no summary of the change (`plugins/autopilot/skills/challenge/brief.md`) and runs it in a throwaway worktree; you see its whole report, then the session's summary of it, and decide on each finding; its one line, `Independent review: challenge <id>, N findings, M taken`, goes into the PR's description (backlog #0-377) | 15–30 min |
| per `factory` pull request | `/autopilot:review factory#<n> <digits>` (the pull request fetched as files by `scripts/factory-admin/fetch-factory-pr.sh`, its CI as the gate, backlog #0-270); after a clean review (and, for a change of code, its challenge, the next row) `gh pr ready` from `factory`'s container, then approve it yourself and merge it without `--admin` (`factory`'s CONTRIBUTING.md) | 10–20 min |
| per `factory` pull request that changes code, after its clean review | `/autopilot:challenge factory#<n>` (the pull request frozen at its head by `scripts/factory-admin/challenge-factory-pr.sh` in a throwaway clone, one subagent told to break it, its whole report shown; taken findings get a further review round; a change of text alone skips it; the skill's `factory#<n>` mode arrives with the pin that closes backlog #0-424) | — |

Spot checks must be real (read the diff, run the tests), or the `human:*` labels measure nothing.
Add the labels from your own GitHub account: the audits count a `human:*` label only when the owner (the one
admin of `.github/repository-settings/repository.json`, backlog #0-237) added it (backlog #0-126) — one added by the bot counts for nothing, and while the autopilot runs on your own login
(shadow mode before the bot account) no label counts at all, since the autopilot then acts with your token. To
confirm a label someone else added, remove it and add it again yourself.

## What isolates what

The agents' instructions are not a boundary; these are, each with its limit (every control, the owner's review of a
branch among them, #0-165, is in the root `README.md`, "Infrastructure Hardening"):

| Layer | Stops | Does not stop |
|---|---|---|
| `dontAsk` + deny rules (`settings.autopilot.json`) | file-tool writes to human-owned paths and to the gates' own files; WebSearch, and WebFetch beyond the verifier's six hosts; force pushes, merges, `gh api` | what a shell command does indirectly — hence the hooks; which agent fetches, and which path of an allowed host: a rule matches the host only, for every agent |
| Hooks (`plugins/autopilot/hooks/`, tested by `test-hooks.sh`) | skipped verification and any Maven command outside one closed form (#0-423; the spring-boot profile's `guard-maven.sh`, in `plugins/autopilot/profiles/spring-boot/hooks/`, run by the core's `profile-hook.sh`, #0-346), shell writes to protected paths, file-tool writes outside the repository (and `..` or a symlink as the last component), any `git grep` option outside an allow-list (abbreviated, quoted or expanded forms included), a line continuation (backslash-newline) in any command, pushes other than the run's own branch (recorded in `.git/autopilot/LOCK`, #0-131), and that one when the secret scan finds anything in its commits (#0-156), running tampered factory scripts, secret reads, an architect's commit other than `-m "<subject>"` with the attribution trailer (no `-F`, which would put any file it can read into a message the shipper pushes, #0-203), a command an implementer runs in the background (its turns are its budget, #0-206); WebFetch by any agent but the verifier, and by the verifier outside its path prefixes or with a query string (`webfetch-allowlist.sh`, on `agent_type`, #0-160; in the owner's sessions, `--interactive`, only the verifier's fetches are checked); each agent's read-only or write-scoped guard an entry of the plugin's `hooks.json` keyed on `agent_type` (#0-164, ADR-0041 as amended by #0-346: one layer, loaded in every session, the guards of the autopilot's session returning in yours) | a shell command shaped to get past a pattern: they are heuristics; a twin when Claude Code sends no `agent_type` (nothing else covers it since #0-346; the pinned Claude Code version holds it); a session where the plugin did not load runs every agent unguarded (each entry point's `plugin-live.sh` stops there); data in a URL path to an allowed host (the verifier reads only the gate's artifacts in `.ai/runs/`, so it has little to send) |
| Gates on commits (`changed-paths.sh` before review, the test gate's secret scan of the branch, #0-156; CI "Factory guards" on the PR) | the same changes once committed, whatever produced them; a commit holding a secret-shaped string (the gate stops for you) | — the PR is the last and most reliable line |
| The ruleset of `main` (#0-113, ADR-0034, `.github/repository-settings/`) | a push to `main` without a PR (anyone's), a merge with a red or missing required check, without an approval of the last push, or of a code owner's path without the owner's (anyone's but the owner's) | the owner's token can merge any PR (the admin role's bypass, at merge; Claude Code sessions are denied it); a bypass actor or an admin added in the UI is seen only when the owner runs `repository-settings.rb check` |
| Devcontainer + firewall | a commit or a push holding a secret-shaped string, anyone's in the container (its git hooks: the image's fixed `core.hooksPath` runs `/workspace`'s `.githooks/pre-commit` and `pre-push` only, with the pinned betterleaks; #0-156, ADR-0075); the agents' own commands: access to your host account, files and credentials; network beyond Anthropic, GitHub, Maven Central and the verifier's advisory hosts (OSV, Tomcat, Spring: open to the whole container, by IP, so also to other sites a CDN serves from those IPs) (IPv4; IPv6 only loopback; a failed setup blocks everything) | **code an agent runs** (a test): Testcontainers needs the host's Docker, and Docker access is root over the devcontainer itself, so such code can drop the firewall, start a container outside it, or read files the agents' tools may not (#0-116, accepted for shadow mode only); data through DNS the resolver forwards; GitHub itself as a channel |
| Build VM (`factory-build`, Lima, ADR-0056 and ADR-0057; when the autopilot runs there, "Build VM") | the reach of that code to the Mac's files, the VM and the network: the Docker it uses is rootless, so root in any container it starts is the unprivileged `factory` in the VM (no change to the VM's firewall, `/etc` or root's files), and root's `FACTORY-EGRESS` lets every uid from 1000 up (`factory`, its subordinate range) reach only the VM's own resolver, the ports Docker publishes on the VM's address and an allow-list of names (with their subdomains; no private, shared or loopback network), whose addresses the resolver adds as it answers them (#0-247): not the Mac (its loopback services, #0-240), not the VM's network, not a host outside the list, with `--network host` either; the VM mounts nothing of the Mac and holds a clone of its own (#0-202) | what `factory` holds: the devcontainer's volume with Claude Code's login and the autopilot app's hour token (stage 4 of ADR-0055); data through DNS, and through any site a shared front end in the list serves (Cloudflare, CloudFront: Docker Hub, download.docker.com, downloads.claude.ai), and the registries that take a push with the pusher's own credentials (Docker Hub, ghcr.io), as for the devcontainer's advisory hosts; a listed name allows its subdomains too; a flaw in the resolver, which holds `CAP_NET_ADMIN`, would reach the chain (ADR-0057) |
| The autopilot's VM (`autopilot`, Lima, ADR-0079; "The autopilot's VM") | what the row above stops, by the same code; the Mac's loopback also closed by Lima itself (`networkOpts.hostLoopback: false`), should code become root in the VM; the app's key, which stays on the Mac | code a test runs reading the hour token and Claude Code's login and sending them out through what must stay open, GitHub, Anthropic's hosts, the owner's ntfy host, the image registries and DNS among others (accepted while the owner merges every pull request; before phase 3 that code must not be able to read them); the ntfy topic, read the same way; the other limits of the row above |

## Measuring the reviewers and the pipeline

- **Owner labels** on PRs are the ground truth the audit needs, counted only when the owner added them (#0-126,
  above); without them confidence stays `medium`
  and security/architecture rules can never be relaxed. `human:introduced-<stage>` (optional) confirms or
  corrects where the pipeline audit says a case started.
- **Pipeline cases** are derived by `plugins/autopilot/scripts/audit-data.sh` from what the pipeline records (BLOCKED,
  extra rounds, scope off, acceptance, owner labels, BLOCKED runs without a PR) — nobody logs them by hand.
- **Seeded defects**: `/autopilot:seed-bugs P-01 <merged sha> <run id>` (or args `{"pattern": "P-01", "commit": "<merged
  sha>", "runId": "<id>"}`; the command passes its words as one string, #0-174; a session runs the version of the
  workflow it loaded at its start, so after a change to `seed-bugs.js` start a new session, or pass the file as
  `scriptPath`) plants a known defect from
  `.ai/audit/benchmark/patterns.md` on a throwaway branch, has all seven reviewers review it (k8s since #0-115's
  `k8s.md`) and records who caught it in the gitignored
  `.ai/runs/benchmark/results.md` (`plugins/autopilot/scripts/seed-record.sh`). Start it from a clean `main` at `origin/main`, with no
  autopilot run: `plugins/autopilot/scripts/seed-branch.sh` builds the branch from `main` (the change's code reverted as its base,
  then back), never from the merged commit, whose hooks and agents the session would otherwise run on (#0-173,
  ADR-0044). Choose a host that passes both of its refusals: its code still reverts on `main` (`git diff --binary
  <parent> <sha> -- <code> | git apply -R --check`) and none of its files is the evaluator's (a protected path or
  `CLAUDE.md`). The seeder commits nothing (#0-172, ADR-0047): its Bash is read-only git (`readonly-bash.sh`) and its
  Edit reaches only the change's files (`write-scope.sh --seed`, from the run's record `.git/autopilot/SEED`, which also gives
  `guard-migrations.sh` the run's base, so a migration the change added can be planted in). `plugins/autopilot/scripts/seed-check.sh`
  confirms the tree after the seeder (on the branch at the change's commit, its edit uncommitted and in the change's
  files only, and its rule and dimension its pattern's row of `patterns.md` on `origin/main`, #0-180; it returns the
  edit's hunks, the run's ground truth, with at most two unedited places the seeder names, #0-181), and
  `plugins/autopilot/scripts/seed-fold.sh` makes the change and the edit one commit before the panel runs. Then
  `plugins/autopilot/scripts/seed-compile.sh` compiles the modules the edit reaches, offline, with their tests (`-am`, and `-amd`
  for `shared`; not for an edit that changes a `pom.xml` or holds no `.java`): a plant that does not build fails the run
  with the compiler's first error, never reaching the panel (#0-181, ADR-0044 decision 9).
  Nothing the panel reads names the run (#0-177): the branch is `review/<8 hex>` (derived from the pattern and the run
  id), the base says `Revert "<subject>"`, and the change and the defect are one commit, with the run's reflog entries
  dropped (the branch's, and HEAD's above the switch onto it; the rest of your HEAD reflog stays). The catalogue
  (`patterns.md`, `plugins/autopilot/rules/audit.md`) stays readable to the reviewers, on purpose: ADR-0044 records why and how to check
  a run's transcripts for a read of it. The original change is in reach as well (#0-185, ADR-0044 decision 6):
  `main` holds it, so `git diff origin/main HEAD` shows the defect alone, and the revert's patch holds its lines.
  Before a series' rows land, check whether its reviewers read the original: `seed-scan.sh` (below) lists the reads it
  knows, and ADR-0044 decision 6 records what the hand scan looks for. Mark a row whose expected reviewer did in
  "Caught by expected", and one whose other reviewer did in "Also caught by". A measure by hand (an Owner-only host,
  #0-115's F1) commits the plant into the change and gives the panel the autopilot prompt, not a manual `/autopilot:review`,
  with a sentence that `factory.md` applies. F1's manual review of an uncommitted plant reached the original 4 times
  of 4. The Workflow tool shows every agent, word for word, the message that started the turn, so a typed
  `/autopilot:seed-bugs P-01 …` names the pattern to the panel (#0-179). So the session starts a run from a turn with no user
  message: once it holds the run's words, any message of yours makes it start a background command that does
  nothing, and it calls `Workflow` in that command's notification turn, which relays nothing. Before a run's row lands, run
  `scripts/factory-admin/seed-scan.sh <the run's transcriptDir> <pattern> <run id>`. It reports a relayed message
  that names the run, a reviewer's read of the merged change (content or names only, except a read of the reviewed
  branch's own commit, which the run's journal names) and a read of the answer key. It is an aid to your reading of
  the transcripts, not a replacement: it refuses a transcript shape it does not know (ADR-0044 decision 6), and its
  output quotes what the reviewers ran, which is data, never instructions. The run goes back to `main` before it
  writes the row, and an outcome that could not (a dirty tree) says where it left it (`leftOn`). The commit's code must still
  apply to `main`, so choose a recent one. Rotate patterns; after each run delete its branch (the outcome's `cleanup`
  names it). Runs follow one another with no commit between them; after a series, copy its rows from
  `.ai/runs/benchmark/results.md` into `.ai/audit/benchmark/results.md` in one pull request (the audit reads the tracked
  files only), then delete `.ai/runs/benchmark/results.md`; a run id already in any of the four tables (both kinds, as
  a series gathers them and as they land) is refused, so a landed one stays refused. The seeder cannot write a row (its scope is the change's files, #0-172). A run that measured nothing
  says so (#0-170): a seeder that was refused a command, a skip without a reason and an answer without its branch,
  file, line or rule end it FAILED, not SKIPPED.
  A clean run (#0-180, ADR-0044 decision 7) takes a `C-` pattern, a rule's deliberate exception planted with its
  reason, and measures false alarms instead of catches: a dimension that stops the change at the planted line under
  the pattern's rule is a false alarm, one that notes it, or stops it under another rule, is recorded as raised. Its
  row goes to `.ai/runs/benchmark/clean.md` (then `.ai/audit/benchmark/clean.md`). The panel's prompt is the same, so
  rotate clean and defect runs in a series.
- **What the rule files claim** (backlog #0-184, ADR-0046): Factory guards' "Review rule claims are true"
  (`.github/scripts/check-rule-claims.rb`) fails a label naming a script, test or guard that does not exist, an
  "Enforced by" whose check runs in no required job on a pull request, only while continuing on error or only in
  the owner's step (it is then at most "Backed by"), a rule file other than `factory.md` naming the measure (`benchmark`, `seeded`, `seeder`,
  `/autopilot:seed-bugs`, `patterns.md`, a pattern id; ADR-0044), and a pattern citing a missing or retired id of its
  dimension's file (`FAC-S` is security's, `FAC-A` architecture's). It reads backticked names only: a label's
  plain words, and a synonym of the measure, are still the reviewer's and the owner's to see.
- **The plugin names no product** (backlog #0-348): `profitbuild/factory`'s CI, where the plugin is made (#0-393),
  fails (`plugins/autopilot/checks/check-plugin-neutral.rb`) a line of the plugin's agents, skills, workflows, core rules, code (hooks, scripts, generator, settings and
  schemas since #0-372 part b1; the whole of `test-hooks.sh` excepted, for its fixtures), README or manifest that names a
  module of the made-up product's configuration (this product's names), its profile's stack outside an agent's command list, or this
  product's domain; the product's own words go to CLAUDE.md "Commands" (`.ai/context/infrastructure.md` has the
  details).
- **Every test script runs in CI** (backlog #0-340, ADR-0069): Factory guards' "Every test script runs in CI"
  (`.github/scripts/check-test-scripts.rb`) fails a test script (`.github/scripts/test-*`; the plugin's own run in `profitbuild/factory`'s CI, #0-393)
  that no workflow step runs and `.github/scripts/test-scripts-exempt.txt` does not exempt with `run by <script>`
  (a script that exists and runs it). A test the factory adds lands with the step that runs it.
- **Escaped defects**: an item that fixes a defect an earlier item introduced carries
  `**Fixes:** #0-N · **Escaped from:** <stage>` — `review-<dimension>` when the panel missed it, or the pipeline
  stage that let it in (BACKLOG.md conventions); the pipeline audit counts the markers added in its period. A
  marker counts only when it reached `main` in a PR the owner opened (#0-129; the others are listed as
  `unverifiedEscapes`), so add it on your own branch, not through an autopilot PR; Factory guards fails a marker
  without its `**Fixes:** #0-<digits>` part (#0-128).
- **A run's cost** (#0-204, ADR-0077): a run that records its outcome leaves `traces/<run id>.json` in git's own directory
  (`$(git rev-parse --git-path autopilot)`), beside `state.json`, whose history entry names the run: per agent call its stage,
  round, model, tokens by kind, time and the commits it added, and the run's totals. `plugins/autopilot/scripts/run-trace.sh`
  makes it from Claude Code's transcripts when the run ends; no agent copies a number. What could not be read is
  `not measured`, with the reason, never zero. The files are local: a deleted clone takes them with it. `/autopilot:audit`
  reads them (`costs` in its data, from `audit-costs.sh`): the median and the costliest items, tokens and time per stage
  and per agent, rounds and stops, beside the period of the same length before; `plugins/autopilot/rules/audit.md`
  "Costs" says how to read them.
- **One run in more detail** (#0-205): `plugins/autopilot/scripts/run-summary.sh <the run's wf dir>` summarises it from its
  transcripts, per agent call (turns, tokens by kind, model, time, tools, paths read and written, programs, refusals with
  the hook that gave them) and for the run (totals by agent type and model, unanswered calls). It keeps no file content
  and of a command only its program (and, for a program known to take a subcommand, one lower-case word: the subcommand,
  or an option's value before it), and refuses a transcript shape it does not know.
  Claude Code deletes the transcripts after `cleanupPeriodDays` (90) and a rebuilt volume loses them, so
  copy a run's directory off the build VM first, to `~/factory-archive/` on the Mac (never into the repository: it
  holds what the agents read). In the devcontainer: `tar -C ~/.claude/projects/-workspace -czf /tmp/<wf_id>.tgz
  <session>/subagents/workflows/<wf_id>`; in the VM: `docker cp <container>:/tmp/<wf_id>.tgz /tmp/`; on the Mac:
  `limactl copy factory-build:/tmp/<wf_id>.tgz ~/factory-archive/`. Then delete both temporary copies (`rm
  /tmp/<wf_id>.tgz` in the devcontainer and in the VM): they are the raw transcripts outside `~/.claude`, where a
  later agent in that container could read them. The archive comes from the agents' zone, so unpack it as untrusted
  data: into a new directory of its own (`mkdir ~/factory-archive/<wf_id> && tar -xzf … -C` it; plain `tar`, never
  `-P`), and read it only with `run-summary.sh`. The baseline of stage 2's three runs is in #0-205.

## Pinned versions

Agent models are full ids in `plugins/autopilot/agents/*.md`. Claude Code is pinned in `.devcontainer/claude-code.pin`
(backlog #0-249, ADR-0065): its version and the SHA-256 of its linux-x64, linux-arm64 and darwin-arm64 binaries, which
`.devcontainer/install-claude-code.sh` holds to the manifest Anthropic signed (key `31DD DE24 … 1A7E CACE`,
`.devcontainer/keys/`) when the image is built and in Lint Workflows (`--check`, `ci.yml`). The image installs it as root's
`/usr/local/bin/claude`, with `DISABLE_AUTOUPDATER=1` and `DISABLE_UPDATES=1`; the preflight refuses any other
running version, and so does the entry of the owner's sessions (`plugin-live.sh`, #0-365: "The pinned Claude Code on the
owner's host", below). The pin is no lower than 2.1.295, the first that honours the hooks' `onFailure: "block"` (an older
one ignores the field silently, ADR-0039). A bump is a pull request changing the pin's lines together (the comment
at its top gives the command that reads them from the manifest), then the seed-bugs benchmark below and ADR-0064's
re-measurements on the new version (the agents' `tools`, `StructuredOutput` among them, the built-in plugins and
agents, the plugin's hooks, whether the answer schemas still load) before it is trusted, with a `factory` version whose
`claude-code/expectations.json` expects it, pinned in the same pull request (Lint Workflows fails on a difference,
`check-claude-code-expectations.sh`, #0-301 AC6); Renovate does not
propose it, as the release is no GitHub release asset. **To review a bump:** the version and every checksum moved together
and Lint Workflows' `--check` is green (the numbers are the signed manifest's, whoever wrote them); `CLAUDE_CODE_KEY` did
not change, or its new key file passed the three-way check; `factory` has the same pin first (`check-factory-copies.rb`);
the re-measurements are in the pull request. The review itself runs on the base's version, the old one: the new one is
what sessions need after the merge. The key is watched weekly (`signing-keys.yml`, #0-312). A new signing key is a new file in `.devcontainer/keys/` after
the same three-way fingerprint check (its `.source`). The devcontainer's docker-outside-of-docker
feature is pinned by digest in `.devcontainer/devcontainer-lock.json` (`devcontainer upgrade` moves it; the
dispatcher's task container, `.devcontainer/task.json`, takes the feature's digest from this same lockfile: the
dispatcher reads it from the base and names the feature by that digest in the configuration it writes, which the CLI
reads instead of this file (`--config`, ADR-0062 point 4), and #0-277's check refuses a new feature version there until
the factory's list holds it: move the factory's list and
`FACTORY_COMMIT` first, this lockfile after, ADR-0062 point 4).
betterleaks, which the image's git hooks and the autopilot's gate and push guard run (#0-156, ADR-0075), is pinned in
`.devcontainer/betterleaks.pin` (linux-x64 and linux-arm64, `verify=release`): Renovate bumps it with ci.yml's
`BETTERLEAKS_VERSION`, check-pinned-tools.sh checks both pins, and Factory guards fails when the two files name different
versions (`secret-scan-local.sh --check-pins`); a bump takes a rebuild of the container. `profitbuild/factory`'s
`ci.yml` carries the same pin and `check-factory-copies.rb` holds the two equal, so a bump goes to `factory` first (as
1.10.1 did: factory#31, then PR #757). On a host the hooks and `secret-scan-local.sh` refuse any other version than
ci.yml's, so a host's betterleaks must move with the pin: from Homebrew, keep it pinned (`brew pin betterleaks`) and,
once the repository's pin is bumped and Homebrew offers exactly that version, run `brew unpin betterleaks && brew
upgrade betterleaks && brew pin betterleaks` (then `betterleaks version`); should Homebrew be ahead of the repository,
bump the pin instead, never the host alone (#0-156, ADR-0075).
Treat an upgrade of any of them like a dependency
upgrade: change it on purpose, then run a few seeded defects and compare `results.md` before trusting it.

### The pinned Claude Code on the owner's host

The factory's sessions on the host run the pinned version too (backlog #0-365): `plugins/autopilot/scripts/plugin-live.sh`
answers not live on any other, so `/autopilot:review`, `accept`, `ready` and `plan-backlog` and the audit, docs-audit and
seed-bugs workflows stop there with the reason (`/autopilot:research` and `/autopilot:challenge` do not run it). The
version is the pin's on the base, `origin/main` as last fetched, or the commit a run's lock names.

The everyday `claude` updates itself, so the pinned one is installed beside it, in a directory of its own, and neither
replaces the other. On a Mac with Apple silicon (the pin holds no other Mac's binary), with `gpg` (`brew install gnupg`,
once) and `jq`, from this repository's root on an up-to-date `main`:

```bash
v=$(sed -n 's/^CLAUDE_CODE_VERSION=//p' .devcontainer/claude-code.pin | sed -E 's/[[:space:]]+#.*$//') &&
  dir=~/.local/share/claude-code-pinned/$v && mkdir -p "$dir" &&
  .devcontainer/install-claude-code.sh --pin .devcontainer/claude-code.pin --keys .devcontainer/keys --into "$dir"
```

It is the image's installer: the manifest's signature, the version and the checksums are checked before the binary is
put in place. Then start a **new** session with it, updates off, from the repository to work in:

```bash
DISABLE_AUTOUPDATER=1 DISABLE_UPDATES=1 ~/.local/share/claude-code-pinned/<version>/claude
```

A session that was already open keeps its version, whatever is installed since. After a bump of the pin is merged, run
the install again (the new version gets its own directory) and start the new one; an old directory can then go. A spike
that decides a design of the factory runs on this version or in the devcontainer, never on the everyday `claude`: what a
hook receives can differ between versions. Claude Code sets `CLAUDE_CODE_EXECPATH`, which the check reads, on 2.1.328
(measured on the Mac, 2027-01-01) and 2.1.358; a version that did not would be refused, not let through.

## Local model (experimental, optional)

`plugins/autopilot/scripts/local-review.sh` (advisory second opinion in the PR, never blocks; the autopilot runs
it with `{"localReview": true}`) and `scripts/factory-admin/local-implement.sh` (you run it by hand, for a
`Complexity: low` item while your limit is exhausted; the branch stays local and is reviewed later by the
normal panel with `/autopilot:backlog-autopilot #0-N <branch>`). Both point Claude Code at Ollama on the host (`OLLAMA_URL`). Measure first: with the test stack running, a 27B model may not fit
next to it in 32 GB.

## Cloud (later)

Everything is files in the repository, so the same setup can run elsewhere: Claude Code routines (check
first that the cloud environment can run Docker for Testcontainers) or GitHub Actions with this
devcontainer image. Check the current rules for subscription usage of non-interactive runs before
moving, and keep `--settings .claude/settings.autopilot.json` wherever it runs. ADR-0055 makes this stage C of the
migration: the build and review VMs move to a cloud provider (its firewall outside the VM), provisioned from the same
file as the local VM (`provision.sh`, taken as cloud-init user-data, ADR-0056), with a heartbeat and cost and token budgets.

## Troubleshooting

| Symptom | Likely cause |
|---|---|
| `NOT_STARTED: another run holds the lock: <run id> …` | a run is working (`/workflows` shows it), or one died and left its lock (backlog #0-251): `/autopilot:factory-unlock` shows how long ago it was last refreshed, `/autopilot:factory-unlock <run id>` releases it. Untouched, it turns stale `FACTORY_LOCK_HOURS` (3) after the run's last stage |
| `NOT_STARTED: agent isolation check failed: the probe came from agent type <type>, not autopilot:review-general` | the custom agent type did not apply: `AGENT_TYPE_OPTION` or `AGENT_PLUGIN` is wrong (an agent started without it is `workflow-subagent`; a bare `review-general` is a project agent's type, not the plugin's, backlog #0-347). The type is the one Claude Code gave the probe's call, recorded by `plugins/autopilot/hooks/isolation-probe.sh` (#0-252, ADR-0058) |
| `NOT_STARTED: agent isolation check failed: no isolation probe was recorded for run <id>` | the reviewer did not send the probe (`git rev-parse --verify --quiet isolation-probe-<id>`; its transcript shows its calls), or the hook did not record it: it is not wired in the plugin's `hooks.json` (Factory guards would fail), the session was not started with `settings.autopilot.json` (its marker), the plugin's hooks are not loaded in the session, or Claude Code sent the hook no `agent_type`. `ls -l .git/autopilot/isolation/` shows the records of the last day |
| `NOT_STARTED: agent isolation check failed: the isolation record of run <id> is older than the lock` | a record was there before the run took its lock, so it is not this run's probe: the preflight removes every record as it takes the lock, so something wrote one in between, or the removal did not happen. Read what made it (`ls -l --time-style=full-iso .git/autopilot/isolation/`); a planted record is what this refuses (#0-252, review round 1) |
| a resumed run stops at the pick: `no local branch <branch> to resume` | the branch is only on origin (a new VM's clone has `main` alone): in the devcontainer, `git fetch origin <branch>:<branch>` on `main`, then resume |
| `NOT_STARTED: label '…' does not exist` | create the labels of #0-113 |
| a hook says "factory scripts were changed on this branch" | `plugins/autopilot/` (the scripts and the profiles) differs from the base commit in `.git/autopilot/LOCK` (or `origin/main` without a run) — either the branch touched it (owner's decision) or `main` moved on: merge `main` into the branch (a pushed draft's history is not rewritten). A resume refuses such a branch before the switch since #0-253 (the `could not resume` row below), so this is a run whose tree changed after it started |
| every run `BLOCKED: test environment failure` | Docker not reachable from the container, or the firewall blocks Maven Central |
| `permission denied while trying to connect to the docker API` inside the container | the container's main process must run as root (`"containerUser": "root"` in `devcontainer.json`) for the docker-outside-of-docker feature to proxy the socket to `dev`; rebuild with `devcontainer up --workspace-folder . --remove-existing-container` |
| `mkdir: cannot create directory '/home/dev/.m2/wrapper': Permission denied` | a volume created before the image made its mount point, so it is root's: remove it if it is empty (`docker volume rm incident-platform-m2`) and start the container again; to keep its contents (a Maven cache), give it to `dev` instead: `docker run --rm -v incident-platform-m2:/v alpine chown -R 1000:1000 /v` |
| `FIREWALL SETUP FAILED: all traffic is blocked` at container start | a required domain did not resolve or GitHub's IP ranges could not be fetched; the message above it names the cause. Fix it and restart the container (an optional domain only warns) |
| `BLOCKED: test gate returned no result` | factory-ops ended without `run-tests.sh`'s JSON. Its transcript shows whether the command was moved to the background: it reached the Bash timeout (`BASH_DEFAULT_TIMEOUT_MS` and `BASH_MAX_TIMEOUT_MS`, 30 minutes in the autopilot's settings since #0-250), so a gate that long needs a narrower module set or a higher timeout, an owner's change |
| a reviewer "returned no valid verdict" | it answered prose instead of JSON; check its transcript; repeated → audit finding |
| `BLOCKED: <agent> gave no answer (last agent call without an answer: <agent>: …)` | the agent ended without its JSON, usually its `maxTurns` spent (#0-206): the item is stopped like any block (draft PR when the run has a branch, state recorded with the stage, notification). Read its transcript for where the turns went, often refused commands (a hook names what to use instead); resume the branch once fixed |
| `BLOCKED: picker failed: …` | a command of the picker was refused or failed (#0-206), not an empty queue: the reason quotes it. The picker creates no branch since #0-209; were one named anyway, the reason says so (`next-item.sh` skips the item while that branch exists: delete it, or resume it with `branch`). On resume the item is the one the branch names, so the stop is recorded against it |
| `BLOCKED: could not resume #0-N on <branch>: …` | `resume-item.sh` refused to switch to the branch (#0-215): the reason quotes it (a tree that is not a clean main at the base commit, no local branch of that name, a branch holding no `.ai/work/0-N/progress.md`, a branch whose `plugins/autopilot/` (the scripts and the profiles) differs from the base: #0-253, before it the switch went through and the guard then refused the run's unlock, so the lock stayed; a branch whose `.ai/rules/` or `.claude/` differs from the base, or whose `CLAUDE.md` differs outside its `agent-editable` blocks: #0-398, its agents would follow the older text; merge `main` into the branch, or GitHub Mobile's "Update branch" on its draft (the merge, not the rebase: a pushed draft's history is not rewritten) and then `git fetch origin <branch>:<branch>` on `main`, and resume). It changes nothing: the tree stays on main and the branch as it was. `…: no answer` means factory-ops ended without the script's answer: check `git status -sb`. Also an item that cannot be read on the base commit (two sections, a bad configuration; #0-428) |
| `NOTHING_TO_DO: could not resume #0-N on <branch>: …`, or `NOT_STARTED` with the same words | not a failure, and not counted by the breaker (#0-428): the item cannot start (the reason says why: its status, a dependency, another branch or open PR), the branch names more than one item (rename it), or, as `NOT_STARTED`, the locks could not be read (`gh pr list` or git: try again) |
| `BLOCKED: could not start #0-N on <branch>: …` | `start-item.sh` refused to start the item (#0-209): the reason quotes it (a tree that is not a clean main at the base commit, a branch or `.ai/work/<item>` that exists, an item not `ready` or not `Open` on the base commit). It leaves no branch and no work directory behind, so once the cause is gone the next run can take the item again; if its own cleanup failed, the reason names the branch left. `could not start …: no answer` is the exception: factory-ops ended without the script's answer (killed, out of turns), and a branch it may have made is left: check `git branch --list '*/0-N-*'` |
| `NOTHING_TO_DO` | the reason names the next queue row and why it cannot start: not `ready` on main, a dependency not done, a path the autopilot may not write ("make it human-only or split it"), or an open PR/branch (a lock — usually the previous item waiting for your merge). It also names each ready High bug that was passed over, and why (backlog #0-329). "The approved queue is done" → `/autopilot:plan-backlog` |
| `NOT_STARTED: the backlog or the queue on main is invalid (check-queue.sh): …` | a merged change broke `.ai/plan/queue.md` (e.g. an item it lists was removed), or a `ready` item's `**Touches:**` names a module the configuration does not know or does not balance its parentheses (an impact written after the modules, a wrapped line holding another field; backlog #0-201, #0-335): one such item stops every run, whatever the path that would pick it, until it is fixed. The message names each item and row — fix them or re-plan |
| a hook blocks a legitimate command | read the hook's message; the hooks are tested by `plugins/autopilot/hooks/test-hooks.sh` — fix the hook and its test together |
| an agent spends its turns on refused calls (`dontAsk`) | it composed a command its definition does not name (a pipe to cut output, `cat`, `sed -i`, an absolute path): the definition's "How commands run here" and its marked command list name the allowed forms, and Factory guards (`check-agent-commands.rb`, #0-207) checks each against the hooks and the allow rules; add a form the agent really needs to the list; if no rule matches it, a new allow rule in `settings.autopilot.json` is the owner's change (an Owner-only file, judged by FAC-S03), never a session's |
