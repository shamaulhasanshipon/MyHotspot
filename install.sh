#!/bin/sh
# MyHotspot for OpenWrt — Phase 1 safe preflight
# This release intentionally makes NO network, firewall, wireless, or package changes.
set -eu

APP="MyHotspot"
STATE_DIR="/etc/myhotspot"
BACKUP_DIR="/root/myhotspot-backup"
LOG="/tmp/myhotspot-preflight.log"

say() { printf '%s\n' "$*"; }
fail() { say "ERROR: $*"; exit 1; }

[ "$(id -u)" = "0" ] || fail "Run as root (SSH: root@ROUTER_IP)."
[ -r /etc/openwrt_release ] || fail "This does not appear to be OpenWrt."

. /etc/openwrt_release
BOARD="$(ubus call system board 2>/dev/null || true)"
MODEL="$(printf '%s' "$BOARD" | jsonfilter -e '@.model' 2>/dev/null || true)"
BOARD_ID="$(printf '%s' "$BOARD" | jsonfilter -e '@.board_name' 2>/dev/null || true)"
if command -v opkg >/dev/null 2>&1; then
  ARCH="$(opkg print-architecture 2>/dev/null | tail -n 1)"
elif command -v apk >/dev/null 2>&1; then
  ARCH="$(apk --print-arch 2>/dev/null || true)"
else
  ARCH="unknown"
fi
FREE_KB="$(df -Pk /overlay 2>/dev/null | awk 'NR==2 {print $4}' || echo unknown)"

{
  say "MyHotspot safe preflight"
  say "Date: $(date 2>/dev/null || echo unknown)"
  say "Model: ${MODEL:-unknown}"
  say "Board: ${BOARD_ID:-unknown}"
  say "OpenWrt: ${DISTRIB_RELEASE:-unknown} (${DISTRIB_REVISION:-unknown})"
  say "Target: ${DISTRIB_TARGET:-unknown}"
  say "Architecture: ${ARCH:-unknown}"
  say "Free overlay KB: ${FREE_KB:-unknown}"
  say ""
  say "Network addresses:"
  ip -br addr 2>/dev/null || ifconfig 2>/dev/null || true
  say ""
  say "Routes:"
  ip route 2>/dev/null || route -n 2>/dev/null || true
  say ""
  say "Network config (sanitized UCI):"
  uci show network 2>/dev/null | sed -E "s/(\\.password=).*/\\1'[hidden]'/; s/(\\.key=).*/\\1'[hidden]'/; s/(\\.username=).*/\\1'[hidden]'/" || true
  say ""
  say "Wireless config (SSID values omitted):"
  uci show wireless 2>/dev/null | sed -E "s/(\.ssid=).*/\1'[hidden]'/; s/(\.key=).*/\1'[hidden]'/; s/(\.password=).*/\1'[hidden]'/" || true
  say ""
  say "Firewall backend:"
  command -v fw4 >/dev/null 2>&1 && say "fw4 present" || say "fw4 not found"
  command -v nft >/dev/null 2>&1 && nft --version 2>/dev/null || say "nft not found"
  say ""
  say "Package manager:"
  command -v apk >/dev/null 2>&1 && say "apk present"
  command -v opkg >/dev/null 2>&1 && say "opkg present"
} | tee "$LOG"

say ""
say "Creating backup of key configuration files..."
mkdir -p "$BACKUP_DIR"
STAMP="$(date +%Y%m%d-%H%M%S 2>/dev/null || echo unknown)"
FILES=""
for f in network wireless firewall dhcp uhttpd; do
  [ -f "/etc/config/$f" ] && FILES="$FILES etc/config/$f"
done
if [ -n "$FILES" ]; then
  # shellcheck disable=SC2086
  tar -czf "$BACKUP_DIR/config-$STAMP.tar.gz" -C / $FILES 2>/dev/null || fail "Could not create config backup."
  say "Backup: $BACKUP_DIR/config-$STAMP.tar.gz"
else
  say "No standard UCI config files found; no archive created."
fi

say ""
say "PRECHECK COMPLETE. No router settings, Wi-Fi, firewall, or packages were changed."
say "Please send the output of this command to the developer:"
say "  cat $LOG"
say ""
say "The next release will install the hotspot only after confirming this router's exact OpenWrt build and network layout."
