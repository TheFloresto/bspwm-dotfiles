#!/usr/bin/env bash
# Read-only diagnostics for Zproger BSPWM Fedora Edition.
set -u

pass=0
warn=0
fail=0

ok() { printf '\033[1;32m[ OK ]\033[0m %s\n' "$*"; pass=$((pass + 1)); }
warning() { printf '\033[1;33m[WARN]\033[0m %s\n' "$*"; warn=$((warn + 1)); }
error() { printf '\033[1;31m[FAIL]\033[0m %s\n' "$*"; fail=$((fail + 1)); }

printf '\nZPROGER BSPWM — FEDORA DIAGNOSTICS\n\n'

if [[ -r /etc/os-release ]]; then
  . /etc/os-release
  [[ "${ID:-}" == fedora ]] && ok "Fedora detected: ${PRETTY_NAME:-unknown}" || warning "Not Fedora: ${PRETTY_NAME:-unknown}"
  [[ "${VERSION_ID:-}" == 45 ]] && ok "Fedora 45 target" || warning "Target is Fedora 45; detected ${VERSION_ID:-unknown}"
else
  error "Cannot read /etc/os-release"
fi

[[ "${XDG_SESSION_TYPE:-}" == x11 ]] && ok "Current session is X11" || warning "Current session type is '${XDG_SESSION_TYPE:-unknown}', not X11"

required=(bspwm bspc sxhkd picom polybar rofi dunst feh alacritty fish xrandr xrdb xsetroot xclip xdotool thunar pamixer)
for command_name in "${required[@]}"; do
  command -v "$command_name" >/dev/null 2>&1 && ok "Command available: $command_name" || error "Missing required command: $command_name"
done

optional=(i3lock flameshot redshift brightnessctl nmcli notify-send dunstify)
for command_name in "${optional[@]}"; do
  command -v "$command_name" >/dev/null 2>&1 && ok "Optional command available: $command_name" || warning "Optional command missing: $command_name"
done

for path in \
  "$HOME/.config/bspwm/bspwmrc" \
  "$HOME/.config/sxhkd/sxhkdrc" \
  "$HOME/.config/polybar/config.ini" \
  "$HOME/.config/polybar/launch.sh" \
  "$HOME/bin/powermenu" \
  "$HOME/bin/random_wallpaper" \
  "$HOME/bin/volume"; do
  [[ -e "$path" ]] && ok "Config/file exists: $path" || error "Missing config/file: $path"
done

[[ -f /usr/share/xsessions/zproger-bspwm.desktop ]] && ok "X11 login entry installed" || warning "X11 login entry not found"

if rpm -q mesa-dri-drivers mesa-vulkan-drivers >/dev/null 2>&1; then
  ok "Mesa DRI and Vulkan packages installed"
else
  warning "Mesa DRI/Vulkan packages not both installed (AMD graphics use the in-kernel amdgpu driver plus Mesa)"
fi

printf '\nSummary: %d OK, %d warning(s), %d failure(s)\n' "$pass" "$warn" "$fail"
((fail == 0))
