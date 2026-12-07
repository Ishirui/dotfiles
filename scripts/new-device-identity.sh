#!/usr/bin/env bash
# new-device-identity.sh — create the age key of a device identity, encrypted
# to the master key into secrets/devices/<device>.age, and print its public key
# for .sops.yaml. Needs only the master's public key, not the master itself.
#
#   scripts/new-device-identity.sh vertex
set -euo pipefail
cd "$(dirname "$0")/.."

device=$1
out="secrets/devices/$device.age"
[[ -e $out ]] && { echo "$out already exists" >&2; exit 1; }

master=$(sed -n 's/^ *- &master //p' .sops.yaml)
key=$(age-keygen 2>/dev/null)

mkdir -p secrets/devices
age -r "$master" -a -o "$out" <<<"$key"
echo "Add to .sops.yaml: - &$device $(age-keygen -y <<<"$key")"
