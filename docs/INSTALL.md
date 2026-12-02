# Installing WayTouch

WayTouch sits on top of [PlumTouch](https://github.com/B4nJuice/PlumTouch).
Install and set up PlumTouch **first** (its kernel driver + fprintd + the first
monitored enrolment), then add WayTouch for the lock screen.

## 1. PlumTouch first

Follow [PlumTouch's install guide](https://github.com/B4nJuice/PlumTouch/blob/main/docs/INSTALL.md):
install the `linux-asahi-sep` kernel and the `plumtouch` package, boot the new
kernel, and run `sudo plumtouch-setup` once (loads the driver, enrols your first
finger, monitored). Keep `linux-asahi` as the fallback boot entry.

## 2. Build or download the WayTouch package

From CI (the `build`/`tests` workflow artifact) or locally (`makepkg -f`, see
[BUILDING.md](BUILDING.md)). You get `waytouch-0.1.0-1-any.pkg.tar.*`.

## 3. Install

```sh
sudo pacman -U waytouch-0.1.0-1-any.pkg.tar.zst
```

`pacman` will require `plumtouch` and `fprintd` to be installed already (step 1).

## 4. Enrol a finger (optional — PlumTouch does the enrolling)

```sh
sudo waytouch enroll left-index-finger  # hands over to PlumTouch (plumtouch-enroll)
# equivalently, straight from PlumTouch:
sudo plumtouch-enroll left-index-finger
fprintd-list "$USER"                    # see enrolled fingers
```

`waytouch enroll` with no finger uses the default (right index); on a machine
where the driver is not loaded yet it hands over to `plumtouch-setup` (PlumTouch's
first-time monitored setup). WayTouch never creates or stores fingerprints itself.

## 5. Turn on lock-screen unlock

```sh
sudo waytouch lock enable     # wires hyprlock (and any other installed locker)
waytouch doctor               # sanity check
```

Lock your screen and touch the sensor. Your password still unlocks it.

## Reverting

```sh
sudo waytouch lock disable    # removes WayTouch's PAM lines, restores backups
sudo pacman -R waytouch       # remove the package
```

Removing WayTouch does not touch PlumTouch, your kernel, or enrolled fingerprints
(manage those with PlumTouch / `fprintd-delete "$USER"`).

## If fingerprint unlock blocks

If a match ever fails closed (the sensor stops answering until reboot), your
password still works. Check PlumTouch's recovery notes
([runbook](https://github.com/B4nJuice/PlumTouch/blob/main/docs/DECISION-AND-RUNBOOK.md)).
