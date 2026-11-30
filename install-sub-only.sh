#!/usr/bin/env bash
# ProLinux subscription template — safe install, file only.
# Based on Aurora by Ho3einK84 — https://github.com/ProLinuxVpn/Aurora
# Repo: https://github.com/ProLinuxVpn/Aurora
#
# What this does, and ONLY this:
#   1. Backs up /var/lib/rebecca/templates/subscription/index.html
#      to index.html.bak (only if no backup exists yet).
#   2. Replaces that ONE file with the ProLinux release build.
# What it does NOT do:
#   - No service restart, no systemctl, no config changes.
#   - No other file on the server is touched.
#   - No download of the installer itself, no re-exec.
#
# WARNING: the subscription template is GLOBAL on a Rebecca server.
# Installing it changes the subscription page for EVERY user on
# that server, not only one reseller. On a shared/reseller panel
# this must be approved by the panel owner. There is no per-user
# template in Rebecca — a truly separate page needs a separate
# Rebecca instance.
#
# Usage (as root, on the Rebecca server):
#   sudo bash install-sub-only.sh
# Undo:
#   cp /var/lib/rebecca/templates/subscription/index.html.bak \
#      /var/lib/rebecca/templates/subscription/index.html
set -euo pipefail

TARGET_DIR="/var/lib/rebecca/templates/subscription"
TARGET_FILE="${TARGET_DIR}/index.html"
RELEASE_URL="https://github.com/ProLinuxVpn/Aurora/releases/latest/download/index.html"

if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
  echo "Run as root (use sudo)." >&2
  exit 1
fi

mkdir -p "$TARGET_DIR"

if [[ -f "$TARGET_FILE" && ! -f "${TARGET_FILE}.bak" ]]; then
  cp "$TARGET_FILE" "${TARGET_FILE}.bak"
  echo "Backup: ${TARGET_FILE}.bak"
fi

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
if command -v curl >/dev/null 2>&1; then
  curl -fsSL "$RELEASE_URL" -o "$tmp"
else
  wget -qO "$tmp" "$RELEASE_URL"
fi
test -s "$tmp"
mv -f "$tmp" "$TARGET_FILE"
chmod 644 "$TARGET_FILE"
echo "Installed ProLinux template to $TARGET_FILE"
echo "No service was restarted. If the page does not show the new template, restart Rebecca yourself at a quiet time: systemctl restart rebecca"
