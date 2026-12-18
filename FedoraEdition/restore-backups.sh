#!/usr/bin/env bash
# Restore files that the Fedora installer backed up. This does not uninstall RPMs.
set -Eeuo pipefail

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/zproger-bspwm"
BACKUP_DIR="${1:-}"

die() { printf '[FAIL] %s\n' "$*" >&2; exit 1; }

((EUID != 0)) || die "Run this as your normal user, not through sudo."
command -v sudo >/dev/null 2>&1 || die "sudo is required to restore the X11 session files."

if [[ -z "$BACKUP_DIR" ]]; then
  [[ -f "$STATE_DIR/latest-backup" ]] || die "No latest-backup pointer found."
  IFS= read -r BACKUP_DIR < "$STATE_DIR/latest-backup"
fi

case "$BACKUP_DIR" in
  "$STATE_DIR"/backups/*) ;;
  *) die "Refusing a backup path outside $STATE_DIR/backups." ;;
esac
[[ -d "$BACKUP_DIR" ]] || die "Backup directory does not exist: $BACKUP_DIR"

printf 'Backup to restore: %s\n' "$BACKUP_DIR"
printf 'Saved user files will be copied back. Fedora packages will remain installed.\n'
read -r -p "Continue? [y/N] " answer
[[ "$answer" =~ ^[Yy]$ ]] || exit 0

if [[ -d "$BACKUP_DIR/home" ]]; then
  cp -a -- "$BACKUP_DIR/home/." "$HOME/"
  printf '[ OK ] Restored saved user-file backups.\n'
else
  printf '[WARN] No user-file backups are present.\n'
fi

if [[ -f "$BACKUP_DIR/session-installed" ]]; then
  for relative in \
    usr/local/bin/zproger-bspwm-session \
    usr/share/xsessions/zproger-bspwm.desktop; do
    saved="$BACKUP_DIR/system/$relative"
    target="/$relative"
    if [[ -e "$saved" || -L "$saved" ]]; then
      sudo install -d -m 0755 "$(dirname "$target")"
      sudo cp -a -- "$saved" "$target"
      printf '[ OK ] Restored %s\n' "$target"
    else
      sudo rm -f -- "$target"
      printf '[ OK ] Removed newly-created %s\n' "$target"
    fi
  done
fi

printf '\nRestore finished. Installed RPM packages were not removed.\n'
printf 'New user files that had no previous backup are left in place.\n'
