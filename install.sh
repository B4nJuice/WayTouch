#!/usr/bin/env bash
# WayTouch installer — Touch ID at the Wayland lock screen + the "Touch ID"
# fingerprint manager, on an Apple M1 MacBook Air (J313) that already runs
# PlumTouch.
#
#   bash install.sh                 install WayTouch, wire the lock screen,
#                                   make sure a polkit agent exists
#   bash install.sh --from DIR      use waytouch-*.pkg.tar.* from DIR (offline)
#   bash install.sh --no-lock       install only; do not touch the lock screen
#   bash install.sh --yes           do not ask before each step
#   bash install.sh --dry-run       print what would happen, change nothing
#   bash install.sh --uninstall     turn the lock screen and sudo back to the previous setup
#                                   and remove the package
#
# Safe and reversible: WayTouch never writes to the Secure Enclave or the disk
# partition. Each PAM file it edits is backed up first (*.waytouch.bak /
# *.bak-<date>), and your password keeps working everywhere.
#
# PlumTouch's installer runs this script for you (unless --minimal), so you
# only need it on its own to add WayTouch to an existing PlumTouch install.
set -euo pipefail

REPO=B4nJuice/WayTouch
FROM="" ; LOCK=1 ; YES=0 ; DRY=0 ; UNINSTALL=0 ; TAG=latest

BOLD=$'\e[1m'; GRN=$'\e[32m'; YEL=$'\e[33m'; RED=$'\e[31m'; OFF=$'\e[0m'
info() { printf '%s==>%s %s\n' "$GRN" "$OFF" "$*"; }
warn() { printf '%s!  %s%s\n' "$YEL" "$*" "$OFF"; }
die()  { printf '%s✗  %s%s\n' "$RED" "$*" "$OFF" >&2; exit 1; }
run()  { if [ "$DRY" = 1 ]; then printf '   [dry-run] %s\n' "$*"; else "$@"; fi; }
ask()  {
  [ "$YES" = 1 ] || [ "$DRY" = 1 ] && return 0
  printf '%s%s%s [Y/n] ' "$BOLD" "$1" "$OFF"; read -r r
  case "$r" in n|N|no|non) return 1 ;; *) return 0 ;; esac
}

usage() { sed -n '2,/^set -euo/p' "$0" | sed 's/^# \{0,1\}//;/^set -euo/d'; }

while [ $# -gt 0 ]; do
  case "$1" in
    --from) FROM="${2:?--from needs a directory}"; shift ;;
    --version) TAG="${2:?--version needs a tag, e.g. v0.2.0}"; shift ;;
    --no-lock) LOCK=0 ;;
    --yes|-y) YES=1 ;;
    --dry-run) DRY=1 ;;
    --uninstall) UNINSTALL=1 ;;
    -h|--help) usage; exit 0 ;;
    *) die "unknown option $1 (see --help)" ;;
  esac
  shift
done

SUDO=sudo; [ "$(id -u)" = 0 ] && SUDO=""

# ------------------------------------------------------------------ uninstall
if [ "$UNINSTALL" = 1 ]; then
  info "Turning the lock screen back to password-only…"
  command -v waytouch >/dev/null && run $SUDO waytouch lock disable || true
  command -v waytouch >/dev/null && run $SUDO waytouch sudo disable || true
  info "Removing the waytouch package (PlumTouch and your fingerprints stay)…"
  pacman -Q waytouch >/dev/null 2>&1 && run $SUDO pacman -R waytouch || true
  info "Done."
  exit 0
fi

# ----------------------------------------------------------------- pre-checks
if [ "$DRY" = 0 ]; then
  command -v pacman >/dev/null || die "this installer is for Arch Linux ARM (pacman not found)"
fi
if ! pacman -Q plumtouch >/dev/null 2>&1; then
  [ "$DRY" = 1 ] || die "PlumTouch is not installed. Install it first — its installer also installs WayTouch:
     https://github.com/B4nJuice/PlumTouch#install"
  warn "PlumTouch is not installed (dry-run continues)"
fi

