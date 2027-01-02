#!/usr/bin/env bash
# ============================================================
# Tests for watch-signing-keys.sh and signing-key-issue.sh (backlog #0-152, #0-312), offline: gh and curl are stubs on PATH that serve a publisher's key
# file from a temporary directory; the keys are generated here with the real gpg. Without gpg the cases are
# reported as skipped (CI's runner has it).
# Run: .github/scripts/test-watch-signing-keys.sh   (also run by ci.yml's lint-workflows job)
# ============================================================
set -uo pipefail

SCRIPT="$(cd "$(dirname "$0")" && pwd)/watch-signing-keys.sh"
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
failures=0
ok()   { echo "  ok: $1"; }
fail() { echo "::error::$1"; failures=$((failures+1)); }

echo "watch-signing-keys.sh"
if ! command -v gpg >/dev/null 2>&1; then
    echo "  skipped: gpg is not installed (CI's runner runs these)"
    exit 0
fi

# gh stub: `api -H <accept> repos/<repo>/contents/<path>` serves $SRV/<repo>/<path>, or fails as a 404.
mkdir -p "$WORK/bin" "$WORK/srv" "$WORK/keys"
cat > "$WORK/bin/gh" <<'STUB'
#!/usr/bin/env bash
[ "$1" = api ] || { echo "gh stub: unexpected $*" >&2; exit 1; }
p=${4#repos/}; r=${p%%/contents/*}; f=${p#*/contents/}
[ -f "$SRV/$r/$f" ] || { echo "HTTP 404" >&2; exit 1; }
cat "$SRV/$r/$f"
STUB
# curl stub: serves $SRV/web/<host and path> of an https URL into -o's file; anything but the script's own closed form
# (https only, redirects too) is refused, so a looser call fails the cases.
cat > "$WORK/bin/curl" <<'STUB'
#!/usr/bin/env bash
case " $* " in *" --proto =https --proto-redir =https "*) ;; *) echo "curl stub: not https only: $*" >&2; exit 1 ;; esac
out="" url=""
while [ $# -gt 0 ]; do case "$1" in -o) out=$2; shift ;; https://*) url=${1#https://} ;; esac; shift; done
[ -f "$SRV/web/$url" ] || { echo "curl: (22) The requested URL returned error: 404" >&2; exit 22; }
cat "$SRV/web/$url" > "$out"
STUB
chmod +x "$WORK/bin/gh" "$WORK/bin/curl"
export SRV="$WORK/srv" PATH="$WORK/bin:$PATH"

G="$WORK/gnupg"; mkdir -m 700 "$G"
gen() { gpg --homedir "$G" --batch --quiet --passphrase '' --quick-gen-key "$1" ed25519 sign "$2" 2>/dev/null
        gpg --homedir "$G" --batch --with-colons --fingerprint "$1" 2>/dev/null | awk -F: '$1 == "fpr" { print $10; exit }'; }
KEY=$(gen "Pub <p@example.org>" 1y)
NEW=$(gen "Pub next <n@example.org>" 2y)
gpg --homedir "$G" --armor --export "$KEY" > "$WORK/keys/$KEY.asc"
printf 'o/cli keys/signing.pgp\n' > "$WORK/keys/$KEY.source"
mkdir -p "$SRV/o/cli/keys"

# expect <name> <exit> <text the output must contain>
expect() {
    local out rc
    out=$("$SCRIPT" "$WORK/keys" 2>&1); rc=$?
    if [ "$rc" -ne "$2" ]; then fail "$1: exit $rc, wanted $2: $out"; return; fi
    case "$out" in *"$3"*) ok "$1" ;; *) fail "$1: output does not contain '$3': $out" ;; esac
}

cp "$WORK/keys/$KEY.asc" "$SRV/o/cli/keys/signing.pgp"
expect "the publisher's key is the committed one" 0 "Every signing key is as its publisher publishes it"
gpg --homedir "$G" --armor --export "$NEW" > "$SRV/o/cli/keys/signing.pgp"
expect "the publisher rotated to a new key" 3 "rotated: o/cli:keys/signing.pgp has a new key $NEW"
gpg --homedir "$G" --armor --export "$KEY" "$NEW" > "$SRV/o/cli/keys/signing.pgp"
expect "the publisher serves the old and the new key" 3 "has a new key $NEW"
gpg --homedir "$G" --batch --quiet --quick-set-expire "$KEY" 3y 2>/dev/null
gpg --homedir "$G" --armor --export "$KEY" > "$SRV/o/cli/keys/signing.pgp"
expect "the publisher extended the committed key" 3 "extended: o/cli:keys/signing.pgp has $KEY expiring"
rm "$SRV/o/cli/keys/signing.pgp"
expect "the publisher's file cannot be fetched: fails closed" 1 "cannot fetch o/cli:keys/signing.pgp (gh: HTTP 404)"
printf 'not a key\n' > "$SRV/o/cli/keys/signing.pgp"
expect "the publisher's file holds no key: fails closed" 1 "holds no key gpg can read"
cp "$WORK/keys/$KEY.asc" "$SRV/o/cli/keys/signing.pgp"
mv "$WORK/keys/$KEY.source" "$WORK/source.bak"
expect "a key without its source file: fails closed" 1 "naming where the publisher keeps the key"
out=$("$SCRIPT" --sources-only "$WORK/keys" 2>&1); rc=$?
if [ "$rc" -eq 1 ] && [[ "$out" == *"naming where the publisher keeps the key"* ]]; then ok "--sources-only: a key without its source fails"
else fail "--sources-only without a source: exit $rc: $out"; fi
mv "$WORK/source.bak" "$WORK/keys/$KEY.source"
out=$("$SCRIPT" --sources-only "$WORK/keys" 2>&1); rc=$?
if [ "$rc" -eq 0 ] && [[ "$out" == *"Every signing key names where its publisher keeps it"* ]]; then ok "--sources-only: every key has its source"
else fail "--sources-only with every source: exit $rc: $out"; fi
expect "back to the committed key (control)" 0 "Every signing key is as its publisher publishes it"
# The publisher revokes the committed key (gpg wrote a revocation certificate when it made the key): same
# fingerprint, same expiry, so only the validity tells (review round 1 of #0-152, sec-3c7a).
sed 's/^:-----/-----/' "$G/openpgp-revocs.d/$KEY.rev" | gpg --homedir "$G" --batch --quiet --import 2>/dev/null
gpg --homedir "$G" --armor --export "$KEY" > "$SRV/o/cli/keys/signing.pgp"
expect "the publisher revoked the committed key" 3 "revoked: o/cli:keys/signing.pgp has revoked $KEY"

echo "watch-signing-keys.sh: a key whose source is a URL, in a second directory (backlog #0-312)"
rm "$WORK/keys/"*; rm -rf "$WORK/keys2"; mkdir -p "$WORK/keys2" "$SRV/web/dl.example.test/keys"
WEB="$SRV/web/dl.example.test/keys/tool.asc"
SNYK=$(gen "Pub two <s@example.org>" 1y)
URLKEY=$(gen "Pub url <u@example.org>" 1y)
gpg --homedir "$G" --armor --export "$SNYK" > "$WORK/keys/$SNYK.asc"
printf 'o/cli keys/signing.pgp\n' > "$WORK/keys/$SNYK.source"
cp "$WORK/keys/$SNYK.asc" "$SRV/o/cli/keys/signing.pgp"
gpg --homedir "$G" --armor --export "$URLKEY" > "$WORK/keys2/$URLKEY.asc"
url_source() { printf '%s\n# a comment, as the committed one has\n' "$1" > "$WORK/keys2/$URLKEY.source"; }
url_source https://dl.example.test/keys/tool.asc
# expect2 <name> <exit> <text> [--sources-only] — over both directories
expect2() {
    local out rc
    out=$("$SCRIPT" ${4:+"$4"} "$WORK/keys" "$WORK/keys2" 2>&1); rc=$?
    if [ "$rc" -eq "$2" ] && [[ "$out" == *"$3"* ]]; then ok "$1"; else fail "$1: exit $rc, wanted $2 with '$3': $out"; fi
}
cp "$WORK/keys2/$URLKEY.asc" "$WEB"
expect2 "the URL serves the committed key" 0 "Every signing key is as its publisher publishes it"
gpg --homedir "$G" --armor --export "$NEW" > "$WEB"
expect2 "the URL serves a new key" 3 "rotated: https://dl.example.test/keys/tool.asc has a new key $NEW"
gpg --homedir "$G" --batch --quiet --quick-set-expire "$URLKEY" 3y 2>/dev/null
gpg --homedir "$G" --armor --export "$URLKEY" > "$WEB"
expect2 "the URL serves the key extended" 3 "extended: https://dl.example.test/keys/tool.asc has $URLKEY expiring"
sed 's/^:-----/-----/' "$G/openpgp-revocs.d/$URLKEY.rev" | gpg --homedir "$G" --batch --quiet --import 2>/dev/null
gpg --homedir "$G" --armor --export "$URLKEY" > "$WEB"
expect2 "the URL serves the key revoked" 3 "revoked: https://dl.example.test/keys/tool.asc has revoked $URLKEY"
printf '<html>not a key</html>\n' > "$WEB"
expect2 "the URL serves no key: fails closed" 1 "holds no key gpg can read"
rm "$WEB"
expect2 "the URL cannot be fetched: fails closed" 1 "cannot fetch https://dl.example.test/keys/tool.asc (curl: (22)"
expect2 "--sources-only: a URL is a source" 0 "Every signing key names where its publisher keeps it" --sources-only
url_source http://dl.example.test/keys/tool.asc
expect2 "a URL without TLS is no source" 1 "has no first line naming where" --sources-only
url_source "https://dl.example.test/keys/tool.asc more"
expect2 "text after the URL is no source" 1 "has no first line naming where" --sources-only
for bad in 'https:///' 'https://dl.example.test' 'https://dl.example.test/{a,b}' 'https://dl.example.test/k[1-2]' \
    'https://user@dl.example.test/k' 'https://dl.example.test/k?x=1' $'https://dl.example.test/k\r'; do
    url_source "$bad"
    expect2 "no source: $(printf '%q' "$bad")" 1 "has no first line naming where" --sources-only
done
rm "$WORK/keys2/$URLKEY.source"
expect2 "--sources-only: a key of the second directory without its source fails" 1 "$URLKEY.asc: no " --sources-only
rm "$WORK/keys2/"*
expect2 "a directory without a key fails" 1 "no key file under" --sources-only
# Without an argument the watch reads the repository's own two directories.
out=$("$SCRIPT" --sources-only 2>&1); rc=$?
if [ "$rc" -eq 0 ]; then ok "the repository's own keys each name a source"; else fail "the repository's own keys: exit $rc: $out"; fi
copy="$WORK/copy"; mkdir -p "$copy/.github/scripts"
cp "$SCRIPT" "$copy/.github/scripts/"; cp -R "$(dirname "$SCRIPT")/../keys" "$copy/.github/keys"
mkdir "$copy/.devcontainer"; cp -R "$(dirname "$SCRIPT")/../../.devcontainer/keys" "$copy/.devcontainer/keys"
rm "$copy/.devcontainer/keys/"*.source
out=$("$copy/.github/scripts/watch-signing-keys.sh" --sources-only 2>&1); rc=$?
if [ "$rc" -eq 1 ] && [[ "$out" == *".devcontainer/keys/"*"naming where"* ]]; then ok "... and .devcontainer/keys/ is one of the two"
else fail ".devcontainer/keys/ without its source: exit $rc: $out"; fi

echo "signing-key-issue.sh: what reaches the owner (backlog #0-312)"
# gh stub: the open issues are $ISSUES/<number>.json ({number, title, body, comments: [{login, body}]}); create and
# comment are logged, and a read fails when $ISSUES/fail is there.
export ISSUES="$WORK/issues" GH_REPO=o/r
mkdir "$WORK/bin2"
cat > "$WORK/bin2/gh" <<'STUB'
#!/usr/bin/env bash
[ ! -e "$ISSUES/fail" ] || { echo "HTTP 502" >&2; exit 1; }
jqarg() { while [ $# -gt 0 ]; do [ "$1" = --jq ] && { printf '%s' "$2"; return; }; shift; done; }
case "$1 $2" in
    "issue list") cat "$ISSUES"/*.json 2>/dev/null | jq -s '[.[] | {number, title}]' ;;
    "issue create"|"issue comment") printf '%s\n' "$@" >> "$ISSUES/log" ;;
    "api repos/o/r/issues/"*) jq -r "$(jqarg "$@")" "$ISSUES/${2##*/}.json" ;;
    "api --paginate") n=${3%/comments}; jq '[.comments[] | {user: {login: .login}, body}]' "$ISSUES/${n##*/}.json" | jq -r "$(jqarg "$@")" ;;
    *) echo "gh stub: unexpected $*" >&2; exit 1 ;;
