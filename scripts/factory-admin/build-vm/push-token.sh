#!/usr/bin/env bash
# ============================================================
# Owner-run, on the Mac (scripts/factory-admin/). Keeps the autopilot's VM supplied with the app's hour token and the
# ntfy topic (backlog #0-116, ADR-0079): the key stays on the Mac, and no directory of the Mac is mounted into the VM.
#
#   push-token.sh           beside `dev-token.mjs --app autopilot --watch`, as long as the autopilot runs; Ctrl-C stops
#                           it and removes both files from the VM
#   push-token.sh --once    sends what is there now, and exits: 1 when the VM did not take it or there is no token
#
# It reads the directory dev-token.mjs writes, ~/.local/state/profitbuild-autopilot (`token`, and `ntfy-topic`, the
# owner's), and writes the same two names into the same directory of `factory`'s home in the VM, which devcontainer.json
# mounts read-only at /run/factory-token through ${localEnv:HOME}, as it mounts the Mac's.
#   - A changed file is sent within PUSH_TOKEN_POLL seconds (5): dev-token.mjs revokes the token it replaces, so until
#     then git and gh in the VM hold a dead one. Everything is sent again each minute, changed or not, so a VM made anew
#     or restarted is supplied without a restart of this script.
#   - A file gone from the Mac (dev-token.mjs stopped, or refused what GitHub answered) is removed from the VM.
#   - The values go by stdin only, never in an argument (`ps` shows those) nor in a message.
#   - They are written in the VM as `factory`, never as root: a link planted in factory's home then redirects nothing
#     factory could not write itself (ADR-0057). Each is a new file renamed into place, so a reader sees no half of one.
#     Mode 0644: the container's `dev` is a subordinate uid of factory's, another user than the file's owner, and factory's
#     home (0750, set by provision.sh and checked by create.sh) keeps the VM's other users out.
# What it does not do: hide the token from code that runs in the VM (named in the ADR).
# Tested by .github/scripts/test-push-token.sh.
# ============================================================
set -uo pipefail

NAME=autopilot
SRC=$HOME/.local/state/profitbuild-autopilot
POLL=${PUSH_TOKEN_POLL:-5}
RESEND=60

say() { echo "push-token.sh: $*" >&2; }
case "$#:${1-}" in 0:) once=no ;; 1:--once) once=yes ;; *) say "usage: push-token.sh [--once]"; exit 2 ;; esac
[[ $POLL =~ ^[1-9][0-9]*$ ]] || { say "PUSH_TOKEN_POLL '$POLL' is not a number of seconds"; exit 2; }
command -v limactl >/dev/null || { say "limactl not found (brew install lima)"; exit 1; }

# read_value <name>: the file's one line, nothing when the file is not there; 1 when it is not a plain file of one
# printable word, which nothing here should be.
read_value() {
  local file=$SRC/$1 value
  [ -e "$file" ] || [ -L "$file" ] || return 0
  [ -f "$file" ] && [ ! -L "$file" ] || { say "$file is not a regular file"; return 1; }
  # Gone between the test and the read: dev-token.mjs removed it, the next look sees that.
  value=$(cat "$file" 2>/dev/null) || return 0
  [[ $value =~ ^[A-Za-z0-9._-]+$ ]] || { say "$file does not hold one word"; return 1; }
  printf '%s' "$value"
}

# send <token|ntfy-topic> <value>: the value on stdin; an empty one removes that file. A directory of that name, which
# code in the VM can make, goes first: mv would put the file into it. That code can make it again at once, or a link to
# one, so the result is judged last: a plain file there, or nothing after a removal, or the call fails and nothing is
# said to be sent or removed.
send() {
  # shellcheck disable=SC2016 # expanded by the VM's shell, with the argument after `_`
  printf '%s' "$2" | limactl shell --workdir / "$NAME" sudo -u factory -H sh -c '
    d=${HOME:?}/.local/state/profitbuild-autopilot
    f=${d:?}/${1:?}
    [ ! -d "$f" ] || rm -rf -- "$f" || exit 1
    mkdir -p -- "$d" && t=$(mktemp -- "$f.XXXXXX") || exit 1
    cat > "$t" && chmod 0644 "$t" && mv -f -- "$t" "$f" || { unlink "$t"; exit 1; }
    if [ -L "$f" ] || [ ! -f "$f" ]; then rm -f -- "$f/${t##*/}"; exit 1; fi
    [ -s "$f" ] || { unlink "$f" && [ ! -e "$f" ] && [ ! -L "$f" ]; }' _ "$1" >/dev/null 2>&1
}

# push <all|changed>: both files read and sent; what the VM holds afterwards in sent_*, `?` when that is unknown.
sent_token='?' sent_topic='?' reached=''
push() {
  local token topic ok=yes
  # Refused on the Mac: nothing of it may stay in the VM either.
  token=$(read_value token) || token=''
  topic=$(read_value ntfy-topic) || topic=''
  if [ "$1" = all ] || [ "$token" != "$sent_token" ]; then
    if send token "$token"; then
      if [ "$token" != "$sent_token" ]; then
        if [ -n "$token" ]; then say "token sent"
        else say "no token on the Mac, so none in the VM: is dev-token.mjs --app autopilot --watch running?"; fi
      fi
      sent_token=$token
    else sent_token='?' ok=no; fi
  fi
  if [ "$1" = all ] || [ "$topic" != "$sent_topic" ]; then
    if send ntfy-topic "$topic"; then sent_topic=$topic; else sent_topic='?' ok=no; fi
  fi
  # Said once when it changes, not at every look.
  if [ "$ok" = no ] && [ "$reached" != no ]; then say "the VM $NAME does not answer or did not take the file (limactl list): trying again every $POLL s"; fi
  reached=$ok
  [ "$ok" = yes ]
}

if [ "$once" = yes ]; then
  push all && [ -n "$sent_token" ]
  exit
fi

pause=''
# shellcheck disable=SC2329 # called by the trap
stop() {
  trap - EXIT INT TERM HUP
  # Waited for with its message dropped: bash would report the killed sleep as "Terminated".
  [ -z "$pause" ] || { kill "$pause"; wait "$pause"; } 2>/dev/null
  # Both tried, whatever the first answers.
  local gone=yes
  send token '' || gone=no
  send ntfy-topic '' || gone=no
  if [ "$gone" = yes ]; then say "stopped; token and topic removed from the VM"
  else say "stopped; the VM $NAME did not answer or did not remove them, so its copies may stay (the token dies within the hour, the ntfy topic does not)"; fi
  exit 0
}
trap stop EXIT INT TERM HUP
last=-$RESEND
while :; do
  if [ $((SECONDS - last)) -ge "$RESEND" ]; then push all; last=$SECONDS; else push changed; fi
  # In the background and waited for, so that a signal is taken at once, not after the sleep.
  sleep "$POLL" & pause=$!
  wait "$pause"
done
