# Bootstrapping a machine

Checklist for provisioning a fresh CachyOS install with this repo. Hostnames are lowercase and must match both the metapac row (`home/dot_config/metapac/config.toml.tmpl`) and the inventory (`hosts`).

## Physical machines (cuboid, vertex)

1. During the CachyOS install, set the hostname (`cuboid` or `vertex`) and encrypt the root disk. If it's wrong afterwards: `sudo hostnamectl set-hostname <host>`.
2. Install what the playbook needs before metapac runs:
   ```sh
   sudo pacman -S --needed git ansible sops age rbw
   ```
3. Log in to Vaultwarden and clone the repo:
   ```sh
   rbw config set email veyrencpierrelouis@gmail.com
   rbw config set base_url https://vaultwarden.veyrenc.com
   rbw login
   git clone https://github.com/Ishirui/dotfiles.git ~/Documents/dotfiles
   cd ~/Documents/dotfiles
   ```
4. Install the device's sops key, decrypted with the master key from Vaultwarden:
   ```sh
   rbw unlock
   scripts/device-key.sh <host> | install -Dm600 /dev/stdin ~/.config/sops/age/keys.txt
   ```
5. Install the Ansible collections and take baseline snapshots of root and home:
   ```sh
   ansible-galaxy collection install -r requirements.yml
   sudo snapper create --description "pre-ansible-baseline"
   sudo btrfs subvolume snapshot -r /home /home/pre-ansible
   ```
   The root snapshot can be booted from the Limine menu; the home one is a read-only copy to compare against or copy files back from. Neither undoes the subvolumes the playbook creates, so for a truly clean slate, reinstall.
6. Run the playbook:
   ```sh
   ansible-playbook local.yml --limit <host> --connection local --ask-become-pass
   ```
7. Afterwards:
   - Log out and back in (docker group, fcitx5), then reboot once (Wi-Fi regulatory domain).
   - `gh auth login`.
   - vertex: `fprintd-enroll`, then bind the root volume to the TPM with a PIN: `sudo systemd-cryptenroll --tpm2-device=auto --tpm2-with-pin=yes --tpm2-pcrs=7 /dev/<root LUKS partition>`.
   - cuboid: pair Moonlight in Sunshine's web UI.
   - Check Japanese input (`Meta+Space`).

If something breaks at the system level, boot the last good snapshot from the Limine menu and make it permanent with Btrfs Assistant (never plain `snapper rollback` on CachyOS). Root has snapper snapshots (every pacman transaction, plus a timeline); `@home` and `@projects` get hourly btrbk snapshots in `@hsnapshots`.

## VMs (dev-vm, gui-vm)

1. Set the hostname to the matching row: `dev-vm` (headless) or `gui-vm` (remote workstation). Do steps 2 and 3 above, without the `rbw` part.
2. dev-vm only: push its key from a trusted machine, so the master never enters the VM:
   ```sh
   scripts/device-key.sh dev-vm | incus exec <vm> -- install -Dm600 -o ishirui -g ishirui /dev/stdin /home/ishirui/.config/sops/age/keys.txt
   ```
3. Run the playbook with an ad hoc inventory putting `localhost` in the matching group:
   ```sh
   printf '[gui_vm]\nlocalhost ansible_connection=local\n' > /tmp/inventory.ini   # or [dev_vm]
   ansible-galaxy collection install -r requirements.yml
   ansible-playbook -i /tmp/inventory.ini local.yml --ask-become-pass
   ```

## New device identities

A machine that isn't `vertex` or `dev-vm` yet has no sops key or secrets: see the Secrets section of the [README](../README.md#secrets-sops--age) to create one.
