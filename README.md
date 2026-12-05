# hxs-xpt-scripts

[![lint scripts](https://github.com/hxs-os/hxs-xpt-scripts/actions/workflows/lint.yml/badge.svg)](https://github.com/hxs-os/hxs-xpt-scripts/actions/workflows/lint.yml)
[![make a tarball on release](https://github.com/hxs-os/hxs-xpt-scripts/actions/workflows/mktarballs.yml/badge.svg)](https://github.com/hxs-os/hxs-xpt-scripts/actions/workflows/mktarballs.yml)

a set of HxS-specific scripts to use with [`xpt`](https://sr.ht/~juanvel400/xpt) that do not fit in upstream.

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
