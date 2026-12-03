# WayTouch — Touch ID at the Wayland lock screen on the Apple M1 (J313).
#
# The DISPLAY layer on top of PlumTouch (SEP kernel driver + fprintd + monitored
# enrolment): wires the Wayland lock screen's PAM for fingerprint unlock
# (reversible, password kept) and ships the "Touch ID" manager window to list,
# test, add and remove fingerprints. Adding/removing is done by PlumTouch.
pkgname=waytouch
pkgver=0.2.0
pkgrel=1
pkgdesc="Touch ID for the Wayland lock screen + fingerprint manager on the Apple M1 (J313), built on PlumTouch"
arch=('any')
url="https://github.com/B4nJuice/WayTouch"
license=('GPL-2.0-only')
depends=('plumtouch>=0.2.0' 'fprintd' 'bash' 'polkit'
         'python' 'python-gobject' 'gtk4' 'libadwaita')
optdepends=('hyprlock: Hyprland lock screen (primary target)'
            'swaylock: sway/wlroots lock screen'
            'gtklock: GTK lock screen'
            'waylock: minimal wlroots locker'
            'hyprpolkitagent: polkit agent for Hyprland (needed by the manager to add/remove fingers)')
source=(waytouch waytouch-manager io.github.b4njuice.WayTouch.desktop org.waytouch.policy)
sha256sums=('SKIP' 'SKIP' 'SKIP' 'SKIP')

package() {
  install -Dm755 "$srcdir/waytouch"         "$pkgdir/usr/bin/waytouch"
  install -Dm755 "$srcdir/waytouch-manager" "$pkgdir/usr/bin/waytouch-manager"
  install -Dm644 "$srcdir/io.github.b4njuice.WayTouch.desktop" \
    "$pkgdir/usr/share/applications/io.github.b4njuice.WayTouch.desktop"
  install -Dm644 "$srcdir/org.waytouch.policy" \
    "$pkgdir/usr/share/polkit-1/actions/org.waytouch.policy"
}

# vim:set ts=8 sts=2 sw=2 et:
