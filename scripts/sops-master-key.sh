#!/usr/bin/env bash
# sops-master-key.sh — print the sops master age key, read from Vaultwarden
# through rbw (which prompts to unlock if needed).
set -euo pipefail

exec rbw get "dotfiles sops master key"
