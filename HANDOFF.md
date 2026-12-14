# Handoff: dotfiles repo, Vertex setup

## Context
- Repo: `Ishirui/dotfiles` (public). Ansible (`local.yml`, roles) + chezmoi (`home/`) + metapac (packages, `home/dot_config/metapac/`). Read `README.md` and `docs/bootstrap.md` first.
- Machine: **vertex**, a Lenovo Legion Slim 5 14APH8 (Ryzen + RTX 4060, Goodix 27c6:550a fingerprint reader). Reinstalled with CachyOS + KDE Plasma 6 (Wayland), Limine, LUKS on the 512 GB SK Hynix drive (Drive A). The 2 TB WD drive (Drive B) is not set up yet.
- Hostnames are lowercase everywhere (`vertex`, `cuboid`, `dev-vm`, `gui-vm`); prose may capitalise them.
- Run the playbook with: `ansible-playbook local.yml --limit vertex --connection local --ask-become-pass`. Ansible output can be huge; capture with `2>&1 | tee ~/ansible-run.log`.
- The playbook has gone through on the reinstalled Vertex (twice), and the post-install checks are done. Current work: customising things and fixing what's still broken.

## Working agreements
- Atomic, ordered commits with semantic messages (`feat|fix|refactor|chore|docs(scope): …`). Never mix fixes, refactors and features. No references to chat or plans in commits or comments. Pushing to `main` is fine.
- Explain what you'll do before larger changes; ask on preferences. Don't start implementing during discussions without a go-ahead.
- Never print secrets. Secrets are sops/age: per-device key in `~/.config/sops/age/keys.txt`, master key only in Vaultwarden (`rbw get "dotfiles sops master key"`), used through the repo's `.envrc` (needs `direnv allow` and `rbw unlock`). See the README Secrets section.
- The repo targets fresh machines: no migration/cleanup logic for old states.
- Never run Ansible against the work Mac; changes there are made by hand.
- The homelab repo (`Ishirui/homelab`) has its own `AGENTS.md`: ask before any live change, commit what was applied.
- Test VM: Incus remote `matrix-tls`, instance `spike-devbox` (CachyOS, hostname currently `gui-vm`, repo copy in `/home/ishirui/dotfiles`; disk nearly full, needs growing, ask first). Vertex has its own trusted Incus client cert, so it can reach it.
- This file is a temporary handoff, committed as a `wip` commit to be removed later.

## Decisions and quirks worth knowing
- Roles: `base` (bootstrap, metapac, SSH key, full chezmoi apply, Docker, Incus cert) → `physical` (btrfs/snapper/btrbk, Syncthing via REST API, UFW rules, bluetooth, Wi-Fi regdom FR, SteamVR setcap path unit) → `workstation` (dirs, Vicinae, Zen policies) → `laptop` (fingerprint, GPU, TLP, LegionLinux, display).
- Packages: metapac installs repo packages before AUR ones in one paru run; a failing AUR build blocks everything after it.
- Bootstrap swaps `libfprint` → `libfprint-tod` before the sync (`aur_replacements` in `group_vars/laptop/packages.yml`).
- Fingerprint: Lenovo TOD driver `libfprint-2-tod1-goodix-v2`. sudo uses `pam-fprint-grosshack` (password or finger in parallel). polkit gets a full `/etc/pam.d/polkit-1`. The lock screen is handled by Plasma's `kde-fingerprint`. The login screen doesn't support fingerprints.
- NVIDIA kernel modules are left to chwd (prebuilt `linux-cachyos*-nvidia-open`); headers are declared for DKMS (LegionLinux).
- LegionLinux: CachyOS's stable `lenovolegionlinux-dkms` (module 0.1.8 from cachyos-v3 with tools 0.1.10; version skew accepted).
- TLP: `power-profiles-daemon` is masked (it's D-Bus activatable and cancels TLP).
- Snapshots: root via snapper (pacman pre/post + timeline, root weekly limit 2); `@home`/`@projects` via btrbk hourly into `@hsnapshots`. The btrfs top level is permanently mounted world-readable at `/mnt/btrfs` (known quirk; tools scanning from `/` see snapshots).
- KDE: stock Breeze look enforced (the strict `chezmoi_modify_manager` merges delete undeclared keys in `kdeglobals`/`kwinrc`; `plasmarc` removes the theme name). App shortcuts in `kglobalshortcutsrc`: Meta+B Zen / Shift Chromium, Meta+E Dolphin, Meta+T Konsole, Meta+N Kate / Shift Obsidian, Meta+Z Zed / Shift VS Code, Meta+M Feishin / Shift Moonfin, Meta+S Steam (PlasmaZones owns Meta+I/J/K/L).
- fcitx5 + Mozc on Meta+Space (US international with dead keys). The profile is stored exactly as fcitx5 rewrites it.
- VS Code: `visual-studio-code-bin`; chezmoi deploys `~/.config/Code/User/settings.json` and a script installs the extension list (log: `~/.cache/vscode-extensions-install.log`). After UI changes: `chezmoi re-add`.
- Syncthing: config applied through its REST API, only writing differences; undeclared folders/devices are kept.

## Open items
1. ~~Finish the playbook run and check idempotency.~~ Done.
2. ~~Post-install checks (fingerprint, input, shortcuts, Syncthing device on Tesseract).~~ Done.
3. TPM + PIN: first check `grep '^HOOKS' /etc/mkinitcpio.conf`. It needs `systemd` + `sd-encrypt`; if it has the busybox `encrypt` hook, switch it first. Then `systemd-cryptenroll --tpm2-device=auto --tpm2-with-pin=yes --tpm2-pcrs=7 /dev/<root LUKS partition>`, keeping the passphrase as fallback.
4. Drive B, once everything works: wipe it, LUKS with a keyfile stored on the (unlocked) root and listed in crypttab for automatic unlock, `btrfs device add` into the root pool, rebalance (metadata raid1, data single; no device affinity in btrfs). Manual, not automated by the playbook.
5. Later: KDE settings capture and Zen/Vencord capture from Cuboid; AirVPN per-device WireGuard configs into sops; rename Cuboid's hostname to `cuboid` before its next run; Wi-Fi networks in `group_vars/workstation/secrets.sops.yaml` (template NetworkManager keyfiles, SSIDs only in values); a custom KDE global theme (deferred).
