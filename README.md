# MyHotspot

OpenWrt hotspot management for TP-Link Archer C6 V3.

## Planned features

- Local-only administrator dashboard
- Guest Wi-Fi separated from the main/repeater network
- New device pending approval; approved devices receive internet access
- Per-device expiry (1, 7, 15, or 30 days)
- Per-device upload/download rate limits
- Safe backup, update, and uninstall workflows

## Current status: Phase 1 — safe preflight only

**This is not yet a working hotspot installer.** The current `install.sh` only identifies the OpenWrt device, records network details, and backs up selected UCI configuration files. It does not install packages or change Wi-Fi, network, firewall, or routing settings.

This staged approach is intentional: the Archer C6 V3 firmware build and the existing repeater/WWAN layout must be confirmed before generating device-specific network and firewall changes.

## Requirements for the first test

1. TP-Link Archer C6 V3 (verify exact hardware revision/region).
2. Working OpenWrt SSH access as `root`.
3. Keep a separate way to recover the router before testing.
4. Run the preflight and review its output before any installation.

## Run the safe preflight

Download, inspect, then run:

```sh
wget -O /tmp/myhotspot-install.sh https://raw.githubusercontent.com/shamaulhasanshipon/MyHotspot/main/install.sh
less /tmp/myhotspot-install.sh
sh /tmp/myhotspot-install.sh
cat /tmp/myhotspot-preflight.log
```

The script creates a configuration archive under `/root/myhotspot-backup/`. It does not transmit router data anywhere. Review the log before sharing it; redact public IP addresses or other details you do not want to disclose.

## Files

- `install.sh` — safe device preflight and configuration backup only
- `update.sh` — placeholder; makes no changes
- `uninstall.sh` — placeholder; removes nothing

## Security

Do not run an unreviewed remote script with `wget ... | sh`. Download it, inspect it, and then execute it. The repository is public, so never put Wi-Fi passwords, SSH keys, tokens, or personal data here.

## License

No license has been selected yet. All rights remain with the repository owner.
