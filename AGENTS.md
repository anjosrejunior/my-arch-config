# AGENTS.md

## What this repo is

- Personal Arch Linux dotfiles and reinstall automation with two variants:
  - `my-setup-hyprland/` — Arch + Hyprland, full desktop setup.
  - `my-setup-kde/` — Arch + KDE Plasma, apps/dev/shell-only variant (no Hyprland).
- There is no application build, package manifest, test suite, lint config, or CI.
- Each variant has its own `install.sh` entrypoint; the numbered scripts are the source of truth over prose in `README.md` / `setup-docs/`, which can be stale.
- The `.devcontainer/` is a Debian sandbox for editing only. Never run either installer there: they target Arch, use `pacman`/`yay`/`sudo`, make system-wide destructive changes, and are interactive.

## Verification

- No tests or linter are configured. For shell edits, run `bash -n <file>` (and if available, `shellcheck <file>`).
- Hyprland install (Arch only): `cd my-setup-hyprland && ./install.sh`.
- KDE install (Arch only): `cd my-setup-kde && ./install.sh`.
- After the first graphical login, run the matching `./post-install.sh` (user systemd services), then `./verify-services.sh` to check them.
- `GIT_NAME` and `GIT_EMAIL` can pre-seed the Git prompts. Both variants also honor `NVIDIA_CHOICE=1050ti|no_nvidia` and `BOOTLOADER_CHOICE=systemd-boot|grub` (Hyprland asks for the bootloader only with `1050ti`). The reboot prompt still reads stdin.
- `my-setup-kde/scripts/06-graphics-drivers.sh` with `1050ti` edits `/etc` and the bootloader configuration (systemd-boot or GRUB, chosen in the script); review the script before running it.

## Installer structure (both variants)

- `install.sh` **sources** the numbered scripts in order, in one shell, so they share state (`SCRIPT_DIR`, `BIN_DST_DIR`, `GIT_NAME`, `GIT_EMAIL`, `NVIDIA_CHOICE`), the checklist, traps, and `set -Eeuo pipefail`. Add a new thematic script to the `SCRIPTS` array and keep numbered order; do not switch to executing it as a subprocess.
- Every script starts with the `MY_SETUP_COMMON_LOADED` guard that sources `scripts/lib/common.sh`. Preserve it so the script also works standalone.
- Use `log`, `step`, `ok`, `warn`, `err`, and `finish_checklist` from `scripts/lib/common.sh` instead of raw output. `warn`/`err` feed the generated `~/install-checklist-*.txt`.
- Keep comments and user-facing messages in Portuguese (pt-BR), matching the existing scripts.
- Anything needing a graphical user session (`systemctl --user`, `gsettings`) belongs in `post-install.sh`, not `install.sh`.
- Repo-to-install naming convention: source scripts keep `.sh`, but installed commands drop it into `~/.local/bin` (e.g. `obs-v4l2loopback.sh` -> `obs-v4l2loopback`, `sync-obsidian.sh` -> `sync-obsidian`). The `ExecStart=` paths in the service files rely on the installed names.
- `23-dev-tools.sh` (Hyprland) and `10-dev-tools.sh` (KDE) pin NVM and UV versions **and SHA-256 checksums**; bump the version and checksum together or installs abort.
- The GitHub SSH key setup lives in `my-setup-hyprland/post-install.sh` (it used to be a separate `post-install/config-git-ssh-key.sh`, now removed). It prompts for a passphrase and reads the Git e-mail from `git config`, so it only works after `05-git-aur.sh` ran or with a Git e-mail already configured.

### Shared files across variants

Configuration identical in both variants lives once in `common/` at the repo root (`common/zed/settings.json`, `common/obs/obs-v4l2loopback.sh`, `common/obsidian-rclone/sync-obsidian.sh`). The scripts read it through `COMMON_DIR`, defined in `scripts/lib/common.sh` as `$SCRIPT_DIR/../common`. Edit these files only in `common/`.

Keep these in sync unless a variant-specific difference is intentional:

- `scripts/lib/common.sh` (exact copy in both variants, including the `COMMON_DIR` line).
- `scripts/23-dev-tools.sh` (Hyprland) / `10-dev-tools.sh` (KDE) versions and SHA-256 checksums.
- The ZSH/Starship block in `02-zsh-starship.sh` (Hyprland and KDE).

Intentional KDE differences:

- `obs-v4l2loopback.service` and `obsidian-sync.service` use `default.target`, not `graphical-session.target`. Service files stay per variant in `obs/` and `obsidian-rclone/`, not in `common/`.
- `02-zsh-starship.sh` leaves `ssh-agent` activation to `post-install.sh`; `my-setup-hyprland` activates it during install.
- `11-flatpak-apps.sh` adds Chrome to the Flatpak list and does not apply the `GTK_THEME=Materia-dark` override.
- `06-graphics-drivers.sh` handles only NVIDIA drivers, not Hyprland/UWSM/greetd.

## my-setup-hyprland (Arch + Hyprland)

