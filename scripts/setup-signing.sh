#!/usr/bin/env bash
# Makes the signing key once, keeps a local backup, and stores it as this repo's Actions secrets.
# Passwords never appear on screen or on a command line.
#
# Usage: scripts/setup-signing.sh OWNER/REPO BACKUP_DIR
set -euo pipefail

repo=${1:?usage: setup-signing.sh OWNER/REPO BACKUP_DIR}
backup=${2:?usage: setup-signing.sh OWNER/REPO BACKUP_DIR}
alias=luckytool-autobuild
jks="$backup/$alias.jks"

if [ -e "$jks" ]; then
  echo "$jks already exists. Refusing to make a new key: builds signed with it could no longer update older ones." >&2
  echo "To upload the existing key again, set the secrets by hand from $backup." >&2
  exit 1
fi

umask 077
mkdir -p "$backup"
LT_PASS=$(openssl rand -hex 24)
export LT_PASS

keytool -genkeypair -keystore "$jks" -storetype PKCS12 \
  -storepass:env LT_PASS -keypass:env LT_PASS -alias "$alias" \
  -keyalg RSA -keysize 4096 -validity 36500 -dname "CN=LuckyTool autobuild" >/dev/null
printf 'alias=%s\npassword=%s\n' "$alias" "$LT_PASS" > "$backup/$alias.txt"

base64 < "$jks" | tr -d '\n' | gh secret set KEYSTORE_BASE64 --repo "$repo"
printf '%s' "$LT_PASS" | gh secret set KEYSTORE_PASSWORD --repo "$repo"
printf '%s' "$LT_PASS" | gh secret set KEY_PASSWORD --repo "$repo"
printf '%s' "$alias" | gh secret set KEY_ALIAS --repo "$repo"

echo
echo "Done. Key and password backup: $backup (keep it; losing it means one more uninstall)."
echo "Certificate SHA-256 (public, for checking APKs):"
keytool -list -v -keystore "$jks" -storepass:env LT_PASS | grep -m1 'SHA256:'
