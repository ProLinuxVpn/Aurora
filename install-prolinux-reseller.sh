#!/usr/bin/env bash
# ProLinux subscription template — per-reseller install (shared panel safe).
# Based on Aurora by Ho3einK84 — https://github.com/Ho3einK84/Aurora
# Repo: https://github.com/ProLinuxVpn/Aurora
#
# What this does, and ONLY this:
#   1. Copies the ProLinux release build to its OWN directory:
#        /var/lib/rebecca/templates/prolinux/subscription/index.html
#      (backs up any previous file there to index.html.bak)
#   2. Prints the per-admin settings the panel owner must set for
#      ONE reseller admin only (in the panel UI, Settings ->
#      Subscriptions -> that admin's subscription settings).
# What it does NOT do:
#   - Does NOT touch /var/lib/rebecca/templates/subscription/index.html
#     (the global template) or any other file on the server.
#   - Does NOT restart any service, does NOT change any panel setting
#     itself, does NOT touch the database.
#
# After running this, the panel owner sets ONLY for the ProLinux admin:
#   subscription_page_template  = subscription/index.html
#   custom_templates_directory  = /var/lib/rebecca/templates/prolinux
#   subscription_profile_title  = ProLinux
#   subscription_support_url    = https://t.me/ProLinuxsupport
# No restart is needed — Rebecca reads the template from disk on
# every subscription-page request.
#
# NOTE: the per-admin template override is how Rebecca is designed
# (template resolution receives the user's AdminID), but its exact
# merge behaviour was not verified against every Rebecca version.
# The per-admin profile title + support URL are verified to be
# per-reseller and are the safe part: even if the template override
# is not honoured on an old version, the title/support branding
# still shows only for this reseller, and nothing else changes.
# Rollback: delete the per-admin override keys (or reset them to the
# global defaults) — the global template is untouched, so the page
# goes back immediately, with no restart.
#
# Usage (as root, on the Rebecca server):
#   sudo bash install-prolinux-reseller.sh
set -euo pipefail

TARGET_DIR="/var/lib/rebecca/templates/prolinux/subscription"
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
echo "Global template was NOT touched. No service was restarted."
echo ""
echo "Panel owner: in Settings -> Subscriptions, set ONLY for the ProLinux admin:"
echo "  subscription_page_template = subscription/index.html"
echo "  custom_templates_directory = /var/lib/rebecca/templates/prolinux"
echo "  subscription_profile_title = ProLinux"
echo "  subscription_support_url   = https://t.me/ProLinuxsupport"
echo "Then open one ProLinux subscription link to verify. Other resellers are unchanged."