- Full installation: scripts `00` through `24`, one responsibility per script, named `NN-responsibility.sh` (same convention as KDE). Numbers keep the execution order.
- Hyprland uses the Lua config (`hyprland.lua`), not `hyprland.conf`. `07-hyprland-session.sh` installs Hyprland and UWSM; `08-nvidia-drivers.sh` copies `hyprland-1050ti.lua` when `NVIDIA_CHOICE=1050ti`; keep both variants in sync (currently they differ only by the NVIDIA env block).
- `08-nvidia-drivers.sh` installs the NVIDIA drivers and configures modeset before the graphical session (modprobe, mkinitcpio modules, `nvidia_drm.modeset=1` in systemd-boot/GRUB, `/boot` space check), with the same helpers as KDE's `06-graphics-drivers.sh`; keep them in sync. Like KDE's, it edits `/etc` and the bootloader configuration; `09-login-greetd.sh` sets up greetd/tuigreet; `10-lock-screen.sh` sets up hyprlock/hypridle.
- `11-waybar-rofi.sh` and `12-dunst.sh` deploy their configs (`waybar/`, `rofi/`, `dunst/dunstrc`). The Dunst style (dark background, yellow details, thin rounded frame) lives in `dunst/dunstrc`, not in the script.
- Includes Waybar, Rofi, Dunst, Hyprpaper, Materia-dark, GNOME Keyring, UFW and NetworkManager.

## my-setup-kde (Arch + KDE Plasma)

- Apps/dev/shell variant: scripts `00, 01, 02, 04, 05, 06, 08, 09, 10, 11`.
- There are intentionally no `03-network.sh` or `07-desktop.sh` scripts; do not renumber the existing scripts to fill the gaps.
- No Hyprland, Waybar, Rofi, Hyprpaper, greetd, UWSM, wallpaper, Materia-dark or `gsettings` theme setup. The only theme setup is Breeze Dark via `plasma-apply-colorscheme`/`plasma-apply-lookandfeel` in `post-install.sh`.
- Uses KDE-native tools (Dolphin, Ark, plasma-pa, Spectacle) for file management, archives, audio and screenshots. `kitty` is installed as the terminal.
- KDE script names are descriptive after the number (`02-zsh-starship.sh`, `06-graphics-drivers.sh`, `11-flatpak-apps.sh`, ...); the numbers keep the order. Hyprland uses the same descriptive style.
- `01-system-base.sh` installs FUSE 2/3 and GTK 3 for compatibility with programs that still need them.
- `06-graphics-drivers.sh` handles only the optional NVIDIA 1050ti drivers:
  - installs headers for the kernels present;
  - installs `libva-nvidia-driver`, `egl-wayland` and `nvidia-580xx-dkms`/`nvidia-580xx-utils`/`lib32-nvidia-580xx-utils` via YAY;
  - writes `/etc/modprobe.d/nvidia.conf` with `options nvidia_drm modeset=1`;
  - adds the NVIDIA modules to `/etc/mkinitcpio.conf`;
  - checks at least 500 MB free in `/boot` before changing anything (override with `NVIDIA_BOOT_MIN_MB`) (the `/boot` partition is small and `mkinitcpio -P` fails silently-ish when it fills up);
  - `00-user-input.sh` asks which bootloader to use (menu `1) systemd-boot 2) GRUB`, or `BOOTLOADER_CHOICE=systemd-boot|grub` via env), right after the NVIDIA choice;
  - `00-user-input.sh` also asks whether to create a GPG key (name/email default to the Git profile; `GPG_CHOICE=yes|no` via env) and an SSH key for GitHub (`SSH_CHOICE=yes|no`); `04-git-aur.sh` creates them;
  - for systemd-boot: adds `nvidia_drm.modeset=1` to `/etc/kernel/cmdline` or `/boot/loader/entries/*.conf`, with backups, and runs `reinstall-kernels` when available;
  - for GRUB: adds `nvidia_drm.modeset=1` to `GRUB_CMDLINE_LINUX_DEFAULT` in `/etc/default/grub` (and to `/etc/kernel/cmdline` when present, for GRUB booting UKIs via `15_uki`), with a backup, and regenerates `/boot/grub/grub.cfg` with `grub-mkconfig`;
  - regenerates initramfs with `mkinitcpio -P`.
- User services (`obs-v4l2loopback`, `obsidian-sync`) use `default.target`; `post-install.sh` also enables PipeWire and `ssh-agent`, and applies Breeze Dark.
- Flatpaks: Zed, DBeaver, Discord, Spotify, Anki, Zen, Obsidian, Chrome and Bitwarden. Overrides cover the shared folder, Anki base and Obsidian vault.
- Shared assets (`zed`, `obs`, `obsidian-rclone`) live in `common/`, not in `my-setup-kde/`.

## Layout

- `common/` — configs shared by both variants: `zed/settings.json`, `obs/obs-v4l2loopback.sh`, `obsidian-rclone/sync-obsidian.sh`.
- `my-setup-hyprland/` — Hyprland installer plus deployed configs (`hypr/`, `waybar/`, `rofi/`, `dunst/`, `greetd/`, service files).
- `my-setup-kde/` — KDE installer plus `scripts/`, `scripts/lib/common.sh`, `obs/` and `obsidian-rclone/` (service files only), `install.sh`, `post-install.sh`, `verify-services.sh`.
- `setup-docs/` — per-topic manual setup notes (pacman, NVIDIA, greetd, secure boot, etc.).
- `scripts/` — one-off helper scripts, separate from the installers.
