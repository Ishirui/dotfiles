#!/usr/bin/env bash
# device-key.sh — print the private age key of a device identity, decrypted
# with the master key. Install it on the device as its sops key file:
#
#   scripts/device-key.sh vertex | install -Dm600 /dev/stdin ~/.config/sops/age/keys.txt
#   scripts/device-key.sh dev-vm | incus exec <vm> -- install -Dm600 -o ishirui -g ishirui /dev/stdin /home/ishirui/.config/sops/age/keys.txt
set -euo pipefail
cd "$(dirname "$0")/.."

scripts/sops-master-key.sh | age -d -i - "secrets/devices/$1.age"
