#!/usr/bin/env bash
# Zproger BSPWM dotfiles — Fedora Edition
# Safe-by-default installer. Does not remove GNOME, replace the display manager,
# change the login shell, alter system Xinit files, or enable unrelated services.

set -Eeuo pipefail
IFS=$'\n\t'

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
ROOT_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd -P)"
PACKAGE_FILE="$SCRIPT_DIR/packages.conf"
LOG_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/zproger-bspwm"
LOG_FILE="$LOG_DIR/install-$(date +%Y%m%d-%H%M%S).log"
BACKUP_DIR="$LOG_DIR/backups/$(date +%Y%m%d-%H%M%S)"
DRY_RUN=0
SKIP_PACKAGES=0
SKIP_DOTFILES=0
SKIP_SESSION=0
INSTALL_EXTRAS=0
ASSUME_YES=0
ALLOW_OTHER_FEDORA=0

info(){ printf '\033[1;34m[INFO]\033[0m %s\n' "$*"; }
ok(){ printf '\033[1;32m[ OK ]\033[0m %s\n' "$*"; }
warn(){ printf '\033[1;33m[WARN]\033[0m %s\n' "$*" >&2; }
die(){ printf '\033[1;31m[FAIL]\033[0m %s\n' "$*" >&2; exit 1; }

usage(){
  cat <<'EOF'
Zproger BSPWM — Fedora Edition

Usage: ./FedoraEdition/install.sh [options]

  --dry-run                 Show actions without changing the system
  --skip-packages           Do not install RPM packages
  --skip-dotfiles           Do not copy user configuration files
  --skip-session            Do not install the BSPWM X11 login session
  --extras                  Also install desktop, terminal, media and dev groups
  --yes                     Do not ask for the final confirmation
  --allow-other-fedora      Allow Fedora versions other than 45
  -h, --help                Show this help

The installer keeps GNOME and the current display manager intact. Existing
managed files are backed up before they are replaced.
EOF
}

while (($#)); do
  case "$1" in
    --dry-run) DRY_RUN=1 ;;
    --skip-packages) SKIP_PACKAGES=1 ;;
    --skip-dotfiles) SKIP_DOTFILES=1 ;;
    --skip-session) SKIP_SESSION=1 ;;
    --extras) INSTALL_EXTRAS=1 ;;
    --yes|-y) ASSUME_YES=1 ;;
    --allow-other-fedora) ALLOW_OTHER_FEDORA=1 ;;
    -h|--help) usage; exit 0 ;;
    *) die "Неизвестный параметр: $1 (см. --help)" ;;
  esac
  shift
done

mkdir -p "$LOG_DIR"
touch "$LOG_FILE"
exec > >(tee -a "$LOG_FILE") 2>&1

run(){
  if ((DRY_RUN)); then
    printf '[DRY-RUN]'; printf ' %q' "$@"; printf '\n'
  else
    "$@"
  fi
}

[[ -r /etc/os-release ]] || die "Не найден /etc/os-release."
# shellcheck disable=SC1091
source /etc/os-release
[[ "${ID:-}" == "fedora" ]] || die "Этот установщик предназначен для Fedora. Обнаружено: ${PRETTY_NAME:-unknown}."
if [[ "${VERSION_ID:-}" != "45" && "$ALLOW_OTHER_FEDORA" -eq 0 ]]; then
  die "Ожидалась Fedora 45, обнаружена Fedora ${VERSION_ID:-unknown}. Для теста другой версии используйте --allow-other-fedora."
fi
[[ "$(uname -m)" == "x86_64" ]] || warn "Проверка выполнена на архитектуре $(uname -m); некоторые пакеты могут отличаться."

if [[ ! -f "$PACKAGE_FILE" ]]; then die "Не найден файл пакетов: $PACKAGE_FILE"; fi
# shellcheck disable=SC1090
source "$PACKAGE_FILE"

if ((EUID == 0)); then
  die "Не запускайте установщик от root. Запустите его из обычной учётной записи с sudo."
elif command -v sudo >/dev/null 2>&1; then
  SUDO=(sudo)
else
  die "Нужен sudo."
fi

backup_path(){
  local target="$1"
  [[ -e "$target" || -L "$target" ]] || return 0
  local rel="${target#"$HOME"/}"
  local destination="$BACKUP_DIR/home/$rel"
  info "Резервная копия: $target -> $destination"
  run mkdir -p "$(dirname "$destination")"
  run cp -a -- "$target" "$destination"
}

install_group(){
  local allow_missing="$1"; shift
  local label="$1"; shift
  local -a pkgs=("$@")
  (("${#pkgs[@]}" == 0)) && return 0
  info "Установка группы: $label"
  local -a dnf_args=(install -y)
  if [[ "$allow_missing" == "1" ]]; then dnf_args+=(--skip-unavailable); fi
  if ((DRY_RUN)); then
    printf '[DRY-RUN]'; printf ' %q' "${SUDO[@]}" dnf "${dnf_args[@]}" "${pkgs[@]}"; printf '\n'
  elif ! "${SUDO[@]}" dnf "${dnf_args[@]}" "${pkgs[@]}"; then
    warn "Группа '$label' завершилась с ошибкой. См. лог."
    return 1
  fi
  return 0
}

printf '\nZPROGER BSPWM — FEDORA EDITION\n'
printf 'Система: %s\n' "${PRETTY_NAME:-Fedora}"
printf 'Репозиторий: %s\n' "$ROOT_DIR"
printf 'Лог: %s\n' "$LOG_FILE"
printf 'Резервные копии: %s\n\n' "$BACKUP_DIR"

if ((!ASSUME_YES && !DRY_RUN)); then
  read -r -p "Продолжить? Существующие файлы будут сохранены в резервной копии. [y/N] " answer
  [[ "$answer" =~ ^[YyДд]$ ]] || { info "Отменено пользователем."; exit 0; }
fi

run mkdir -p "$BACKUP_DIR"
if ((!DRY_RUN)); then printf "%s\n" "$BACKUP_DIR" > "$LOG_DIR/latest-backup"; fi

if ((!SKIP_PACKAGES)); then
  info "Обновление метаданных DNF"
  run "${SUDO[@]}" dnf makecache
  install_group 0 "BSPWM / X11 (обязательная)" "${FEDORA_CORE_PACKAGES[@]}" || die "Не удалось установить базовую группу BSPWM."
  if ((INSTALL_EXTRAS)); then
    install_group 1 "Desktop" "${FEDORA_DESKTOP_PACKAGES[@]}" || true
    install_group 1 "Terminal" "${FEDORA_TERMINAL_PACKAGES[@]}" || true
    install_group 1 "Media" "${FEDORA_MEDIA_PACKAGES[@]}" || true
    install_group 1 "Development" "${FEDORA_DEV_PACKAGES[@]}" || true
  fi
else
  info "Установка пакетов пропущена (--skip-packages)."
fi

if ((!SKIP_DOTFILES)); then
  info "Установка пользовательских конфигураций"
  run mkdir -p "$HOME/.config" "$HOME/.local" "$HOME/bin" "$HOME/Pictures"

  if [[ -d "$ROOT_DIR/config" ]]; then
    shopt -s nullglob
    for source in "$ROOT_DIR/config"/*; do
      name="$(basename "$source")"
      backup_path "$HOME/.config/$name"
      run cp -a -- "$source" "$HOME/.config/"
    done
    shopt -u nullglob
  fi

  for file in Xresources gtkrc-2.0; do
    [[ -f "$ROOT_DIR/$file" ]] || continue
    target="$HOME/.$file"
    backup_path "$target"
    run install -m 0644 "$ROOT_DIR/$file" "$target"
  done

  if [[ -d "$ROOT_DIR/local" ]]; then
    shopt -s nullglob
    for source in "$ROOT_DIR/local"/*; do
      name="$(basename "$source")"
      backup_path "$HOME/.local/$name"
      run cp -a -- "$source" "$HOME/.local/"
    done
    shopt -u nullglob
  fi

  if [[ -d "$ROOT_DIR/themes" ]]; then
    backup_path "$HOME/.themes"
    run mkdir -p "$HOME/.themes"
    run cp -a -- "$ROOT_DIR/themes/." "$HOME/.themes/"
  fi

  if [[ -d "$ROOT_DIR/bin" ]]; then
    backup_path "$HOME/bin"
    run mkdir -p "$HOME/bin"
    run cp -a -- "$ROOT_DIR/bin/." "$HOME/bin/"
    run chmod -R u+rwX "$HOME/bin"
  fi

  # These entry points are executed directly by bspwm/polybar autostart.
  for executable in "$HOME/.config/bspwm/bspwmrc" "$HOME/.config/polybar/launch.sh" "$HOME/bin/battery-alert" "$HOME/bin/cursor_tracker.sh"; do
    [[ -f "$executable" ]] && run chmod u+x "$executable"
  done

  if [[ -d "$ROOT_DIR/Images" ]]; then
    run mkdir -p "$HOME/Images"
    # Add bundled assets without overwriting files the user already has.
    run cp -an -- "$ROOT_DIR/Images/." "$HOME/Images/"
  fi

  # Resolve old hard-coded author paths only in the known GTK bookmarks file.
  bookmarks="$HOME/.config/gtk-3.0/bookmarks"
  if [[ -f "$bookmarks" ]]; then
    backup_path "$bookmarks"
    if ((DRY_RUN)); then
      info "[DRY-RUN] Replace stale /home/user paths in $bookmarks"
    else
      sed -i "s|/home/user|$HOME|g" "$bookmarks"
    fi
  fi
else
  info "Копирование dotfiles пропущено (--skip-dotfiles)."
fi

if ((!SKIP_SESSION)); then
  info "Настройка отдельной сессии BSPWM для X11"
  session_script="/usr/local/bin/zproger-bspwm-session"
  session_file="/usr/share/xsessions/zproger-bspwm.desktop"
  if ((DRY_RUN)); then
    printf '[DRY-RUN] install session launcher: %s\n' "$session_script"
    printf '[DRY-RUN] install X11 session entry: %s\n' "$session_file"
  else
    "${SUDO[@]}" install -d -m 0755 /usr/local/bin /usr/share/xsessions
    if [[ -e "$session_script" || -L "$session_script" ]]; then
      run mkdir -p "$BACKUP_DIR/system/usr/local/bin"
      run "${SUDO[@]}" cp -a -- "$session_script" "$BACKUP_DIR/system/usr/local/bin/"
    fi
    if [[ -e "$session_file" || -L "$session_file" ]]; then
      run mkdir -p "$BACKUP_DIR/system/usr/share/xsessions"
      run "${SUDO[@]}" cp -a -- "$session_file" "$BACKUP_DIR/system/usr/share/xsessions/"
    fi
    printf '%s\n' '#!/usr/bin/env bash' 'set -e' 'exec bspwm' | "${SUDO[@]}" tee "$session_script" >/dev/null
    "${SUDO[@]}" chmod 0755 "$session_script"
    printf '%s\n' '[Desktop Entry]' 'Name=Zproger BSPWM' 'Comment=Zproger BSPWM desktop (X11)' 'Exec=/usr/local/bin/zproger-bspwm-session' 'Type=Application' 'DesktopNames=bspwm' > "$BACKUP_DIR/zproger-bspwm.desktop"
    "${SUDO[@]}" install -m 0644 "$BACKUP_DIR/zproger-bspwm.desktop" "$session_file"
  fi
  if ((!DRY_RUN)); then : > "$BACKUP_DIR/session-installed"; fi
fi

if ((!DRY_RUN)); then
  ok "Установка завершена."
  info "Выход из текущего сеанса и выбор 'Zproger BSPWM' на экране входа активируют новую сессию."
  info "GNOME и текущий дисплейный менеджер не отключались."
  info "Резервная копия: $BACKUP_DIR"
  info "Лог: $LOG_FILE"
else
  ok "Проверка завершена: изменения не применялись."
fi
