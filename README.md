# WayTouch — Touch ID at the Wayland lock screen for the Apple M1 (J313)

> ⚠️ **Status: prepared, not yet hardware-tested.** The scripts are linted and
> packaged in CI, but fingerprint unlock has not been run on hardware by the
> author. Read the safety notes below and in
> **[PlumTouch's runbook](https://github.com/B4nJuice/PlumTouch/blob/main/docs/DECISION-AND-RUNBOOK.md)**
> before enrolling anything.

WayTouch is the **display layer**: it lets the built-in fingerprint sensor unlock
your **Wayland lock screen** (hyprlock, swaylock, gtklock, waylock) on an Apple
Silicon M1 MacBook Air running Linux. It is a thin, reversible userspace layer on
top of **[PlumTouch](https://github.com/B4nJuice/PlumTouch)**, which provides the
Secure Enclave kernel driver, the `fprintd` stack, **and the enrolment** (it
creates and stores the fingerprints). WayTouch only connects them to your lock
screen.

## What it does

- **`waytouch lock enable|disable|status`** — wires the installed Wayland
  locker's PAM service (`/etc/pam.d/<locker>`) so a fingerprint unlocks it, with
  your **password kept as a fallback**. Every change is backed up and reversible.
- **`waytouch enroll [finger]`** — a convenience that **hands over to PlumTouch**
  (`plumtouch-enroll`, or `plumtouch-setup` on first run). PlumTouch does the
  actual enrolment and the monitored read-only check of macOS-shared storage;
  WayTouch never creates or stores fingerprints itself.
- **`waytouch doctor`** — checks the sensor/driver/fprintd/locker setup.

## Requires PlumTouch first

WayTouch does nothing on its own. Install and set up
**[PlumTouch](https://github.com/B4nJuice/PlumTouch)** (kernel driver + fprintd +
monitored enrolment) first, then install WayTouch for the lock-screen piece. See
[`docs/INSTALL.md`](docs/INSTALL.md).

## Safety

- WayTouch **never writes to the Secure Enclave or the partition**. It only edits
  lock-screen PAM files, which are backed up (`*.waytouch.bak`) and removed by
  `waytouch lock disable`. Your password always works.
- Enrolment (creating/storing fingerprints) is PlumTouch's, and is monitored
  there: the guard (`xart_guard=1`) refuses to rewrite any record that predates
  Linux, failing closed rather than touching macOS's data.
- Never restore an old gigalocker image over the partition — see PlumTouch's
  [runbook](https://github.com/B4nJuice/PlumTouch/blob/main/docs/DECISION-AND-RUNBOOK.md).

## Build

Pure userspace; CI lints and packages it. See [`docs/BUILDING.md`](docs/BUILDING.md).
Install the built package (after PlumTouch), then:

```sh
sudo waytouch enroll           # hands over to PlumTouch to create/store the print
sudo waytouch lock enable      # fingerprint unlocks hyprlock, password still works
waytouch doctor                # sanity check
```

## Related

- **[PlumTouch](https://github.com/B4nJuice/PlumTouch)** — the kernel driver,
  SEP safety guard, and `sudo`/login integration this project builds on.

## License

GPL-2.0. See [`LICENSE`](LICENSE) and [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md).