# ---------------------------------------------------------- get the package
fetch_pkg() {  # -> path of waytouch-*.pkg.tar.* in $1
  local dir=$1
  if [ -n "$FROM" ]; then
    ls "$FROM"/waytouch-*.pkg.tar.* 2>/dev/null | sort -V | tail -1; return
  fi
  if command -v gh >/dev/null && gh auth status >/dev/null 2>&1; then
    local t=$TAG; [ "$t" = latest ] && t=$(gh release view -R "$REPO" --json tagName -q .tagName)
    gh release download "$t" -R "$REPO" -p 'waytouch-*.pkg.tar.*' -D "$dir" --clobber >&2
  else
    local api="https://api.github.com/repos/$REPO/releases/latest"
    [ "$TAG" = latest ] || api="https://api.github.com/repos/$REPO/releases/tags/$TAG"
    local url
    url=$(curl -fsSL "$api" | python3 -c 'import json,sys
for a in json.load(sys.stdin)["assets"]:
    if a["name"].startswith("waytouch-") and ".pkg.tar." in a["name"]: print(a["browser_download_url"]); break') \
      || die "cannot reach the GitHub release (private repo? run 'gh auth login' or use --from DIR)"
    curl -fL --retry 3 -o "$dir/${url##*/}" "$url" >&2
  fi
  ls "$dir"/waytouch-*.pkg.tar.* 2>/dev/null | sort -V | tail -1
}

TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
if [ "$DRY" = 1 ] && [ -z "$FROM" ]; then
  PKG="waytouch-<release>.pkg.tar.zst"
  info "[dry-run] would download WayTouch ($TAG) from github.com/$REPO"
else
  PKG=$(fetch_pkg "$TMP"); [ -n "$PKG" ] || die "no waytouch package found"
fi

# -------------------------------------------------------------------- install
info "Step 1/4 — install WayTouch ($PKG)"
echo "   adds: waytouch (CLI), waytouch-manager (the 'Touch ID' window), a menu entry,"
echo "   and a polkit rule so the window can ask for your password/finger."
ask "Install it?" || die "cancelled, nothing changed"
run $SUDO pacman -U --needed "$PKG"

# ------------------------------------------------------------ polkit agent
info "Step 2/4 — polkit agent (lets the Touch ID window ask for authentication)"
agent_running() { pgrep -fa 'polkit' 2>/dev/null | grep -qvE 'polkitd|pgrep'; }
if agent_running; then
  echo "   a polkit agent is already running — nothing to do."
elif [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] || command -v Hyprland >/dev/null; then
  echo "   Hyprland detected and no polkit agent running: hyprpolkitagent is the official one."
  if ask "Install and start hyprpolkitagent (systemd user service)?"; then
    run $SUDO pacman -S --needed hyprpolkitagent
    run systemctl --user enable --now hyprpolkitagent.service \
      || warn "could not start it now; add 'exec-once = systemctl --user start hyprpolkitagent' to hyprland.conf"
  fi
else
  warn "no polkit agent found: start your desktop's agent (e.g. polkit-gnome, lxqt-policykit)"
  warn "or the Touch ID window cannot add/remove fingers (the CLI still can)."
fi

# --------------------------------------------------------------- lock screen
if [ "$LOCK" = 1 ]; then
  info "Step 3/4 — Touch ID on the lock screen"
  if ask "Let your fingerprint unlock the lock screen (password still works)?"; then
    run $SUDO waytouch lock enable || warn "no Wayland locker found yet (install hyprlock, then: sudo waytouch lock enable)"
  fi
else
  info "Step 3/4 — lock screen left as is (--no-lock)"
fi

# --------------------------------------------------- quick password fallback
info "Step 4/4 — quick password fallback"
echo "   sudo: silent Touch ID with no timeout — touch the sensor or type your password,"
echo "   whichever you like, at the usual prompt. Lock screens: 1 try / 10 s, then password."
tune() {
  local f=$1
  [ -f "$f" ] || return 0
  grep -q 'pam_fprintd\.so' "$f" || return 0
  if grep -q 'pam_fprintd\.so.*max-tries' "$f"; then echo "   $f: already tuned"; return 0; fi
  run $SUDO cp -a "$f" "$f.bak-$(date +%Y%m%d-%H%M%S)"
  run $SUDO sed -i -E 's#(pam_fprintd\.so)#\1 max-tries=1 timeout=10#' "$f"
  echo "   $f: max-tries=1 timeout=10"
}
if ask "Apply the quick fallback?"; then
  run $SUDO waytouch sudo enable || warn "sudo left as is (try: sudo waytouch sudo enable)"
  for f in /etc/pam.d/hyprlock /etc/pam.d/swaylock \
           /etc/pam.d/gtklock /etc/pam.d/waylock; do tune "$f"; done
fi

echo
cat <<EOF
${GRN}${BOLD}WayTouch is installed.${OFF}
  - Open ${BOLD}Touch ID${OFF} from your app launcher (or run ${BOLD}waytouch manage${OFF}) to list,
    test, add and remove fingerprints and switch lock-screen unlock on/off.
  - Lock your screen and touch the sensor. Your password always works too.
  - ${BOLD}waytouch doctor${OFF} checks everything; ${BOLD}bash install.sh --uninstall${OFF} reverts.
EOF
