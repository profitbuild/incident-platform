#!/usr/bin/env bash
# ============================================================
# Tests for the limits of `factory`'s user slice on the build VM (backlog #0-315): provision.sh's factory_slice_limits,
# read from the file the way create.sh reads it, derives MemoryMax (MemTotal less max(1.5 GiB, 12 %)) from the VM's
# memory, with MemoryHigh written as infinity (no throttling: #0-315's AC2 trial) and TasksMax 16384, and refuses a
# MemTotal that is not a number or a VM that would leave
# factory less than 4 GiB; and provision.sh writes the result into a drop-in of user-<factory's uid>.slice under /etc,
# before the reload and before factory's lingering session starts. And create.sh's check_slice_limits, which reads
# those limits back from systemd on the VM, run against a stub `vm` that drains its stdin as ssh does (backlog #0-319).
# Run: .github/scripts/test-factory-slice-limits.sh   (also run by .github/workflows/factory-guards.yml)
# ============================================================
set -uo pipefail

SRC=$(cd "$(dirname "$0")/../.." && pwd)
PROVISION=$SRC/scripts/factory-admin/build-vm/provision.sh
CREATE=$SRC/scripts/factory-admin/build-vm/create.sh
failures=0
ok()   { echo "  ok: $1"; }
fail() { echo "::error::$1"; failures=$((failures+1)); }

echo "factory_slice_limits (provision.sh)"
# The function as create.sh reads it: from its first line to the first line that is `}`.
body=$(sed -n '/^factory_slice_limits() {/,/^}$/p' "$PROVISION")
[ "$(grep -c '^factory_slice_limits() {' "$PROVISION")" = 1 ] || { echo "::error::provision.sh defines factory_slice_limits not exactly once"; exit 1; }
[ "$(tail -n 1 <<<"$body")" = "}" ] || { echo "::error::no closing line of factory_slice_limits in provision.sh"; exit 1; }
eval "$body"

# expect <name> <MemTotal kB> <MemoryMax kB>
expect() {
    local out rc want
    out=$(factory_slice_limits "$2" 2>&1); rc=$?
    want=$(printf '[Slice]\nMemoryHigh=infinity\nMemoryMax=%sK\nTasksMax=16384' "$3")
    if [ "$rc" -ne 0 ]; then fail "$1: exit $rc ($out)"
    elif [ "$out" != "$want" ]; then fail "$1: got $(tr '\n' ' ' <<<"$out"), wanted $(tr '\n' ' ' <<<"$want")"
    else ok "$1"; fi
}
# refused <name> <MemTotal> <text the error must hold>
refused() {
    local out rc
    out=$(factory_slice_limits "$2" 2>&1); rc=$?
    if [ "$rc" -eq 0 ]; then fail "$1: accepted ($out)"
    elif ! grep -qF -- "$3" <<<"$out"; then fail "$1: error lacks '$3' ($out)"
    else ok "$1"; fi
}

# The build VM as it is (factory-build.yaml's 12 GiB, MemTotal read there on 2026-11-22): 12 % is below 1.5 GiB.
expect "a 12 GiB VM keeps the 1.5 GiB reserve"           12221396 10648532
# A 16 GiB VM (M5's two slots): 12 % is above 1.5 GiB and takes over.
expect "a 16 GiB VM keeps a 12 % reserve"                16777216 14763951
expect "a VM that leaves factory exactly 4 GiB passes"    5767168  4194304
refused "a VM that leaves factory 1 kB under 4 GiB fails" 5767167 "below the 4 GiB a gate needs"
refused "a 4 GiB VM fails"                                4194304 "below the 4 GiB a gate needs"
refused "a VM smaller than the reserve fails"             1048576 "below the 4 GiB a gate needs"
refused "an empty MemTotal fails"                         ""      "is not a number of kB"
refused "a MemTotal with a unit fails"                    "12221396 kB" "is not a number of kB"
refused "a negative MemTotal fails"                       "-12221396" "is not a number of kB"

echo "provision.sh writes it"
# Each line as provision.sh has it, then its order: the drop-in written before the reload that applies it, and both
# before factory's session starts (enable-linger), so its daemon starts inside the limits on a new VM.
line_of() { grep -nF -- "$1" "$PROVISION" | head -1 | cut -d: -f1; }
# shellcheck disable=SC2016 # provision.sh's own lines, matched as text: their $… are that file's, never this shell's
{
    read_mem=$(line_of 'limits=$(factory_slice_limits "$(awk '"'"'$1 == "MemTotal:" { print $2 }'"'"' /proc/meminfo)") || exit 1')
    written=$(line_of '> "/etc/systemd/system/user-$factory_uid.slice.d/50-factory-limits.conf"')
    owned=$(line_of 'chown root:root "/etc/systemd/system/user-$factory_uid.slice.d/50-factory-limits.conf"')
    moded=$(line_of 'chmod 0644 "/etc/systemd/system/user-$factory_uid.slice.d/50-factory-limits.conf"')
    linger=$(line_of 'loginctl enable-linger "$FACTORY_USER"')
}
reload=$(awk -v w="${written:-0}" 'NR > w && /^systemctl daemon-reload$/ { print NR; exit }' "$PROVISION")
if [ -z "$read_mem" ]; then fail "provision.sh does not derive the limits from /proc/meminfo's MemTotal"; else ok "the limits come from MemTotal"; fi
if [ -z "$written" ] || [ -z "$owned" ] || [ -z "$moded" ]; then
    fail "provision.sh does not write a root-owned 0644 drop-in of user-\$factory_uid.slice"
