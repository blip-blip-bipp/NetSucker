# NetSucker

A tiny macOS menu bar app that shows your network traffic — all the time, no clicking required.

<p align="left"><img src="assets/icon_master.png" width="128" alt="NetSucker icon"></p>

## What it does

- **Live ↓/↑ meter in the menu bar title itself** — always visible, e.g. `↓6KB/s ↑3KB/s`. Reads the raw counters of whatever interface currently holds the default route (`netstat -ib` / `route get default`), the same technique standalone "Bandwidth+"-style meter apps use. No separate app needed.
- **Top bandwidth-hogging apps**, in a dropdown, refreshed every few seconds — built on `nettop` (built into macOS, no kernel extensions required).
- **NIC info submenu** — click the meter to see the active interface's hardware name (e.g. "Wi-Fi"), IP address, MAC address, and link status.
- **AoIP submenu** — live Dante bandwidth, plus a combined "other L2" number that covers SoundGrid, AVB, and any other raw-Ethernet protocol tcpdump can't decode (see [Notes](#notes) for why those are lumped together).

No kernel extensions, no $45.

## Install

Download `NetSucker.app` from the [Releases](../../releases) page, drag it into `/Applications`, and open it.

Since it isn't notarized/signed, the first launch needs a right-click → **Open** (or `xattr -dr com.apple.quarantine /Applications/NetSucker.app`) to get past Gatekeeper.

On first launch it'll ask whether to start automatically at login; you can change that later in **System Settings → General → Login Items**.

## Run from source

```bash
pip3 install rumps
python3 bandwidth_menubar.py
```

## Build the app yourself

```bash
python3 -m venv venv
./venv/bin/pip install rumps py2app
./venv/bin/python3 setup.py py2app
```

Produces a self-contained `dist/NetSucker.app` that bundles Python and all dependencies, so it runs without the venv or system Python.

## AoIP meter setup

The Dante/SoundGrid/AVB meter works by watching packets (`tcpdump`) on the active interface, which macOS normally restricts to root. Rather than have the app nag you for your password every few seconds forever, there's a one-time setup (the same trick Wireshark's installer uses) that lets your user account read the BPF devices directly:

```bash
sudo ./scripts/install_bpf_permissions.sh
```

Then log out and back in (or reboot) once, so your new group membership takes effect. After that, the AoIP submenu works with no further prompts. If you skip this step, the submenu just tells you it needs setup instead of showing numbers.

**Why Dante gets real numbers but SoundGrid/AVB get lumped together:** Dante audio rides on ordinary UDP, on port ranges Audinate documents publicly, so it's identifiable. SoundGrid and AVB are both raw-Ethernet protocols — no IP header at all — and Waves has never published SoundGrid's EtherType, so there's no clean way to tell "SoundGrid" traffic apart from "AVB" traffic apart from random non-IP chatter (LLDP, STP, etc.) on the wire. The "Other L2" number is honestly just "all non-IP Ethernet traffic," which is everything AoIP-flavored that isn't Dante. If you can get us a packet capture from a real SoundGrid network, we can split it out properly.

## Notes

- `nettop` (used for the per-app list) only shows full detail for processes it can see without root. For everyday apps (Chrome, Slack, Dropbox, etc.) that's normally plenty. If entries look sparse, try running the underlying command with `sudo` in Terminal instead:
  ```bash
  sudo nettop -x -P -J bytes_in,bytes_out -l 1
  ```
- The menu bar meter itself doesn't use `nettop` at all, so it isn't affected by that limitation.
