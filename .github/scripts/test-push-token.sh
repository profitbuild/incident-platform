#!/usr/bin/env bash
# ============================================================
# Tests for scripts/factory-admin/build-vm/push-token.sh (backlog #0-116, ADR-0079), offline: `limactl` is a stub on PATH
# that records its arguments and runs the VM's command here, with a directory of the test's as factory's home. The
# token and the topic reach the VM, readable and whole; a changed one is sent again, one gone from the Mac is removed;
# neither value is ever in an argument or a message; what is not one word, or is a link, is not sent and is removed from
# the VM; a VM that does not answer is no success, and one that comes back is supplied; a stop removes both.
# Run: .github/scripts/test-push-token.sh   (also run by .github/workflows/factory-guards.yml)
# ============================================================
set -uo pipefail

SRC=$(cd "$(dirname "$0")/../.." && pwd)
SCRIPT=$SRC/scripts/factory-admin/build-vm/push-token.sh
WORK=$(mktemp -d) || exit 1
bg=''
trap '[ -z "$bg" ] || kill "$bg" 2>/dev/null; rm -rf "${WORK:?}"' EXIT
failures=0
ok()   { echo "  ok: $1"; }
fail() { echo "::error::$1"; failures=$((failures+1)); }
# check <name> <command…>: the command succeeds.
check() { local name=$1; shift; if "$@"; then ok "$name"; else fail "$name"; fi; }
not() { ! "$@"; }

MAC=$WORK/mac/.local/state/profitbuild-autopilot
VM=$WORK/vm/.local/state/profitbuild-autopilot
mkdir -p "$WORK/bin" "$MAC" "$WORK/vm"
cat > "$WORK/bin/limactl" <<STUB
#!/usr/bin/env bash
echo "\$*" >> "$WORK/args"
[ ! -e "$WORK/vm-down" ] || { cat >/dev/null; exit 1; }
[ "\$1 \$2 \$3 \$4 \$5 \$6 \$7 \$8" = "shell --workdir / autopilot sudo -u factory -H" ] || { echo "unexpected: \$*" >> "$WORK/unexpected"; exit 1; }
shift 8
HOME="$WORK/vm" exec "\$@"
STUB
chmod +x "$WORK/bin/limactl"
run() { HOME="$WORK/mac" PATH="$WORK/bin:$PATH" PUSH_TOKEN_POLL=1 "$SCRIPT" "$@" 2>"$WORK/last"; local rc=$?; cat "$WORK/last" >> "$WORK/messages"; return $rc; }
# plant <dir|link>: whenever a file is written in the VM, its name becomes a directory, or a link to one, just before the
# rename, as code running there could do after push-token.sh cleared it: a stub of mktemp, until `unplant`.
REAL_MKTEMP=$(command -v mktemp)
# shellcheck disable=SC2016 # the stub's own text: its $f and ${2%...} are the written file's, not this shell's
plant() {
    local make='mkdir -p "$f"'
    [ "$1" = dir ] || make="mkdir -p '$WORK/vm/planted'; ln -s '$WORK/vm/planted' \"\$f\""
    printf '#!/bin/sh\nf=${2%%.XXXXXX}\nunlink "$f" 2>/dev/null\n%s\nexec "%s" "$@"\n' "$make" "$REAL_MKTEMP" > "$WORK/bin/mktemp"
    chmod +x "$WORK/bin/mktemp"
}
unplant() { unlink "$WORK/bin/mktemp"; rm -rf "${VM:?}/token" "$VM/ntfy-topic" "$WORK/vm/planted"; }
copies() { grep -rl 'ghs_\|topicVALUE' "$WORK/vm"; }
holds() { [ -f "$1" ] && [ "$(cat "$1")" = "$2" ]; }
# within <seconds> <command…>: it succeeds before the time is out.
within() { local end=$((SECONDS + $1)); shift; until "$@"; do [ "$SECONDS" -lt "$end" ] || return 1; sleep 0.2; done; }
mode() { stat -c %a "$1" 2>/dev/null || stat -f %Lp "$1"; }

