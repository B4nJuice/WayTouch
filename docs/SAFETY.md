# Safety

WayTouch inherits PlumTouch's safety model. Read
[PlumTouch's decision & runbook](https://github.com/B4nJuice/PlumTouch/blob/main/docs/DECISION-AND-RUNBOOK.md)
first — it explains the shared storage, the guard levels, and the one real
trade-off. This page only covers what WayTouch adds.

## What WayTouch itself changes

| Action | Touches | Reversible? | Risk |
| --- | --- | --- | --- |
| `waytouch lock enable/disable` | text files in `/etc/pam.d` | yes (backup + `disable`) | none to macOS; a bad edit only affects that locker, and the password still works |
| `waytouch enroll` | nothing directly — it `exec`s PlumTouch's enroller | — | the risk lives in PlumTouch (below), not in WayTouch |

WayTouch never writes to the Secure Enclave or the partition. The only files it
writes are lock-screen PAM files, each backed up as `<service>.waytouch.bak` and
removed by `waytouch lock disable`.

## Enrolment (done by PlumTouch) is monitored and fails closed

`waytouch enroll` hands over to PlumTouch, which:

- is guarded by `xart_guard=1`: it refuses to rewrite any xART record that
  predates Linux. A refused write **fails closed** — the SEP stops answering
  until reboot, and macOS's data is left untouched.
- images the shared gigalocker **read-only** before and after and diffs them,
  reporting exactly which SEP records changed (exit 0 = only Linux-owned records;
  1 = a pre-existing record changed, review; other = stop and report).
- keeps the before/after images for diffing only. **Never restore one over the
  partition** — anti-replay will reject it and can desync SEP state.

See PlumTouch's [runbook](https://github.com/B4nJuice/PlumTouch/blob/main/docs/DECISION-AND-RUNBOOK.md).

## Rules

- Run enrolment on AC power.
- Keep your `linux-asahi` kernel as the fallback boot entry until Touch ID is
  proven stable (PlumTouch installs alongside it, never replacing it).
- Your password remains a valid login/unlock everywhere. If fingerprint unlock
  ever misbehaves, `sudo waytouch lock disable` reverts the lock screen instantly.

## Reporting a vulnerability

See [SECURITY.md](../SECURITY.md).
