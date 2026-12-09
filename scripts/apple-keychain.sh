#!/usr/bin/env bash
# Imports a base64 .p12 certificate into a temporary CI keychain and prints
# the SHA-1 of its signing identity.
#
# Usage: apple-keychain.sh <CERT_ENV_VAR> <PASSWORD_ENV_VAR>
# Example: apple-keychain.sh APPLE_CERTIFICATE APPLE_CERTIFICATE_PASSWORD
#
# Notes on provisioning (see docs/APPLE_SIGNING.md):
#   - Follow https://codesigning.guide/ for the certificate/profile model.
#   - fastlane match can create and store the cert + profiles:
#       bundle exec fastlane match development --app_identifier com.iamtanzir.universaldev
#       bundle exec fastlane match appstore  --app_identifier com.iamtanzir.universaldev
#   - Export the .p12, base64 it, and store it as a repository secret.
set -euo pipefail

CERT="${!1:?certificate variable is empty}"
PASS="${!2:-}"

TMP="${RUNNER_TEMP:-/tmp}"
KC="$TMP/universal-dev-$1.keychain-db"
KC_PASS="$(uuidgen)"

security delete-keychain "$KC" >/dev/null 2>&1 || true
security create-keychain -p "$KC_PASS" "$KC"
security set-keychain-settings -lut 21600 "$KC"
security unlock-keychain -p "$KC_PASS" "$KC"

printf '%s' "$CERT" | base64 --decode > "$TMP/$1.p12"
security import "$TMP/$1.p12" -k "$KC" -P "$PASS" -f pkcs12 \
  -T /usr/bin/codesign -T /usr/bin/security -T /usr/bin/productbuild >/dev/null
rm -f "$TMP/$1.p12"

security set-key-partition-list -S apple-tool:,apple:,codesign: -s -k "$KC_PASS" "$KC" >/dev/null
security list-keychains -d user -s "$KC" $(security list-keychains -d user | tr -d '"')

ID="$(security find-identity -v -p codesigning "$KC" | awk 'NR==1 && $2 ~ /^[0-9A-F]{40}$/ {print $2}')"
test -n "$ID" || { echo "No valid signing identity in $1" >&2; exit 1; }
echo "$ID"