echo "push-token.sh --once"
echo ghs_FIRSTvalue1 > "$MAC/token"; echo topicVALUE9 > "$MAC/ntfy-topic"
check "exits 0 with a token"                   run --once
check "the token is in the VM"                 holds "$VM/token" ghs_FIRSTvalue1
check "the topic is in the VM"                 holds "$VM/ntfy-topic" topicVALUE9
check "readable by the container's dev (0644)" [ "$(mode "$VM/token")" = 644 ]
check "no temporary file is left"              [ "$(find "$VM" -type f | wc -l)" -eq 2 ]
unlink "$MAC/token"
check "no token on the Mac is no success"      not run --once
check "and the VM's is removed"                [ ! -e "$VM/token" ]
check "the topic stays"                        holds "$VM/ntfy-topic" topicVALUE9
echo ghs_FIRSTvalue1 > "$MAC/token"; run --once
printf 'two words\n' > "$MAC/token"
check "a file that is not one word is refused" not run --once
check "and leaves no token in the VM"          [ ! -e "$VM/token" ]
unlink "$MAC/token"; echo ghs_LINKEDvalue > "$WORK/elsewhere"; ln -s "$WORK/elsewhere" "$MAC/token"
check "a link is refused"                      not run --once
check "and what it points to is not sent"      [ ! -e "$VM/token" ]
unlink "$MAC/token"; echo ghs_FIRSTvalue1 > "$MAC/token"; touch "$WORK/vm-down"
check "a VM that does not answer is no success" not run --once
unlink "$WORK/vm-down"
# A write that fails in the VM: its chmod, a stub for this case alone.
printf '#!/bin/sh\nexit 1\n' > "$WORK/bin/chmod"; /bin/chmod +x "$WORK/bin/chmod"
check "a write that fails in the VM is no success" not run --once
check "and leaves no temporary file there"     [ -z "$(find "$VM" -name '*.??????')" ]
unlink "$WORK/bin/chmod"
# A directory in the file's place, or a link to one, as code in the VM could make.
mkdir "$VM/token"; echo x > "$VM/token/planted"
check "a directory in the token's place: sent"  run --once
check "and the token is the file"              holds "$VM/token" ghs_FIRSTvalue1
unlink "$VM/token"; mkdir "$WORK/vm/other"; ln -s "$WORK/vm/other" "$VM/token"
check "a link to a directory: sent"            run --once
check "and the token is the file, no link"     [ -f "$VM/token" -a ! -L "$VM/token" ]
check "and nothing is in the linked directory" [ -z "$(ls -A "$WORK/vm/other")" ]
for kind in dir link; do
    plant $kind
    check "a $kind made again while sending: no success" not run --once
    check "and nothing said to be sent ($kind)"   not grep -q 'sent' "$WORK/last"
    check "but that it was not taken ($kind)"     grep -q 'did not take the file' "$WORK/last"
    check "and no copy is left in it ($kind)"     [ -z "$(copies)" ]
    mv "$MAC/token" "$WORK/kept"
    check "the same while removing: no success ($kind)" not run --once
    check "and nothing said to be gone ($kind)"   not grep -q 'none in the VM' "$WORK/last"
    mv "$WORK/kept" "$MAC/token"
    unplant
done
check "an unknown argument is refused"         not run --watch

echo "push-token.sh (running)"
: > "$WORK/messages.running"
touch "$WORK/vm-down"
HOME="$WORK/mac" PATH="$WORK/bin:$PATH" PUSH_TOKEN_POLL=1 "$SCRIPT" 2>>"$WORK/messages.running" & bg=$!
check "it says the VM does not answer"         within 10 grep -q "does not answer" "$WORK/messages.running"
unlink "$WORK/vm-down"
check "a VM that comes back is supplied"       within 10 holds "$VM/token" ghs_FIRSTvalue1
echo ghs_SECONDvalue2 > "$MAC/.t"; mv "$MAC/.t" "$MAC/token"
check "a renewed token is sent"                within 10 holds "$VM/token" ghs_SECONDvalue2
unlink "$MAC/token"
check "a token gone from the Mac is removed"   within 10 [ ! -e "$VM/token" ]
echo ghs_THIRDvalue3 > "$MAC/token"
check "and a new one sent"                     within 10 holds "$VM/token" ghs_THIRDvalue3
# The same at a stop: a directory holding a copy goes with it.
unlink "$VM/ntfy-topic"; mkdir "$VM/ntfy-topic"; echo topicVALUE9 > "$VM/ntfy-topic/copy"
kill -TERM "$bg"; wait "$bg"; bg=''
check "a stop removes the token"               [ ! -e "$VM/token" ]
check "and the topic"                          [ ! -e "$VM/ntfy-topic" ]

plant dir
HOME="$WORK/mac" PATH="$WORK/bin:$PATH" PUSH_TOKEN_POLL=1 "$SCRIPT" 2>"$WORK/messages.planted" & bg=$!
check "a directory made again: said, running"  within 10 grep -q 'did not take the file' "$WORK/messages.planted"
kill -TERM "$bg"; wait "$bg"; bg=''
check "and at a stop"                          grep -q 'did not remove them' "$WORK/messages.planted"
check "nothing said to be removed"             not grep -q 'removed from the VM' "$WORK/messages.planted"
unplant

echo "what it shows"
check "limactl was called"                     [ -s "$WORK/args" ]
check "only as expected"                       [ ! -e "$WORK/unexpected" ]
check "no value in an argument"                not grep -q 'ghs_\|topicVALUE' "$WORK/args"
check "messages were written"                  [ -s "$WORK/messages.running" ]
check "no value in a message"                  not grep -q 'ghs_\|topicVALUE' "$WORK/messages" "$WORK/messages.running" "$WORK/messages.planted"

if [ "$failures" -gt 0 ]; then echo "$failures push-token case(s) failed."; exit 1; fi
echo "All push-token cases passed."
