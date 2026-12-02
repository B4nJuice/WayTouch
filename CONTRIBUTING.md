# Contributing

Thanks for helping. WayTouch is the small **display layer** on top of
[PlumTouch](https://github.com/B4nJuice/PlumTouch); keep it that way. The hard
and dangerous parts (the SEP driver, the guard, creating/storing fingerprints)
live in PlumTouch — do not reimplement them here.

## Workflow
- Work on a branch; open a pull request against `main`. No direct pushes to `main`.
- One logical change per PR. Reference an issue when there is one.
- CI must stay green: `shellcheck` + syntax, and the package build.

## Scope rules
- WayTouch only ever edits **lock-screen PAM files** under `/etc/pam.d`, and only
  for installed Wayland lockers. Every edit must be backed up and reversible with
  `waytouch lock disable`.
- WayTouch must **never** write to the Secure Enclave or the disk partition, and
  must never run `fprintd-enroll` itself. Enrolment is delegated to PlumTouch.
- The password must always remain a working fallback (`sufficient`, never
  `required`, for `pam_fprintd`).

## Style
- Bash with `set -euo pipefail`; keep it `shellcheck`-clean (`-S warning`).
- Explain *why* in comments, not just *what*.

By contributing you agree your work is licensed GPL-2.0-only.
