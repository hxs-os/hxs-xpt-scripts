# hxs-xpt-scripts

[![lint scripts](https://github.com/hxs-os/hxs-xpt-scripts/actions/workflows/lint.yml/badge.svg)](https://github.com/hxs-os/hxs-xpt-scripts/actions/workflows/lint.yml)
[![make a tarball on release](https://github.com/hxs-os/hxs-xpt-scripts/actions/workflows/mktarballs.yml/badge.svg)](https://github.com/hxs-os/hxs-xpt-scripts/actions/workflows/mktarballs.yml)

a set of HxS-specific scripts to use with [`xpt`](https://sr.ht/~juanvel400/xpt) that do not fit in upstream.

## `xpt-mkchroot(8)`

`xpt-mkchroot(8)` creates `hxs.build` template archives used by `xpt-buildpackage(8)` to build packages in an isolated manner.

`xpt-mkchroot(8)` uses `hxsbootstrap(1)` to bootstrap a base HxS system, `bsdtar(1)` (with zstd) to create the archive, and `xpt(8)` to install base build dependencies.

## `xpt-buildpackage(8)`

`xpt-buildpackage(8)` uses a `hxs.build` template archive to build an `ebs(5)` formula in an isolated environment.

`xpt-buildpackage(8)` uses `ecw(8)` to enter the aforementioned environment, and `bsdtar(1)` (with zstd) to extract it.

## `xpt-mkindex(1)`

`xpt-mkindex(1)` is a python script that reads a JSON manifest containing information about a repository, and walks a pool looking for matching `.xpt` package archives, to then generate an `xpt.index(5)`.

it works similarly to `rig(1)`, the repository index generator from `xpt`, except the latter simply indexes a directory.

## `xpt-mkset(1)`

`xpt-mkset(1)` creates set files from a list of package paths.

a set file is a newline-separated list of packages to install in order, where each package is:

```set
name version checksum
```

## installation

```sh
make install
```

by default, installs to `/usr/local`, override with `PREFIX`:

```sh
make install PREFIX=/usr
```

> `DESTDIR` is supported for staged installations.

## project status

hxs-xpt-scripts is **not yet production-ready** for real-world usage.

- [CHANGELOG.md](./CHANGELOG.md) — release history
- [CONTRIBUTING.md](./CONTRIBUTING.md) — how to report bugs and send patches

## license

[BSD-3-Clause](https://spdx.org/licenses/BSD-3-Clause.html), see [LICENSE](./LICENSE)
