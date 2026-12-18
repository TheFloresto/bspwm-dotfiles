# Installing Zproger BSPWM on Fedora 45

This is a separate Fedora port of the original dotfiles. It keeps BSPWM on X11, uses DNF/RPM packages, and does not remove GNOME.

## What is installed

- BSPWM and SXHKD;
- Xorg and the required X11 utilities;
- Polybar, Picom, Rofi and Dunst;
- Alacritty, Fish, Thunar and thumbnail dependencies;
- User configuration from `config/`, scripts from `bin/`, themes and icons.

Packages are split into a required base and optional desktop, terminal, media and development groups.

## Before installing

1. Update Fedora and reboot if a kernel update requires it.
2. Make sure your account can use sudo.
3. Clone the repository and switch to `fedora45-port`.
4. Preview the changes first:

```bash
./FedoraEdition/install.sh --dry-run
```

## Interactive Builder

Start the menu:

```bash
python3 FedoraEdition/builder.py
```

The menu offers a full install, packages-only or dotfiles-only setup, optional groups, a dry-run, and custom stage selection. All system changes are delegated to the single `install.sh` implementation.

## Install

Base installation:

```bash
chmod +x FedoraEdition/install.sh
./FedoraEdition/install.sh
```

Include optional package groups:

```bash
./FedoraEdition/install.sh --extras
```

The installer asks for confirmation. Use `--yes` for an unattended run.

## Post-install diagnostics

Run the read-only diagnostics:

```bash
bash FedoraEdition/doctor.sh
```

It checks required commands, configuration files, session type, and Mesa packages. It does not modify the system. The same check is available from the Builder menu.

## Fonts

Fedora Edition installs JetBrains Mono and Font Awesome from Fedora repositories. The original configuration also references Nerd Font and Material Design Icons; those font files are not bundled in this repository. Some decorative symbols may use fallback glyphs until the matching fonts are installed.

## Log in to BSPWM

Log out after installation and select **Zproger BSPWM** from the display manager's session menu. GNOME remains installed and available.

The added session is an X11 session. BSPWM is not a Wayland compositor and does not replace GNOME.

## Backups

Managed user files are backed up before replacement under:

```
~/.local/state/zproger-bspwm/backups/
```

Installer logs are stored in the same state directory.

## Initial port limitations

The original Builder targets Arch Linux and contains Pacman/AUR commands. Do not run that Builder on Fedora. Fedora Edition has a separate installer; the original Arch Builder is left unchanged for now.

Some optional features rely on packages that may not be available in Fedora's standard repositories. They will be integrated only after their source and compatibility are reviewed.

AMD graphics: Fedora uses the in-kernel `amdgpu` driver and Mesa. Do not install NVIDIA drivers or third-party AMD drivers without a specific reason. Gaming and 32-bit application dependencies should be handled as a separate optional package group.

## Removing the BSPWM session entry

To remove only the added session entry:

```bash
sudo rm -f /usr/share/xsessions/zproger-bspwm.desktop
sudo rm -f /usr/local/bin/zproger-bspwm-session
```

This does not uninstall packages or modify GNOME. Restore user dotfiles manually from the backup directory if needed.


## Restore saved backups

To restore files saved before installation, run:

```bash
bash FedoraEdition/restore-backups.sh
```

The script restores saved user files and the previous BSPWM session entry if one existed. It does not uninstall RPM packages; newly copied user files without a previous backup are left in place.
