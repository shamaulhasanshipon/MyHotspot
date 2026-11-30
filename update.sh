#!/bin/sh
# MyHotspot updater — intentionally disabled until a tested release exists.
set -eu
[ "$(id -u)" = "0" ] || { echo "Run as root."; exit 1; }
echo "MyHotspot updater: no published update channel yet."
echo "No files or router settings were changed."
echo "Wait for a versioned release and verified update instructions."
