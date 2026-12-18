# Zproger BSPWM — Fedora Edition

This directory contains the first native Fedora port layer for the original Zproger BSPWM dotfiles.

## Target

- Fedora 45 Workstation Minimal
- X11 session with BSPWM + SXHKD
- Polybar, Picom, Rofi and Dunst
- Existing GNOME installation and display manager are preserved
- Native RPM packages installed with DNF; no Pacman, yay or AUR

## Interactive Builder

Run the menu front-end:

```bash
python3 FedoraEdition/builder.py
```

It offers a full install, package-only or dotfiles-only installation, optional package groups, a dry-run, and custom stage selection. The menu delegates all system changes to `install.sh`.

## Install

Clone the repository and enter it:

```bash
git clone https://github.com/TheFloresto/bspwm-dotfiles.git
cd bspwm-dotfiles
git switch fedora45-port
chmod +x FedoraEdition/install.sh
```

Preview all planned actions first:

```bash
./FedoraEdition/install.sh --dry-run
```

Install the BSPWM/X11 base and dotfiles:

```bash
./FedoraEdition/install.sh
```

Install optional desktop, terminal, media and development packages too:

```bash
./FedoraEdition/install.sh --extras
```

Useful flags:

| Flag | Meaning |
| --- | --- |
| `--dry-run` | Preview without changing the machine |
| `--skip-packages` | Skip DNF |
| `--skip-dotfiles` | Skip copying user configuration |
| `--skip-session` | Do not create the X11 login entry |
| `--extras` | Install optional package groups |
| `--yes` | Skip final confirmation |
| `--allow-other-fedora` | Permit a Fedora release other than 45 |

## Safety behavior

- Does not uninstall GNOME or replace GDM.
- Does not switch the user's default shell.
- Does not overwrite `~/.xinitrc`, `/etc/X11/xinitrc`, or global desktop settings.
- Does not enable Tor, MPD, Bluetooth, or other unrelated services.
- Existing managed dotfiles are copied into a timestamped backup before replacement.
- DNF uses Fedora package names. Packages unavailable in enabled repositories are skipped where DNF supports it.
- A separate `Zproger BSPWM` X11 session is added under `/usr/share/xsessions`.

Backups and logs are stored under:

```
~/.local/state/zproger-bspwm/
```

## Current port status

This is the initial installer/package layer, not a claim that every optional script and third-party component has been ported. Some original features depend on packages outside Fedora's standard repositories (for example Greenclip, i3lock-color, rofi Bluetooth scripts, or the original brightness helper). Those are being tracked separately rather than silently pulling software from unreviewed sources.

Read [the Russian Fedora 45 guide](../Docs/04_fedora45_installing_bspwm_russian.md) for the setup flow and limitations.


## Diagnostics

After installation, run the read-only system check:

```bash
bash FedoraEdition/doctor.sh
```

The interactive Builder also has a diagnostics entry. The check reports missing required commands, configuration files, X11 session state, and Mesa packages. It does not change the system.

## Fonts

Fedora packages provide JetBrains Mono and Font Awesome. The original configuration also uses Nerd Font / Material Design glyphs; those fonts are not bundled in this repository. Some decorative symbols may therefore fall back to another glyph until the matching fonts are installed by the user.


## Restore saved backups

Use the Builder menu entry or run:

```bash
bash FedoraEdition/restore-backups.sh
```

The script restores files that were backed up before replacement and restores/removes the BSPWM session entry when the installer created it. It does not uninstall RPM packages, and newly copied user files without an earlier backup are left in place.
