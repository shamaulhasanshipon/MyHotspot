#!/bin/sh
# MyHotspot uninstaller — safe placeholder; does not remove anything.
set -eu
[ "$(id -u)" = "0" ] || { echo "Run as root."; exit 1; }
echo "MyHotspot uninstaller is not active in this preflight release."
echo "Nothing was removed and no router settings were changed."
echo "A tested uninstaller will be published after the installation layout is finalized."
