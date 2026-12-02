# Building WayTouch

WayTouch is pure userspace (two scripts), so building is trivial and needs no
cross-compilation. CI lints the scripts with `shellcheck`, checks syntax, and
builds the package.

## In CI

The `tests` workflow (`.github/workflows/test.yml`) runs on every pull request:

- `shellcheck` and `bash -n` / `sh -n` on `bin/waytouch` and `bin/waytouch-enroll`;
- `makepkg` in an Arch container to produce `waytouch-*.pkg.tar.*`
  (built **without** `-s`, since the runtime deps `plumtouch`/`fprintd` are not in
  any repo and are not needed to build — the scripts have no build step).

The package is `arch=any`, so CI builds it on a normal x86 Arch container; the
result installs on your aarch64 machine all the same.

## Locally (optional)

On any Arch system:

```sh
makepkg -f                      # no -s: runtime deps are recorded, not installed
namcap waytouch-*.pkg.tar.*     # optional lint
```

You do **not** need to build on the M1 to produce the package. You do need
PlumTouch installed to *use* it.

## Install

See [INSTALL.md](INSTALL.md).
