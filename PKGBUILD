# WayTouch — Touch ID at the Wayland lock screen on the Apple M1 (J313).
#
# The DISPLAY layer on top of PlumTouch (SEP kernel driver + fprintd + monitored
# enrolment): wires the Wayland lock screen's PAM for fingerprint unlock
# (reversible, password kept), offers a silent, no-timeout Touch ID for sudo
# (pam_waytouch.so: finger or password at the same prompt) and ships the "Touch ID" manager window to list,
# test, add and remove fingerprints. Adding/removing is done by PlumTouch.
pkgname=waytouch
pkgver=0.3.0
pkgrel=1
pkgdesc="Touch ID for the Wayland lock screen + fingerprint manager on the Apple M1 (J313), built on PlumTouch"
arch=('aarch64')
url="https://github.com/B4nJuice/WayTouch"
license=('GPL-2.0-only')
depends=('plumtouch>=0.2.0' 'fprintd' 'bash' 'polkit'
         'python' 'python-gobject' 'gtk4' 'libadwaita')
makedepends=('git' 'pam' 'systemd')
optdepends=('hyprlock: Hyprland lock screen (primary target)'
            'swaylock: sway/wlroots lock screen'
            'gtklock: GTK lock screen'
            'waylock: minimal wlroots locker'
            'hyprpolkitagent: polkit agent for Hyprland (needed by the manager to add/remove fingers)')
# pam_waytouch.so = pam-fprint-grosshack (finger and password in parallel),
# patched to print nothing but the usual password prompt.
_grosshack=45b42524fb5783e1e555067743d7e0f70d27888a
source=(waytouch waytouch-manager io.github.b4njuice.WayTouch.desktop org.waytouch.policy
        "grosshack::git+https://gitlab.com/mishakmak/pam-fprint-grosshack.git#commit=$_grosshack"
        waytouch-sudo.patch)
sha256sums=('SKIP' 'SKIP' 'SKIP' 'SKIP' 'SKIP' 'SKIP')

prepare() {
  cd "$srcdir/grosshack"
  patch -Np1 -i "$srcdir/waytouch-sudo.patch"
}

build() {
  cd "$srcdir/grosshack/pam"
  printf '#define GETTEXT_PACKAGE "fprintd"\n#define LOCALEDIR "/usr/share/locale"\n' > config.h
  # shellcheck disable=SC2086
  gcc $CFLAGS $LDFLAGS -fPIC -shared -I. -o pam_waytouch.so pam_fprintd.c \
    -Wl,--version-script=pam_fprintd.ver -lpam -lsystemd -pthread
}

package() {
  install -Dm755 "$srcdir/waytouch"         "$pkgdir/usr/bin/waytouch"
  install -Dm755 "$srcdir/grosshack/pam/pam_waytouch.so" "$pkgdir/usr/lib/security/pam_waytouch.so"
  install -Dm755 "$srcdir/waytouch-manager" "$pkgdir/usr/bin/waytouch-manager"
  install -Dm644 "$srcdir/io.github.b4njuice.WayTouch.desktop" \
    "$pkgdir/usr/share/applications/io.github.b4njuice.WayTouch.desktop"
  install -Dm644 "$srcdir/org.waytouch.policy" \
    "$pkgdir/usr/share/polkit-1/actions/org.waytouch.policy"
}

# vim:set ts=8 sts=2 sw=2 et:
