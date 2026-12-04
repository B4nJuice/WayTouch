# WayTouch — Touch ID lock screen for Asahi Linux on the M1 MacBook Air

Use the built-in Touch ID fingerprint sensor on Asahi Linux (Arch Linux ARM) to unlock
the Wayland lock screen (hyprlock, swaylock, gtklock, waylock) and manage your
fingerprints from a GTK4 window.

**Unlock hyprlock, swaylock, gtklock or waylock with the built-in Touch ID
sensor of the M1 MacBook Air under Asahi Linux, and manage your fingerprints in
a small GTK4 / libadwaita window.** Your password always keeps working.

[![tests](https://github.com/B4nJuice/WayTouch/actions/workflows/test.yml/badge.svg)](https://github.com/B4nJuice/WayTouch/actions/workflows/test.yml)
[![license: GPL-2.0](https://img.shields.io/badge/license-GPL--2.0-blue.svg)](LICENSE)
![Wayland](https://img.shields.io/badge/Wayland-hyprlock%20%7C%20swaylock%20%7C%20gtklock%20%7C%20waylock-informational)

<p align="center">
  <img src="docs/img/manager-light.png" width="420" alt="The Touch ID window, light">
  <img src="docs/img/manager-dark.png" width="420" alt="The Touch ID window, dark with an orange accent">
</p>

WayTouch is the **display layer** on top of
**[PlumTouch](https://github.com/B4nJuice/PlumTouch)**, which provides the Secure
Enclave kernel driver, the fprintd stack and the **monitored enrolment**.
PlumTouch creates and stores fingerprints; WayTouch connects them to your lock
screen and gives you a window to manage them.

## Status: working on real hardware ✅

On a MacBook Air M1 (J313) with Hyprland + hyprlock:

| Checked on the machine | Result |
| --- | --- |
| `waytouch lock enable` → hyprlock unlocks with a finger | ✅ |
| Password still unlocks the lock screen | ✅ |
| Touch ID window: lists the enrolled fingers, sensor and PAM status | ✅ |
| Window follows light/dark, accent colour and a custom GTK theme | ✅ (rendered and checked) |
| macOS Touch ID still works afterwards | ✅ |

New in 0.2.0, and so far exercised only up to the password/consent prompt (the
underlying `plumtouch-enroll` is the same as the CLI): **Add** and **Remove** in
the window. The window, the installer and the package are checked by CI on every
change, including an offscreen render of the window in each appearance mode.

## Install

**New machine:** use PlumTouch's installer. It installs WayTouch by default
(`--minimal` leaves it out):

```sh
bash plumtouch-install.sh
```

**PlumTouch already installed:** download the installer from the
[latest release](https://github.com/B4nJuice/WayTouch/releases/latest):

```sh
curl -fLO https://github.com/B4nJuice/WayTouch/releases/latest/download/waytouch-install.sh
```

then run it:

```sh
bash waytouch-install.sh
```

That installs WayTouch, a polkit agent if needed, lock-screen unlock and the
quick password fallback. Options, to add to that same command if you want them:
`--no-lock` (install only, leave the lock screen alone), `--dry-run` (show the
plan, change nothing), `--uninstall` (revert).

The installer: installs the package (CLI, the Touch ID window, a menu entry, a
polkit rule); on Hyprland, installs and starts **hyprpolkitagent** if no polkit
agent runs (the window needs one to ask for your password or finger); wires the
lock screen; turns on silent Touch ID for `sudo` (the usual password prompt,
nothing else printed, no timeout: touch the sensor at any moment or type your
password); and sets the quick password fallback (`max-tries=1 timeout=10`) on
the locker. Every PAM file is backed up first.

By hand: `sudo pacman -U waytouch-*.pkg.tar.zst && sudo waytouch lock enable`.
Pacman local repo and building: [`docs/INSTALL.md`](docs/INSTALL.md),
[`docs/BUILDING.md`](docs/BUILDING.md).

## The Touch ID window

Open **Touch ID** from your app launcher, or run `waytouch manage`.

- **Status** — sensor detected, Touch ID for sudo/login/polkit, and a switch for
  **lock-screen unlock** (`waytouch lock enable|disable` behind the scenes).
- **Fingerprints** — every enrolled finger with **Test** (a real fprintd verify,
  exactly what sudo or the lock screen does) and **Remove**; **+** to add one.
- **Add / Remove** run PlumTouch's monitored `plumtouch-enroll` through polkit:
  you confirm, authenticate, touch the sensor, and the window streams the log
  and ends with PlumTouch's verdict on the storage shared with macOS —
  **OK**, **REVIEW** or **STOP**.
- On a machine where Touch ID is not set up yet, it offers to run the first
  setup (`plumtouch-setup`) in a terminal.

`waytouch list` prints the same information without a window.

### Appearance — follows your theme

By default the window follows **your system**: light/dark and the accent colour
from your desktop settings (xdg-desktop-portal / gsettings), and the **GTK theme
you chose** (`GTK_THEME`, `~/.config/gtk-4.0/settings.ini` or
`gsettings … gtk-theme`) when it ships a `gtk-4.0` stylesheet. It switches live
when your desktop flips between light and dark.

You can override it in the window's **Appearance** section, or in
`~/.config/waytouch/manager.ini`:

```ini
[appearance]
color-scheme = system   ; system | light | dark
accent       = system   ; system | blue | teal | green | yellow | orange | red | pink | purple | slate | #rrggbb
gtk-theme    = system   ; system (your GTK theme, if any) | adwaita | <theme name>
css          =          ; optional path to an extra stylesheet, loaded last
```

or for one run: `waytouch manage --color-scheme dark --accent "#e5a50a"`.

## Command line

```sh
waytouch manage                  # the Touch ID window
waytouch list                    # enrolled fingers + what uses Touch ID
sudo waytouch lock enable        # fingerprint unlock for installed Wayland lockers
sudo waytouch lock disable       # back to password only
waytouch lock status
sudo waytouch sudo enable        # sudo: finger or password at the same prompt, silent, no timeout
sudo waytouch sudo disable       # back to the previous sudo setup
waytouch doctor                  # check sensor, driver, fprintd, lockers
waytouch enroll [finger]         # hands over to PlumTouch's plumtouch-enroll
```

## Safety

- WayTouch **never writes to the Secure Enclave or the disk partition**. It edits
  lock-screen PAM files only, with a backup (`*.waytouch.bak`), and
  `waytouch lock disable` removes exactly its line. The password stays in the
  PAM stack as the fallback.
- Adding or removing a finger is **PlumTouch's** job, done by
  `plumtouch-enroll`: read-only image of the macOS-shared storage before and
  after, record-by-record diff, and the kernel guard (`xart_guard=1`) refuses to
  rewrite macOS's own records. The window only starts it and shows its output.
- The polkit rule allows exactly two programs (`/usr/bin/plumtouch-enroll`,
  `/usr/bin/waytouch`), and only after administrator authentication.

## Requirements

Apple M1 MacBook Air (J313) with [PlumTouch](https://github.com/B4nJuice/PlumTouch)
set up; Arch Linux ARM; a Wayland lock screen; GTK 4, libadwaita ≥ 1.6 and
PyGObject for the window (pulled in by the package).

## FAQ

**Does Touch ID work on Asahi Linux?** Not in official Asahi Linux, where Touch
ID support is still listed as TBA. Yes on the M1 MacBook Air (J313) with
[PlumTouch](https://github.com/B4nJuice/PlumTouch), which provides the Secure
Enclave driver and fprintd stack; WayTouch adds lock-screen unlock and the
fingerprint window on top.

**Does it work on Fedora Asahi Remix?** No: WayTouch and PlumTouch are packaged
for Arch Linux ARM only (pacman / PKGBUILD).

**Which Macs are supported?** The MacBook Air M1 2020 (J313 / T8103). Other M1
machines (J274 Mac mini, J293 MacBook Pro 13") are untested and need their own
device tree in PlumTouch; M2 and later are out of scope.

**Which lock screens?** hyprlock is tested on the machine; swaylock, gtklock and
waylock are wired the same way through PAM but not yet checked on hardware.

**Does my password still work?** Yes. WayTouch adds a `sufficient` fingerprint
line above the existing password line, and `sudo waytouch lock disable` removes
it.

## Related projects

- **[PlumTouch](https://github.com/B4nJuice/PlumTouch)** — the kernel driver,
  Secure Enclave safety guard, monitored enrolment and `sudo`/login integration
  this project builds on.
- **[paid4j/touchid-asahi-m1](https://github.com/paid4j/touchid-asahi-m1)** —
  the J313 (M1 MacBook Air) port of the SEP driver and its Touch ID patches.
- **[aurora-silicon/linux](https://github.com/aurora-silicon/linux)** — the
  Secure Enclave (SEP) driver and xART guard.
- **[aurora-silicon/alarm-aurora](https://github.com/aurora-silicon/alarm-aurora)** —
  Arch Linux ARM packages for the aurora Touch ID userspace stack.

## Name and forks

The code is GPL-2.0: you are free to study, modify, fork and redistribute it
under the same licence. The **WayTouch** and **PlumTouch** names, however, refer
to these projects: forks and modified versions must use a different name and must
not present themselves as the official project. Contributions are welcome here
through pull requests.

## License

GPL-2.0-only. See [`LICENSE`](LICENSE) and [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md).
