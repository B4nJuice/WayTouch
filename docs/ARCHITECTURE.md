# How WayTouch works

WayTouch is two small scripts and some PAM wiring. All the hard parts — talking
to the Secure Enclave, the fingerprint sensor, and the safety guard — live in
[PlumTouch](https://github.com/B4nJuice/PlumTouch); WayTouch only connects them
to the Wayland lock screen and to enrolment.

## The unlock path

```
  touch sensor ──> SEP (apple_sep, xart_guard) ──> libfprint ──> fprintd (D-Bus)
                                                                      │
  hyprlock/swaylock/… ──PAM──> pam_fprintd.so ──────────────────────┘
        │
        └──PAM fallback──> pam_unix.so (your password)
```

A Wayland locker authenticates through PAM. `waytouch lock enable` inserts, at
the top of the locker's `/etc/pam.d/<service>` auth stack:

```
auth    sufficient    pam_fprintd.so    # WAYTOUCH
```

- `sufficient` means: if the fingerprint matches, authentication succeeds and the
  stack stops. If it does not (no match, timeout, or no sensor), PAM falls
  through to the lines already there — normally `pam_unix.so`, i.e. your
  password. So the password is always a working fallback; WayTouch never removes
  it.
- The line is tagged `# WAYTOUCH` so `waytouch lock disable` can remove exactly
  what it added, and the original file is also saved as `<service>.waytouch.bak`.

### Locker specifics

- **hyprlock** (primary target) runs PAM auth in a background thread and does not
  draw a separate "touch the sensor" prompt; with WayTouch wired, simply touching
  the sensor unlocks, and typing your password still works.
- **swaylock / gtklock / waylock** use PAM the same way. WayTouch only touches a
  locker's PAM file if that locker is installed (or its PAM file already exists).

## Enrolment is PlumTouch's, not WayTouch's

Creating and storing fingerprints belongs to
[PlumTouch](https://github.com/B4nJuice/PlumTouch). `waytouch enroll` is only a
convenience: it `exec`s PlumTouch's monitored enroller — `plumtouch-enroll` for
an extra finger, or `plumtouch-setup` on the very first run (which also creates
Linux's SEP identity in the one-time keybag-create window). PlumTouch does the
`fprintd-enroll` and the read-only before/after diff of the macOS-shared
gigalocker. WayTouch never runs `fprintd-enroll` itself. See [SAFETY.md](SAFETY.md).

## What WayTouch deliberately does not do

- It does not write to the disk partition or the Secure Enclave, ever.
- It does not create, store, list or delete fingerprints — that is PlumTouch's job.
- It does not change login or greeter PAM — also PlumTouch's job. The one
  exception is opt-in: `waytouch sudo enable` swaps PlumTouch's `pam_fprintd`
  sudo line for `pam_waytouch.so` (pam-fprint-grosshack, patched silent), which
  listens for the finger while the normal password prompt is open, with no
  timeout. `waytouch sudo disable` puts the old line back.
- It does not set the guard level or load the driver (the first `enroll` hands
  over to `plumtouch-setup`, which does so, with monitoring).
