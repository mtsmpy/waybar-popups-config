#!/usr/bin/env python3
import json
import os
import re
import subprocess
import sys

ENV = {**os.environ, "LC_ALL": "C"}


def run(*args):
    return subprocess.run(
        ["nmcli", *args], capture_output=True, text=True, env=ENV, check=True
    ).stdout


def split_terse(line):
    fields, current = [], []
    escaped = False
    for char in line.rstrip("\n"):
        if escaped:
            current.append(char)
            escaped = False
        elif char == "\\":
            escaped = True
        elif char == ":":
            fields.append("".join(current))
            current = []
        else:
            current.append(char)
    if escaped:
        current.append("\\")
    fields.append("".join(current))
    return fields


def main():
    radio = run("-t", "radio", "wifi").strip().lower() == "enabled"
    wifi_devices = [
        row for row in map(split_terse, run("-t", "-e", "yes", "-f", "DEVICE,TYPE,STATE", "device", "status").splitlines())
        if len(row) >= 3 and row[1] == "wifi"
    ]
    active_devices = [row[0] for row in wifi_devices if row[2].lower().startswith("connected")]
    devices = active_devices or [row[0] for row in wifi_devices]
    current_profile = ""
    if active_devices:
        current_profile = run("-g", "GENERAL.CONNECTION", "device", "show", active_devices[0]).strip()

    networks = {}
    current = ""
    if radio:
        rows = run(
            "-t", "-e", "yes", "-f", "IN-USE,SSID,BSSID,SIGNAL,SECURITY,FREQ",
            "device", "wifi", "list", "--rescan", "yes",
        ).splitlines()
        for row in map(split_terse, rows):
            if len(row) < 6:
                continue
            in_use, ssid, bssid, signal, security, frequency = row[:6]
            if not ssid:
                continue
            frequency_match = re.search(r"\d+(?:\.\d+)?", frequency)
            frequency_value = float(frequency_match.group()) if frequency_match else 0
            if "ghz" in frequency.lower() and frequency_value < 100:
                frequency_value *= 1000
            item = {
                "ssid": ssid,
                "bssid": bssid,
                "signal": int(signal) if signal.isdigit() else 0,
                "security": security.strip(),
                "frequency": int(frequency_value),
                "connected": in_use.strip() == "*",
            }
            if item["connected"]:
                current = ssid
            key = bssid or f"{ssid}\0{security}"
            old = networks.get(key)
            if old is None or item["signal"] > old["signal"] or item["connected"]:
                networks[key] = item

    result = {
        "enabled": radio,
        "device": devices[0] if devices else "",
        "profile": current_profile,
        "current": current,
        "networks": sorted(networks.values(), key=lambda item: (-item["signal"], item["ssid"].casefold())),
    }
    print(json.dumps(result, ensure_ascii=False))


radio_state = None
try:
    main()
except (subprocess.CalledProcessError, OSError) as error:
    detail = getattr(error, "stderr", "") or str(error)
    try:
        radio_state = run("-t", "radio", "wifi").strip().lower() == "enabled"
    except (subprocess.CalledProcessError, OSError):
        pass
    print(json.dumps({"error": detail.strip(), "enabled": radio_state, "device": "", "profile": "", "current": "", "networks": []}, ensure_ascii=False))
    sys.exit(1)
