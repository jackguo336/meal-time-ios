#!/usr/bin/env bash
# Print an xcodebuild -destination value for an iOS Simulator.
# Prefers a booted iPhone on MIN_OS+; otherwise PREFERRED_NAME on MIN_OS.
set -euo pipefail

MIN_OS="${MIN_OS:-26.5}"
PREFERRED_NAME="${PREFERRED_NAME:-iPhone 17 Pro}"

python3 - "${MIN_OS}" "${PREFERRED_NAME}" <<'PY'
import json, subprocess, sys

min_os, preferred = sys.argv[1], sys.argv[2]

def parse_version(v):
    return tuple(int(x) for x in v.split("."))

min_ver = parse_version(min_os)

raw = subprocess.check_output(
    ["xcrun", "simctl", "list", "devices", "available", "-j"],
    text=True,
)
data = json.loads(raw)

iphones = []
for runtime, devices in data["devices"].items():
    if "iOS" not in runtime:
        continue
    # runtime key like "com.apple.CoreSimulator.SimRuntime.iOS-26-5"
    parts = runtime.split("iOS-")
    os_ver = parts[-1].replace("-", ".") if len(parts) > 1 else "0"
    for dev in devices:
        if "iPhone" not in dev["name"]:
            continue
        if not dev.get("isAvailable", True):
            continue
        iphones.append({
            "name": dev["name"],
            "udid": dev["udid"],
            "os": os_ver,
            "booted": dev.get("state") == "Booted",
        })

def meets_min(d):
    try:
        return parse_version(d["os"]) >= min_ver
    except ValueError:
        return False

# Prefer booted iPhone that meets minimum OS (e.g. tests need 26.5).
for d in iphones:
    if d["booted"] and meets_min(d):
        print(f"platform=iOS Simulator,name={d['name']},OS={d['os']}")
        sys.exit(0)

# Named device on minimum OS.
for d in iphones:
    if d["name"] == preferred and d["os"] == min_os:
        print(f"platform=iOS Simulator,name={d['name']},OS={d['os']}")
        sys.exit(0)

# Any iPhone on minimum OS.
for d in iphones:
    if d["os"] == min_os:
        print(f"platform=iOS Simulator,name={d['name']},OS={d['os']}")
        sys.exit(0)

# Any iPhone meeting minimum OS.
for d in sorted(iphones, key=lambda d: parse_version(d["os"]), reverse=True):
    if meets_min(d):
        print(f"platform=iOS Simulator,name={d['name']},OS={d['os']}")
        sys.exit(0)

print(f"No iPhone simulator found with iOS {min_os}+. Install the runtime in Xcode.", file=sys.stderr)
sys.exit(1)
PY
