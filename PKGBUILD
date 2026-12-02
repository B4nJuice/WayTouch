# WayTouch — Touch ID at the Wayland lock screen on the Apple M1 (J313).
#
# Pure userspace: one bash script, the DISPLAY layer. It builds on PlumTouch
# (the SEP kernel driver + fprintd + fingerprint enrolment) — install and set
# that up first. WayTouch wires the Wayland lock screen's PAM for fingerprint
# unlock (reversible, password kept); `waytouch enroll` hands enrolment to
# PlumTouch, which creates and stores the fingerprints.
pkgname=waytouch
pkgver=0.1.0
pkgrel=1
pkgdesc="Touch ID at the Wayland lock screen on the Apple M1 (J313), built on PlumTouch"
arch=('any')
url="https://github.com/B4nJuice/WayTouch"
license=('GPL2')
depends=('plumtouch' 'fprintd')
optdepends=('hyprlock: Hyprland lock screen (primary target)'
            'swaylock: sway/wlroots lock screen'
            'gtklock: GTK lock screen'
            'waylock: minimal wlroots locker')
source=(waytouch)
sha256sums=('SKIP')

package() {
  install -Dm755 "$srcdir/waytouch" "$pkgdir/usr/bin/waytouch"
}

# vim:set ts=8 sts=2 sw=2 et:
