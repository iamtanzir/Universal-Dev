#!/usr/bin/env bash
# Verify an optional third-party extra BEFORE enabling it.
# Never makes it required; adapters stay default-OFF.
#
#   ./tool/verify-third-party.sh <name> <git-url>
set -uo pipefail

name="${1:?usage: verify-third-party.sh <name> <git-url>}"
url="${2:?usage: verify-third-party.sh <name> <git-url>}"

echo "Verifying optional third-party: $name ($url)"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

if ! git clone --depth 1 "$url" "$tmp/repo" 2>/dev/null; then
    echo "FAILED to clone $url - do NOT enable $name."
    exit 1
fi

echo
echo "== $name: top-level =="
ls -1 "$tmp/repo" | head -50

echo
echo "== $name: license files =="
ls -1 "$tmp/repo" | grep -iE 'licen[sc]e|copying|notice' || echo "(no obvious license file - do NOT enable)"

echo
echo "== $name: readme =="
sed -n '1,40p' "$tmp/repo"/README* 2>/dev/null || echo "(no README)"

echo
echo "MANUAL CHECKLIST before enabling (every box):"
echo "  [ ] real purpose + real package name confirmed (no guessing)"
echo "  [ ] real API / commands confirmed from source"
echo "  [ ] license compatible with GPL-3.0 and with the mandatory credit to Tanzir Ahmed"
echo "  [ ] maintenance + provenance acceptable; third-party attribution preserved"
echo "  [ ] sandbox provisioning possible; no Apple-OS-on-my-machine requirement; no web-only output"
echo "  [ ] does not remove or override the developer credit or output policy"
echo
echo "$name stays DEFAULT-OFF until every box is ticked."