esac
STUB
chmod +x "$WORK/bin2/gh"
CHANGED="A signing key changed at its publisher: refresh the key file (backlog #0-152)"
UNREAD="The signing key watch could not check every key (backlog #0-152)"
ROT="rotated: o/cli:k.pgp has a new key AAAA (expires 2029-01-01); BBBB is committed (expires 2027-01-06)"
REV="revoked: https://dl.example.test/k.asc has revoked CCCC, which the committed file does not show: refresh the file now"
ERR="::error::.github/keys/BBBB.asc: cannot fetch o/cli:k.pgp (gh: HTTP 404)"
# issue <number> <title> <body> [<comment's login> <comment>]
issue() {
    jq -n --argjson n "$1" --arg t "$2" --arg b "$3" --arg l "${4:-}" --arg c "${5:-}" \
        '{number: $n, title: $t, body: $b, comments: (if $l == "" then [] else [{login: $l, body: $c}] end)}' > "$ISSUES/$1.json"
}
none() { rm -rf "$ISSUES"; mkdir "$ISSUES"; }
# report <name> <exit code of the watch> <wanted: text of the log, or "" for no write> <the watch's lines...>
report() {
    local name=$1 rc=$2 want=$3 got="" out; shift 3
    printf '%s\n' "$@" > "$WORK/watch.txt"
    if ! out=$(PATH="$WORK/bin2:$PATH" "$(dirname "$SCRIPT")/signing-key-issue.sh" "$rc" "$WORK/watch.txt" 2>&1); then fail "$name: failed: $out"; return; fi
    [ ! -e "$ISSUES/log" ] || got=$(cat "$ISSUES/log")
    if { [ -z "$want" ] && [ -z "$got" ]; } || { [ -n "$want" ] && [[ "$got" == *"$want"* ]]; }; then ok "$name"
    else fail "$name: wanted '$want', gh was told: $got"; fi
}
none; report "no issue open: one is opened" 3 $'create\n--title\n'"$CHANGED" "$ROT"
none; report "a key that cannot be checked has its own title" 1 $'create\n--title\n'"$UNREAD" "$ERR"
none; report "one key unread and another revoked: the title says changed" 1 $'create\n--title\n'"$CHANGED" "$ERR" "$REV"
none; issue 7 "$CHANGED" "~~~ $ROT ~~~"
report "the same finding a week later: nothing new" 3 "" "$ROT"
report "the same finding with another date: nothing new" 3 "" "${ROT/2029/2030}"
report "another key revoked while the issue is open: a comment names it" 3 $'comment\n7\n' "$ROT" "$REV"
if grep -qF "$REV" "$ISSUES/log"; then ok "... with the revocation's line"; else fail "the comment lacks the revocation"; fi
none; issue 7 "$CHANGED" "~~~ $ROT ~~~" 'github-actions[bot]' "$REV"
report "already said in the watch's own comment: nothing new" 3 "" "$ROT" "$REV"
none; issue 7 "$CHANGED" "~~~ $ROT ~~~" stranger "$REV"
report "said only in someone else's comment: it does not silence the watch" 3 $'comment\n7\n' "$ROT" "$REV"
none; issue 8 "$UNREAD" "~~~ $ERR ~~~"
report "a revocation while only the other kind is open: an issue of its own" 1 $'create\n--title\n'"$CHANGED" "$ERR" "$REV"
none; issue 8 "$UNREAD" "~~~ $ERR ~~~"
report "a second key that cannot be checked: a comment" 1 $'comment\n8\n' "$ERR" "::error::.devcontainer/keys/CCCC.asc: cannot fetch https://dl.example.test/k.asc (curl: (22) 404)"
none; touch "$ISSUES/fail"; printf '%s\n' "$REV" > "$WORK/watch.txt"
if PATH="$WORK/bin2:$PATH" "$(dirname "$SCRIPT")/signing-key-issue.sh" 3 "$WORK/watch.txt" >/dev/null 2>&1; then fail "gh failing passed as quiet"
else ok "gh failing fails the step"; fi

if [ "$failures" -gt 0 ]; then echo "$failures signing key watch test(s) failed"; exit 1; fi
echo "All signing key watch tests passed."
