#!/bin/bash
# One-time setup for the AoIP meter: lets tcpdump run as your normal user
# (no sudo, no repeated password prompts) by putting you in the
# "access_bpf" group and giving that group read/write on /dev/bpf*.
# This is the same trick Wireshark's macOS installer uses.
#
# Run once with sudo:
#   sudo ./scripts/install_bpf_permissions.sh
#
# You'll need to log out and back in (or reboot) afterwards for the new
# group membership to take effect.
set -euo pipefail

if [ "$EUID" -ne 0 ]; then
    echo "Run this with sudo: sudo ./scripts/install_bpf_permissions.sh" >&2
    exit 1
fi

REAL_USER="${SUDO_USER:-$(whoami)}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SUPPORT_DIR="/Library/Application Support/NetSucker"
DAEMON_PLIST="/Library/LaunchDaemons/com.netsucker.chmodbpf.plist"

dseditgroup -o create access_bpf 2>/dev/null || true
dseditgroup -o edit -a "$REAL_USER" -t user access_bpf

mkdir -p "$SUPPORT_DIR"
cp "$SCRIPT_DIR/chmod_bpf.sh" "$SUPPORT_DIR/chmod_bpf.sh"
chmod 755 "$SUPPORT_DIR/chmod_bpf.sh"
chown root:wheel "$SUPPORT_DIR/chmod_bpf.sh"

cp "$SCRIPT_DIR/com.netsucker.chmodbpf.plist" "$DAEMON_PLIST"
chown root:wheel "$DAEMON_PLIST"
chmod 644 "$DAEMON_PLIST"

launchctl unload "$DAEMON_PLIST" 2>/dev/null || true
launchctl load -w "$DAEMON_PLIST"

"$SUPPORT_DIR/chmod_bpf.sh"

echo "Done. Log out and back in (or reboot) so your new access_bpf group membership takes effect."