else ok "a root-owned 0644 drop-in of factory's slice"; fi
if [ -n "$read_mem" ] && [ -n "$written" ] && [ -n "$reload" ] && [ -n "$linger" ] \
    && [ "$read_mem" -lt "$written" ] && [ "$written" -lt "$reload" ] && [ "$reload" -lt "$linger" ]; then
    ok "derived, written, reloaded, then factory's session"
else
    fail "the order is not MemTotal ($read_mem) < drop-in ($written) < daemon-reload ($reload) < enable-linger ($linger)"
fi

echo "check_slice_limits (create.sh)"
# Backlog #0-319: the read-back only a real VM ran. Its first version read the keys in a loop whose `vm` calls drained
# the loop's input, so it checked the first key alone and passed. Read from create.sh as the derivation is read from
# provision.sh: defined once, from its first line to the first line that is `}`.
check_fn=$(sed -n '/^check_slice_limits() {/,/^}$/p' "$CREATE")
[ "$(grep -c '^check_slice_limits() {' "$CREATE")" = 1 ] || { echo "::error::create.sh defines check_slice_limits not exactly once"; exit 1; }
[ "$(tail -n 1 <<<"$check_fn")" = "}" ] || { echo "::error::no closing line of check_slice_limits in create.sh"; exit 1; }

# The build VM's limits as provision.sh derives them (the MemTotal of factory-build.yaml's 12 GiB VM, as above).
VM_MEM=12221396
VM_LIMITS=$(factory_slice_limits "$VM_MEM")
VM_UID=1001
# What systemd reports for each key while the drop-in is in effect: a size in bytes, anything else as written.
right_values() {
    local key value
    while IFS='=' read -r key value; do
        case $key in '[Slice]' | '') continue ;; esac
        case $value in *[0-9]K) echo "$key=$(( ${value%K} * 1024 ))" ;; *) echo "$key=$value" ;; esac
    done <<<"$VM_LIMITS"
}
# run_check <function body> <reported KEY=VALUE lines> [fails]: the body run in a subshell against stubs. The stub `vm`
# reads all of its stdin first, as `limactl shell` (ssh) does, then answers `systemctl show user-<uid>.slice -p <key>
# --value` from the reported values, or fails when asked to; boundary_fail prints and exits, as create.sh's does.
run_check() {
    (
        REPORTED=$2
        VM_FAILS=${3:-}
        # shellcheck disable=SC2329 # called by check_slice_limits, which reaches this shell only through eval below
        boundary_fail() { echo "boundary: $*"; exit 1; }
        # shellcheck disable=SC2329 # called by check_slice_limits, which reaches this shell only through eval below
        vm() {
            cat >/dev/null
            [ -z "$VM_FAILS" ] || return 1
            [ "$1 $2 $3 $4 $6" = "systemctl show user-$VM_UID.slice -p --value" ] || { echo "unexpected vm call: $*"; return 1; }
            sed -n "s/^$5=//p" <<<"$REPORTED"
        }
        eval "$1"
        check_slice_limits "$VM_UID" "$VM_LIMITS" "$VM_MEM"
        echo "passed"
    ) 2>&1
}
# check_case <name> <body> <reported> <"" or fails> <text the output must hold>
check_case() {
    local out
    out=$(run_check "$2" "$3" "$4")
    if grep -qF -- "$5" <<<"$out"; then ok "$1"; else fail "$1: wanted '$5', got: $(tr '\n' ' ' <<<"$out")"; fi
}

keys=$(grep -c '^[A-Za-z][A-Za-z]*=' <<<"$VM_LIMITS")
[ "$keys" -ge 3 ] || fail "provision.sh's limits hold $keys keys, fewer than the 3 these tests expect"
check_case "the values systemd reports pass" "$check_fn" "$(right_values)" "" "passed"
while IFS='=' read -r key _; do
    check_case "a wrong $key fails" "$check_fn" "$(right_values | sed "s/^$key=.*/$key=1/")" "" "user-$VM_UID.slice has $key=1"
done < <(right_values)
check_case "a vm that does not answer fails" "$check_fn" "$(right_values)" fails "cannot read"
# The guard against a loop cut short: without </dev/null the stub drains the loop's input after its first key, and the
# count of keys checked must then refuse instead of passing.
redirect=' </dev/null)'
drained=${check_fn//"$redirect"/)}
if [ "$drained" = "$check_fn" ]; then
    fail "check_slice_limits's vm call has no </dev/null to remove"
else
    check_case "a loop that checks fewer keys than given fails" "$drained" "$(right_values)" "" "checked 1 of the $keys limits"
fi

if [ "$failures" -gt 0 ]; then echo "$failures failure(s)"; exit 1; fi
echo "all passed"
